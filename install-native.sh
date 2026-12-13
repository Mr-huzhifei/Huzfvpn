#!/bin/sh
set -eu

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

uid=${NATIVE_INSTALL_UID:-$(id -u)}
[ "$uid" -eq 0 ] || fail 'Run this installer as root.'

os_release_file=${NATIVE_OS_RELEASE_FILE:-/etc/os-release}
[ -r "$os_release_file" ] || fail 'Cannot identify the operating system.'
# shellcheck disable=SC1090
. "$os_release_file"
os_id=${ID:-}
case "$os_id" in
    debian|alpine) ;;
    *) fail "This entry point supports Debian or Alpine only (detected ${os_id:-unknown})." ;;
esac

root_home=${NATIVE_ROOT_HOME:-/root}
etc_dir=${NATIVE_ETC_DIR:-/etc}
zoneinfo_dir=${NATIVE_ZONEINFO_DIR:-/usr/share/zoneinfo}
installer_override=${NATIVE_INSTALLER_OVERRIDE:-}
install_root=${NATIVE_INSTALL_ROOT:-${HUZF_MAIN_FOLDER:-${XUI_MAIN_FOLDER:-/usr/local/huzf}}}

if [ "${NATIVE_SKIP_EXISTING_CHECK:-0}" != 1 ] && { [ -e "$install_root" ] || [ -e /usr/local/x-ui ] || [ -e /usr/local/huzf ]; }; then
    fail 'This native entry point is for fresh installations only; an existing Huzf/x-ui installation path was found.'
fi

public_port=${HUZF_SSL_PUBLIC_PORT:-}
if [ -z "$public_port" ]; then
    [ -t 0 ] || fail 'Set HUZF_SSL_PUBLIC_PORT to your public high port when running without a terminal.'
    printf 'Public HTTPS port forwarded to local 443 (1024-65535): ' >&2
    IFS= read -r public_port || fail 'Could not read public HTTPS port.'
fi
case "$public_port" in
    ''|*[!0-9]*) fail 'Public HTTPS port must be a decimal integer.' ;;
esac
public_port=$(printf '%s' "$public_port" | sed 's/^0*//')
[ -n "$public_port" ] || fail 'Public HTTPS port must be between 1024 and 65535.'
[ "${#public_port}" -le 5 ] || fail 'Public HTTPS port must be between 1024 and 65535.'
[ "$public_port" -ge 1024 ] 2>/dev/null && [ "$public_port" -le 65535 ] 2>/dev/null || fail 'Public HTTPS port must be between 1024 and 65535.'
[ "$public_port" -ne 443 ] || fail 'Use a public high port; the local panel listener is fixed at 443.'

install_packages() {
    [ "${NATIVE_SKIP_PACKAGE_BOOTSTRAP:-0}" = 1 ] && return 0
    case "$os_id" in
        debian)
            apt-get update || fail 'Could not refresh Debian package indexes.'
            DEBIAN_FRONTEND=noninteractive apt-get install -y bash curl openssl iproute2 ca-certificates tzdata ||
                fail 'Could not bootstrap Debian dependencies.'
            ;;
        alpine)
            apk add --no-cache bash curl openssl iproute2 ca-certificates tzdata ||
                fail 'Could not bootstrap Alpine dependencies.'
            ;;
    esac
}

install_packages
command -v bash >/dev/null 2>&1 || fail 'Bash is required.'
command -v curl >/dev/null 2>&1 || fail 'curl is required.'
command -v openssl >/dev/null 2>&1 || fail 'OpenSSL is required.'
if command -v ss >/dev/null 2>&1; then
    ss -ltn 2>/dev/null | awk '$4 ~ /:443$/ { found=1 } END { exit !found }' && fail 'Local TCP port 443 is already occupied.'
elif command -v netstat >/dev/null 2>&1; then
    netstat -lnt 2>/dev/null | awk '$4 ~ /:443$/ { found=1 } END { exit !found }' && fail 'Local TCP port 443 is already occupied.'
else
    lsof -nP -iTCP:443 -sTCP:LISTEN >/dev/null 2>&1 && fail 'Local TCP port 443 is already occupied.'
fi

