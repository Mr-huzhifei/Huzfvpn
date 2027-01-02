#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
INSTALLER="${ROOT}/install-docker-baota.sh"
COMPOSE_FIXTURE="${ROOT}/docker-compose.baota.yml"
export COMPOSE_FIXTURE
BASH_BIN="$(command -v bash)"
SYSTEM_PATH="$PATH"
TEMP="$(mktemp -d)"
trap 'rm -rf -- "$TEMP"' EXIT

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
contains() { grep -Fq -- "$2" "$1" || fail "${1} does not contain: ${2}"; }
not_contains() { if grep -Fq -- "$2" "$1"; then fail "${1} unexpectedly contains: ${2}"; fi; }

setup_case() {
    CASE_DIR="${TEMP}/$1"
    MOCK_BIN="${CASE_DIR}/bin"
    mkdir -p "${CASE_DIR}/work" "$MOCK_BIN"
    cat > "${MOCK_BIN}/docker" <<EOF
#!${BASH_BIN}
set -eu
printf '%s\\n' "\$*" >> "\$DOCKER_LOG"
if [[ "\$1" == inspect ]]; then
    if [[ "\${CONTAINER_COLLISION:-0}" == 1 ]]; then
        printf '%s\\n' '/another/compose.yml'
        exit 0
    fi
    exit 1
fi
if [[ "\$1" == info ]]; then
    [[ "\${DAEMON_FAIL:-0}" == 0 ]]
    exit
fi
[[ "\$1" == compose ]] || exit 2
shift
if [[ "\${1:-}" == version ]]; then
    [[ "\${COMPOSE_MISSING:-0}" == 0 ]]
    exit
fi
compose_file=''
while ((\$#)); do
    case "\$1" in
        -f) compose_file="\$2"; shift 2 ;;
        config|pull|up) action="\$1"; shift; break ;;
        *) shift ;;
    esac
done
case "\${action:-}" in
    config)
        [[ -f "\$compose_file" ]] || exit 3
        [[ "\${CONFIG_FAIL:-0}" == 0 ]] || exit 1
        grep -Fqx '    network_mode: host' "\$compose_file" || exit 4
        grep -Fq 'HUZF_WEB_LISTEN: "127.0.0.1"' "\$compose_file" || exit 4
        grep -Fq 'HUZF_SUB_LISTEN: "127.0.0.1"' "\$compose_file" || exit 4
        grep -Fq './db:/etc/huzf' "\$compose_file" || exit 4
        grep -Fq './cert:/root/cert' "\$compose_file" || exit 4
        grep -Fq './acme:/root/.acme.sh' "\$compose_file" || exit 4
        ! grep -Fq '    ports:' "\$compose_file" || exit 4
        [[ "\${UNSAFE_COMPOSE:-0}" == 0 ]] || exit 0
        ;;
    pull)
        grep -Eq '^    image: ghcr\.io/mr-huzhifei/huzfvpn:' "\$compose_file" || exit 5
        [[ "\${PULL_FAIL:-0}" == 0 ]]
        ;;
    up) [[ "\${UP_FAIL:-0}" == 0 ]] ;;
    *) exit 2 ;;
esac
EOF
    cat > "${MOCK_BIN}/curl" <<EOF
#!${BASH_BIN}
set -eu
printf '%s\\n' "\$*" >> "\$CURL_LOG"
[[ "\${CURL_FAIL:-0}" == 0 ]] || exit 22
url=''
while ((\$#)); do
    case "\$1" in
        http://*) url="\$1"; shift ;;
        *) shift ;;
    esac
done
[[ "\$url" == 'http://127.0.0.1:2053/' && "\${READY_FAIL:-0}" == 0 ]]
EOF
    cat > "${MOCK_BIN}/nginx" <<EOF
#!${BASH_BIN}
printf '%s\\n' "\$*" >> "\$NGINX_LOG"
exit 97
EOF
    cat > "${MOCK_BIN}/bt" <<EOF
#!${BASH_BIN}
printf '%s\\n' "\$*" >> "\$BAOTA_LOG"
exit 97
EOF
    cat > "${MOCK_BIN}/sleep" <<EOF
#!${BASH_BIN}
exit 0
EOF
    chmod +x "${MOCK_BIN}/docker" "${MOCK_BIN}/curl" "${MOCK_BIN}/nginx" "${MOCK_BIN}/bt" "${MOCK_BIN}/sleep"
    : > "${CASE_DIR}/docker.log"
    : > "${CASE_DIR}/curl.log"
    : > "${CASE_DIR}/nginx.log"
    : > "${CASE_DIR}/baota.log"
}

