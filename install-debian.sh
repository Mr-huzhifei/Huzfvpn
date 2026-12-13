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

public_port=${HUZF_SSL_PUBLIC_PORT:-443}
case "$public_port" in
    ''|*[!0-9]*) fail 'Public HTTPS port must be a decimal integer.' ;;
esac
# Strip leading zeroes before range validation without relying on octal arithmetic.
public_port=$(printf '%s' "$public_port" | sed 's/^0*//')
[ -n "$public_port" ] || fail 'Public HTTPS port must be between 443 and 65535.'
[ "${#public_port}" -le 5 ] || fail 'Public HTTPS port must be between 443 and 65535.'
[ "$public_port" -ge 443 ] 2>/dev/null && [ "$public_port" -le 65535 ] 2>/dev/null || fail 'Public HTTPS port must be between 443 and 65535.'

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
