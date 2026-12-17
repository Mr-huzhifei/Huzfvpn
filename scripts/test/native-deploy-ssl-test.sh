#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
TEMP=$(mktemp -d)
trap 'rm -rf "$TEMP"' EXIT
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

load_function() {
    local definition
    definition=$(awk -v name="$1" '$0 == name "() {" {copy=1} copy {print} copy && /^}$/ {exit}' "$ROOT/install.sh")
    [[ -n "$definition" ]] || fail "missing installer function: $1"
    eval "$definition"
}

for name in load_native_tls_settings ip_ssl_ipv4 ip_ssl_public_ipv4 normalize_panel_port is_port_in_use select_panel_port select_ssl_public_port setup_self_signed_certificate verify_self_signed_listener start_native_self_signed_service stop_native_panel_for_cert configure_self_signed_panel configure_root_prompt configure_native_host; do
    load_function "$name"
done

# shellcheck disable=SC2317,SC2329
xui_env_file_path() { printf '%s\n' "$TEST_ENV_FILE"; }
# shellcheck disable=SC2317,SC2329
load_xui_env() {
    [[ -r "$TEST_ENV_FILE" ]] || return 0
    set -a
    # shellcheck disable=SC1090
    . "$TEST_ENV_FILE"
    set +a
}
export TEST_ENV_FILE="$TEMP/huzf.env"
export red='' green='' yellow='' blue='' plain='' release=ubuntu
mkdir -p "$TEMP/root/usr/share/zoneinfo/Asia" "$TEMP/root/etc" "$TEMP/root/root"
printf 'test zone data\n' > "$TEMP/root/usr/share/zoneinfo/Asia/Shanghai"
export NONINTERACTIVE=1 HUZF_NATIVE_SELF_SIGNED=1
load_native_tls_settings
# shellcheck disable=SC2317,SC2329
ss() {
    printf 'State Recv-Q Send-Q Local Address:Port Peer Address:Port\n'
    [[ "${PORT_443_BUSY:-0}" == 1 ]] && printf 'LISTEN 0 128 0.0.0.0:443 0.0.0.0:*\n'
}
# shellcheck disable=SC2317,SC2329
systemctl() { [[ "${1:-}" != is-active ]]; }
[[ "$(select_panel_port)" == 443 ]] || fail 'native install did not select local panel port 443'
PORT_443_BUSY=1
[[ "$(select_panel_port)" == 443 ]] || fail 'native install did not keep local port 443 fixed'
PORT_443_BUSY=0
unset HUZF_NATIVE_SELF_SIGNED
XUI_NATIVE_SELF_SIGNED=1
load_native_tls_settings
[[ "$(select_panel_port)" == 443 ]] || fail 'legacy XUI native-install flag no longer enables port 443'
HUZF_NATIVE_SELF_SIGNED=1
HUZF_SSL_PUBLIC_PORT=24853 XUI_SSL_PUBLIC_PORT=24854
load_native_tls_settings
[[ "$(select_ssl_public_port)" == 24853 ]] || fail 'HUZF public TLS port did not take precedence over the legacy alias'
unset HUZF_SSL_PUBLIC_PORT
load_native_tls_settings
[[ "$(select_ssl_public_port)" == 24854 ]] || fail 'legacy public TLS port fallback was lost'
unset XUI_SSL_PUBLIC_PORT
printf 'PASS: native SSL uses HUZF settings and keeps XUI compatibility fallbacks\n'

for address in 1.1.1.1 8.8.8.8 9.9.9.9; do
    ip_ssl_public_ipv4 "$address" || fail "public IPv4 $address was rejected"
done
for address in 0.1.2.3 10.0.0.1 100.64.0.1 127.0.0.1 169.254.1.1 172.16.0.1 192.168.1.1 192.0.2.1 198.51.100.1 203.0.113.1 224.0.0.1 255.255.255.255; do
    if ip_ssl_public_ipv4 "$address"; then fail "non-public IPv4 $address was accepted"; fi
done
printf 'PASS: public IPv4 selection rejects private, reserved, and documentation ranges\n'

configure_native_host "$TEMP/root" || fail 'native timezone or root shell configuration failed'
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) ;;
    *)
        [[ -L "$TEMP/root/etc/localtime" ]] || fail 'Shanghai timezone link was not created'
        [[ "$(readlink "$TEMP/root/etc/localtime")" == "$TEMP/root/usr/share/zoneinfo/Asia/Shanghai" ]] || fail 'Shanghai timezone was not selected'
        ;;