run_case() {
    local path="$1"
    shift
    (
        cd -- "${CASE_DIR}/work"
        export PATH="$path" DOCKER_LOG="${CASE_DIR}/docker.log" HUZF_PANEL_UPDATE=off
        export CURL_LOG="${CASE_DIR}/curl.log" NGINX_LOG="${CASE_DIR}/nginx.log"
        export BAOTA_LOG="${CASE_DIR}/baota.log"
        for override in "$@"; do
            # shellcheck disable=SC2163
            export "$override"
        done
        "${BASH_BIN}" "${INSTALLER}"
    ) > "${CASE_DIR}/output.log" 2>&1 || {
        cat "${CASE_DIR}/output.log" >&2
        return 1
    }
}

expect_failure() {
    local label="$1"
    shift
    if run_case "$@"; then fail "${label} unexpectedly succeeded"; fi
}

setup_case success
run_case "${MOCK_BIN}:${SYSTEM_PATH}"
DEPLOY_DIR="${CASE_DIR}/work/huzf-baota"
[[ -f "${DEPLOY_DIR}/docker-compose.baota.yml" ]] || fail 'Compose file was not installed'
for expected in 'image: ghcr.io/mr-huzhifei/huzfvpn:latest' 'container_name: huzf-baota' 'network_mode: host' 'TZ: "Asia/Shanghai"' 'HUZF_USERNAME: "huzf"' 'HUZF_PASSWORD: "huzf"' 'HUZF_WEB_LISTEN: "127.0.0.1"' 'HUZF_SUB_LISTEN: "127.0.0.1"' './db:/etc/huzf' './cert:/root/cert' './acme:/root/.acme.sh'; do
    contains "${DEPLOY_DIR}/docker-compose.baota.yml" "$expected"
done
not_contains "${DEPLOY_DIR}/docker-compose.baota.yml" '    ports:'
not_contains "${DEPLOY_DIR}/docker-compose.baota.yml" '39000'
for path in db cert acme; do [[ -d "${DEPLOY_DIR}/${path}" ]] || fail "persistent directory was not created: ${path}"; done
contains "${CASE_DIR}/docker.log" 'compose -f'
contains "${CASE_DIR}/docker.log" 'pull'
contains "${CASE_DIR}/docker.log" 'up -d --no-build'
contains "${CASE_DIR}/output.log" 'http://127.0.0.1:2053'
contains "${CASE_DIR}/output.log" 'Default panel login: huzf / huzf'
contains "${CASE_DIR}/output.log" 'http://127.0.0.1:2096'
contains "${CASE_DIR}/output.log" 'location / {'
contains "${CASE_DIR}/output.log" 'proxy_pass http://127.0.0.1:2053;'
contains "${CASE_DIR}/output.log" 'proxy_pass http://127.0.0.1:2096;'
contains "${CASE_DIR}/output.log" 'Trusted Proxy CIDRs'
contains "${CASE_DIR}/output.log" '127.0.0.1/32,::1/128'
contains "${CASE_DIR}/output.log" 'Network mode: host. Every TCP/UDP inbound port created in Huzf is exposed directly on this host.'
[[ ! -s "${CASE_DIR}/nginx.log" && ! -s "${CASE_DIR}/baota.log" ]] || fail 'installer invoked Baota Nginx or panel commands'
not_contains "${CASE_DIR}/docker.log" '/www/server'
not_contains "${CASE_DIR}/curl.log" '/www/server'
printf 'PASS: deployment uses host networking, keeps panel listeners on loopback, and prints Baota proxy guidance\n'

setup_case missing-docker
expect_failure 'missing Docker CLI' ''
contains "${CASE_DIR}/output.log" 'Docker CLI is required'
[[ ! -e "${CASE_DIR}/work/huzf-baota" ]] || fail 'missing Docker CLI created deployment files'
printf 'PASS: missing Docker CLI is rejected before filesystem changes\n'