zoneinfo="$zoneinfo_dir/Asia/Shanghai"
[ -f "$zoneinfo" ] || fail "Timezone data is missing: $zoneinfo"
mkdir -p "$etc_dir" || fail 'Could not prepare the system configuration directory.'
localtime="$etc_dir/localtime"
localtime_tmp="$etc_dir/.localtime.huzf.$$"
rm -f -- "$localtime_tmp"
ln -s "$zoneinfo" "$localtime_tmp" || fail "Could not create timezone link $localtime_tmp"
mv -f -- "$localtime_tmp" "$localtime" || { rm -f -- "$localtime_tmp"; fail "Could not install timezone link $localtime"; }
timezone_tmp="$etc_dir/.timezone.huzf.$$"
printf 'Asia/Shanghai\n' > "$timezone_tmp" || fail 'Could not write system timezone.'
chmod 644 "$timezone_tmp" || fail 'Could not set system timezone file permissions.'
mv -f -- "$timezone_tmp" "$etc_dir/timezone" || { rm -f -- "$timezone_tmp"; fail 'Could not install system timezone.'; }

managed_begin='# >>> Huzf native installer prompt >>>'
managed_end='# <<< Huzf native installer prompt <<<'
ash_prompt='PS1="\[\e[1;36m\]\t\[\e[0m\] \[\e[1;35m\]\u\[\e[1;34m\]@hzf\[\e[0m\]:\[\e[1;37m\]\w\[\e[0m\]\$ "'
bash_prompt="$ash_prompt"

update_startup_file() {
    file="$1"
    block="$2"
    mkdir -p "$(dirname "$file")" || fail "Could not prepare $(dirname "$file")"
    if [ -e "$file" ] && [ ! -f "$file" ]; then
        fail "Shell startup path is not a regular file: $file"
    fi
    if [ -f "$file" ] && ! grep -Fq "$managed_begin" "$file"; then
        backup="$file.huzf-native.bak"
        if [ -e "$backup" ] || [ -L "$backup" ]; then
            backup="$file.huzf-native.bak.$(date +%Y%m%d%H%M%S).$$"
        fi
        cp -p -- "$file" "$backup" || fail "Could not back up $file"
    fi
    temp=$(mktemp "${file}.huzf-native.XXXXXX") || fail "Could not create a temporary file for $file"
    if [ -f "$file" ]; then
        awk -v begin="$managed_begin" -v end="$managed_end" '
            $0 == begin { skip=1; next }
            $0 == end { skip=0; next }
            !skip { print }
        ' "$file" > "$temp" || { rm -f "$temp"; fail "Could not read $file"; }
    fi
    {
        printf '\n%s\n' "$managed_begin"
        printf '%s\n' "$block"
        printf '%s\n' "$managed_end"
    } >> "$temp"
    chmod 600 "$temp" || { rm -f "$temp"; fail "Could not protect $temp"; }
    mv -f -- "$temp" "$file" || { rm -f "$temp"; fail "Could not update $file"; }
}

mkdir -p "$root_home" || fail 'Could not prepare root home.'
case "$os_id" in
    alpine)
        ashrc="$root_home/.ashrc"
        profile="$root_home/.profile"
        update_startup_file "$ashrc" "$ash_prompt"
        update_startup_file "$profile" "export ENV=\"${root_home}/.ashrc\"; . \"\$ENV\""
        ;;
    debian)
        bashrc="$root_home/.bashrc"
        profile="$root_home/.profile"
        update_startup_file "$bashrc" "$bash_prompt"
        update_startup_file "$profile" "if [ -n \"\${BASH_VERSION:-}\" ] && [ -f \"${root_home}/.bashrc\" ]; then . \"${root_home}/.bashrc\"; fi"
        ;;
esac

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
installer=${installer_override:-$script_dir/install.sh}
installer_tmp=''
if [ ! -f "$installer" ]; then
    installer_tmp=$(mktemp)
    trap 'rm -f "$installer_tmp"' EXIT HUP INT TERM
    curl -fLsS https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh -o "$installer_tmp" || fail 'Could not download install.sh.'
    installer=$installer_tmp
fi

status=0
HUZF_SSL_PUBLIC_PORT=$public_port XUI_SSL_PUBLIC_PORT=$public_port \
HUZF_NATIVE_SELF_SIGNED=1 XUI_NATIVE_SELF_SIGNED=1 \
    bash "$installer" || status=$?
[ -z "$installer_tmp" ] || rm -f "$installer_tmp"
exit "$status"
