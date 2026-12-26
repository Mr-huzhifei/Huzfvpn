package service

import (
	"context"
	"crypto/sha256"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"runtime"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/xray"
)

func TestGeoAssetRules(t *testing.T) {
	bin := t.TempDir()
	t.Setenv("XUI_BIN_FOLDER", bin)
	t.Setenv("XRAY_LOCATION_ASSET", bin)
	cfg := &xray.Config{
		RouterConfig:    []byte(`{"rules":[{"ip":["!ext-ip:geoip_IR.dat:private","geoip:private","ext:../geoip_RU.dat:x","ext:private-customer.dat:x"]}]}`),
		DNSConfig:       []byte(`{"hosts":{"ext-domain:geosite_RU.dat:test":"localhost","geosite:cn":"localhost"}}`),
		OutboundConfigs: []byte(`[{"settings":{"finalRules":[{"ip":["EXT:geoip_IR.dat:cn"]}]}}]`),
		Geodata:         []byte(`{"cron":"0 4 * * *","assets":[{"file":"geosite_IR.dat"},{"file":"../geoip.dat"},{"file":"private-customer.dat"}]}`),
	}
	got := inspectAssets(t.Context(), cfg, "missing", true)
	if !slices.Equal(got.download, []string{"geoip_IR.dat", "geosite_IR.dat", "geosite_RU.dat"}) {
		t.Fatalf("download: %v", got.download)
	}
	if got.custom != 1 || strings.Contains(got.hint(), "customer") || !strings.Contains(got.hint(), "geoip.dat") || !strings.Contains(got.hint(), "geosite.dat") {
		t.Fatalf("unsafe or incomplete hint: %s", got.hint())
	}
	if err := os.WriteFile(filepath.Join(bin, "geosite_IR.dat"), []byte("custom"), 0o600); err != nil {
		t.Fatal(err)
	}
	got = inspectAssets(t.Context(), cfg, "missing", false)
	if !slices.Equal(got.download, []string{"geoip_IR.dat", "geosite_RU.dat"}) {
		t.Fatalf("overwrite planned: %v", got)
	}
	t.Setenv("XRAY_LOCATION_ASSET", t.TempDir())
	if found := inspectAssets(t.Context(), cfg, "missing", false); len(found.download) > 0 {
		t.Fatalf("must not download into inactive bin: %v", found)
	}
}

func TestGeoAssetVersionRange(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("shell fixture is Unix-only")
	}
	bin := t.TempDir()
	t.Setenv("XUI_BIN_FOLDER", bin)
	t.Setenv("XRAY_LOCATION_ASSET", bin)
	core := filepath.Join(bin, "candidate")
	for _, tc := range []struct {
		version string
		legacy  bool
	}{
		{"26.6.22", false}, {"26.6.27", true}, {"26.10.21", true}, {"v26.10.30", true}, {"26.10.31", false}, {"26.12.22", false}, {"2.0.0", false}, {"26.7.bad", false}, {"26.7.-1", false},
	} {
		if err := os.WriteFile(core, []byte(fakeXrayCore(tc.version, true)), 0o700); err != nil {
			t.Fatal(err)
		}
		for _, cron := range []string{"", `"cron":null,`, `"cron":"",`, `"cron":"0 4 * * *",`} {
			cfg := &xray.Config{Geodata: []byte(`{` + cron + `"assets":[{"file":"geoip_RU.dat","url":"https://example.invalid/custom"}]}`)}
			want := cron == `"cron":"0 4 * * *",` || (tc.legacy && (cron == "" || cron == `"cron":null,`))
			got := inspectAssets(t.Context(), cfg, core, false).download
			if (len(got) > 0) != want {
				t.Errorf("version %s, %q: %v", tc.version, cron, got)
			}
		}
	}
	marker := filepath.Join(bin, "probed")
	if err := os.WriteFile(core, []byte("#!/bin/sh\ntouch '"+marker+"'\necho 'Xray 26.6.27'\n"), 0o700); err != nil {
		t.Fatal(err)
	}
	for _, raw := range []string{`{}`, `{"cron":"","assets":[{"file":"geoip_IR.dat"}]}`, `{"assets":[{"file":"private.dat"}]}`, `{"assets":[{"file":"../geoip.dat"}]}`} {
		if len(inspectAssets(t.Context(), &xray.Config{Geodata: []byte(raw)}, core, false).download) > 0 {
			t.Fatal(raw)
		}
	}
	if _, err := os.Stat(marker); !errors.Is(err, os.ErrNotExist) {
		t.Fatal("ran an unnecessary version probe")
	}
}

func geoUpdateEnv(t *testing.T, repo string) string {
	t.Helper()
	bin := geofileTestEnv(t, map[string]geofileEntry{
		"geoip_IR.dat": {repo, "geoip_IR.dat", "geoip_IR.dat", "v1"},
		"geoip_RU.dat": {repo, "geoip_RU.dat", "geoip_RU.dat", "v1"},
	})
	t.Setenv("XUI_LOG_FOLDER", t.TempDir())
	t.Setenv("XRAY_LOCATION_ASSET", bin)
	stopped := isManuallyStopped.Swap(false)
	reconcile := isNeedXrayReconcile.Swap(false)
	t.Cleanup(func() {
		isManuallyStopped.Store(stopped)
		isNeedXrayReconcile.Store(reconcile)
	})
	return bin
}

