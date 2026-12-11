#!/usr/bin/env bash
set -euo pipefail
ROOT="${IP_SSL_ENTRY_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}"
source_function() {
    source /dev/stdin < <(awk -v name="$2" '$0==name"() {" {body=1} body {print} body && /^}/ {exit}' "$1")
}
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
TEMP=$(mktemp -d)
trap 'rm -rf "$TEMP"' EXIT
export red='' green='' yellow='' blue='' plain='' release=ubuntu
source /dev/stdin < <(awk '/^# BEGIN GENERATED IP SSL HELPERS/ {block=1;next} /^# END GENERATED IP SSL HELPERS/ {block=0} block {print}' "$ROOT/install.sh")
source_function "$ROOT/install.sh" prompt_or_default
source_function "$ROOT/install.sh" prompt_and_setup_ssl
source_function "$ROOT/install.sh" setup_self_signed_certificate
# Invoked by the real installer function loaded above, before the failure stubs.
# shellcheck disable=SC2317,SC2329
setup_ip_certificate() { captured="${2:-}"; called=1; }
# shellcheck disable=SC2317,SC2329
systemctl() { stopped=1; }
export NONINTERACTIVE=1 XUI_SSL_MODE=ip XUI_SSL_IPV6='not:ipv6'
called=0; stopped=0
SSL_HOST=''
prompt_and_setup_ssl 2053 / 198.51.100.8 > "$TEMP/invalid" 2>&1 || fail 'an invalid XUI_SSL_IPV6 aborted the installer instead of skipping the certificate'
[[ "$called" == 0 && "$stopped" == 0 ]] || fail 'invalid IPv6 stopped panel or reached issuance'
grep -q 'Invalid public IPv6' "$TEMP/invalid" || fail 'invalid environment value has no clear diagnostic'
[[ "$SSL_HOST" == 198.51.100.8 ]] || fail 'the installer lost its access host after skipping the certificate'
unset XUI_SSL_IPV6
called=0; stopped=0
prompt_and_setup_ssl 2053 / 198.51.100.900 > "$TEMP/invalid-v4" 2>&1 || fail 'an invalid IPv4 aborted the installer'
[[ "$called" == 0 && "$stopped" == 0 ]] || fail 'invalid IPv4 stopped panel or reached issuance'
called=0
prompt_and_setup_ssl 2053 / 198.51.100.8 </dev/null > "$TEMP/unattended" 2>&1
[[ "$called" == 1 && -z "$captured" ]] || fail 'unattended unset override did not retain IPv4-only issuance'
if grep -q 'Detecting public IPv6' "$TEMP/unattended"; then fail 'unattended installer detected IPv6 without opt-in'; fi
export XUI_SSL_IPV6='2001:4860::1'; called=0
prompt_and_setup_ssl 2053 / 198.51.100.8 </dev/null > /dev/null
[[ "$called" == 1 && "$captured" == '2001:4860::1' ]] || fail 'explicit IPv6 override was lost'
unset XUI_SSL_IPV6
ip() {
    [[ "$*" != '-6 route get '* ]] || return 0
    printf '2: eth0 inet6 2001:4860::1/64 scope global valid_lft forever preferred_lft forever\n'
}
NONINTERACTIVE=0
prompt_and_setup_ssl 2053 / 198.51.100.8 <<< $'\ny\ny' > "$TEMP/accepted" 2>&1
[[ "$captured" == '2001:4860::1' ]] || fail 'interactive installer did not include confirmed detected address'
prompt_and_setup_ssl 2053 / 198.51.100.8 <<< $'\ny\nn\n' > "$TEMP/rejected" 2>&1
[[ -z "$captured" ]] || fail 'interactive installer included a rejected address'
printf 'PASS: installer consent, explicit configuration, no unattended prompts, and validation before service stop\n'

# The extracted menu calls these service and issuance stubs indirectly.
# shellcheck disable=SC2317,SC2329
setup_ip_certificate() { return 1; }
# The sourced installer functions call these stubs through command lookup.
# shellcheck disable=SC2317,SC2329
systemctl() { :; }
# shellcheck disable=SC2317,SC2329
rc-service() {
    case "$*" in
        'huzf stop') : ;;
        'crond status') [[ "${CROND_RUNNING:-0}" == 1 ]] ;;
        'dcron start') printf 'rc-service %s\n' "$*" >> "$TEMP/cron" ;;
        *) return 1 ;;
    esac
}
NONINTERACTIVE=1
export XUI_SSL_IPV6='2001:4860::1'
for release in ubuntu alpine; do
    SSL_HOST=''
    prompt_and_setup_ssl 2053 / 198.51.100.8 > "$TEMP/failed" 2>&1 || fail "a failed IP certificate aborted the $release installer: the panel must still be installed over HTTP"
    grep -q 'IP certificate setup failed' "$TEMP/failed" || fail 'failed issuance was not reported'
    [[ "$SSL_HOST" == 198.51.100.8 ]] || fail 'the installer lost its access host after a failed certificate'
done
printf 'PASS: a failed IP certificate is reported and the installer carries on on systemd/OpenRC\n'

rc-update() { printf 'rc-update %s\n' "$*" >> "$TEMP/cron"; }
ip_ssl_enable_openrc_cron ubuntu
CROND_RUNNING=1 ip_ssl_enable_openrc_cron alpine
[[ ! -e "$TEMP/cron" ]] || fail 'an existing cron service was disturbed'
ip_ssl_enable_openrc_cron alpine
[[ "$(cat "$TEMP/cron")" == $'rc-update add dcron default\nrc-service dcron start' ]] || fail 'Alpine cron was not enabled and started'
printf 'PASS: IP setup keeps an existing daemon and enables Alpine cron when needed\n'