esac
[[ "$(cat "$TEMP/root/etc/timezone")" == Asia/Shanghai ]] || fail 'timezone name was not persisted'
for profile in .bashrc .profile .bash_profile; do
    [[ -s "$TEMP/root/root/$profile" ]] || fail "root $profile was not configured"
    grep -Fq '# Huzf managed root prompt' "$TEMP/root/root/$profile" || fail "root prompt is missing from $profile"
done
configure_native_host "$TEMP/root" || fail 'native host setup was not repeatable'
[[ $(grep -Fc '# Huzf managed root prompt' "$TEMP/root/root/.bashrc") == 1 ]] || fail 'root prompt was duplicated on rerun'
printf 'PASS: native setup applies Shanghai timezone and idempotent root prompts\n'

# Generated panel certificates must carry an IP SAN and a matching private key.
cert_dir="$TEMP/cert-generation"
setup_self_signed_certificate 198.51.100.44 "$cert_dir" || fail 'certificate generation failed for valid IPv4'
cert_digest=$(sha256sum "$cert_dir/current/fullchain.pem" | awk '{print $1}')
setup_self_signed_certificate 198.51.100.44 "$cert_dir" || fail 'a valid existing certificate was not reused'
[[ "$(sha256sum "$cert_dir/current/fullchain.pem" | awk '{print $1}')" == "$cert_digest" ]] || fail 'existing certificate was rotated unexpectedly'
[[ -s "$cert_dir/current/fullchain.pem" && -s "$cert_dir/current/privkey.pem" ]] || fail 'certificate or private key was not created'
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) ;;
    *)
        [[ "$(stat -c '%a' "$cert_dir/current/privkey.pem")" == 600 ]] || fail 'private key mode must be 0600'
        [[ "$(stat -c '%a' "$cert_dir/current/fullchain.pem")" == 644 ]] || fail 'certificate mode must be 0644'
        ;;
esac
openssl x509 -in "$cert_dir/current/fullchain.pem" -noout -checkip 198.51.100.44 >/dev/null 2>&1 || fail 'certificate IP SAN is wrong'
cert_pub=$(openssl x509 -in "$cert_dir/current/fullchain.pem" -pubkey -noout)
key_pub=$(openssl pkey -in "$cert_dir/current/privkey.pem" -pubout)
[[ "$cert_pub" == "$key_pub" ]] || fail 'certificate and private key do not match'
setup_self_signed_certificate 203.0.113.44 "$cert_dir" || fail 'certificate did not rotate for a changed public IP'
openssl x509 -in "$cert_dir/current/fullchain.pem" -noout -checkip 203.0.113.44 >/dev/null 2>&1 || fail 'rotated certificate has the wrong IP SAN'
[[ ! -e "$cert_dir/.self-signed-backup.$$" ]] || fail 'certificate rotation left a backup directory behind'
if setup_self_signed_certificate 198.51.100.999 "$TEMP/invalid" >/dev/null 2>&1; then
    fail 'invalid IPv4 was accepted'
fi
[[ ! -e "$TEMP/invalid" ]] || fail 'invalid IPv4 left a partial certificate directory'
printf 'PASS: self-signed certificate SAN, key pair, permissions, and invalid-IP rejection\n'

# A NAT/public HTTPS port is separate from the fixed local 443 listener.
export NONINTERACTIVE=1
unset HUZF_SSL_PUBLIC_PORT
[[ "$(select_ssl_public_port)" == 443 ]] || fail 'noninteractive setup did not default public HTTPS to 443'
for invalid in abc 0 442 65536 999999999999; do
    HUZF_SSL_PUBLIC_PORT=$invalid
    if select_ssl_public_port >/dev/null 2>&1; then fail "invalid public port $invalid was accepted"; fi
done
export HUZF_SSL_PUBLIC_PORT=24853
[[ "$(select_ssl_public_port)" == 24853 ]] || fail 'explicit public port was not preserved'
export NONINTERACTIVE=0
unset HUZF_SSL_PUBLIC_PORT
[[ "$(select_ssl_public_port <<< 24854)" == 24854 ]] || fail 'interactive public port was not read'
[[ "$(select_ssl_public_port <<< 443)" == 443 ]] || fail 'public port 443 was rejected'
printf 'PASS: public TLS port defaults to 443 and is range-checked\n'

