#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEMP=$(mktemp -d)
trap 'rm -rf -- "$TEMP"' EXIT
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

extract_function() {
    local file="$1" function_name="$2"
    awk -v name="$function_name" '$0 == name "() {" {copy=1} copy {print} copy && /^}$/ {exit}' "$file"
}

# Legacy version input must never become shell syntax and only numeric tags download.
legacy_fn=$(extract_function "$ROOT/huzf.sh" legacy_version)
[[ -n "$legacy_fn" ]] || fail 'legacy_version function was not found'
: > "$TEMP/downloads"
: > "$TEMP/installs"
curl() {
    printf '%s\n' "$*" >> "$TEMP/downloads"
    while (($#)); do
        if [[ "$1" == -o ]]; then printf 'fixture\n' > "$2"; return 0; fi
        shift
    done
    return 2
}
bash() {
    [[ -s "$1" ]] || fail 'downloaded installer file was not passed to bash'
    printf '%s\n' "$2" >> "$TEMP/installs"
}
eval "$legacy_fn"
for invalid in '2.4.0; touch /tmp/legacy-version-pwned' '2.4.0$(touch /tmp/legacy-version-pwned)' 'v2.4' '02.4.0'; do
    if printf '%s\n' "$invalid" | legacy_version >/dev/null 2>&1; then
        fail "legacy_version accepted invalid input: $invalid"
    fi
done
[[ ! -s "$TEMP/downloads" && ! -s "$TEMP/installs" ]] || fail 'invalid legacy version reached curl or bash'
printf 'v2.4.0\n' | legacy_version >/dev/null || fail 'valid legacy release was rejected'
grep -Fq 'https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/v2.4.0/install.sh' "$TEMP/downloads" || fail 'legacy URL was not constructed from the validated version'
[[ "$(<"$TEMP/installs")" == v2.4.0 ]] || fail 'version argument was not passed directly to the installer'
installer_tmp=$(awk '{print $NF}' "$TEMP/downloads" | tail -n1)
[[ ! -e "$installer_tmp" ]] || fail 'temporary installer file was not removed'
printf 'PASS: legacy version validation blocks shell metacharacters and invokes downloaded installer directly\n'

# Port matching must be numeric and exact for IPv4 and bracketed IPv6 endpoints.
for source in "$ROOT/huzf.sh" "$ROOT/install.sh"; do
    port_fn=$(extract_function "$source" is_port_in_use)
    [[ -n "$port_fn" ]] || fail "is_port_in_use missing from $source"
    eval "$port_fn"
    ss() {
        printf '%s\n' \
            'LISTEN 0 128 0.0.0.0:53 0.0.0.0:*' \
            'LISTEN 0 128 127.0.0.1:8080 0.0.0.0:*' \
            'LISTEN 0 128 [::]:443 [::]:*'
    }
    is_port_in_use 53 || fail "port 53 listener not found in $source"
    is_port_in_use 8080 || fail "port 8080 listener not found in $source"
    is_port_in_use 443 || fail "IPv6 port 443 listener not found in $source"
    if is_port_in_use 808; then fail "port 808 matched 8080 in $source"; fi
    for invalid in 0 65536 abc '22;touch'; do
        if is_port_in_use "$invalid"; then fail "invalid port $invalid was reported busy in $source"; fi
    done
    unset -f is_port_in_use ss
 done
printf 'PASS: installer port detection matches exact IPv4/IPv6 listener ports and rejects invalid values\n'

native_port_fn=$(extract_function "$ROOT/install-native.sh" select_native_port)
[[ -n "$native_port_fn" ]] || fail 'native port selector was not found'
eval "$native_port_fn"
unset HUZF_NATIVE_PORT
[[ "$(select_native_port)" == 443 ]] || fail 'native installer default port is not 443'
HUZF_NATIVE_PORT=8443
[[ "$(select_native_port)" == 8443 ]] || fail 'native installer ignored an explicit port override'
for invalid in 0 65536 abc '44;touch'; do
    HUZF_NATIVE_PORT=$invalid
    if select_native_port >/dev/null 2>&1; then fail "native installer accepted invalid port $invalid"; fi
done
unset HUZF_NATIVE_PORT
printf 'PASS: native installer defaults to 443, honors the port override, and rejects invalid ports\n'

# The native credential selector keeps the agreed account while result quoting stays safe.
credential_fn=$(extract_function "$ROOT/install-native.sh" set_native_panel_credentials)
quote_fn=$(extract_function "$ROOT/install-native.sh" shell_quote)
valid_fn=$(extract_function "$ROOT/install-native.sh" valid_credential)
[[ -n "$credential_fn" ]] || fail 'native credential selector is missing'
eval "$credential_fn"
eval "$quote_fn"
eval "$valid_fn"
set_native_panel_credentials
[[ "$panel_username" == huzf && "$panel_password" == huzf ]] || fail 'native credential selector changed the requested credentials'
credential='x$(touch /tmp/native-credential-pwned); `id` ; with spaces'
valid_credential "$credential" || fail 'printable credential values were rejected'
bad_credential=$'bad\nvalue'
if valid_credential "$bad_credential"; then fail 'credential newline was accepted'; fi
printf 'HUZF_USERNAME=%s\nHUZF_PASSWORD=%s\n' "$(shell_quote "$credential")" "$(shell_quote "$credential")" > "$TEMP/credentials.env"
# shellcheck disable=SC1090
. "$TEMP/credentials.env"
[[ "$HUZF_USERNAME" == "$credential" && "$HUZF_PASSWORD" == "$credential" ]] || fail 'sourced credentials did not round-trip literally'
[[ ! -e /tmp/native-credential-pwned ]] || fail 'credential result file executed interpolated shell input'
printf 'PASS: native credential result quoting is safe\n'

# Exercise the real native jail generator in a temporary Fail2ban tree.
generator=$(extract_function "$ROOT/huzf.sh" create_iplimit_jails | sed "s|/etc/fail2ban|$TEMP/fail2ban|g")
[[ -n "$generator" ]] || fail 'create_iplimit_jails function was not found'
mkdir -p "$TEMP/fail2ban/jail.d" "$TEMP/fail2ban/filter.d" "$TEMP/fail2ban/action.d" "$TEMP/bin"
printf 'Port 22\n' > "$TEMP/sshd_config"
cat > "$TEMP/bin/huzf" <<'MOCK'
#!/bin/sh
printf 'port: 2053\n'
MOCK
chmod +x "$TEMP/bin/huzf"
(
    green=''; plain=''
    grep() {
        case "${*: -1}" in
            /etc/ssh/sshd_config) printf '22\n' ;;
            *) command grep "$@" ;;
        esac
    }
    ensure_iplimit_ban_tools() { return 0; }
    release=debian xui_folder="$TEMP/bin" iplimit_log_path="$TEMP/3xipl.log" \
        iplimit_banned_log_path="$TEMP/3xipl-banned.log"
    eval "$generator"
    create_iplimit_jails
)
action="$TEMP/fail2ban/action.d/3x-ipl.conf"
grep -Fq 'iptables = iptables' "$action" || fail 'action did not explicitly configure iptables'
grep -Fq 'ip6tables = ip6tables' "$action" || fail 'action did not explicitly configure ip6tables'
grep -Fq 'blocktype = DROP' "$action" || fail 'IPv4 block type was not explicit'
grep -Fq 'ip6blocktype = DROP' "$action" || fail 'IPv6 block type was not explicit'
grep -Fq '<ip6tables> -N f2b-<name>' "$action" || fail 'action did not create IPv6 jail chain'
grep -Fq '<ip6blocktype>' "$action" || fail 'IPv6 ban did not use IPv6 block type'
printf 'PASS: native 3x-ipl action is generated with explicit IPv4 and IPv6 firewall configuration\n'

# Keep the Docker template and image startup failure visible as well.
grep -Fq 'ip6tables = ip6tables' "$ROOT/DockerEntrypoint.sh" || fail 'Docker action lacks IPv6 firewall configuration'
grep -Fq 'Fail2ban failed to start' "$ROOT/DockerEntrypoint.sh" || fail 'Docker entrypoint hides Fail2ban startup failure'
grep -Eq '^[[:space:]]+iptables[[:space:]]*\\?$' "$ROOT/Dockerfile" || grep -Fq '  iptables \\' "$ROOT/Dockerfile" || fail 'Docker image does not install iptables'
printf 'PASS: Docker action includes IPv6 configuration and startup failure diagnostics\n'
