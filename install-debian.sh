#!/bin/sh
set -eu

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || fail 'Run this installer as root.'
[ -r /etc/os-release ] || fail 'Cannot identify the operating system.'
# shellcheck disable=SC1091
. /etc/os-release
case "${ID:-}" in
    debian) ;;
    *) fail "This entry point supports Debian only (detected ${ID:-unknown})." ;;
esac

if ! command -v bash >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1 || \
    ! command -v openssl >/dev/null 2>&1 || \
    { ! command -v ss >/dev/null 2>&1 && ! command -v netstat >/dev/null 2>&1 && ! command -v lsof >/dev/null 2>&1; }; then
    apt-get update || fail 'Could not refresh Debian package indexes.'
    DEBIAN_FRONTEND=noninteractive apt-get install -y bash curl openssl iproute2 ca-certificates || \
        fail 'Could not bootstrap Bash, curl, OpenSSL, and port inspection tools.'
fi

install_root=${HUZF_MAIN_FOLDER:-${XUI_MAIN_FOLDER:-/usr/local/huzf}}
if [ -e "$install_root" ] || [ -e /usr/local/x-ui ] || [ -e /usr/local/huzf ]; then
    fail 'This entry point is for fresh installs only; an existing Huzf/x-ui installation path was found.'
fi
if ! command -v ss >/dev/null 2>&1 && ! command -v netstat >/dev/null 2>&1 && ! command -v lsof >/dev/null 2>&1; then
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y iproute2 || fail 'Could not install iproute2 to check whether local port 443 is available.'
fi
port_in_use=0
if command -v ss >/dev/null 2>&1; then
    ss -ltn 2>/dev/null | awk '$4 ~ /:443$/ { found=1 } END { exit !found }' && port_in_use=1
elif command -v netstat >/dev/null 2>&1; then
    netstat -lnt 2>/dev/null | awk '$4 ~ /:443$/ { found=1 } END { exit !found }' && port_in_use=1
else
    lsof -nP -iTCP:443 -sTCP:LISTEN >/dev/null 2>&1 && port_in_use=1
fi
[ "$port_in_use" -eq 0 ] || fail 'Local TCP port 443 is already occupied.'

public_port=${HUZF_SSL_PUBLIC_PORT:-}
if [ -z "$public_port" ]; then
    [ -t 0 ] || fail 'Set HUZF_SSL_PUBLIC_PORT to your public high port when running without a terminal.'
    printf 'Public HTTPS port forwarded to local 443 (1024-65535): ' >&2
    IFS= read -r public_port || fail 'Could not read public HTTPS port.'
fi
case "$public_port" in
    ''|*[!0-9]*) fail 'Public HTTPS port must be a decimal integer.' ;;
esac
# Strip leading zeroes before range validation without relying on octal arithmetic.
public_port=$(printf '%s' "$public_port" | sed 's/^0*//')
[ -n "$public_port" ] || fail 'Public HTTPS port must be between 1024 and 65535.'
[ "${#public_port}" -le 5 ] || fail 'Public HTTPS port must be between 1024 and 65535.'
[ "$public_port" -ge 1024 ] 2>/dev/null && [ "$public_port" -le 65535 ] 2>/dev/null || fail 'Public HTTPS port must be between 1024 and 65535.'
[ "$public_port" -ne 443 ] || fail 'Use a public high port; the local panel listener is fixed at 443.'

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
if [ -f "$script_dir/install.sh" ]; then
    installer=$script_dir/install.sh
else
    installer_tmp=$(mktemp)
    trap 'rm -f "$installer_tmp"' EXIT HUP INT TERM
    curl -fLsS https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh -o "$installer_tmp" || fail 'Could not download install.sh.'
    installer=$installer_tmp
fi

status=0
HUZF_SSL_PUBLIC_PORT=$public_port XUI_SSL_PUBLIC_PORT=$public_port \
HUZF_NATIVE_SELF_SIGNED=1 XUI_NATIVE_SELF_SIGNED=1 \
    bash "$installer" || status=$?
[ -z "${installer_tmp:-}" ] || rm -f "$installer_tmp"
exit "$status"