setup_case missing-curl
mkdir -p "${CASE_DIR}/bin-no-curl"
cp "${MOCK_BIN}/docker" "${CASE_DIR}/bin-no-curl/docker"
expect_failure 'missing curl' "${CASE_DIR}/bin-no-curl"
contains "${CASE_DIR}/output.log" 'curl is required for panel readiness checks'
[[ ! -e "${CASE_DIR}/work/huzf-baota" ]] || fail 'missing curl created deployment files'
printf 'PASS: missing curl is rejected before filesystem changes\n'

setup_case missing-compose
expect_failure 'missing Compose plugin' "${MOCK_BIN}:${SYSTEM_PATH}" COMPOSE_MISSING=1
contains "${CASE_DIR}/output.log" 'Docker Compose plugin is required'
[[ ! -e "${CASE_DIR}/work/huzf-baota" ]] || fail 'missing Compose plugin created deployment files'
printf 'PASS: missing Docker Compose plugin is rejected before filesystem changes\n'

setup_case unavailable-daemon
expect_failure 'unavailable Docker daemon' "${MOCK_BIN}:${SYSTEM_PATH}" DAEMON_FAIL=1
contains "${CASE_DIR}/output.log" 'Docker daemon is unavailable'
[[ ! -e "${CASE_DIR}/work/huzf-baota" ]] || fail 'unavailable daemon created deployment files'
printf 'PASS: unavailable Docker daemon is rejected before filesystem changes\n'

setup_case not-ready
expect_failure 'panel readiness timeout' "${MOCK_BIN}:${SYSTEM_PATH}" READY_FAIL=1
contains "${CASE_DIR}/output.log" 'Container did not become reachable'
contains "${CASE_DIR}/docker.log" ' up -d'
not_contains "${CASE_DIR}/docker.log" ' down'
printf 'PASS: panel readiness timeout reports failure without removing the running container\n'

setup_case invalid-config
expect_failure 'invalid Compose configuration' "${MOCK_BIN}:${SYSTEM_PATH}" CONFIG_FAIL=1
contains "${CASE_DIR}/output.log" 'Docker Compose configuration validation failed'
[[ ! -e "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml" ]] || fail 'invalid Compose file was installed'
not_contains "${CASE_DIR}/docker.log" ' pull'
not_contains "${CASE_DIR}/docker.log" ' up -d'
printf 'PASS: Compose validation failure prevents pull and startup\n'

setup_case compose-rejects-privileged
mkdir -p "${CASE_DIR}/work/huzf-baota"
cp "$COMPOSE_FIXTURE" "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
printf '    privileged: true\n' >> "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
expect_failure 'privileged Compose override' "${MOCK_BIN}:${SYSTEM_PATH}"
contains "${CASE_DIR}/output.log" 'only reviewed container settings are accepted'
not_contains "${CASE_DIR}/docker.log" ' config'
printf 'PASS: privileged Compose overrides are rejected before Docker\n'

setup_case compose-rejects-volume
mkdir -p "${CASE_DIR}/work/huzf-baota"
cp "$COMPOSE_FIXTURE" "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
printf '      - /:/host\n' >> "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
expect_failure 'host volume Compose override' "${MOCK_BIN}:${SYSTEM_PATH}"
contains "${CASE_DIR}/output.log" 'only reviewed container settings are accepted'
not_contains "${CASE_DIR}/docker.log" ' config'
printf 'PASS: unapproved host mounts are rejected before Docker\n'

