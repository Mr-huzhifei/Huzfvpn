package config

import (
	"os"
	"path/filepath"
	"testing"
)

func TestGetPanelVersion(t *testing.T) {
	orig := buildCommit
	t.Cleanup(func() { buildCommit = orig })

	buildCommit = ""
	if got := GetPanelVersion(); got != GetBaseVersion() {
		t.Fatalf("stable build: GetPanelVersion = %q, want %q", got, GetBaseVersion())
	}

	buildCommit = "1d1128cf"
	if got := GetPanelVersion(); got != "dev+1d1128cf" {
		t.Fatalf("dev build: GetPanelVersion = %q, want %q", got, "dev+1d1128cf")
	}

	buildCommit = "1d1128cf945c4615efa05cf41ba7fa766e2ee428"
	if got := GetPanelVersion(); got != "dev+1d1128cf" {
		t.Fatalf("dev build (full sha): GetPanelVersion = %q, want %q", got, "dev+1d1128cf")
	}
}

func TestGetPortOverride(t *testing.T) {
	tests := []struct {
		name       string
		value      string
		set        bool
		wantPort   int
		configured bool
		wantErr    bool
	}{
		{name: "unset"},
		{name: "empty", value: "", set: true},
		{name: "whitespace", value: "   ", set: true},
		{name: "minimum", value: "1", set: true, wantPort: 1, configured: true},
		{name: "default panel port", value: "2053", set: true, wantPort: 2053, configured: true},
		{name: "surrounding whitespace", value: " 8080 ", set: true, wantPort: 8080, configured: true},
		{name: "maximum", value: "65535", set: true, wantPort: 65535, configured: true},
		{name: "zero", value: "0", set: true, configured: true, wantErr: true},
		{name: "above maximum", value: "65536", set: true, configured: true, wantErr: true},
		{name: "negative", value: "-1", set: true, configured: true, wantErr: true},
		{name: "non-numeric", value: "abc", set: true, configured: true, wantErr: true},
		{name: "decimal", value: "8080.0", set: true, configured: true, wantErr: true},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			t.Setenv("HUZF_PORT", "")
			if tt.set {
				t.Setenv("XUI_PORT", tt.value)
			} else {
				original, existed := os.LookupEnv("XUI_PORT")
				if err := os.Unsetenv("XUI_PORT"); err != nil {
					t.Fatalf("unset XUI_PORT: %v", err)
				}
				t.Cleanup(func() {
					if existed {
						_ = os.Setenv("XUI_PORT", original)
					} else {
						_ = os.Unsetenv("XUI_PORT")
					}
				})
			}

			port, configured, err := GetPortOverride()
			if port != tt.wantPort {
				t.Errorf("port = %d, want %d", port, tt.wantPort)
			}
			if configured != tt.configured {
				t.Errorf("configured = %t, want %t", configured, tt.configured)
			}
			if (err != nil) != tt.wantErr {
				t.Errorf("error = %v, wantErr %t", err, tt.wantErr)
			}
		})
	}
}

func TestHUZFEnvironmentOverridesLegacyXUI(t *testing.T) {
	t.Setenv("XUI_PORT", "2053")
	t.Setenv("HUZF_PORT", "3150")
	if got := Getenv("XUI_PORT"); got != "3150" {
		t.Fatalf("Getenv(XUI_PORT) = %q, want HUZF_PORT value", got)
	}
	port, configured, err := GetPortOverride()
	if err != nil || !configured || port != 3150 {
		t.Fatalf("GetPortOverride() = (%d, %t, %v), want (3150, true, nil)", port, configured, err)
	}
}

func TestLegacyXUIEnvironmentRemainsSupported(t *testing.T) {
	t.Setenv("XUI_PORT", "2053")
	t.Setenv("HUZF_PORT", "")
	if got := Getenv("XUI_PORT"); got != "2053" {
		t.Fatalf("Getenv(XUI_PORT) = %q, want legacy fallback", got)
	}
	port, configured, err := GetPortOverride()
	if err != nil || !configured || port != 2053 {
		t.Fatalf("GetPortOverride() = (%d, %t, %v), want (2053, true, nil)", port, configured, err)
	}
}

func TestNodeTokenKeyEnvFallsBackFromEmptyHUZFValue(t *testing.T) {
	t.Setenv("HUZF_NODE_TOKEN_KEY", "")
	t.Setenv("XUI_NODE_TOKEN_KEY", "legacy-key")
	if got := GetNodeTokenKeyEnv(); got != "XUI_NODE_TOKEN_KEY" {
		t.Fatalf("GetNodeTokenKeyEnv() = %q, want XUI_NODE_TOKEN_KEY", got)
	}
}

func TestApplyEnvAliasesDoesNotEraseLegacyValueWithEmptyHUZF(t *testing.T) {
	t.Setenv("XUI_PORT", "2053")
	t.Setenv("HUZF_PORT", "")
	ApplyEnvAliases()
	if got := os.Getenv("XUI_PORT"); got != "2053" {
		t.Fatalf("XUI_PORT = %q after ApplyEnvAliases(), want legacy value", got)
	}
}

func TestGetDBPathPrefersHuzfAndFallsBackToLegacyFilename(t *testing.T) {
	folder := t.TempDir()
	t.Setenv("HUZF_DB_FOLDER", folder)
	t.Setenv("XUI_DB_FOLDER", "")

	legacyPath := filepath.Join(folder, "x-ui.db")
	if err := os.WriteFile(legacyPath, []byte("legacy"), 0o600); err != nil {
		t.Fatal(err)
	}
	if got := GetDBPath(); got != legacyPath {
		t.Fatalf("GetDBPath() = %q, want existing legacy path %q", got, legacyPath)
	}

	newPath := filepath.Join(folder, "huzf.db")
	if err := os.WriteFile(newPath, []byte("new"), 0o600); err != nil {
		t.Fatal(err)
	}
	if got := GetDBPath(); got != newPath {
		t.Fatalf("GetDBPath() = %q, want new path %q", got, newPath)
	}
}
