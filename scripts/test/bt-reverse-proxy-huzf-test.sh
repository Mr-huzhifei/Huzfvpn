#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
SCRIPT="${ROOT}/scripts/bt-reverse-proxy-huzf.sh"
TEMP="$(mktemp -d)"
trap 'rm -rf -- "$TEMP"' EXIT

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
contains() {
    if ! grep -Fq -- "$2" "$1"; then
        printf '%s\n' '--- file contents ---' >&2
        cat "$1" >&2
        fail "${1} does not contain ${2}"
    fi
}

setup_case() {
    CASE_DIR="${TEMP}/$1"
    mkdir -p "${CASE_DIR}/vhost" "${CASE_DIR}/cert/panel.example.com"
    cat > "${CASE_DIR}/panel" <<'EOF'
#!/usr/bin/env bash
printf 'port: 2053\nwebBasePath: /\n'
EOF
    cat > "${CASE_DIR}/nginx" <<'EOF'
#!/usr/bin/env bash
case "$1" in
    -t)
        printf 'test\n' >> "$NGINX_LOG"
        [[ "${NGINX_TEST_FAIL:-0}" == 0 ]]
        ;;
    -s)
        printf 'reload\n' >> "$NGINX_LOG"
        if [[ "${NGINX_RELOAD_FAIL_ONCE:-0}" == 1 && ! -e "${NGINX_LOG}.reload-failed" ]]; then
            : > "${NGINX_LOG}.reload-failed"
            exit 1
        fi
        ;;
    *)
        exit 2
        ;;
esac
EOF
    chmod +x "${CASE_DIR}/panel" "${CASE_DIR}/nginx"
    : > "${CASE_DIR}/nginx.log"
}

run_case() {
    local ssl="${1:-no}"
    local base="${2:-/}"
    local nginx_test_fail="${3:-0}"
    local nginx_reload_fail_once="${4:-0}"
    local domain="${5:-panel.example.com}"
    local port="${6:-2053}"
    HZ_DOMAIN="$domain" \
        HZ_PORT="$port" \
        HZ_BASE="$base" \
        HZ_SSL="$ssl" \
        HZ_PANEL_CLI="${CASE_DIR}/panel" \
        HZ_BT_NGINX_BIN="${CASE_DIR}/nginx" \
        HZ_BT_VHOST_DIR="${CASE_DIR}/vhost" \
        HZ_BT_CERT_DIR="${CASE_DIR}/cert" \
        NGINX_LOG="${CASE_DIR}/nginx.log" \
        NGINX_TEST_FAIL="$nginx_test_fail" \
        NGINX_RELOAD_FAIL_ONCE="$nginx_reload_fail_once" \
        bash "$SCRIPT" > "${CASE_DIR}/output.log" 2>&1
}

setup_case root-http
run_case no /
ROOT_HTTP_CONF="${CASE_DIR}/vhost/panel.example.com.conf"
contains "$ROOT_HTTP_CONF" '    location / {'
contains "$ROOT_HTTP_CONF" 'proxy_pass http://127.0.0.1:2053/;'
if grep -Fq 'location //' "$ROOT_HTTP_CONF"; then
    fail 'root web path generated a double-slash location'
fi
contains "${CASE_DIR}/nginx.log" 'reload'

setup_case root-https
run_case yes /
ROOT_HTTPS_CONF="${CASE_DIR}/vhost/panel.example.com.conf"
contains "$ROOT_HTTPS_CONF" '    location / {'
contains "$ROOT_HTTPS_CONF" 'proxy_pass http://127.0.0.1:2053/;'
contains "$ROOT_HTTPS_CONF" 'listen 443 ssl;'

setup_case nested-path
run_case no /panel
NESTED_CONF="${CASE_DIR}/vhost/panel.example.com.conf"
contains "$NESTED_CONF" '    location /panel/ {'
contains "$NESTED_CONF" 'proxy_pass http://127.0.0.1:2053/panel/;'

setup_case occupied-site
OCCUPIED_CONF="${CASE_DIR}/vhost/panel.example.com.conf"
printf 'existing Baota site configuration\n' > "$OCCUPIED_CONF"
cp "$OCCUPIED_CONF" "${CASE_DIR}/expected.conf"
if run_case no /; then
    fail 'existing Baota site configuration was overwritten instead of rejected'
fi
cmp -s "$OCCUPIED_CONF" "${CASE_DIR}/expected.conf" || fail 'existing Baota site configuration changed'
[[ ! -s "${CASE_DIR}/nginx.log" ]] || fail 'Nginx ran after an existing site was rejected'
contains "${CASE_DIR}/output.log" '已存在'

setup_case invalid-config
if run_case no / 1; then
    fail 'invalid generated Nginx configuration was accepted'
fi
INVALID_CONF="${CASE_DIR}/vhost/panel.example.com.conf"
[[ ! -e "$INVALID_CONF" ]] || fail 'generated configuration remained active after syntax validation failed'
if grep -Fq 'reload' "${CASE_DIR}/nginx.log"; then
    fail 'Nginx reloaded after syntax validation failed'
fi
contains "${CASE_DIR}/output.log" '已删除生成的配置'

setup_case failed-reload
if run_case no / 0 1; then
    fail 'failed Nginx reload was accepted'
fi
RELOAD_CONF="${CASE_DIR}/vhost/panel.example.com.conf"
[[ ! -e "$RELOAD_CONF" ]] || fail 'generated configuration remained active after reload failed'
[[ "$(grep -Fc 'reload' "${CASE_DIR}/nginx.log")" == 2 ]] || fail 'cleanup did not reload the original configuration after removing the failed one'
contains "${CASE_DIR}/output.log" '并重新加载原有 Nginx 配置'

for invalid_domain in '../outside' 'bad/name' '-invalid.example' 'invalid..example' 'invalid-.example' 'invalid.example-'; do
    setup_case "invalid-domain-${RANDOM}"
    if run_case no / 0 0 "$invalid_domain"; then
        fail "invalid domain was accepted: ${invalid_domain}"
    fi
    [[ ! -e "${CASE_DIR}/vhost/panel.example.com.conf" ]] || fail "invalid domain wrote a config: ${invalid_domain}"
done

for invalid_base in '/../../outside' '/panel/../admin' '/panel?x=1' '/panel#section' '/panel;bad'; do
    setup_case "invalid-base-${RANDOM}"
    if run_case no "$invalid_base"; then
        fail "invalid base path was accepted: ${invalid_base}"
    fi
    [[ ! -e "${CASE_DIR}/vhost/panel.example.com.conf" ]] || fail "invalid base path wrote a config: ${invalid_base}"
done

for invalid_port in 0 65536 abc 12x; do
    setup_case "invalid-port-${RANDOM}"
    if run_case no / 0 0 panel.example.com "$invalid_port"; then
        fail "invalid port was accepted: ${invalid_port}"
    fi
    [[ ! -e "${CASE_DIR}/vhost/panel.example.com.conf" ]] || fail "invalid port wrote a config: ${invalid_port}"
done

printf 'PASS: Baota reverse-proxy path and safe-install regressions\n'
