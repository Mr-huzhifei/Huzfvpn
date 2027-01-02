#!/usr/bin/env bash
set -Eeuo pipefail

install_dir="$(pwd -P)/huzf-baota"
if [[ -d "$install_dir" ]]; then
    install_dir="$(cd -- "$install_dir" && pwd -P)"
fi
compose_file="${install_dir}/docker-compose.baota.yml"
temporary_compose=''
update_mode=${HUZF_PANEL_UPDATE:-auto}
update_state=/var/lib/huzf-updater
update_runtime=/run/huzf-updater
update_mount='      - /run/huzf-updater:/run/huzf-updater:ro'
update_image=ghcr.io/mr-huzhifei/huzfvpn:latest
update_unit=huzf-update
panel_container=huzf-baota
panel_port=2053
project_name=huzf-baota

fail() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

if [[ ${1:-} == --compose ]]; then
    shift
    [[ $# == 0 || ( $# == 1 && $1 == --enable-panel-update ) ]] || fail 'Usage: --compose [--enable-panel-update]'
    install_dir=$(pwd -P)
    compose_file="$install_dir/docker-compose.yml"
    panel_container=huzf_app
    update_unit=huzf-compose-update
    update_state=/var/lib/huzf-compose-updater
    update_runtime=/run/huzf-compose-updater
    update_mount='      - /run/huzf-compose-updater:/run/huzf-updater:ro'
    project_name=$(printf '%s' "${install_dir##*/}" | LC_ALL=C tr '[:upper:]' '[:lower:]' | LC_ALL=C sed 's/[^a-z0-9_-]//g; s/^[-_]*//')
    [[ -n $project_name ]] || fail 'Use a directory with a valid Compose project name.'
    update_mode=on
fi

if [[ $# == 1 && "$1" == --enable-panel-update ]]; then
    update_mode=on
elif (( $# )); then
    fail 'Usage: install-docker-baota.sh [--compose | --enable-panel-update]'
fi
[[ $update_mode == auto || $update_mode == on || $update_mode == off ]] || fail 'HUZF_PANEL_UPDATE must be auto, on or off.'

cleanup() {
    if [[ -n "$temporary_compose" && -e "$temporary_compose" ]]; then
        rm -f -- "$temporary_compose"
    fi
}
trap cleanup EXIT

validate_host_compose() {
    awk '
        /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
        /^services:$/ { if (top++) bad=1; next }
        /^  huzf:$/ { if (service++) bad=1; next }
        /^    image: ghcr\.io\/mr-huzhifei\/huzfvpn(-new)?:(latest|v?[0-9]+\.[0-9]+\.[0-9]+)$/ { if (!service || image++) bad=1; next }
        /^    container_name: huzf-baota$/ { if (!service || container_name++) bad=1; next }
        /^    restart: unless-stopped$/ { if (!service || restart++) bad=1; next }
        /^    network_mode: host$/ { if (!service || network_mode++) bad=1; next }
        /^    tty: (true|false)$/ { if (!service || tty++) bad=1; next }
        /^    (cap_add|volumes|environment):$/ {
            if (!service) bad=1
            key=$1; sub(/:$/, "", key)
            if (allowed[key]++) bad=1
            next
        }
        /^      - (NET_ADMIN|NET_RAW)$/ { if (!allowed["cap_add"]) bad=1; next }
        /^      - \.\/db:\/etc\/huzf$/ { if (key != "volumes" || db++) bad=1; next }
        /^      - \.\/cert:\/root\/cert$/ { if (key != "volumes" || cert++) bad=1; next }
        /^      - \.\/acme:\/root\/\.acme\.sh$/ { if (key != "volumes" || acme++) bad=1; next }
        /^      - \/run\/huzf-updater:\/run\/huzf-updater:ro$/ { if (key != "volumes" || updater++) bad=1; next }
        /^      TZ: "[A-Za-z0-9_\/+-]+"$/ { if (!allowed["environment"] || tz++) bad=1; next }
        /^      HUZF_USERNAME: "huzf"$/ { if (!allowed["environment"] || username++) bad=1; next }
        /^      HUZF_PASSWORD: "huzf"$/ { if (!allowed["environment"] || password++) bad=1; next }
        /^      XRAY_VMESS_AEAD_FORCED: "false"$/ { if (!allowed["environment"]) bad=1; next }
        /^      HUZF_ENABLE_FAIL2BAN: "(true|false)"$/ { if (!allowed["environment"]) bad=1; next }
        /^      HUZF_WEB_LISTEN: "127\.0\.0\.1"$/ { if (!allowed["environment"] || web_listen++) bad=1; next }
        /^      HUZF_SUB_LISTEN: "127\.0\.0\.1"$/ { if (!allowed["environment"] || sub_listen++) bad=1; next }
        { bad=1 }
        END { if (top != 1 || service != 1 || image != 1 || container_name != 1 || restart != 1 || network_mode != 1 || tty != 1 || tz > 1 || username > 1 || password > 1 || web_listen != 1 || sub_listen != 1 || db != 1 || cert != 1 || acme != 1 || bad) exit 1 }
    ' "$1"
}

validate_standard_compose() {
    awk -v mount="$update_mount" '
        /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
        /^services:$/ && !top++ { next }
        /^  huzf:$/ && top && !service { service="panel"; next }
        /^  postgres:$/ && service == "panel" { service="postgres"; section=""; next }
        /^    (cap_add|volumes|environment|ports):$/ { section=$1; next }
        /^    restart: unless-stopped$/ { next }
        service == "postgres" {
            if ($0 == "    image: postgres:16-alpine" || $0 == "    container_name: huzf_postgres") next
            if ($0 == "    profiles: [\"postgres\"]") { profile++; next }
            if (section == "environment:" && /^      POSTGRES_(USER|PASSWORD|DB): [a-zA-Z0-9_.-]+$/) next
            if (section == "volumes:" && $0 == "      - $PWD/pgdata/:/var/lib/postgresql/data") next
            bad=1; next
        }
        service != "panel" { bad=1; next }
        /^    image: ghcr\.io\/mr-huzhifei\/huzfvpn:latest$/ { image++; next }
        /^    container_name: huzf_app$/ { name++; next }
        /^    tty: (true|false)$/ || /^    mem_limit: [0-9]+[mMgG]$/ { next }
        section == "cap_add:" && /^      - (NET_ADMIN|NET_RAW)$/ { next }
        section == "volumes:" {
            if ($0 == "      - $PWD/db/:/etc/huzf/") db++
            else if ($0 == "      - $PWD/cert/:/root/cert/") cert++
            else if ($0 == "      - $PWD/acme/:/root/.acme.sh/") acme++
            else if ($0 == mount) updater++
            else bad=1
            next
        }
        section == "environment:" && /^      TZ: "[A-Za-z0-9_\/+-]+"$/ { if (tz++) bad=1; next }
        section == "environment:" && /^      (HUZF_(USERNAME|PASSWORD|INIT_WEB_BASE_PATH|ENABLE_FAIL2BAN|GOGC|MEMORY_RELEASE_INTERVAL|MEMORY_LIMIT|PPROF)|GOMEMLIMIT|XRAY_VMESS_AEAD_FORCED): "[^"$\\]*"$/ { next }
        section == "environment:" && /^      HUZF_PORT: "[1-9][0-9]*"$/ { port=$2; gsub(/"/, "", port); next }
        section == "environment:" && /^      HUZF_DB_TYPE: "sqlite"$/ { next }
        section == "ports:" && /^      - "([0-9.]+:)?[0-9-]+:[0-9-]+(\/(tcp|udp))?"$/ { next }
        { bad=1 }
        END {
            if (bad || top != 1 || image != 1 || name != 1 || db != 1 || cert != 1 || acme != 1 || updater > 1 || (service == "postgres" && profile != 1) || port+0 > 65535) exit 1
            print port ? port : 2053
        }
    ' "$1"
}

validate_legacy_compose() {
    awk '
        /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
        /^services:$/ { if (top++) bad=1; next }
        /^  huzf:$/ { if (service++) bad=1; next }
        /^    image: ghcr\.io\/mr-huzhifei\/huzfvpn(-new)?:(latest|v?[0-9]+\.[0-9]+\.[0-9]+)$/ { if (!service || image++) bad=1; next }
        /^    container_name: huzf-baota$/ { if (!service || container_name++) bad=1; next }
        /^    restart: unless-stopped$/ { if (!service || restart++) bad=1; next }
        /^    tty: (true|false)$/ { if (!service || tty++) bad=1; next }
        /^    (cap_add|volumes|environment|ports):$/ {
            if (!service) bad=1
            key=$1; sub(/:$/, "", key)
            if (allowed[key]++) bad=1
            next
        }
        /^      - (NET_ADMIN|NET_RAW)$/ { if (!allowed["cap_add"]) bad=1; next }
        /^      - \.\/(db|cert|acme):\/[^[:space:]]+$/ { if (!allowed["volumes"]) bad=1; next }
        /^      TZ: "[A-Za-z0-9_\/+-]+"$/ { if (!allowed["environment"] || tz++) bad=1; next }
        /^      XRAY_VMESS_AEAD_FORCED: "false"$/ { if (!allowed["environment"]) bad=1; next }
        /^      HUZF_ENABLE_FAIL2BAN: "(true|false)"$/ { if (!allowed["environment"]) bad=1; next }
        /^      - "127\.0\.0\.1:2053:2053\/tcp"$/ { if (!allowed["ports"] || panel++) bad=1; next }
        /^      - "127\.0\.0\.1:2096:2096\/tcp"$/ { if (!allowed["ports"] || subpage++) bad=1; next }
        /^      - "39000-39999:39000-39999\/(tcp|udp)"$/ { if (!allowed["ports"]) bad=1; next }
        /^      - "127\.0\.0\.1:[0-9]{1,5}:[0-9]{1,5}(\/(tcp|udp))?"$/ { if (!allowed["ports"]) bad=1; next }
        { bad=1 }
        END { if (top != 1 || service != 1 || image != 1 || container_name != 1 || restart != 1 || tty != 1 || tz > 1 || panel != 1 || subpage != 1 || !allowed["environment"] || bad) exit 1 }
    ' "$1"
}

upgrade_compose() {
    awk -v legacy="$2" -v mount="$update_mount" -v enable="$enable_update" '
        $0 == mount { next }
        /^    volumes:$/ { print; if (enable) print mount; next }
        /^    image: / { sub(/\/huzfvpn-new:/, "/huzfvpn:") }
        /^    ports:$/ { print "    network_mode: host"; in_ports=1; next }
        in_ports && /^      - / { next }
        in_ports && /^      #/ { next }
        in_ports { in_ports=0 }
        legacy && /^    environment:$/ {
            print
            print "      HUZF_USERNAME: \"huzf\""
            print "      HUZF_PASSWORD: \"huzf\""
            print "      HUZF_WEB_LISTEN: \"127.0.0.1\""
            print "      HUZF_SUB_LISTEN: \"127.0.0.1\""
            next
        }
        { print }
    ' "$1"
}

trusted_deployment() {
    local directory=$install_dir mode path
    while [[ -n $directory ]]; do
        [[ -d $directory && ! -L $directory ]] || return 1
        mode=$(stat -c '%u:%a' -- "$directory") || return 1
        [[ $mode =~ ^0:[0-7]*[0145][0145]$ ]] || return 1
        directory=${directory%/*}
    done
    for path in db cert acme; do
        [[ -d $install_dir/$path && ! -L $install_dir/$path ]] || return 1
    done
    [[ ! -e $install_dir/.env && ! -L $install_dir/.env ]] || return 1
    if [[ $panel_container == huzf_app ]]; then
        for path in compose.yaml compose.yml docker-compose.yaml {docker-compose,compose}.override.{yaml,yml}; do
            [[ ! -e $install_dir/$path && ! -L $install_dir/$path ]] || return 1
        done
    fi
    if [[ -e $compose_file || -L $compose_file ]]; then
        [[ -f $compose_file && ! -L $compose_file ]] || return 1
        mode=$(stat -c '%u:%a' -- "$compose_file") || return 1
        [[ $mode =~ ^0:[0-7]*[0145][0145]$ ]] || return 1
    fi
}

update_supported() {
    local tool
    [[ $EUID == 0 && -d /run/systemd/system && -S /var/run/docker.sock ]] || return 1
    [[ -z ${DOCKER_HOST:-}${DOCKER_CONTEXT:-}${COMPOSE_PROJECT_NAME:-}${COMPOSE_FILE:-}${COMPOSE_PROFILES:-}${COMPOSE_ENV_FILES:-} ]] || return 1
    [[ $(docker context show) == default ]] || return 1
    for tool in systemctl flock timeout stat cmp install; do
        command -v "$tool" >/dev/null || return 1
    done
    [[ $(date +%s%N) =~ ^[0-9]{19}$ ]] || return 1
    trusted_deployment
}

owns_panel() {
    [[ $1 == "$compose_file" || $1 == "$compose_file,$update_state/rollback.yml" || $1 == "$compose_file,$update_state/target.yml" ]]
}

verify_owner() {
    local owner path destination source
    owner=$(docker inspect --format '{{ index .Config.Labels "com.docker.compose.project.config_files" }}' "$panel_container") || return 1
    owns_panel "$owner" || return 1
    [[ $(docker inspect --format '{{ index .Config.Labels "com.docker.compose.service" }}' "$panel_container") == huzf ]] || return 1
    [[ $(docker inspect --format '{{ index .Config.Labels "com.docker.compose.project" }}' "$panel_container") == "$project_name" ]] || return 1
    if [[ $panel_container == huzf_app ]]; then
        for path in db cert acme; do
            case $path in
                db) destination=/etc/huzf ;;
                cert) destination=/root/cert ;;
                acme) destination=/root/.acme.sh ;;
            esac
            source=$(docker inspect --format "{{range .Mounts}}{{if eq .Destination \"$destination\"}}{{.Source}}{{end}}{{end}}" "$panel_container") || return 1
            [[ $source == "$install_dir/$path" ]] || return 1
        done
        docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$panel_container" |
            awk -F= '/^(HUZF|XUI)_DB_TYPE=/ && $2 != "" && $2 != "sqlite" { bad=1 } END { exit bad }' || return 1
    fi
}

write_status() {
    local finished=0
    if [[ $1 != pending ]]; then finished=$(date +%s); fi
    printf '{"runId":"%s","state":"%s","exitCode":%s,"finishedAt":%s}\n' "$run_id" "$1" "$2" "$finished" > "$update_runtime/status.tmp"
    mv -f -- "$update_runtime/status.tmp" "$update_runtime/status.json"
}

panel_healthy() {
    local expected=$1 endpoint="127.0.0.1:$panel_port/.well-known/appspecific/com.chrome.devtools.json"
    [[ $(docker inspect --format '{{.State.Running}} {{.Image}}' "$panel_container") == "true $expected" ]] || return 1
    if [[ $panel_container == huzf_app ]]; then
        timeout 5 docker exec "$panel_container" curl -q --noproxy '*' --fail --silent --max-time 2 "http://$endpoint" >/dev/null ||
            timeout 5 docker exec "$panel_container" curl -q --noproxy '*' --fail --silent --insecure --max-time 2 "https://$endpoint" >/dev/null
    else
        curl --noproxy '*' --fail --silent --max-time 2 http://127.0.0.1:2053/ >/dev/null
    fi
}

wait_for_panel() {
    local expected=$1
    for _ in {1..30}; do
        if panel_healthy "$expected"; then
            sleep 2
            if panel_healthy "$expected"; then return 0; fi
        fi
        sleep 2
    done
    return 1
}

restore_panel() {
    local path
    printf 'Restoring Huzf from %s\n' "$backup" >&2
    timeout 60 "${compose[@]}" stop -t 30 huzf || return 1
    mkdir -- "$backup/failed" "$backup/restore" || return 1
    cp -a -- "$backup/db" "$backup/cert" "$backup/acme" "$backup/restore/" || return 1
    for path in db cert acme; do
        mv -- "$install_dir/$path" "$backup/failed/" || return 1
        mv -- "$backup/restore/$path" "$install_dir/" || return 1
    done
    printf 'services:\n  huzf:\n    image: %s-rollback:previous\n' "$panel_container" > "$update_state/rollback.yml" || return 1
    timeout 90 "${compose[@]}" -f "$update_state/rollback.yml" up -d --no-deps --no-build --pull never --force-recreate huzf || return 1
    wait_for_panel "$old_image"
}

finish_update() {
    local result=$?
    trap - EXIT
    if ((result == 0)); then
        write_status success 0
        return
    fi
    case $phase in
        stopping)
            if timeout 60 "${compose[@]}" start huzf && wait_for_panel "$old_image"; then result=20; else result=22; fi ;;
        replacing)
            if restore_panel; then result=21; else result=22; fi ;;
        *) result=20 ;;
    esac
    printf 'Huzf update %s failed during %s (code %s)\n' "$run_id" "$phase" "$result" >&2
    write_status failed "$result"
    exit "$result"
}

run_update() {
    local request new_image previous=0 target_image=$update_image
    local -a override=()
    umask 077
    IFS= read -r -t 3 -n 40 request || { printf 'invalid\n'; exit 1; }
    if [[ $request =~ ^update\ ([0-9]{1,9}\.[0-9]{1,9}\.[0-9]{1,9})$ ]]; then
        target_image="${update_image%:*}:${BASH_REMATCH[1]}"
        override=(-f "$update_state/target.yml")
    elif [[ $request != update ]]; then
        printf 'invalid\n'
        exit 1
    fi
    exec 9>"$update_state/lock"
    flock -n 9 || { printf 'busy\n'; exit 0; }
    if [[ -f $update_state/last ]]; then read -r previous < "$update_state/last"; fi
    if (( $(date +%s) - previous < 60 )); then printf 'busy\n'; exit 0; fi
    run_id=$(date +%s%N)
    [[ $run_id =~ ^[0-9]{19}$ ]] || exit 1
    phase=checking
    compose=(docker compose --env-file "$update_state/empty.env" -f "$compose_file")
    backup="$install_dir/.huzf-backups/$run_id"
    date +%s > "$update_state/last"
    write_status pending 0
    trap finish_update EXIT
    trap 'exit 1' HUP INT TERM
    printf '%s\n' "$run_id"
    exec </dev/null >&2
    trusted_deployment
    cd -P -- "$install_dir"
    cmp -s -- "$compose_file" "$update_state/approved.yml"
    verify_owner
    old_image=$(docker inspect --format '{{.Image}}' "$panel_container")
    [[ $old_image =~ ^sha256:[a-f0-9]{64}$ ]]
    panel_healthy "$old_image"
    phase=pulling
    timeout 240 docker pull "$target_image"
    new_image=$(docker image inspect --format '{{.Id}}' "$target_image")
    [[ $new_image =~ ^sha256:[a-f0-9]{64}$ ]]
    if [[ $new_image == "$old_image" ]]; then return 0; fi
    if ((${#override[@]})); then
        printf 'services:\n  huzf:\n    image: %s\n' "$target_image" > "$update_state/target.tmp"
        mv -f -- "$update_state/target.tmp" "$update_state/target.yml"
        "${compose[@]}" "${override[@]}" config --quiet
    fi
    trusted_deployment
    cmp -s -- "$compose_file" "$update_state/approved.yml"
    verify_owner
    panel_healthy "$old_image"
    docker image tag "$old_image" "$panel_container-rollback:previous"
    [[ ! -L $install_dir/.huzf-backups ]]
    install -d -m 0700 -- "$install_dir/.huzf-backups"
    mkdir -- "$backup"
    cp -a -- "$compose_file" "$backup/"
    printf '%s\n' "$old_image" > "$backup/image-id"
    phase=stopping
    timeout 60 "${compose[@]}" stop -t 30 huzf
    cp -a -- "$install_dir/db" "$install_dir/cert" "$install_dir/acme" "$backup/"
    phase=replacing
    timeout 90 "${compose[@]}" "${override[@]}" up -d --no-deps --no-build --pull never --force-recreate huzf
    wait_for_panel "$new_image"
}

install_updater() {
    {
        printf 'set -Eeuo pipefail\n'
        printf 'install_dir=%q\ncompose_file=%q\nupdate_runtime=%q\nupdate_state=%q\nupdate_image=%q\n' "$install_dir" "$compose_file" "$update_runtime" "$update_state" "$update_image"
        printf 'panel_container=%q\nproject_name=%q\npanel_port=%q\n' "$panel_container" "$project_name" "$panel_port"
        declare -f trusted_deployment owns_panel verify_owner write_status panel_healthy wait_for_panel restore_panel finish_update run_update
        printf 'run_update\n'
    } > "$update_state/worker.tmp"
    bash -n "$update_state/worker.tmp"
    mv -f -- "$update_state/worker.tmp" "$update_state/worker.sh"
    : > "$update_state/empty.env"
    install -m 0600 -- "$compose_file" "$update_state/approved.yml"
    cat > "/etc/systemd/system/$update_unit.socket" <<SOCKET
[Unit]
Description=Huzf panel update requests

[Socket]
ListenStream=$update_runtime/control.sock
SocketMode=0600
DirectoryMode=0700
Accept=yes
MaxConnections=4
RemoveOnStop=yes

[Install]
WantedBy=sockets.target
SOCKET
    cat > "/etc/systemd/system/$update_unit@.service" <<SERVICE
[Unit]
Description=Update the approved Huzf deployment ($panel_container)
After=docker.service

[Service]
ExecStart=/bin/bash $update_state/worker.sh
StandardInput=socket
StandardOutput=socket
StandardError=journal
UMask=0077
NoNewPrivileges=yes
ProtectSystem=full
PrivateTmp=yes
RuntimeMaxSec=20min
SERVICE
    systemctl daemon-reload
    systemctl enable --now "$update_unit.socket"
}

command -v docker >/dev/null 2>&1 || fail 'Docker CLI is required.'
command -v curl >/dev/null 2>&1 || fail 'curl is required for panel readiness checks.'
docker compose version >/dev/null 2>&1 || fail 'Docker Compose plugin is required.'
docker info >/dev/null 2>&1 || fail 'Docker daemon is unavailable.'

if [[ $panel_container == huzf_app ]]; then
    cd -P -- "$install_dir"
    [[ -f $compose_file && ! -L $compose_file ]] || fail 'Run --compose in the directory containing the official docker-compose.yml.'
    panel_port=$(validate_standard_compose "$compose_file") || fail 'Panel updates require the standard latest Compose template with SQLite and the original data mounts. No changes made.'
fi

if container_owner=$(docker inspect --format '{{ index .Config.Labels "com.docker.compose.project.config_files" }}' "$panel_container" 2>/dev/null); then
    owns_panel "$container_owner" || fail "Container $panel_container already exists and is not owned by ${compose_file}; leaving it untouched."
    if [[ $panel_container == huzf_app ]]; then
        verify_owner || fail 'The current Compose project, database or mounts do not match the deployment. No changes made.'
    fi
fi

mkdir -p -- "$install_dir" "$install_dir/db" "$install_dir/cert" "$install_dir/acme"
enable_update=0
if [[ $update_mode != off ]] && update_supported; then
    if [[ ! -f $compose_file ]] || grep -Eq '^    image: ghcr\.io/mr-huzhifei/huzfvpn(-new)?:latest$' "$compose_file"; then
        enable_update=1
    fi
fi
if [[ $update_mode == on && $enable_update == 0 ]]; then
    fail 'Panel updates require root, local Docker, systemd, the latest tag and a trusted root-owned deployment without .env.'
fi
if ((enable_update)); then
    install -d -m 0700 -- "$update_runtime" "$update_state"
    exec 8>"$update_state/lock"
    flock -n 8 || fail 'An update is in progress; retry later.'
fi

if [[ $panel_container == huzf_app ]]; then
    candidate_compose=$compose_file
    if ! grep -Fxq "$update_mount" "$compose_file"; then
        temporary_compose=$(mktemp "$install_dir/.docker-compose.yml.XXXXXX")
        awk -v mount="$update_mount" '/^  huzf:$/ { panel=1 } /^  postgres:$/ { panel=0 } { print } panel && /^    volumes:$/ { print mount }' "$compose_file" > "$temporary_compose"
        candidate_compose=$temporary_compose
    fi
    if ! validate_standard_compose "$candidate_compose" >/dev/null || ! grep -Fxq "$update_mount" "$candidate_compose"; then
        fail 'Invalid standard Compose update configuration.'
    fi
elif [[ -e "$compose_file" || -L "$compose_file" ]]; then
    [[ -f "$compose_file" && ! -L "$compose_file" ]] || fail "${compose_file} must be a regular file, not a symlink."
    if validate_host_compose "$compose_file"; then
        legacy=0
    elif validate_legacy_compose "$compose_file"; then
        legacy=1
    else
        fail 'Compose file contains unsupported or privileged configuration; only reviewed container settings are accepted.'
    fi
    candidate_compose="$compose_file"
    mounted=0
    if grep -Fxq "$update_mount" "$compose_file"; then mounted=1; fi
    if ((legacy || mounted != enable_update)) || grep -q '^    image: ghcr\.io/mr-huzhifei/huzfvpn-new:' "$compose_file"; then
        temporary_compose="$(mktemp "${install_dir}/.docker-compose.baota.yml.XXXXXX")" || fail 'Could not create a temporary Compose upgrade file.'
        upgrade_compose "$compose_file" "$legacy" > "$temporary_compose" || fail 'Could not upgrade the Compose file.'
        validate_host_compose "$temporary_compose" || fail 'Upgraded Compose file failed validation; the existing Compose file was left untouched.'
        candidate_compose="$temporary_compose"
    fi
else
    temporary_compose="$(mktemp "${install_dir}/.docker-compose.baota.yml.XXXXXX")" || fail 'Could not create a temporary Compose file.'
    candidate_compose="$temporary_compose"
    cat > "$candidate_compose" <<'COMPOSE'
services:
  huzf:
    image: ghcr.io/mr-huzhifei/huzfvpn:latest
    container_name: huzf-baota
    restart: unless-stopped
    network_mode: host
    cap_add:
      - NET_ADMIN
      - NET_RAW
    volumes:
      - ./db:/etc/huzf
      - ./cert:/root/cert
      - ./acme:/root/.acme.sh
    environment:
      TZ: "Asia/Shanghai"
      HUZF_USERNAME: "huzf"
      HUZF_PASSWORD: "huzf"
      HUZF_WEB_LISTEN: "127.0.0.1"
      HUZF_SUB_LISTEN: "127.0.0.1"
      XRAY_VMESS_AEAD_FORCED: "false"
      HUZF_ENABLE_FAIL2BAN: "true"
    tty: true
COMPOSE
    if ((enable_update)); then
        sed -i '/^    volumes:$/a\      - /run/huzf-updater:/run/huzf-updater:ro' "$candidate_compose"
    fi
fi

validate_baota_deployment() {
    local required
    for required in \
        '  huzf:' \
        'container_name: huzf-baota' \
        'network_mode: host' \
        'HUZF_WEB_LISTEN: "127.0.0.1"' \
        'HUZF_SUB_LISTEN: "127.0.0.1"' \
        './db:/etc/huzf' \
        './cert:/root/cert' \
        './acme:/root/.acme.sh'; do
        grep -Fq -- "$required" "$candidate_compose" || fail "Compose file is missing required host-network or loopback listener setting: ${required}"
    done
    grep -Eq '^    image: ghcr\.io/mr-huzhifei/huzfvpn:(latest|v?[0-9]+\.[0-9]+\.[0-9]+)$' "$candidate_compose" || fail 'Compose file must use the Huzf image with latest or a stable semver tag.'
    if ((enable_update)); then
        if ! validate_host_compose "$candidate_compose" || ! grep -Fxq "    image: $update_image" "$candidate_compose" || ! grep -Fxq "$update_mount" "$candidate_compose"; then
            fail 'Invalid panel update configuration.'
        fi
    fi
}

pull_args=()
if [[ $panel_container == huzf_app ]]; then
    pull_args=(huzf)
else
    validate_baota_deployment
fi
docker compose -f "$candidate_compose" config --quiet || fail 'Docker Compose configuration validation failed; no containers were changed.'
docker compose -f "$candidate_compose" pull "${pull_args[@]}" || fail 'Image pull failed; existing containers were left running.'

if [[ -n "$temporary_compose" ]]; then
    if [[ -e "$compose_file" ]]; then
        backup_file="${compose_file}.bak.$(date +%s%N)"
        cp -p -- "$compose_file" "$backup_file" || fail 'Could not back up the existing Compose file; leaving it untouched.'
        mv -f -- "$temporary_compose" "$compose_file" || fail 'Could not install the upgraded Compose file; backup retained.'
    else
        mv -n -- "$temporary_compose" "$compose_file" || fail 'Could not install the Compose file.'
        [[ ! -e "$temporary_compose" ]] || fail 'A Compose file appeared during setup; leaving it untouched.'
    fi
    temporary_compose=''
fi

if ((enable_update)); then
    install_updater
    printf 'Panel updates enabled via %s.socket (stable Docker image only).\n' "$update_unit"
else
    printf 'Docker panel updates disabled; use the host Compose command to update.\n'
fi

if [[ $panel_container == huzf_app ]]; then
    docker compose -f "$compose_file" up -d --no-deps --no-build --pull never huzf || fail 'Compose up failed. Check the host logs and existing backups.'
    verify_owner || fail 'The new container does not match the approved deployment.'
    installed_image=$(docker image inspect --format '{{.Id}}' "$update_image")
    wait_for_panel "$installed_image" || fail 'Panel not ready. Inspect huzf_app and its configured port.'
    printf 'Huzf Compose is running from %s. Check published ports with docker compose ps.\n' "$install_dir"
    exit 0
fi

docker compose -f "$compose_file" up -d --no-build || fail 'Compose up failed; no down or container removal was attempted.'

ready=0
for _ in {1..30}; do
    if curl --fail --silent --show-error --max-time 2 http://127.0.0.1:2053/ >/dev/null 2>&1; then
        ready=1
        break
    fi
    sleep 2
done
[[ "$ready" == 1 ]] || fail 'Container did not become reachable on 127.0.0.1:2053. The container was left running for inspection.'

printf '\nHuzf Docker deployment is running from: %s\n' "$install_dir"
printf 'Panel: http://127.0.0.1:2053 (host loopback only)\n'
printf 'Default panel login: huzf / huzf (change the password in Panel Settings after first login).\n'
printf 'Subscriptions: http://127.0.0.1:2096 (host loopback only)\n'
printf 'Persistent directories: %s/db (database), %s/cert (certificates), %s/acme (ACME state).\n' "$install_dir" "$install_dir" "$install_dir"
printf 'Network mode: host. Every TCP/UDP inbound port created in Huzf is exposed directly on this host.\n'
printf 'Choose inbound ports not already used by Baota Nginx (80/443) or other services, then allow them in Baota Firewall and your cloud security group.\n'
printf 'In Baota, add the following location to the panel site server block. Do not replace Baota Nginx files.\n\n'
cat <<'PANEL_NGINX'
location / {
    proxy_pass http://127.0.0.1:2053;
    proxy_http_version 1.1;
    proxy_set_header Host $http_host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_read_timeout 300s;
    proxy_send_timeout 300s;
}
PANEL_NGINX
printf '\nFor a separate subscription site, add this location to its server block:\n\n'
cat <<'SUBSCRIPTION_NGINX'
location / {
    proxy_pass http://127.0.0.1:2096;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
SUBSCRIPTION_NGINX
printf '\nWith host networking, Baota Nginx reaches the panel from 127.0.0.1. In Huzf Settings → General → Trusted Proxy CIDRs, keep 127.0.0.1/32,::1/128 and do not add Docker or public proxy ranges.\n'