# Certificate path must be stored and validated before changing the panel to 443.
xui_folder="$TEMP/bin"
mkdir -p "$xui_folder"
cat > "$xui_folder/huzf" <<'MOCK'
#!/usr/bin/env bash
set -eu
printf '%s\n' "$*" >> "$CLI_LOG"
case "$1" in
    cert)
        [[ "${CERT_CONFIG_FAIL:-0}" == 0 ]] || exit 1
        printf 'set certificate public key success\nset certificate private key success\nset certificate for subscription public key success\nset certificate for subscription private key success\n'
        ;;
    setting)
        case "$2" in
            -port)
                [[ "${PORT_CONFIG_FAIL:-0}" == 0 ]] || exit 1
                printf 'Port set successfully: %s\n' "$3"
                ;;
            -getCert) printf 'cert: %s\nkey: %s\n' "$EXPECTED_CERT" "$EXPECTED_KEY" ;;
            -show) printf 'hasDefaultCredential: true\nwebBasePath: /\nport: 443\n' ;;
            *) exit 2 ;;
        esac
        ;;
    *) exit 2 ;;
esac
MOCK
chmod +x "$xui_folder/huzf"
export CLI_LOG="$TEMP/cli.log" EXPECTED_CERT="$cert_dir/current/fullchain.pem" EXPECTED_KEY="$cert_dir/privkey.pem"
: > "$CLI_LOG"
SSL_SCHEME=''
SSL_HOST=''
SSL_URL_PORT=''
PORT_443_BUSY=0
panel_cert_dir="$TEMP/panel-cert"
export EXPECTED_CERT="$panel_cert_dir/current/fullchain.pem" EXPECTED_KEY="$panel_cert_dir/current/privkey.pem"
configure_self_signed_panel 198.51.100.44 24853 "$panel_cert_dir" || fail 'self-signed panel configuration failed'
[[ "$SSL_SCHEME" == https && "$SSL_HOST" == 198.51.100.44 && "$SSL_URL_PORT" == 24853 ]] || fail 'external HTTPS URL was not kept separate from listener port'
[[ $(sed -n '1p' "$CLI_LOG") == "cert -webCert $panel_cert_dir/current/fullchain.pem -webCertKey $panel_cert_dir/current/privkey.pem" ]] || fail 'certificate paths were not configured first'
[[ $(sed -n '3p' "$CLI_LOG") == 'setting -port 443' ]] || fail 'panel did not switch to local port 443 after TLS configuration'
[[ $(wc -l < "$CLI_LOG") == 4 ]] || fail 'certificate configuration was not read back and checked'
[[ -s "$TEST_ENV_FILE" ]] || fail 'local 443 runtime override was not persisted'
grep -Fxq 'HUZF_PORT=443' "$TEST_ENV_FILE" || fail 'HUZF_PORT is not pinned to local 443'
grep -Fxq 'XUI_PORT=443' "$TEST_ENV_FILE" || fail 'legacy runtime port is not pinned to local 443'
printf 'PASS: TLS paths are configured and verified before setting local port 443\n'

: > "$CLI_LOG"
PORT_443_BUSY=1
if configure_self_signed_panel 198.51.100.44 24853 "$TEMP/failed-cert" >/dev/null 2>&1; then
    fail 'occupied local 443 was accepted'
fi
[[ ! -s "$CLI_LOG" ]] || fail 'settings changed while local 443 was occupied'
printf 'PASS: occupied local 443 is rejected before modifying panel settings\n'

: > "$CLI_LOG"
PORT_443_BUSY=0
export CERT_CONFIG_FAIL=1
if configure_self_signed_panel 198.51.100.44 24853 "$TEMP/failed-cert" >/dev/null 2>&1; then
    fail 'certificate CLI failure was ignored'
fi
unset CERT_CONFIG_FAIL
[[ $(wc -l < "$CLI_LOG") == 1 ]] || fail 'panel port changed after certificate configuration failed'
printf 'PASS: certificate configuration failure prevents switching listener to 443\n'