for action in pull up; do
    setup_case "${action}-failure"
    mkdir -p "${CASE_DIR}/work/huzf-baota/db" "${CASE_DIR}/work/huzf-baota/cert" "${CASE_DIR}/work/huzf-baota/acme"
    for path in db cert acme; do printf 'original\n' > "${CASE_DIR}/work/huzf-baota/${path}/state"; done
    cp "$COMPOSE_FIXTURE" "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
    if [[ "$action" == pull ]]; then
        expect_failure 'image pull failure' "${MOCK_BIN}:${SYSTEM_PATH}" PULL_FAIL=1
        contains "${CASE_DIR}/output.log" 'Image pull failed'
        not_contains "${CASE_DIR}/docker.log" ' up -d'
    else
        expect_failure 'Compose up failure' "${MOCK_BIN}:${SYSTEM_PATH}" UP_FAIL=1
        contains "${CASE_DIR}/output.log" 'Compose up failed'
        contains "${CASE_DIR}/docker.log" ' pull'
        contains "${CASE_DIR}/docker.log" ' up -d'
    fi
    for path in db cert acme; do
        [[ "$(<"${CASE_DIR}/work/huzf-baota/${path}/state")" == original ]] || fail "${action} failure modified persistent data in ${path}"
    done
    not_contains "${CASE_DIR}/docker.log" ' down'
    not_contains "${CASE_DIR}/docker.log" ' rm'
    printf 'PASS: %s failure preserves data and never removes or downs containers\n' "$action"
done

setup_case existing-data
: > "${CASE_DIR}/curl.log"
mkdir -p "${CASE_DIR}/work/huzf-baota/db" "${CASE_DIR}/work/huzf-baota/cert" "${CASE_DIR}/work/huzf-baota/acme"
for path in db cert acme; do printf 'keep-%s\n' "$path" > "${CASE_DIR}/work/huzf-baota/${path}/state"; done
cp "$COMPOSE_FIXTURE" "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
printf '# existing local compose state\n' >> "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
cp "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml" "${CASE_DIR}/expected-compose.yml"
run_case "${MOCK_BIN}:${SYSTEM_PATH}"
cmp -s "${CASE_DIR}/expected-compose.yml" "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml" || fail 'existing Compose file was overwritten'
not_contains "${CASE_DIR}/curl.log" 'raw.githubusercontent.com/Mr-huzhifei/Huzfvpn'
for path in db cert acme; do
    [[ "$(<"${CASE_DIR}/work/huzf-baota/${path}/state")" == "keep-${path}" ]] || fail "existing data in ${path} changed"
done
printf 'PASS: existing Compose file and database, certificate, and ACME data are preserved\n'

setup_case old-image
mkdir -p "${CASE_DIR}/work/huzf-baota"
installed="${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
sed 's|/huzfvpn:latest|/huzfvpn-new:v2.0.0|' "$COMPOSE_FIXTURE" > "$installed"
cp "$installed" "${CASE_DIR}/original.yml"
expect_failure 'old image pull failure' "${MOCK_BIN}:${SYSTEM_PATH}" PULL_FAIL=1
cmp -s "${CASE_DIR}/original.yml" "$installed" || fail 'failed pull changed the existing Compose file'
not_contains "${CASE_DIR}/docker.log" ' up -d'
run_case "${MOCK_BIN}:${SYSTEM_PATH}"
sed 's|/huzfvpn:latest|/huzfvpn:v2.0.0|' "$COMPOSE_FIXTURE" > "${CASE_DIR}/expected.yml"
cmp -s "${CASE_DIR}/expected.yml" "$installed" || fail 'image migration changed the pinned tag or host settings'
cmp -s "${CASE_DIR}/original.yml" "$installed".bak.* || fail 'image migration did not preserve the original Compose file'
printf 'PASS: host image migration preserves the tag and settings, and commits only after a successful pull\n'

setup_case unsafe-compose
mkdir -p "${CASE_DIR}/work/huzf-baota/db" "${CASE_DIR}/work/huzf-baota/cert" "${CASE_DIR}/work/huzf-baota/acme"
cp "$COMPOSE_FIXTURE" "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
printf '    network_mode: bridge\n' >> "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
expect_failure 'unsafe Compose network mode' "${MOCK_BIN}:${SYSTEM_PATH}" UNSAFE_COMPOSE=1
contains "${CASE_DIR}/output.log" 'only reviewed container settings are accepted'
not_contains "${CASE_DIR}/docker.log" ' config'
printf 'PASS: unapproved Compose network settings are rejected before Compose\n'

