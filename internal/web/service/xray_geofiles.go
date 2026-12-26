package service

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"slices"
	"strings"
	"time"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/config"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/logger"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/xray"
)

// The installed core and a staged replacement can have different asset
// requirements. Only probe a binary if the difference actually matters.
func requiresUnscheduledAssets(ctx context.Context, binary string) bool {
	before, err := os.Stat(binary)
	if err != nil || !before.Mode().IsRegular() {
		return false
	}
	probe, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()
	cmd := exec.CommandContext(probe, binary, "-version")
	cmd.WaitDelay = time.Second
	data, err := cmd.Output()
	if err != nil || probe.Err() != nil || !sameCoreFile(binary, before) {
		return false
	}
	fields := strings.Fields(string(data))
	if len(fields) < 2 || fields[0] != "Xray" || strings.Trim(strings.TrimPrefix(fields[1], "v"), "0123456789.") != "" {
		return false
	}
	minCmp, okMin := compareXrayCoreVersions(fields[1], "26.6.27")
	maxCmp, okMax := compareXrayCoreVersions(fields[1], "26.10.31")
	return okMin && okMax && minCmp >= 0 && maxCmp < 0
}

func sameCoreFile(binary string, before os.FileInfo) bool {
	after, err := os.Stat(binary)
	if before == nil {
		return errors.Is(err, os.ErrNotExist)
	}
	return err == nil && os.SameFile(before, after) && before.Size() == after.Size() && before.ModTime().Equal(after.ModTime())
}

// missingAssets contains only absent files. Never disclose private filenames
// or fetch an arbitrary URL supplied in the template.
type missingAssets struct {
	download []string
	standard []string
	custom   int
}

func (m missingAssets) hint() string {
	names := m.standard
	if m.custom > 0 {
		names = append(slices.Clone(names), fmt.Sprintf("%d custom file(s)", m.custom))
	}
	if len(names) == 0 {
		return ""
	}
	return ". Missing geodata: " + strings.Join(names, ", ")
}

func assetPresent(name string) bool {
	dirs := []string{assetDir()}
	if runtime.GOOS != "windows" {
		dirs = append(dirs, "/usr/local/share/xray", "/usr/share/xray", "/opt/share/xray")
	}
	for _, dir := range dirs {
		if info, err := os.Stat(filepath.Join(dir, name)); err == nil && info.Mode().IsRegular() {
			return true
		}
	}
	return false
}