mkdir -p "$TEMP/mockbin"
cat > "$TEMP/mockbin/openssl" <<'MOCK'
#!/usr/bin/env bash
set -eu
printf '%s\n' "$*" >> "$OPENSSL_LOG"
case "$1" in
    s_client) [[ "${TLS_HANDSHAKE_FAIL:-0}" == 0 && "${TLS_SAN_FAIL:-0}" == 0 ]] ;;
    x509) [[ "${TLS_SAN_FAIL:-0}" == 0 ]] ;;
    *) exit 2 ;;
esac
MOCK
chmod +x "$TEMP/mockbin/openssl"
export OPENSSL_LOG="$TEMP/openssl.log" PATH="$TEMP/mockbin:$PATH"
# shellcheck disable=SC2317,SC2329
sleep() { :; }
: > "$OPENSSL_LOG"
verify_self_signed_listener 198.51.100.44 "$panel_cert_dir/fullchain.pem" || fail 'valid HTTPS listener was not accepted'
grep -Fq -- '-connect 127.0.0.1:443' "$OPENSSL_LOG" || fail 'TLS verification did not probe local port 443'
grep -Fq -- "-CAfile $panel_cert_dir/fullchain.pem" "$OPENSSL_LOG" || fail 'TLS verification did not trust the generated certificate'
grep -Fq -- '-verify_ip 198.51.100.44' "$OPENSSL_LOG" || fail 'TLS verification did not validate the IP SAN'
: > "$OPENSSL_LOG"
export TLS_SAN_FAIL=1
if verify_self_signed_listener 198.51.100.44 "$panel_cert_dir/fullchain.pem" >/dev/null 2>&1; then fail 'wrong TLS certificate SAN was accepted'; fi
unset TLS_SAN_FAIL
printf 'PASS: service readiness is gated on an IP-SAN TLS handshake at local 443\n'

# shellcheck disable=SC2317,SC2329
verify_self_signed_listener() { printf 'verify %s %s\n' "$1" "$2" >> "$SERVICE_LOG"; [[ "${VERIFY_FAIL:-0}" == 0 ]]; }
# shellcheck disable=SC2317,SC2329
systemctl() { printf 'systemctl %s\n' "$*" >> "$SERVICE_LOG"; }
# shellcheck disable=SC2317,SC2329
rc-service() { printf 'rc-service %s\n' "$*" >> "$SERVICE_LOG"; }
# shellcheck disable=SC2317,SC2329
rc-update() { printf 'rc-update %s\n' "$*" >> "$SERVICE_LOG"; }
export SERVICE_LOG="$TEMP/service.log"
: > "$SERVICE_LOG"
release=debian
start_native_self_signed_service 198.51.100.44 "$panel_cert_dir/fullchain.pem" || fail 'systemd native TLS service did not start'
grep -Fq "verify 198.51.100.44 $panel_cert_dir/fullchain.pem" "$SERVICE_LOG" || fail 'systemd TLS verification did not check the correct certificate'
[[ "$(head -n1 "$SERVICE_LOG")" == 'systemctl start huzf' && "$(tail -n1 "$SERVICE_LOG")" == 'systemctl enable huzf' ]] || fail 'systemd was enabled before TLS verification'
: > "$SERVICE_LOG"
export VERIFY_FAIL=1
if start_native_self_signed_service 198.51.100.44 "$panel_cert_dir/fullchain.pem"; then fail 'failed TLS check allowed the service to be enabled'; fi
[[ "$(head -n1 "$SERVICE_LOG")" == 'systemctl start huzf' && "$(tail -n1 "$SERVICE_LOG")" == 'systemctl stop huzf' ]] || fail 'systemd was not stopped after TLS verification failed'
unset VERIFY_FAIL
: > "$SERVICE_LOG"
release=alpine
start_native_self_signed_service 198.51.100.44 "$panel_cert_dir/fullchain.pem" || fail 'OpenRC native TLS service did not start'
[[ "$(head -n1 "$SERVICE_LOG")" == 'rc-service huzf start' && "$(tail -n1 "$SERVICE_LOG")" == 'rc-update add huzf' ]] || fail 'OpenRC was enabled before TLS verification'
grep -Fq "verify 198.51.100.44 $panel_cert_dir/fullchain.pem" "$SERVICE_LOG" || fail 'OpenRC TLS verification did not check the correct certificate'
printf 'PASS: systemd/OpenRC only enable native service after TLS verification\n'
