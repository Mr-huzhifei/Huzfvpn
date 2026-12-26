package xray

import (
	"context"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
	"time"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/util/json_util"
)

// A kernel-TUN WireGuard outbound in `run -test` adds a second wg device and IPv6 policy
// rules to the host, and the check exits without removing the rules.
func TestCheckConfigKeepsWireGuardOffKernelTun(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("shell fixture is Unix-only")
	}
	dir := t.TempDir()
	checked := filepath.Join(dir, "checked.json")
	core := filepath.Join(dir, "xray")
	script := "#!/bin/sh\n[ \"$1 $2 $3\" = 'run -test -c' ] || exit 99\nexec cp \"$4\" '" + checked + "'\n"
	if err := os.WriteFile(core, []byte(script), 0o700); err != nil {
		t.Fatal(err)
	}

	cfg := &Config{OutboundConfigs: json_util.RawMessage(
		`[{"protocol":"wireguard","tag":"warp","settings":{"noKernelTun":false,"mtu":1420}}]`)}
	if err := CheckConfig(core, cfg); err != nil {
		t.Fatalf("CheckConfig: %v", err)
	}

	data, err := os.ReadFile(checked)
	if err != nil {
		t.Fatal(err)
	}
	var got struct {
		Outbounds []struct {
			Settings map[string]any `json:"settings"`
		} `json:"outbounds"`
	}
	if err := json.Unmarshal(data, &got); err != nil {
		t.Fatalf("checked config: %v\n%s", err, data)
	}
	if len(got.Outbounds) != 1 || got.Outbounds[0].Settings["noKernelTun"] != true {
		t.Fatalf("checked outbounds = %+v, want the wireguard outbound on noKernelTun", got.Outbounds)
	}
}

func TestCheckConfigFailuresAreRedacted(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("shell fixture is Unix-only")
	}
	dir := t.TempDir()
	binary := filepath.Join(dir, "core")
	for _, tc := range []struct{ name, body, want string }{
		{"not executable", "", "cannot start"},
		{"refusal", "echo private-credential >&2; exit 23", "rejected the configuration"},
		{"killed", "kill -KILL $$", "system terminated"},
		{"deadline", "exec sleep 30", "timed out"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			if tc.body != "" {
				if err := os.WriteFile(binary, []byte("#!/bin/sh\n"+tc.body+"\n"), 0o700); err != nil {
					t.Fatal(err)
				}
			}
			ctx := t.Context()
			if tc.name == "deadline" {
				var cancel context.CancelFunc
				ctx, cancel = context.WithTimeout(ctx, 200*time.Millisecond)
				defer cancel()
			}
			err := CheckConfigContext(ctx, binary, &Config{})
			if err == nil || !strings.Contains(err.Error(), tc.want) || strings.Contains(err.Error(), "private-credential") || strings.Contains(err.Error(), dir) {
				t.Fatalf("unexpected diagnostic: %v", err)
			}
			if errors.Is(err, ErrConfigRejected) != (tc.name == "refusal") {
				t.Fatalf("unexpected error classification: %v", err)
			}
			if tc.name == "deadline" && !errors.Is(err, context.DeadlineExceeded) {
				t.Fatal(err)
			}
			if leftovers, _ := filepath.Glob(filepath.Join(dir, ".config-check-*")); len(leftovers) > 0 {
				t.Fatal("test config leaked")
			}
		})
	}
	ctx, cancel := context.WithCancel(t.Context())
	cancel()
	if err := CheckConfigContext(ctx, binary, &Config{}); !errors.Is(err, context.Canceled) {
		t.Fatal(err)
	}
	if err := CheckConfig(filepath.Join(dir, "missing", "core"), &Config{}); err == nil || !strings.Contains(err.Error(), "cannot create") {
		t.Fatal(err)
	}
}

func TestLogPathsBeforeFirstStart(t *testing.T) {
	t.Setenv("XUI_BIN_FOLDER", t.TempDir())
	for _, readPath := range []func() (string, error){GetAccessLogPath, GetErrorLogPath} {
		if got, err := readPath(); got != "" || err != nil {
			t.Fatalf("missing config: %q, %v", got, err)
		}
	}
	if err := os.WriteFile(GetConfigPath(), []byte("{"), 0o600); err != nil {
		t.Fatal(err)
	}
	if _, err := GetAccessLogPath(); err == nil {
		t.Fatal("malformed config must not be ignored")
	}
	if err := os.WriteFile(GetConfigPath(), []byte(`{"log":{"access":"panel.log"}}`), 0o600); err != nil {
		t.Fatal(err)
	}
	if got, err := GetAccessLogPath(); got != "panel.log" || err != nil {
		t.Fatalf("configured log: %q, %v", got, err)
	}
}
