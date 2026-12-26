package main

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"runtime"
	"strings"
	"testing"
)

func scriptFunction(t *testing.T, script, name string) string {
	t.Helper()
	source, err := os.ReadFile(script)
	if err != nil {
		t.Fatal(err)
	}
	_, body, ok := strings.Cut("\n"+string(source), "\n"+name+"() {\n")
	if !ok {
		t.Fatalf("%s: missing function %s", script, name)
	}
	body, _, ok = strings.Cut(body, "\n}\n")
	if !ok {
		t.Fatalf("%s: missing closing brace for %s", script, name)
	}
	return name + "() {\n" + body + "\n}\n"
}

const settingsCLIMock = `#!/bin/bash
set -eu
state=$TEST_SETTINGS_DIR
if [[ "$1" == migrate ]]; then
    printf 'migrate\n' >> "$state/lifecycle"
    if [[ "$TEST_READ_MODE" == migration_failure ]]; then exit 1; fi
    exit 0
fi
shift
case "$1" in
    -show)
        case "$TEST_READ_MODE" in
            failure) exit 1 ;;
            empty) exit 0 ;;
            diagnostic) echo 'get webBasePath failed, error info: database unavailable' ;;
        esac
        echo 'current panel settings as follows:'
        echo "hasDefaultCredential: $(cat "$state/default")"
        echo "port: $(cat "$state/port")"
        case "$TEST_READ_MODE" in
            missing_field) ;;
            malformed) echo 'webBasePath: not-an-absolute-path' ;;
            duplicate) printf 'webBasePath: /\nwebBasePath: /a/\n' ;;
            *)
                path=$(cat "$state/path")
                printf 'webBasePath: %s\n' "${path:-/}" ;;
        esac
        exit 0 ;;
    -getCert)
        if [[ "$TEST_READ_MODE" == ssl_failure ]]; then
            echo 'cert:'
        else
            echo 'cert: /tmp/panel.example/fullchain.pem'
        fi
        exit 0 ;;
    -getApiToken) echo 'apiToken: test-token'; exit 0 ;;
esac
printf 'write\n' >> "$state/writes"
said_port= said_user= said_path=
while [[ $# -gt 0 ]]; do
    key=$1 value=$2
    shift 2
    case "$key" in
        -webBasePath)
            said_path=1
            printf '%s\n' "$value" >> "$state/path-writes"
            [[ "$value" == /* ]] || value="/$value"
            [[ "$value" == */ ]] || value="$value/"
            printf '%s' "$value" > "$state/path" ;;
        -username) said_user=1; printf '%s' "$value" > "$state/username" ;;
        -password) said_user=1; printf '%s' "$value" > "$state/password" ;;
        -port) said_port=$value; printf '%s' "$value" > "$state/port" ;;
        *) echo "unexpected setting: $key" >&2; exit 98 ;;
    esac
done
if [[ "$(cat "$state/username")" != admin && "$(cat "$state/password")" != admin ]]; then
    echo false > "$state/default"
fi
[[ -z "$said_port" ]] || echo "Port set successfully: $said_port"
[[ -z "$said_user" ]] || echo 'Username and password updated successfully'
[[ -z "$said_path" ]] || echo 'Base URI path set successfully'
`

