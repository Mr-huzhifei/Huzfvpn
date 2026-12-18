#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
source "$ROOT/scripts/lib/ip-ssl.sh"
TEMP=$(mktemp -d)
trap 'rm -rf -- "$TEMP"' EXIT
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

source_function() {
    source /dev/stdin < <(awk -v name="$2" -v cert_dir="$3" '$0 == name "() {" {body=1} body {gsub("/root/cert/ip", cert_dir); print} body && /^}/ {exit}' "$1")
}

legacy_cert="$TEMP/cert/ip"
# Simulate a certificate created by an older Huzf release before the state rename.
mkdir -p "$legacy_cert/.xui-ip-ssl/current"
printf 'managed legacy certificate\n' > "$legacy_cert/.xui-ip-ssl/current/config"
ip_ssl_managed_state_exists "$legacy_cert" || fail 'legacy state was not recognized as managed'
[[ ! -e "$legacy_cert/.huzf-ip-ssl" ]] || fail 'test fixture unexpectedly has Huzf state'

source_function "$ROOT/huzf.sh" ssl_cert_issue_main "$legacy_cert"
export HOME="$TEMP/home" MENU_LOG="$TEMP/menu.log" green='' plain='' red='' yellow=''
mkdir -p "$HOME/.acme.sh"
cat > "$HOME/.acme.sh/acme.sh" <<'ACME'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$MENU_LOG"
ACME
chmod +x "$HOME/.acme.sh/acme.sh"

find() { printf 'ip\n'; }
show_menu() { :; }
LOGI() { printf 'INFO %s\n' "$*" >> "$MENU_LOG"; }
LOGE() { printf 'ERROR %s\n' "$*" >> "$MENU_LOG"; }
ip_ssl_scheduled() { printf 'managed-renew %s %s\n' "$1" "$2" >> "$MENU_LOG"; }
xui_folder="$TEMP/panel"
mkdir -p "$xui_folder"

printf '3\nip\n0\n' | ssl_cert_issue_main > "$TEMP/menu.out" 2>&1 || { cat "$TEMP/menu.out" >&2; fail 'force-renew menu flow failed'; }
grep -Fxq "managed-renew $legacy_cert renew-force" "$MENU_LOG" || { cat "$TEMP/menu.out" >&2; cat "$MENU_LOG" >&2; fail 'legacy managed certificate state did not use Huzf force-renew runner'; }
if grep -Fq -- '--renew' "$MENU_LOG"; then fail 'legacy managed certificate state fell through to raw acme.sh renewal'; fi
printf 'PASS: Huzf force-renew menu routes pre-migration certificate state through the managed runner\n'