func setTestGeoAsset(t *testing.T, name string) {
	t.Helper()
	settings := SettingService{}
	template, err := settings.GetXrayConfigTemplate()
	if err != nil {
		t.Fatal(err)
	}
	var cfg xray.Config
	if err := json.Unmarshal([]byte(template), &cfg); err != nil {
		t.Fatal(err)
	}
	cfg.Geodata = []byte(fmt.Sprintf(`{"assets":[{"file":%q,"url":"https://example.invalid/never-download"}]}`, name))
	if err := settings.saveSetting("xrayTemplateConfig", string(mustJSON(t, cfg))); err != nil {
		t.Fatal(err)
	}
}

func TestXrayGeodataSwitch(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("shell fixture is Unix-only")
	}
	for _, tc := range []struct {
		name, candidate string
		bad, need       bool
	}{
		{"staged legacy needs file", "26.10.21", false, true},
		{"modern has no schedule", "26.10.31", false, false},
		{"bad digest leaves old core online", "26.6.27", true, true},
	} {
		t.Run(tc.name, func(t *testing.T) {
			srv, hits := geofileServer(t, []fakeUpstream{{repo: "mirror", assets: map[string]string{"geoip_IR.dat": "verified"}, corrupt: map[string]bool{"geoip_IR.dat": tc.bad}}})
			bin := geoUpdateEnv(t, srv.URL+"/mirror")
			installed := fakeXrayCore("26.12.22", true)
			if err := os.WriteFile(xray.GetBinaryPath(), []byte(installed), 0o700); err != nil {
				t.Fatal(err)
			}
			setTestGeoAsset(t, "geoip_IR.dat")
			running := startFakeCore(t)
			tag := "v" + tc.candidate
			candidate := fakeXrayCore(tc.candidate, true)
			if tc.need {
				candidate = strings.Replace(candidate, "exit 0", `[ "$(cat "$XRAY_LOCATION_ASSET/geoip_IR.dat")" = verified ] || exit 21; exit 0`, 1)
			}
			xrayReleaseServer(t, tag, xrayReleaseZip(t, candidate))
			err := (&ServerService{}).UpdateXray(tag)
			if _, hit := hits.Load("body:mirror/geoip_IR.dat"); hit != tc.need {
				t.Fatalf("unexpected mirror hit: %v", hit)
			}
			if tc.bad {
				if err == nil || !strings.Contains(err.Error(), "checksum") || running != XrayProcess() || !running.IsRunning() {
					t.Fatalf("unsafe failed update: %v", err)
				}
				if data, _ := os.ReadFile(xray.GetBinaryPath()); string(data) != installed {
					t.Fatal("old binary changed")
				}
				if _, err := os.Stat(filepath.Join(bin, "geoip_IR.dat")); !errors.Is(err, os.ErrNotExist) {
					t.Fatal("corrupt file installed")
				}
			} else if err != nil || XrayProcess().GetXrayVersion() != tc.candidate {
				t.Fatalf("update: %v", err)
			}
			if left, _ := filepath.Glob(filepath.Join(bin, ".*")); len(left) > 0 {
				t.Fatalf("temporary files left: %v", left)
			}
		})
	}
}

// A slow mirror lets a user change state while the old process is serving.
func pausedGeoMirror(t *testing.T) (string, <-chan struct{}, func()) {
	t.Helper()
	arrived, release := make(chan struct{}), make(chan struct{})
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if strings.HasSuffix(r.URL.Path, ".sha256sum") {
			fmt.Fprintf(w, "%x  geoip_IR.dat\n", sha256.Sum256([]byte("mirror")))
			return
		}
		close(arrived)
		select {
		case <-release:
			fmt.Fprint(w, "mirror")
		case <-r.Context().Done():
		}
	}))
	resume := func() {
		select {
		case <-release:
		default:
			close(release)
		}
	}
	t.Cleanup(func() { resume(); srv.Close() })
	return srv.URL, arrived, resume
}