func runScriptConfig(t *testing.T, script, path string, defaults bool, mode string, runs int, continueSetup bool) (string, string, error) {
	t.Helper()
	if runtime.GOOS == "windows" {
		t.Skip("installer regressions require a POSIX environment; run them under WSL")
	}
	bash, err := exec.LookPath("bash")
	if err != nil {
		t.Skip("bash is required for the isolated installer regression tests")
	}
	dir := t.TempDir()
	username, password := "custom-user", "custom-password"
	if defaults {
		username, password = "admin", "admin"
	}
	for name, value := range map[string]string{
		"path": path, "username": username, "password": password,
		"default": fmt.Sprint(defaults), "port": "54321", "huzf": settingsCLIMock,
		"writes": "", "path-writes": "", "restarts": "", "lifecycle": "", "huzf.service": "test unit",
	} {
		if err := os.WriteFile(filepath.Join(dir, name), []byte(value), 0o700); err != nil {
			t.Fatal(err)
		}
	}
	function := "config_after_update"
	if script == "install.sh" {
		function = "config_after_install"
	}
	driver := `set -u
red= green= yellow= blue= plain=
xui_folder=$TEST_SETTINGS_DIR
xui_service=$TEST_SETTINGS_DIR
tag_version=test
script_ref=main
NONINTERACTIVE=1
release=ubuntu
SSL_SCHEME=https
SSL_HOST=panel.example
curl() { printf '203.0.113.10\n200\n'; }
systemctl() { printf '%s\n' "$*" >> "$TEST_SETTINGS_DIR/restarts"; }
rc-service() { printf '%s\n' "$*" >> "$TEST_SETTINGS_DIR/restarts"; }
prompt_and_setup_ssl() {
    printf '%s\n' "$*" > "$TEST_SETTINGS_DIR/ssl"
    if [[ "$TEST_READ_MODE" == ssl_failure ]]; then
        printf 'ssl\n' >> "$TEST_SETTINGS_DIR/lifecycle"
        return 1
    fi
}
write_install_result() { printf '%s\n' "$@" > "$TEST_SETTINGS_DIR/result"; }
install_postgres_local() { echo 'unexpected PostgreSQL installation' >&2; exit 97; }
chown() { :; }
chmod() { :; }
[() { if [[ "${2:-}" == /etc/* ]]; then return 1; fi; builtin [ "$@"; }
_install_xui_service_unit() { printf 'unit\n' >> "$TEST_SETTINGS_DIR/lifecycle"; }
setup_fail2ban() { printf 'fail2ban\n' >> "$TEST_SETTINGS_DIR/lifecycle"; }
fail2ban_mode=install
`
	driver += scriptFunction(t, script, "gen_random_string") + scriptFunction(t, script, function)
	if script == "install.sh" {
		for _, helper := range []string{"is_port_in_use", "normalize_panel_port", "select_panel_port"} {
			driver += scriptFunction(t, script, helper)
		}
	}
	if continueSetup {
		parent := "update_huzf"
		if script == "install.sh" {
			parent = "install_huzf"
		}
		body := scriptFunction(t, script, parent)
		startCall := function
		if script == "update.sh" {
			startCall = `echo -e "${green}Migrating database...${plain}"`
			driver += scriptFunction(t, script, "_fail")
		}
		start := strings.Index(body, "\n    "+startCall)
		if start < 0 {
			t.Fatalf("%s: missing configuration call in %s", script, parent)
		}
		driver += "finish_setup() {\n    local legacy_service_unit=\"\" legacy_rc_unit=\"\"\n" + body[start:] + "finish_setup\n"
	} else {
		driver += fmt.Sprintf("for ((i=0; i<%d; i++)); do %s || exit $?; done\n", runs, function)
	}
	cmd := exec.Command(bash, "-c", driver)
	cmd.Dir = dir
	for _, value := range os.Environ() {
		if !strings.HasPrefix(value, "XUI_") && !strings.HasPrefix(value, "TEST_") {
			cmd.Env = append(cmd.Env, value)
		}
	}
	cmd.Env = append(cmd.Env, "TEST_SETTINGS_DIR="+dir, "TEST_READ_MODE="+mode,
		"XUI_DB_TYPE=sqlite", "XUI_PANEL_PORT=41234")
	out, err := cmd.CombinedOutput()
	return dir, string(out), err
}

func readScriptState(t *testing.T, dir, name string) string {
	t.Helper()
	value, err := os.ReadFile(filepath.Join(dir, name))
	if err != nil {
		t.Fatal(err)
	}
	return string(value)
}

func TestWebUpdateKeepsRootStatusURL(t *testing.T) {
	t.Setenv("xui_update_run_id", "1199001188227711302")
	dir, out, err := runScriptConfig(t, "update.sh", "/", false, "", 2, false)
	if err != nil {
		t.Fatalf("web update: %v\n%s", err, out)
	}
	if got := readScriptState(t, dir, "path"); got != "/" {
		t.Fatalf("web update changed the login and polling path to %q", got)
	}
	if readScriptState(t, dir, "path-writes") != "" || readScriptState(t, dir, "restarts") != "" {
		t.Fatal("web update rewrote the root path or restarted twice")
	}
}

