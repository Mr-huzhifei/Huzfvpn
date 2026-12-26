package service

import (
	"archive/zip"
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"runtime"
	"slices"
	"strings"
	"testing"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/database/dbtest"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/database/model"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/xray"
)

// fakeXrayCore handles only the command lines the panel uses to run a core. It exits 99
// on any other, so a changed invocation fails the test.
func fakeXrayCore(version string, acceptsConfig bool) string {
	check := "exit 0"
	if !acceptsConfig {
		check = "echo 'Failed to start: fake core refuses this config'; exit 23"
	}
	return "#!/bin/sh\n" +
		"case \"$*\" in\n" +
		"-version) echo 'Xray " + version + " (fake)' ;;\n" +
		"'run -test -c '*) [ -s \"$4\" ] || exit 98; " + check + " ;;\n" +
		"'-c '*) exec sleep 60 ;;\n" +
		"*) exit 99 ;;\n" +
		"esac\n"
}

func xrayReleaseZip(t *testing.T, core string) []byte {
	t.Helper()
	var buf bytes.Buffer
	zw := zip.NewWriter(&buf)
	w, err := zw.Create("xray")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := w.Write([]byte(core)); err != nil {
		t.Fatal(err)
	}
	if err := zw.Close(); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

func mockXraySources(t *testing.T, primary, fallback string) {
	t.Helper()
	before, other := xrayReleasesURL, xrayFallbackReleasesURL
	xrayReleasesURL, xrayFallbackReleasesURL = primary, fallback
	t.Cleanup(func() { xrayReleasesURL, xrayFallbackReleasesURL = before, other })
}

func releaseJSON(tag string) string {
	file := xrayArchiveName()
	return fmt.Sprintf(`{"tag_name":%q,"assets":[{"name":%q},{"name":%q}]}`, tag, file, file+".dgst")
}

// xrayReleaseServer stands in for GitHub. It lists one version and serves asset with a
// matching .dgst, or a 404 when asset is nil.
func xrayReleaseServer(t *testing.T, version string, asset []byte) {
	t.Helper()
	sum := sha256.Sum256(asset)
	mux := http.NewServeMux()
	mux.HandleFunc("/releases", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "[%s]", releaseJSON(version))
	})
	mux.HandleFunc("/download/"+version+"/", func(w http.ResponseWriter, r *http.Request) {
		switch {
		case asset == nil:
			http.NotFound(w, r)
		case strings.HasSuffix(r.URL.Path, ".zip.dgst"):
			fmt.Fprintf(w, "SHA2-256= %s\n", hex.EncodeToString(sum[:]))
		case strings.HasSuffix(r.URL.Path, ".zip"):
			_, _ = w.Write(asset)
		default:
			http.NotFound(w, r)
		}
	})
	srv := httptest.NewServer(mux)
	t.Cleanup(srv.Close)

	mockXraySources(t, srv.URL+"/releases", srv.URL+"/releases")
	download, fallback := xrayDownloadURL, xrayFallbackDownloadURL
	xrayDownloadURL, xrayFallbackDownloadURL = srv.URL+"/download", srv.URL+"/download"
	t.Cleanup(func() { xrayDownloadURL, xrayFallbackDownloadURL = download, fallback })
}

func TestXrayVersionsSortNewestFirstAndRetainForkVersions(t *testing.T) {
	releasesJSON := "[" + strings.Join([]string{releaseJSON("v26.10.31"), releaseJSON("v26.11.9"), releaseJSON("v2.3.4"), releaseJSON("v26.9.30"), releaseJSON("v26.11.8"), releaseJSON("dev-latest")}, ",") + "]"
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/releases" {
			http.NotFound(w, r)
			return
		}
		_, _ = w.Write([]byte(releasesJSON))
	}))
	defer srv.Close()

	mockXraySources(t, srv.URL+"/releases", srv.URL+"/releases")

	got, err := (&ServerService{}).GetXrayVersions()
	if err != nil {
		t.Fatalf("GetXrayVersions: %v", err)
	}
	want := []string{"v26.11.9", "v26.11.8", "v26.10.31", "v26.9.30", "v2.3.4"}
	if !slices.Equal(got, want) {
		t.Fatalf("versions = %v, want %v", got, want)
	}
}

func TestXrayDownloadURLsPreferHuzfThenUpstream(t *testing.T) {
	releases, download, fallback := xrayReleasesURL, xrayDownloadURL, xrayFallbackDownloadURL
	xrayDownloadURL = "https://github.com/Mr-huzhifei/HuzfXray/releases/download"
	xrayFallbackDownloadURL = "https://github.com/XTLS/Xray-core/releases/download"
	t.Cleanup(func() { xrayReleasesURL, xrayDownloadURL, xrayFallbackDownloadURL = releases, download, fallback })

	got := xrayDownloadURLs("v26.11.9", "Xray-linux-arm64-v8a.zip")
	want := []string{
		"https://github.com/Mr-huzhifei/HuzfXray/releases/download/v26.11.9/Xray-linux-arm64-v8a.zip",
		"https://github.com/XTLS/Xray-core/releases/download/v26.11.9/Xray-linux-arm64-v8a.zip",
	}
	if !slices.Equal(got, want) {
		t.Fatalf("xrayDownloadURLs() = %v, want %v", got, want)
	}
}