setup_case legacy-upgrade
mkdir -p "${CASE_DIR}/work/huzf-baota/db" "${CASE_DIR}/work/huzf-baota/cert" "${CASE_DIR}/work/huzf-baota/acme"
cat > "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml" <<'LEGACY_COMPOSE'
services:
  huzf:
    image: ghcr.io/mr-huzhifei/huzfvpn:latest
    container_name: huzf-baota
    restart: unless-stopped
    cap_add:
      - NET_ADMIN
      - NET_RAW
    volumes:
      - ./db:/etc/huzf
      - ./cert:/root/cert
      - ./acme:/root/.acme.sh
    environment:
      XRAY_VMESS_AEAD_FORCED: "false"
      HUZF_ENABLE_FAIL2BAN: "false"
    tty: true
    ports:
      - "127.0.0.1:2053:2053/tcp"
      - "127.0.0.1:2096:2096/tcp"
      - "39000-39999:39000-39999/tcp"
      - "39000-39999:39000-39999/udp"
LEGACY_COMPOSE
cp "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml" "${CASE_DIR}/expected-legacy.yml"
run_case "${MOCK_BIN}:${SYSTEM_PATH}"
upgraded="${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
contains "$upgraded" '    image: ghcr.io/mr-huzhifei/huzfvpn:latest'
contains "$upgraded" '    network_mode: host'
contains "$upgraded" '      HUZF_USERNAME: "huzf"'
contains "$upgraded" '      HUZF_PASSWORD: "huzf"'
contains "$upgraded" '      HUZF_WEB_LISTEN: "127.0.0.1"'
contains "$upgraded" '      HUZF_SUB_LISTEN: "127.0.0.1"'
contains "$upgraded" '      HUZF_ENABLE_FAIL2BAN: "false"'
not_contains "$upgraded" '    ports:'
not_contains "$upgraded" '39000'
not_contains "$upgraded" '127.0.0.1:2053:2053/tcp'
backup_file=''
for candidate in "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml.bak."*; do
    backup_file="$candidate"
    break
done
[[ -n "$backup_file" && -f "$backup_file" ]] || fail 'legacy Compose upgrade did not create a backup'
cmp -s "${CASE_DIR}/expected-legacy.yml" "$backup_file" || fail 'legacy Compose backup does not match the original file'
printf 'PASS: legacy bridge Compose files migrate to host networking with a backup\n'

setup_case container-collision
mkdir -p "${CASE_DIR}/work/huzf-baota/db"
printf 'valuable database\n' > "${CASE_DIR}/work/huzf-baota/db/state"
printf 'operator compose\n' > "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml"
cp "${CASE_DIR}/work/huzf-baota/db/state" "${CASE_DIR}/expected-db"
cp "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml" "${CASE_DIR}/expected-compose.yml"
expect_failure 'unrelated container collision' "${MOCK_BIN}:${SYSTEM_PATH}" CONTAINER_COLLISION=1
contains "${CASE_DIR}/output.log" 'already exists and is not owned'
cmp -s "${CASE_DIR}/expected-db" "${CASE_DIR}/work/huzf-baota/db/state" || fail 'container collision changed existing database data'
cmp -s "${CASE_DIR}/expected-compose.yml" "${CASE_DIR}/work/huzf-baota/docker-compose.baota.yml" || fail 'container collision changed existing Compose file'
[[ "$(wc -l < "${CASE_DIR}/docker.log")" -eq 3 ]] || fail 'container collision proceeded beyond Docker checks'
[[ ! -s "${CASE_DIR}/curl.log" ]] || fail 'container collision attempted to download Compose'
not_contains "${CASE_DIR}/docker.log" ' pull'
not_contains "${CASE_DIR}/docker.log" ' up -d'
printf 'PASS: unrelated container collision is rejected without touching existing files or containers\n'

setup_case baota-isolation
run_case "${MOCK_BIN}:${SYSTEM_PATH}"
not_contains "${CASE_DIR}/docker.log" '/www/server'
not_contains "${CASE_DIR}/curl.log" '/www/server'
[[ ! -s "${CASE_DIR}/nginx.log" && ! -s "${CASE_DIR}/baota.log" ]] || fail 'installer accessed Baota Nginx or panel commands'
if grep -Eq '/www/server/panel|/etc/nginx|nginx -s reload' "$INSTALLER"; then fail 'installer contains Baota-specific file or command access'; fi
printf 'PASS: installer never accesses Baota files or commands\n'