func TestScriptConfigPreservesCustomBasePaths(t *testing.T) {
	for _, script := range []string{"install.sh", "update.sh"} {
		for _, path := range []string{"/", "", "/a/", "/ab/", "/abc/", "/mypanel/", "/failed/", "/my panel/"} {
			for _, defaults := range []bool{false, true} {
				t.Run(fmt.Sprintf("%s/path=%q/defaults=%t", script, path, defaults), func(t *testing.T) {
					dir, out, err := runScriptConfig(t, script, path, defaults, "", 2, false)
					if err != nil {
						t.Fatalf("configure twice: %v\n%s", err, out)
					}
					actualPath := readScriptState(t, dir, "path")
					initialize := path == "" || path == "/"
					if initialize {
						if !regexp.MustCompile(`^/[A-Za-z0-9]{18}/$`).MatchString(actualPath) {
							t.Errorf("initialized path = %q, want secure 18-character path", actualPath)
						}
						if n := strings.Count(readScriptState(t, dir, "path-writes"), "\n"); n != 1 {
							t.Errorf("path initialized %d times across two runs, want once", n)
						}
					} else if actualPath != path || readScriptState(t, dir, "path-writes") != "" {
						t.Errorf("custom path %q became %q; writes=%q", path, actualPath, readScriptState(t, dir, "path-writes"))
					}
					for _, field := range []string{"username", "password"} {
						actual := readScriptState(t, dir, field)
						if defaults && script == "install.sh" {
							if !regexp.MustCompile(`^[A-Za-z0-9]{10}$`).MatchString(actual) || actual == "admin" {
								t.Errorf("%s was not securely initialized: %q", field, actual)
							}
						} else {
							want := "admin"
							if !defaults {
								want = "custom-" + field
								if field == "username" {
									want = "custom-user"
								}
							}
							if actual != want {
								t.Errorf("%s = %q, want preserved %q", field, actual, want)
							}
						}
					}
					wantRestarts := ""
					if initialize && script == "update.sh" {
						wantRestarts = "restart huzf\n"
					}
					if actual := readScriptState(t, dir, "restarts"); actual != wantRestarts {
						t.Errorf("path-related restarts = %q, want %q", actual, wantRestarts)
					}
					wantWrites := 0
					if initialize || (defaults && script == "install.sh") {
						wantWrites = 1
					}
					if n := strings.Count(readScriptState(t, dir, "writes"), "\n"); n != wantWrites {
						t.Errorf("configuration writes = %d, want %d across two runs", n, wantWrites)
					}
					wantPort := "54321"
					if initialize && defaults && script == "install.sh" {
						wantPort = "41234"
					}
					if actual := readScriptState(t, dir, "port"); actual != wantPort {
						t.Errorf("port = %q, want %q", actual, wantPort)
					}
					if !initialize {
						if _, err := os.Stat(filepath.Join(dir, "ssl")); !os.IsNotExist(err) {
							t.Errorf("configured TLS should not be reinitialized: %v", err)
						}
					}
				})
			}
		}
	}
}

func TestScriptConfigRejectsUnreadableSettings(t *testing.T) {
	for _, script := range []string{"install.sh", "update.sh"} {
		for _, mode := range []string{"failure", "empty", "missing_field", "malformed", "duplicate", "diagnostic"} {
			t.Run(script+"/"+mode, func(t *testing.T) {
				dir, out, err := runScriptConfig(t, script, "/", true, mode, 1, false)
				if err == nil || !strings.Contains(out, "Unable to read webBasePath") {
					t.Errorf("settings read should stop with an actionable error; got %v\n%s", err, out)
				}
				for name, want := range map[string]string{"path": "/", "username": "admin", "password": "admin", "writes": "", "restarts": ""} {
					if actual := readScriptState(t, dir, name); actual != want {
						t.Errorf("failed settings read changed %s to %q, want %q", name, actual, want)
					}
				}
			})
		}
	}
}