func TestDownloadXrayFallsBackToUpstreamAssetAndDigest(t *testing.T) {
	asset := xrayReleaseZip(t, "fallback-core")
	sum := sha256.Sum256(asset)
	fallback := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch {
		case strings.HasSuffix(r.URL.Path, ".zip.dgst"):
			fmt.Fprintf(w, "SHA2-256= %s\n", hex.EncodeToString(sum[:]))
		case strings.HasSuffix(r.URL.Path, ".zip"):
			_, _ = w.Write(asset)
		default:
			http.NotFound(w, r)
		}
	}))
	defer fallback.Close()
	primary := httptest.NewServer(http.NotFoundHandler())
	defer primary.Close()

	downloader, upstream := xrayDownloadURL, xrayFallbackDownloadURL
	xrayDownloadURL, xrayFallbackDownloadURL = primary.URL, fallback.URL
	t.Cleanup(func() { xrayDownloadURL, xrayFallbackDownloadURL = downloader, upstream })

	path, err := (&ServerService{}).downloadXRay(t.Context(), xrayDownloadURLs("v26.11.9", xrayArchiveName()))
	if err != nil {
		t.Fatalf("downloadXRay() fallback: %v", err)
	}
	defer os.Remove(path)
	got, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(got, asset) {
		t.Fatal("downloadXRay() did not return the upstream fallback asset")
	}
}

// startFakeCore runs the installed core on the panel's own config, as RestartXray
// would, and stops whichever core is current when the test ends.
// useFreeXrayAPIPort moves the template's API inbound off its default port for tests that
// serve that gRPC API themselves: a real core on this host may already hold the default.
func useFreeXrayAPIPort(t *testing.T) {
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
	for i := range cfg.InboundConfigs {
		if cfg.InboundConfigs[i].Tag == "api" {
			cfg.InboundConfigs[i].Port = freeLoopbackPort(t)
		}
	}
	if err := settings.saveSetting("xrayTemplateConfig", string(mustJSON(t, cfg))); err != nil {
		t.Fatal(err)
	}
}

func startFakeCore(t *testing.T) *xray.Process {
	t.Helper()
	cfg, err := (&XrayService{}).GetXrayConfig()
	if err != nil {
		t.Fatalf("GetXrayConfig: %v", err)
	}
	p := xray.NewProcess(cfg)
	if err := p.Start(); err != nil {
		t.Fatalf("start fake core: %v", err)
	}
	restore := SetXrayProcessForTest(p)
	t.Cleanup(func() {
		if current := XrayProcess(); current != nil {
			_ = current.Stop()
		}
		_ = p.Stop()
		restore()
		// restore() keeps the hold-back reason that a refused restart sets.
		xrayState.holdBack("")
	})
	return p
}

func TestUpdateXray(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("the fake cores are shell scripts")
	}
	const current, next = "26.6.27", "26.7.1"
	installed := fakeXrayCore(current, true)

	for _, tc := range []struct {
		name        string
		candidate   string // the release's core; empty makes the download 404
		conflict    bool   // two inbounds on one port, added after the old core starts
		wantErr     string
		wantBinary  string
		wantVersion string
	}{
		{
			// The running core hosts the panel egress bridge. Stopping it first made the
			// download bypass the bridge, and when that failed every client stayed offline.
			name:        "failed download leaves the running core alone",
			wantErr:     "unexpected HTTP 404",
			wantBinary:  installed,
			wantVersion: current,
		},
		{
			name:        "core that refuses the config is not installed",
			candidate:   fakeXrayCore(next, false),
			wantErr:     "Xray rejected the configuration (exit code 23)",
			wantBinary:  installed,
			wantVersion: current,
		},
		{
			name:        "accepted core replaces the running one",
			candidate:   fakeXrayCore(next, true),
			wantBinary:  fakeXrayCore(next, true),
			wantVersion: next,
		},
		{
			// A refused restart keeps the old core running, but the new binary is
			// already on disk, so the error has to say the update is installed.
			name:        "refused restart reports the installed core",
			candidate:   fakeXrayCore(next, true),
			conflict:    true,
			wantErr:     "is installed, but the restart failed: xray config refused",
			wantBinary:  fakeXrayCore(next, true),
			wantVersion: current,
		},
	} {
		t.Run(tc.name, func(t *testing.T) {
			dbDir := t.TempDir()
			t.Setenv("XUI_DB_FOLDER", dbDir)
			dbtest.InitDB(t, filepath.Join(dbDir, "x-ui.db"))
			binFolder := t.TempDir()
			t.Setenv("XUI_BIN_FOLDER", binFolder)
			t.Setenv("XUI_LOG_FOLDER", t.TempDir())

			binary := filepath.Join(binFolder, xray.GetBinaryName())
			if err := os.WriteFile(binary, []byte(installed), 0o755); err != nil {
				t.Fatal(err)
			}
			running := startFakeCore(t)
			if tc.conflict {
				for _, tag := range []string{"first", "second"} {
					seedInboundConflict(t, tag, "0.0.0.0", 4443, model.VLESS, `{"network":"tcp"}`, `{}`)
				}
			}

			var asset []byte
			if tc.candidate != "" {
				asset = xrayReleaseZip(t, tc.candidate)
			}
			xrayReleaseServer(t, "v"+next, asset)

			err := (&ServerService{}).UpdateXray("v" + next)
			if tc.wantErr == "" && err != nil {
				t.Fatalf("UpdateXray: %v", err)
			}
			if tc.wantErr != "" && (err == nil || !strings.Contains(err.Error(), tc.wantErr)) {
				t.Fatalf("UpdateXray error = %v, want it to contain %q", err, tc.wantErr)
			}
			if tc.wantErr != "" && (XrayProcess() != running || !running.IsRunning()) {
				t.Fatal("a failed update stopped or replaced the running core")
			}
			if got := XrayProcess().GetXrayVersion(); got != tc.wantVersion {
				t.Fatalf("running core version = %q, want %q", got, tc.wantVersion)
			}
			got, err := os.ReadFile(binary)
			if err != nil {
				t.Fatal(err)
			}
			if string(got) != tc.wantBinary {
				t.Fatalf("installed core:\n%s\nwant:\n%s", got, tc.wantBinary)
			}
			leftovers, err := filepath.Glob(filepath.Join(binFolder, ".*"))
			if err != nil || len(leftovers) > 0 {
				t.Fatalf("temp files left in the bin folder: %v (glob err %v)", leftovers, err)
			}
		})
	}
}