func TestXrayGeodataDuringDownload(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("shell fixture is Unix-only")
	}
	for _, action := range []string{"stop", "cancel", "config change", "custom file", "staged file changed", "installed file changed"} {
		t.Run(action, func(t *testing.T) {
			repo, arrived, resume := pausedGeoMirror(t)
			bin := geoUpdateEnv(t, repo)
			installed := fakeXrayCore("26.12.22", true)
			if err := os.WriteFile(xray.GetBinaryPath(), []byte(installed), 0o700); err != nil {
				t.Fatal(err)
			}
			setTestGeoAsset(t, "geoip_IR.dat")
			running := startFakeCore(t)
			xrayReleaseServer(t, "v26.10.21", xrayReleaseZip(t, fakeXrayCore("26.10.21", true)))
			ctx, cancel := context.WithCancel(t.Context())
			defer cancel()
			done := make(chan error, 1)
			go func() { done <- (&ServerService{}).UpdateXrayContext(ctx, "v26.10.21") }()
			select {
			case <-arrived:
			case err := <-done:
				t.Fatalf("ended before download: %v", err)
			case <-time.After(15 * time.Second):
				t.Fatal("mirror was not reached")
			}
			if !running.IsRunning() {
				t.Error("stopped old process before download")
			}
			dest := filepath.Join(bin, "geoip_IR.dat")
			switch action {
			case "stop":
				if err := (&XrayService{}).StopXray(); err != nil {
					t.Error(err)
				}
			case "cancel":
				cancel()
			case "config change":
				setTestGeoAsset(t, "geoip_RU.dat")
			case "custom file":
				if err := os.WriteFile(dest, []byte("user"), 0o600); err != nil {
					t.Error(err)
				}
			case "installed file changed":
				if err := os.WriteFile(xray.GetBinaryPath(), []byte(installed+"\n"), 0o700); err != nil {
					t.Error(err)
				}
			case "staged file changed":
				stages, _ := filepath.Glob(filepath.Join(bin, ".xray-*"))
				if len(stages) != 1 {
					t.Errorf("unexpected stages: %v", stages)
				} else if err := os.WriteFile(stages[0], []byte(fakeXrayCore("26.10.31", true)+"\n"), 0o700); err != nil {
					t.Error(err)
				}
			}
			resume()
			err := <-done
			if action == "custom file" {
				if err != nil {
					t.Fatal(err)
				}
				if data, _ := os.ReadFile(dest); string(data) != "user" {
					t.Fatal("overwrote a file created during fetch")
				}
				return
			}
			if err == nil {
				t.Fatal("expected update to abort")
			}
			if action == "cancel" {
				if !errors.Is(err, context.Canceled) {
					t.Fatal(err)
				}
				if _, err := os.Stat(dest); !errors.Is(err, os.ErrNotExist) {
					t.Fatal("canceled download installed a file")
				}
			}
			if action == "config change" && !strings.Contains(err.Error(), "requirements changed") {
				t.Fatal(err)
			}
			if action == "stop" && !strings.Contains(err.Error(), "stopped during") {
				t.Fatal(err)
			}
			if action == "installed file changed" {
				installed += "\n"
				if !strings.Contains(err.Error(), "installed Xray executable changed") {
					t.Fatal(err)
				}
			}
			if action == "staged file changed" && !strings.Contains(err.Error(), "executable changed") {
				t.Fatal(err)
			}
			if data, _ := os.ReadFile(xray.GetBinaryPath()); string(data) != installed {
				t.Fatal("old binary changed")
			}
			if XrayProcess() != running || running.IsRunning() != (action != "stop") {
				t.Fatal("unexpected lifecycle change")
			}
		})
	}
}

func TestXrayGeodataRestart(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("shell fixture is Unix-only")
	}
	repo, arrived, resume := pausedGeoMirror(t)
	bin := geoUpdateEnv(t, repo)
	if err := os.WriteFile(xray.GetBinaryPath(), []byte(fakeXrayCore("26.10.21", true)), 0o700); err != nil {
		t.Fatal(err)
	}
	running := startFakeCore(t)
	setTestGeoAsset(t, "geoip_IR.dat")
	svc := &XrayService{}
	err := svc.RestartXray(true)
	if err == nil || !strings.Contains(err.Error(), "downloading missing") {
		t.Fatalf("restart should defer: %v", err)
	}
	select {
	case <-arrived:
	case <-time.After(15 * time.Second):
		t.Fatal("missing request")
	}
	if !running.IsRunning() {
		t.Error("live core interrupted")
	}
	if err := svc.StopXray(); err != nil {
		t.Error(err)
	}
	resume()
	xrayUpdateMu.Lock()
	data, readErr := os.ReadFile(filepath.Join(bin, "geoip_IR.dat"))
	xrayUpdateMu.Unlock()
	if readErr != nil || string(data) != "mirror" {
		t.Fatal("missing verified asset")
	}
	if !isNeedXrayReconcile.Load() {
		t.Fatal("no retry after download")
	}
	svc.ApplyPendingRestart()
	if svc.IsXrayRunning() {
		t.Fatal("background transfer overrode manual stop")
	}
	if err := svc.RestartXray(true); err != nil || !svc.IsXrayRunning() {
		t.Fatalf("restart after download: %v", err)
	}
}

func TestGeoAssetDefaultSettingsBeforeFirstStart(t *testing.T) {
	bin := geoUpdateEnv(t, "https://example.invalid")
	if _, err := (&SettingService{}).GetDefaultSettings("localhost"); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(bin, "config.json"), []byte("{"), 0o600); err != nil {
		t.Fatal(err)
	}
	if _, err := (&SettingService{}).GetDefaultSettings("localhost"); err == nil {
		t.Fatal("invalid config should remain an error")
	}
}