func TestScriptConfigReadFailureKeepsServiceSetup(t *testing.T) {
	for _, script := range []string{"install.sh", "update.sh"} {
		t.Run(script, func(t *testing.T) {
			dir, out, err := runScriptConfig(t, script, "/a/", true, "failure", 1, true)
			if err != nil || !strings.Contains(out, "Unable to read webBasePath") {
				t.Errorf("service setup should continue after the settings warning: %v\n%s", err, out)
			}
			wantLifecycle, wantServices := "migrate\nfail2ban\nunit\n", "daemon-reload\nenable huzf\nstart huzf\n"
			if script == "install.sh" {
				wantServices = "daemon-reload\nenable huzf\nrestart huzf\n"
			}
			for name, want := range map[string]string{
				"path": "/a/", "username": "admin", "password": "admin", "writes": "",
				"lifecycle": wantLifecycle, "restarts": wantServices,
			} {
				if actual := readScriptState(t, dir, name); actual != want {
					t.Errorf("%s = %q, want %q", name, actual, want)
				}
			}
		})
	}
}

func TestInstallerSSLFailureKeepsServiceSetup(t *testing.T) {
	dir, out, err := runScriptConfig(t, "install.sh", "/a/", true, "ssl_failure", 1, true)
	if err != nil {
		t.Fatalf("a failed certificate must not abort the install: %v\n%s", err, out)
	}
	if _, err := os.Stat(filepath.Join(dir, "ssl")); err != nil {
		t.Fatalf("SSL setup was not attempted: %v\n%s", err, out)
	}
	for name, want := range map[string]string{
		"lifecycle": "ssl\nmigrate\nfail2ban\nunit\n", "restarts": "daemon-reload\nenable huzf\nrestart huzf\n",
	} {
		if actual := readScriptState(t, dir, name); actual != want {
			t.Errorf("%s after a failed certificate = %q, want %q: the panel must still be installed and started", name, actual, want)
		}
	}
}

func TestInstallMigrationFailurePreventsServiceStart(t *testing.T) {
	dir, out, err := runScriptConfig(t, "install.sh", "/a/", false, "migration_failure", 1, true)
	if err == nil || !strings.Contains(out, "Database migration failed") {
		t.Fatalf("migration failure should abort the update: %v\n%s", err, out)
	}
	if got := readScriptState(t, dir, "restarts"); got != "" {
		t.Fatalf("service started after a failed migration: %q", got)
	}
	if got := readScriptState(t, dir, "lifecycle"); got != "migrate\n" {
		t.Fatalf("lifecycle after failed migration: %q", got)
	}
}

