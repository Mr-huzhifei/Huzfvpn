#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd -P)
TEMP=$(mktemp -d)
trap 'rm -rf -- "$TEMP"' EXIT
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

make_case() {
    local name="$1" distro="$2"
    CASE="$TEMP/$name"
    mkdir -p "$CASE/bin" "$CASE/root" "$CASE/etc" "$CASE/zoneinfo/Asia"
    : > "$CASE/zoneinfo/Asia/Shanghai"
    printf 'ID=%s\n' "$distro" > "$CASE/os-release"
    cat > "$CASE/bin/id" <<'MOCK'
#!/bin/sh
printf '%s\n' "${MOCK_UID:-0}"
MOCK
    cat > "$CASE/bin/apt-get" <<'MOCK'
#!/bin/sh
printf 'apt-get %s\n' "$*" >> "$PACKAGE_LOG"
MOCK
    cat > "$CASE/bin/apk" <<'MOCK'
#!/bin/sh
printf 'apk %s\n' "$*" >> "$PACKAGE_LOG"
MOCK
    cat > "$CASE/bin/curl" <<'MOCK'
#!/bin/sh
exit 99
MOCK
    cat > "$CASE/bin/openssl" <<'MOCK'
#!/bin/sh
exit 0
MOCK
    cat > "$CASE/bin/ss" <<'MOCK'
#!/bin/sh
if [ "${PORT_443_BUSY:-0}" = 1 ]; then
    printf 'State Recv-Q Send-Q Local Address:Port Peer Address:Port\nLISTEN 0 128 0.0.0.0:443 0.0.0.0:*\n'
fi
exit 0
MOCK
    REAL_BASH=$(command -v bash)
    cat > "$CASE/bin/bash" <<EOF
#!/bin/sh
exec "$REAL_BASH" "\$@"
EOF
    chmod +x "$CASE/bin"/*
    : > "$CASE/package.log"
    : > "$CASE/installer.log"
    export CASE PACKAGE_LOG="$CASE/package.log" INSTALL_LOG="$CASE/installer.log"
}

run_native() {
    PATH="$CASE/bin:/usr/bin:/bin" \
    NATIVE_OS_RELEASE_FILE="$CASE/os-release" NATIVE_ROOT_HOME="$CASE/root" \
    NATIVE_ETC_DIR="$CASE/etc" NATIVE_ZONEINFO_DIR="$CASE/zoneinfo" \
    NATIVE_INSTALLER_OVERRIDE="$CASE/install.sh" NATIVE_SKIP_PACKAGE_BOOTSTRAP=1 \
    HUZF_SSL_PUBLIC_PORT="${HUZF_SSL_PUBLIC_PORT:-}" \
    sh "$ROOT/install-native.sh" "$@" > "$CASE/output.log" 2>&1
}

for distro in debian alpine; do
    make_case "$distro" "$distro"
    printf '# existing root profile content\n' > "$CASE/root/.profile"
    printf '# existing shell rc content\n' > "$CASE/root/.ashrc"
    printf '# existing bash content\n' > "$CASE/root/.bashrc"
    cat > "$CASE/install.sh" <<'MOCK'
#!/bin/sh
printf 'delegate native=%s public=%s args=%s\n' "${HUZF_NATIVE_SELF_SIGNED:-}" "${HUZF_SSL_PUBLIC_PORT:-}" "$*" >> "$INSTALL_LOG"
MOCK
    chmod +x "$CASE/install.sh"
    HUZF_SSL_PUBLIC_PORT=24853 run_native stable-tag
    case "$(uname -s)" in
        MINGW*|MSYS*|CYGWIN*) ;;
        *)
            [[ -L "$CASE/etc/localtime" ]] || fail "$distro: /etc/localtime is not a symlink"
            [[ "$(readlink "$CASE/etc/localtime")" == "$CASE/zoneinfo/Asia/Shanghai" ]] || fail "$distro: system timezone does not resolve to Asia/Shanghai"
            ;;
    esac
    [[ "$(<"$CASE/etc/timezone")" == Asia/Shanghai ]] || fail "$distro: /etc/timezone is not set"
    case "$distro" in
        alpine)
            grep -Fq '# existing root profile content' "$CASE/root/.profile" || fail "$distro: pre-existing profile content was lost"
            grep -Fq '# existing shell rc content' "$CASE/root/.ashrc" || fail "$distro: pre-existing ashrc content was lost"
            grep -Fq 'PS1=' "$CASE/root/.ashrc" || fail "$distro: root ash prompt was not installed"
            grep -Fq '\t' "$CASE/root/.ashrc" || fail "$distro: ash prompt is missing the time token"
            grep -Fq '@hzf' "$CASE/root/.ashrc" || fail "$distro: ash prompt is missing the @hzf marker"
            grep -Fq '\e[1;35m\]' "$CASE/root/.ashrc" || fail "$distro: ash prompt is missing the username color"
            grep -Fq "ENV=\"$CASE/root/.ashrc\"" "$CASE/root/.profile" || fail "$distro: ash ENV was not configured"
            grep -Fq '. "$ENV"' "$CASE/root/.profile" || fail "$distro: ash profile does not apply prompt in the current session"
            [[ -f "$CASE/root/.ashrc.huzf-native.bak" ]] || fail "$distro: existing ashrc was not backed up"
            [[ -f "$CASE/root/.profile.huzf-native.bak" ]] || fail "$distro: existing profile was not backed up"
            ;;
        debian)
            grep -Fq '# existing bash content' "$CASE/root/.bashrc" || fail "$distro: pre-existing bashrc content was lost"
            grep -Fq 'PS1=' "$CASE/root/.bashrc" || fail "$distro: root Bash prompt was not installed"
            grep -Fq '\t' "$CASE/root/.bashrc" || fail "$distro: Bash prompt is missing the time token"
            grep -Fq '@hzf' "$CASE/root/.bashrc" || fail "$distro: Bash prompt is missing the @hzf marker"
            grep -Fq '\e[1;35m\]' "$CASE/root/.bashrc" || fail "$distro: Bash prompt is missing the username color"
            grep -Fq "$CASE/root/.bashrc" "$CASE/root/.profile" || fail "$distro: Bash login profile does not load bashrc"
            [[ -f "$CASE/root/.bashrc.huzf-native.bak" ]] || fail "$distro: existing bashrc was not backed up"
            [[ -f "$CASE/root/.profile.huzf-native.bak" ]] || fail "$distro: existing profile was not backed up"
            ;;
    esac
    grep -Fq 'delegate native=1 public=24853' "$INSTALL_LOG" || fail "$distro: native TLS mode or public port was not passed through"
    printf 'PASS: %s timezone, root prompt and install handoff\n' "$distro"

    HUZF_SSL_PUBLIC_PORT=24853 run_native second-run
    case "$distro" in
        alpine)
            [[ $(grep -c '>>> Huzf native installer prompt >>>' "$CASE/root/.ashrc") == 1 ]] || fail "$distro: ashrc prompt block duplicated"
            [[ $(grep -c '>>> Huzf native installer prompt >>>' "$CASE/root/.profile") == 1 ]] || fail "$distro: profile block duplicated"
            ;;
        debian)
            [[ $(grep -c '>>> Huzf native installer prompt >>>' "$CASE/root/.bashrc") == 1 ]] || fail "$distro: bashrc prompt block duplicated"
            ;;
    esac
    printf 'PASS: %s startup configuration is idempotent\n' "$distro"
done

make_case unsupported fedora
if run_native >/dev/null 2>&1; then fail 'unsupported OS was accepted'; fi
[[ ! -L "$CASE/etc/localtime" ]] || fail 'unsupported OS changed timezone'
printf 'PASS: unsupported operating systems are rejected before configuration\n'

make_case no-public-port debian
if ( unset HUZF_SSL_PUBLIC_PORT; run_native ) > "$CASE/output.log" 2>&1; then fail 'unattended run guessed the public HTTPS port'; fi
grep -q 'HUZF_SSL_PUBLIC_PORT' "$CASE/output.log" || fail 'missing public port failure was not explained'
[[ ! -e "$CASE/etc/localtime" ]] || fail 'missing public port changed system timezone'
printf 'PASS: unattended run requires an explicit public port before changing timezone\n'

make_case port-busy alpine
if ( PATH="$CASE/bin:/usr/bin:/bin" PORT_443_BUSY=1 NATIVE_OS_RELEASE_FILE="$CASE/os-release" NATIVE_ROOT_HOME="$CASE/root" NATIVE_ETC_DIR="$CASE/etc" NATIVE_ZONEINFO_DIR="$CASE/zoneinfo" NATIVE_INSTALLER_OVERRIDE="$CASE/install.sh" NATIVE_SKIP_PACKAGE_BOOTSTRAP=1 HUZF_SSL_PUBLIC_PORT=24853 sh "$ROOT/install-native.sh" ) > "$CASE/output.log" 2>&1; then fail 'local port 443 collision was accepted'; fi
grep -q '443 is already occupied' "$CASE/output.log" || fail 'port conflict diagnostic was not clear'
[[ ! -e "$CASE/etc/localtime" ]] || fail 'port conflict changed timezone before rejecting installation'
printf 'PASS: local 443 is checked before timezone or shell configuration changes\n'

make_case non-root alpine
if ( PATH="$CASE/bin:/usr/bin:/bin" MOCK_UID=1000 NATIVE_OS_RELEASE_FILE="$CASE/os-release" NATIVE_ROOT_HOME="$CASE/root" NATIVE_ETC_DIR="$CASE/etc" NATIVE_ZONEINFO_DIR="$CASE/zoneinfo" NATIVE_INSTALLER_OVERRIDE="$CASE/install.sh" sh "$ROOT/install-native.sh" ) > "$CASE/output.log" 2>&1; then fail 'non-root execution was accepted'; fi
[[ ! -e "$CASE/etc/localtime" ]] || fail 'non-root execution changed timezone'
printf 'PASS: non-root execution is rejected before configuration\n'