// Look for explicit external references, including keys in dns.hosts. The
// two bundled databases implied by plain rules are only diagnostic hints.
// Fetching those implicitly would make a default config depend on the network.
func visitAssetRules(raw []byte, diagnose bool, visit func(string, bool)) {
	if len(raw) == 0 || (!diagnose && !bytes.Contains(bytes.ToLower(raw), []byte("ext")) && !bytes.Contains(raw, []byte(`\`))) {
		return
	}
	dec := json.NewDecoder(bytes.NewReader(raw))
	for {
		token, err := dec.Token()
		if err != nil {
			return
		}
		text, ok := token.(string)
		if !ok {
			continue
		}
		prefix, rule, ok := strings.Cut(strings.TrimLeft(text, "!"), ":")
		if !ok {
			continue
		}
		switch strings.ToLower(prefix) {
		case "ext", "ext-ip", "ext-domain", "ext-site":
			if name, code, ok := strings.Cut(rule, ":"); ok && code != "" {
				visit(name, true)
			}
		case "geoip", "geosite":
			if diagnose {
				visit(strings.ToLower(prefix)+".dat", false)
			}
		}
	}
}

func inspectAssets(ctx context.Context, cfg *xray.Config, binary string, diagnose bool) missingAssets {
	var result missingAssets
	if cfg == nil {
		return result
	}
	// An explicit ext: reference may also be implied by a bundled rule.
	required := map[string]bool{}
	add := func(name string, fetch bool) {
		if !validGeofileName(name) {
			return
		}
		required[name] = required[name] || fetch
	}
	for _, raw := range [][]byte{cfg.RouterConfig, cfg.DNSConfig, cfg.Transport, cfg.OutboundConfigs} {
		visitAssetRules(raw, diagnose, add)
	}
	for _, in := range cfg.InboundConfigs {
		visitAssetRules(in.StreamSettings, diagnose, add)
		visitAssetRules(in.Sniffing, diagnose, add)
	}
	var schedule xrayGeodataSchedule
	if len(cfg.Geodata) > 0 && json.Unmarshal(cfg.Geodata, &schedule) == nil {
		// Older cores stat every listed file even if cron is absent or null.
		// A present but empty cron is invalid and cannot be fixed by downloading.
		probed := false
		for _, entry := range schedule.Assets {
			name := entry.File
			if !validGeofileName(name) || required[name] {
				continue
			}
			if schedule.Cron != nil {
				if strings.TrimSpace(*schedule.Cron) != "" {
					add(name, true)
				}
				continue
			}
			if _, known := geofileAllowlist[name]; (!known && !diagnose) || assetPresent(name) {
				continue
			}
			if !probed {
				if !requiresUnscheduledAssets(ctx, binary) {
					break
				}
				probed = true
			}
			add(name, true)
		}
	}
	dir, err := filepath.Abs(assetDir())
	bin, binErr := filepath.Abs(config.GetBinFolderPath())
	local := err == nil && binErr == nil && dir == bin
	for name, fetch := range required {
		if assetPresent(name) {
			continue
		}
		if _, known := geofileAllowlist[name]; !known {
			result.custom++
			continue
		}
		result.standard = append(result.standard, name)
		if local && fetch {
			result.download = append(result.download, name)
		}
	}
	slices.Sort(result.standard)
	slices.Sort(result.download)
	return result
}

// The caller owns xrayUpdateMu. Keep the active core online, stage and verify
// the complete batch, and never replace a file created during the download.
func (s *ServerService) fetchMissingAssets(ctx context.Context, names []string) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	bin := config.GetBinFolderPath()
	stage, err := os.MkdirTemp(bin, ".geodata-*")
	if err != nil {
		return errors.New("cannot create the geodata staging directory")
	}
	defer os.RemoveAll(stage)
	client := s.settingService.NewProxiedHTTPClient(90 * time.Second)
	var files []stagedGeofile
	for _, name := range names {
		entry, known := geofileAllowlist[name]
		if !known || entry.FileName != name {
			return errors.New("geodata file is not in the built-in list")
		}
		if assetPresent(name) {
			continue
		}
		// Avoid conditional requests and timestamp changes on the destination.
		staged, err := s.stageGeofileRelease(ctx, client, []geofileEntry{entry}, stage, stage)
		if err != nil {
			if ctx.Err() != nil {
				return ctx.Err()
			}
			return fmt.Errorf("cannot download or verify %s from the huzf mirror: %w", name, err)
		}
		if len(staged) != 1 {
			return fmt.Errorf("empty mirror response for missing %s", name)
		}
		files = append(files, stagedGeofile{stagePath: staged[0].stagePath, destPath: filepath.Join(bin, name)})
	}
	for _, file := range files {
		if err := ctx.Err(); err != nil {
			return err
		}
		name := filepath.Base(file.destPath)
		if assetPresent(name) {
			continue
		}
		if err := os.Link(file.stagePath, file.destPath); err != nil && (!errors.Is(err, os.ErrExist) || !assetPresent(name)) {
			return fmt.Errorf("cannot install %s without replacing an existing file", name)
		}
	}
	return nil
}

// A restart must not wait for the network while holding the lifecycle lock.
// The normal reconcile job rebuilds the config after a successful fetch, and
// honors any intervening manual stop. The updater owns the same download slot.
var automaticGeo struct {
	// Guarded by xrayUpdateMu.
	failed  string
	retryAt time.Time
}

func (s *XrayService) awaitMissingAssets(cfg *xray.Config) error {
	binary := xray.GetBinaryPath()
	if runtime.GOOS == "windows" {
		binary += ".exe"
	}
	missing := inspectAssets(context.Background(), cfg, binary, false).download
	if len(missing) == 0 {
		return nil
	}
	names := strings.Join(missing, ", ")
	if !xrayUpdateMu.TryLock() {
		s.SetToNeedReconcile()
		return fmt.Errorf("waiting for another update before preparing geodata: %s", names)
	}
	if automaticGeo.failed == names && time.Now().Before(automaticGeo.retryAt) {
		xrayUpdateMu.Unlock()
		return fmt.Errorf("geodata download failed, retry pending: %s", names)
	}
	go func() {
		defer xrayUpdateMu.Unlock()
		ctx, cancel := context.WithTimeout(context.Background(), 4*time.Minute)
		defer cancel()
		if err := (&ServerService{}).fetchMissingAssets(ctx, missing); err != nil {
			automaticGeo.failed, automaticGeo.retryAt = names, time.Now().Add(time.Minute)
			logger.Warning("Xray geodata download failed: ", err)
			return
		}
		automaticGeo.failed = ""
		s.SetToNeedReconcile()
	}()
	return fmt.Errorf("downloading missing geodata before starting Xray: %s", names)
}

// Keep the old process serving requests while obtaining missing files. When
// the download completes, only test the current config, never the stale one.
func (s *ServerService) checkStagedXray(ctx context.Context, staged string, identity os.FileInfo) error {
	cfg, err := s.xrayService.GetXrayConfig()
	if err != nil {
		return err
	}
	needed := inspectAssets(ctx, cfg, staged, false).download
	if len(needed) > 0 {
		assetCtx, cancel := context.WithTimeout(ctx, 4*time.Minute)
		err = s.fetchMissingAssets(assetCtx, needed)
		cancel()
		if err != nil {
			return err
		}
		if !sameCoreFile(staged, identity) {
			return errors.New("staged Xray executable changed during the update")
		}
		cfg, err = s.xrayService.GetXrayConfig()
		if err != nil {
			return err
		}
		if more := inspectAssets(ctx, cfg, staged, false).download; len(more) != 0 {
			return fmt.Errorf("geodata requirements changed during the update, retry with the current config: %s", strings.Join(more, ", "))
		}
	}
	if !sameCoreFile(staged, identity) {
		return errors.New("staged Xray executable changed during the update")
	}
	if err := xray.CheckConfigContext(ctx, staged, cfg); err != nil {
		if errors.Is(err, xray.ErrConfigRejected) {
			if hint := inspectAssets(ctx, cfg, staged, true).hint(); hint != "" {
				return fmt.Errorf("%w%s", err, hint)
			}
		}
		return err
	}
	return nil
}