func TestUpdateMigrationFailureKeepsServiceUnitForRetry(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("updater regression requires a POSIX environment")
	}
	bash, err := exec.LookPath("bash")
	if err != nil {
		t.Skip("bash is required for the isolated updater regression")
	}
	for _, distro := range []struct {
		name, legacyUnit, newUnit, stopped, retryStopped, started string
	}{
		{"ubuntu", "systemd/x-ui.service", "systemd/huzf.service", "systemctl stop x-ui\nsystemctl disable x-ui\n", "systemctl stop huzf\nsystemctl disable huzf\n", "systemctl daemon-reload\nsystemctl enable huzf\nsystemctl start huzf\nsystemctl daemon-reload\n"},
		{"alpine", "init.d/x-ui", "init.d/huzf", "rc-service x-ui stop\nrc-update del x-ui\n", "rc-service huzf stop\nrc-update del huzf\n", "rc-update add huzf\nrc-service huzf start\n"},
	} {
		t.Run(distro.name, func(t *testing.T) {
			dir := t.TempDir()
			for _, folder := range []string{"x-ui", "x-ui/bin", "systemd", "init.d", "release/huzf", "release/huzf/bin", "bin"} {
				if err := os.MkdirAll(filepath.Join(dir, folder), 0o700); err != nil {
					t.Fatal(err)
				}
			}
			const binary = `#!/bin/bash
if [[ $1 == migrate ]]; then
    printf 'migrate\n' >> "$TEST_ROOT/events"
    [[ $TEST_FAIL_MIGRATION == 0 ]]
else
    printf 'test version\n'
fi
`
			for name, value := range map[string]string{
				distro.legacyUnit: "old unit\n", "x-ui/x-ui": binary, "x-ui/bin/custom.dat": "keep custom data\n",
				"release/huzf/huzf": binary, "release/huzf/huzf.sh": "#!/bin/bash\n",
				"release/huzf/huzf.service": "new unit\n", "release/huzf/huzf.rc": "new unit\n",
				"release/huzf/bin/xray-linux-amd64": "new xray\n",
				"release/huzf/bin/geoip.dat":        "new geodata\n",
			} {
				if err := os.WriteFile(filepath.Join(dir, name), []byte(value), 0o700); err != nil {
					t.Fatal(err)
				}
			}
			driver := `red= green= yellow= blue= plain=
xui_folder="$TEST_ROOT/x-ui"
xui_service="$TEST_ROOT/systemd"
export HUZF_SERVICE="$TEST_ROOT/systemd"
release="$TEST_DISTRO"
arch() { printf 'amd64\n'; }
XUI_UPDATE_TAG=test
curl_bin=fake_curl
require_repo_files() { :; }
load_xui_env() {
    xui_service="$TEST_ROOT/systemd"
    export HUZF_SERVICE="$TEST_ROOT/systemd"
}
setup_fail2ban() { :; }
config_after_update() { :; }
_xui_service_write_paths_dropin() { :; }
_xui_warn_unsupported_hardening() { :; }
chown() { :; }
pkill() { :; }
systemctl() {
    printf 'systemctl %s\n' "$*" >> "$TEST_ROOT/events"
    case "$*" in
        'start huzf')
            if [[ "$TEST_FAIL_START" == 1 && ! -e "$TEST_ROOT/start-failed-once" ]]; then
                : > "$TEST_ROOT/start-failed-once"
                return 1
            fi
            [[ -f "$TEST_ROOT/systemd/huzf.service" ]]
            ;;
    esac
}
rc-service() {
    printf 'rc-service %s\n' "$*" >> "$TEST_ROOT/events"
    case "$*" in
        'huzf start')
            if [[ "$TEST_FAIL_START" == 1 && ! -e "$TEST_ROOT/start-failed-once" ]]; then
                : > "$TEST_ROOT/start-failed-once"
                return 1
            fi
            [[ -f "$TEST_ROOT/init.d/huzf" ]]
            ;;
    esac
}
rc-update() { printf 'rc-update %s\n' "$*" >> "$TEST_ROOT/events"; }
fake_curl() {
    local arg output= url=
    case "$*" in
        *.sha256)
            if [[ $TEST_BROKEN_RELEASE == nochecksum ]]; then printf 404; return; fi
            sha256sum huzf-linux-amd64.tar.gz > huzf-linux-amd64.tar.gz.sha256
            printf 200
            return
            ;;
    esac
    if [[ "$1" == -fLRo ]]; then
        output="$2"
        url="$3"
    else
        for arg in "$@"; do
            case "$arg" in
                -o*) output="${arg#-o}" ;;
                https://*) url="$arg" ;;
            esac
        done
    fi
    case "$url" in
        */huzf.rc) printf 'new unit\n' > "$output" ;;
        */huzf-linux-amd64.tar.gz)
            if [[ $TEST_BROKEN_RELEASE == corrupt ]]; then
                printf 'bad archive' > "$output"
            elif [[ $TEST_BROKEN_RELEASE == incomplete ]]; then
                tar -czf "$output" -C "$TEST_ROOT/release" huzf/huzf
            else
                tar -czf "$output" -C "$TEST_ROOT/release" huzf
            fi
            ;;
        *) return 1 ;;
    esac
}
`
			driver += scriptFunction(t, "update.sh", "_fail") + scriptFunction(t, "update.sh", "_install_xui_service_unit")
			driver += strings.NewReplacer(
				"/etc/init.d/huzf.tmp", "$TEST_ROOT/init.d/huzf.tmp",
				"/etc/init.d/huzf", "$TEST_ROOT/init.d/huzf",
				"/etc/init.d/x-ui", "$TEST_ROOT/init.d/x-ui",
				"/usr/bin/huzf", "$TEST_ROOT/bin/huzf",
				"/var/log/huzf", "$TEST_ROOT/log",
			).Replace(scriptFunction(t, "update.sh", "update_huzf"))
			driver += "update_huzf\n"

			run := func(failMigration, failStart string) (string, error) {
				t.Helper()
				cmd := exec.Command(bash, "-c", driver)
				cmd.Dir = dir
				cmd.Env = append(os.Environ(), "TEST_ROOT="+dir, "TEST_DISTRO="+distro.name, "TEST_FAIL_MIGRATION="+failMigration, "TEST_FAIL_START="+failStart)
				out, err := cmd.CombinedOutput()
				return string(out), err
			}
			for _, bad := range []string{"corrupt", "incomplete", "nochecksum"} {
				t.Setenv("TEST_BROKEN_RELEASE", bad)
				if out, err := run("0", "0"); err == nil {
					t.Fatalf("accepted %s release: %s", bad, out)
				}
				if _, err := os.Stat(filepath.Join(dir, "events")); !os.IsNotExist(err) {
					t.Fatalf("stopped service for %s package: %v", bad, err)
				}
				if got := readScriptState(t, dir, "x-ui/x-ui"); got != binary {
					t.Fatalf("replaced old panel on %s", bad)
				}
			}
			t.Setenv("TEST_BROKEN_RELEASE", "")
			if out, err := run("1", "0"); err == nil || !strings.Contains(out, "Database migration failed") {
				t.Fatalf("first update should fail in migration: %v\n%s", err, out)
			}
			if unit := readScriptState(t, dir, distro.legacyUnit); unit != "old unit\n" {
				t.Fatalf("failed update changed the service unit: %q", unit)
			}
			if got := readScriptState(t, dir, "events"); got != distro.stopped+"migrate\n" {
				t.Fatalf("failed update service actions: %q", got)
			}
			if out, err := run("0", "1"); err == nil || !strings.Contains(out, "startup failed") {
				t.Fatalf("replacement service start failure should abort: %v\n%s", err, out)
			}
			if unit := readScriptState(t, dir, distro.legacyUnit); unit != "old unit\n" {
				t.Fatalf("failed replacement start removed the legacy retry unit: %q", unit)
			}
			if unit := readScriptState(t, dir, distro.newUnit); unit != "new unit\n" {
				t.Fatalf("failed replacement start did not leave the new unit for retry: %q", unit)
			}
			if out, err := run("0", "0"); err != nil {
				t.Fatalf("retry after service start failure failed: %v\n%s", err, out)
			}
			if unit := readScriptState(t, dir, distro.newUnit); unit != "new unit\n" {
				t.Fatalf("retry did not preserve the replacement unit: %q", unit)
			}
			if _, err := os.Stat(filepath.Join(dir, distro.legacyUnit)); !os.IsNotExist(err) {
				t.Fatalf("successful retry did not remove legacy unit: %v", err)
			}
			if got := readScriptState(t, dir, "x-ui/huzf"); got != binary {
				t.Fatalf("retry did not place the Huzf binary at the install root")
			}
			if got := readScriptState(t, dir, "x-ui/bin/custom.dat"); got != "keep custom data\n" {
				t.Fatalf("update did not preserve an unrelated custom bin file: %q", got)
			}
			if got := readScriptState(t, dir, "x-ui/bin/geoip.dat"); got != "new geodata\n" {
				t.Fatalf("release bin contents were not merged into the install directory: %q", got)
			}
			if got := readScriptState(t, dir, "events"); strings.Count(got, "migrate\n") != 3 || !strings.Contains(got, distro.retryStopped) {
				t.Fatalf("retry service actions do not stop the new unit and retry migration: %q", got)
			}
		})
	}
}