# Passed to the sourced installer CLI stub for certificate configuration.
# shellcheck disable=SC2034
xui_folder="$TEMP/self-signed-panel"
SELF_SIGNED_DIR="$xui_folder"
mkdir -p "$SELF_SIGNED_DIR/home"
HOME="$SELF_SIGNED_DIR/home"
SELF_SIGNED_SETTINGS="$SELF_SIGNED_DIR/settings"
export HOME SELF_SIGNED_SETTINGS
# The test writes a CLI stub whose expansions must happen when the stub runs.
# shellcheck disable=SC2016
printf '#!/usr/bin/env bash\nif [[ "$1" == setting ]]; then [[ ! -f "$SELF_SIGNED_SETTINGS" ]] || cat "$SELF_SIGNED_SETTINGS"; exit 0; fi\nprintf "%%s\\n" "$*" >> "$SELF_SIGNED_TEST_LOG"\nif [[ "$1" == cert ]]; then cert="" key=""; shift; while (($#)); do case "$1" in -webCert) cert="$2"; shift ;; -webCertKey) key="$2"; shift ;; esac; shift; done; printf "cert: %%s\\nkey: %%s\\n" "$cert" "$key" > "$SELF_SIGNED_SETTINGS"; fi\n' > "$SELF_SIGNED_DIR/huzf"
chmod +x "$SELF_SIGNED_DIR/huzf"
HUZF_MAIN_FOLDER="$SELF_SIGNED_DIR"
export HUZF_MAIN_FOLDER SELF_SIGNED_TEST_LOG="$TEMP/cert-command"
export XUI_SSL_IPV6='2001:4860::1' XUI_SSL_MODE=self-signed
# The sourced SSL function dispatches the service command by its name.
# shellcheck disable=SC2317,SC2329
systemctl() { printf '%s\n' "$*" >> "$TEMP/service"; }
SSL_HOST=''
prompt_and_setup_ssl 2053 / 198.51.100.8 > "$TEMP/self-signed-output" 2>&1 || fail 'self-signed certificate mode aborted installation'
if [[ ! -f "$SELF_SIGNED_TEST_LOG" ]]; then cat "$TEMP/self-signed-output" >&2; fail 'self-signed mode did not configure panel certificate paths'; fi
cert=$(awk '{print $3}' "$SELF_SIGNED_TEST_LOG")
key=$(awk '{print $5}' "$SELF_SIGNED_TEST_LOG")
[[ "$SSL_SCHEME" == https && "$SSL_HOST" == 198.51.100.8 ]] || fail 'self-signed HTTPS access URL was not retained'
[[ -s "$cert" && -s "$key" ]] || fail 'self-signed certificate or key was not generated'
openssl x509 -in "$cert" -noout -checkip 198.51.100.8 >/dev/null || fail 'self-signed certificate has no IPv4 SAN'
openssl x509 -in "$cert" -noout -checkip 2001:4860::1 >/dev/null || fail 'self-signed certificate has no selected IPv6 SAN'
openssl x509 -in "$cert" -noout -checkend "$((100 * 365 * 86400 - 86400))" >/dev/null || fail 'self-signed certificate is not valid for 100 years'
cmp -s <(openssl x509 -in "$cert" -pubkey -noout) <(openssl pkey -in "$key" -pubout) || fail 'self-signed certificate and private key do not match'
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) ;;
    *) [[ "$(stat -c '%a' "$key")" == 600 ]] || fail 'self-signed private key is not owner-only' ;;
esac
grep -F -- "-webCert $cert -webCertKey $key" "$SELF_SIGNED_TEST_LOG" >/dev/null || fail 'panel certificate paths were not configured'
grep -Fx 'restart huzf' "$TEMP/service" >/dev/null || fail 'panel was not restarted to apply self-signed TLS'
printf 'PASS: self-signed mode installs an IP-SAN certificate with 100-year validity and applies it to the panel\n'

# A bad IP must leave SSL unset instead of claiming HTTPS in the access URL.
SSL_HOST=''
cert_calls_before=$(wc -l < "$SELF_SIGNED_TEST_LOG")
prompt_and_setup_ssl 2053 / invalid-ip > "$TEMP/self-signed-invalid-ip" 2>&1 || fail 'invalid self-signed IP aborted installation'
[[ "$SSL_SCHEME" == http && "$SSL_HOST" == invalid-ip ]] || fail 'invalid self-signed IP was reported as HTTPS'
[[ "$(wc -l < "$SELF_SIGNED_TEST_LOG")" -eq "$cert_calls_before" ]] || fail 'invalid self-signed IP reached panel certificate configuration'
printf 'PASS: invalid self-signed IP does not configure a certificate or advertise HTTPS\n'

# Restart failure must restore the previous paths and discard only the new bundle.
printf 'cert: %s\nkey: %s\n' "$cert" "$key" > "$SELF_SIGNED_DIR/settings"
systemctl() { printf '%s\n' "$*" >> "$TEMP/failed-restarts"; return 1; }
rc-service() { printf '%s\n' "$*" >> "$TEMP/failed-restarts"; return 1; }
if setup_self_signed_certificate 198.51.100.8 2001:4860::1 > "$TEMP/restart-failure" 2>&1; then fail 'certificate setup succeeded despite both service restart commands failing'; fi
[[ "$(cat "$SELF_SIGNED_DIR/settings")" == "$(printf 'cert: %s\nkey: %s' "$cert" "$key")" ]] || fail 'previous certificate paths were not restored after restart failure'
[[ "$(wc -l < "$TEMP/failed-restarts")" -eq 4 ]] || fail 'panel restart was not retried after restoring previous certificate paths'
printf 'PASS: failed panel restart restores certificate configuration and retries the service\n'