func TestXrayReleaseChannels(t *testing.T) {
	mux := http.NewServeMux()
	mux.HandleFunc("/huzf", func(w http.ResponseWriter, _ *http.Request) {
		fmt.Fprintf(w, "[%s,%s]", releaseJSON("v26.11.9"), releaseJSON("v2.4.2"))
	})
	mux.HandleFunc("/official", func(w http.ResponseWriter, _ *http.Request) {
		fmt.Fprintf(w, `[%s,%s,{"tag_name":"v27.1.1","assets":[{"name":%q}]},{"tag_name":"v28.1.2","assets":[]}]`, releaseJSON("v26.12.22"), releaseJSON("v26.11.9"), xrayArchiveName())
	})
	srv := httptest.NewServer(mux)
	defer srv.Close()
	mockXraySources(t, srv.URL+"/huzf", srv.URL+"/official")
	service := &ServerService{}
	versions, choices, err := service.xrayReleases(t.Context())
	if err != nil || !slices.Equal(versions, []string{"v26.12.22", "v26.11.9", "v2.4.2"}) {
		t.Fatalf("unexpected releases: %v, %v", versions, err)
	}
	if !slices.Equal(choices["v26.11.9"], xrayDownloadURLs("v26.11.9", xrayArchiveName())) {
		t.Fatal("primary release lost precedence")
	}
	if urls := choices["v26.12.22"]; len(urls) != 1 || !strings.HasPrefix(urls[0], xrayFallbackDownloadURL+"/") {
		t.Fatal("unpublished primary asset should not be requested")
	}
	xrayReleasesURL = srv.URL + "/unavailable"
	if v, err := service.GetXrayVersions(); err != nil || !slices.Equal(v, []string{"v26.12.22", "v26.11.9"}) {
		t.Fatalf("one unavailable channel: %v, %v", v, err)
	}
	xrayFallbackReleasesURL = xrayReleasesURL
	if _, err := service.GetXrayVersions(); err == nil {
		t.Fatal("both channels unavailable")
	}
}

func TestXrayUpdateCancelAndBusy(t *testing.T) {
	s := &ServerService{}
	ctx, cancel := context.WithCancel(t.Context())
	cancel()
	if err := s.UpdateXrayContext(ctx, "v26.11.9"); err == nil {
		t.Fatal("cancelled update")
	}
	xrayUpdateMu.Lock()
	defer xrayUpdateMu.Unlock()
	if err := s.UpdateGeofile("geoip.dat"); err == nil || !strings.Contains(err.Error(), "in progress") {
		t.Fatalf("concurrent update not rejected: %v", err)
	}
}

func TestXrayArchiveNames(t *testing.T) {
	for arch, want := range map[string]string{"amd64": "64", "386": "32", "arm64": "arm64-v8a", "armv7": "arm32-v7a", "armv6": "arm32-v6", "armv5": "arm32-v5", "s390x": "s390x"} {
		if actual := xrayArchiveNameFor("linux", arch); actual != "Xray-linux-"+want+".zip" {
			t.Errorf("%s: %s", arch, actual)
		}
	}
}
