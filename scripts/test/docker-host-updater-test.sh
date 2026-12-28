#!/usr/bin/env bash
set -Eeuo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
export fixture
export PATH="$fixture/bin:$PATH"
export deployment="$fixture/site with spaces/huzf-baota"
original="sha256:$(printf '%064d' 1)"
replacement="sha256:$(printf '%064d' 2)"
export original replacement
config="$deployment/docker-compose.baota.yml"
worker="$fixture/state/worker.sh"
status="$fixture/runtime/status.json"
log="$fixture/docker.log"
mkdir -p "$fixture/bin" "$fixture/units" "$deployment"
cd -- "$fixture/site with spaces"

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
contains() { grep -Fq -- "$2" "$1" || fail "missing $2 in $1"; }
excludes() { if grep -Fq -- "$2" "$1"; then fail "unexpected $2 in $1"; fi; }

sed -e "s|^update_state=.*|update_state=$fixture/state|" \
    -e "s|^update_runtime=.*|update_runtime=$fixture/runtime|" \
    -e "s|^    update_state=.*|    update_state=$fixture/compose-state|" \
    -e "s|^    update_runtime=.*|    update_runtime=$fixture/compose-runtime|" \
    -e "s|/etc/systemd/system/|$fixture/units/|g" \
    -e '/^    \[\[ .*EUID == 0 /c\    true' \
    "$root/install-docker-baota.sh" > "$fixture/install.sh"
excludes "$fixture/install.sh" '/etc/systemd/system/'
excludes "$fixture/install.sh" 'update_state=/var/'
excludes "$fixture/install.sh" 'update_runtime=/run/'
cat > "$fixture/bin/docker" <<'MOCK'
#!/usr/bin/env bash
set -eu
printf '%s\n' "$*" >> "$fixture/docker.log"
if [[ ${standard:-} == yes && $1 == compose && $2 != version && $PWD != "$deployment" ]]; then exit 4; fi
case "$*" in
    'context show') echo default ;;
    info|'compose version'|compose*' config --quiet'|compose*' pull'|compose*' up -d --no-build') ;;
    compose*' pull huzf') [[ $scenario != pull-fail ]] ;;
    compose*' up -d --no-deps --no-build --pull never huzf') touch "$fixture/created"; rm -f "$fixture/stopped" ;;
    inspect*config_files*' huzf_app') [[ ${fresh:-} != yes || -f $fixture/created ]] || exit 1; echo "${owner:-$deployment/docker-compose.yml}" ;;
    inspect*config_files*) echo "${owner:-$deployment/docker-compose.baota.yml}" ;;
    inspect*compose.service*) echo huzf ;;
    inspect*compose.project*' huzf_app') echo "${project:-standard}" ;;
    inspect*compose.project*) echo huzf-baota ;;
    inspect*Mounts*'/etc/huzf'*) echo "${data_dir:-$deployment/db}" ;;
    inspect*Mounts*'/root/cert'*) echo "$deployment/cert" ;;
    inspect*Mounts*'/root/.acme.sh'*) echo "$deployment/acme" ;;
    inspect*Config.Env*) echo "HUZF_DB_TYPE=${database:-}" ;;
    inspect*State.Running*) echo "true $(cat "$fixture/image")" ;;
    inspect*'.Image}} huzf-baota'|inspect*'.Image}} huzf_app') cat "$fixture/image" ;;
    'exec huzf_app curl '*'/com.chrome.devtools.json')
        [[ ! -e $fixture/stopped && ( $scenario != not-ready || $(cat "$fixture/image") == "$original" ) ]] ;;
    'pull ghcr.io/mr-huzhifei/huzfvpn:latest'|'pull ghcr.io/mr-huzhifei/huzfvpn:2.0.0') [[ $scenario != pull-fail ]] ;;
    'image inspect --format {{.Id}} ghcr.io/mr-huzhifei/huzfvpn:latest'|'image inspect --format {{.Id}} ghcr.io/mr-huzhifei/huzfvpn:2.0.0')
        if [[ $scenario == unchanged ]]; then echo "$original"; else echo "$replacement"; fi ;;
    "image tag $original huzf-baota-rollback:previous"|"image tag $original huzf_app-rollback:previous") ;;
    compose*' stop -t 30 huzf') touch "$fixture/stopped" ;;
    compose*' start huzf') rm -f "$fixture/stopped" ;;
    compose*'rollback.yml up -d --no-deps --no-build --pull never --force-recreate huzf')
        [[ $scenario != rollback-fail ]] || exit 1
        echo "$original" > "$fixture/image"
        rm -f "$fixture/stopped" ;;
    compose*' up -d --no-deps --no-build --pull never --force-recreate huzf')
        [[ -e $fixture/stopped ]] || exit 2
        for data in db cert acme; do echo migrated > "$deployment/$data/state"; done
        echo "$replacement" > "$fixture/image"
        rm -f "$fixture/stopped"
        [[ $scenario != up-fail && $scenario != rollback-fail ]] ;;
    *) echo "Unexpected docker arguments: $*" >&2; exit 3 ;;
esac
MOCK
cat > "$fixture/bin/curl" <<'MOCK'
#!/usr/bin/env bash
[[ ! -e $fixture/stopped ]] || exit 1
[[ ${scenario:-} != not-ready || $(cat "$fixture/image") == "$original" ]]
MOCK
cat > "$fixture/bin/stat" <<'MOCK'
#!/usr/bin/env bash
echo 0:755
MOCK
cat > "$fixture/bin/systemctl" <<'MOCK'
#!/usr/bin/env bash
echo "$*" >> "$fixture/units.log"
MOCK
printf '#!/bin/sh\nexit 0\n' > "$fixture/bin/sleep"
chmod +x "$fixture/bin/"*
export HUZF_PANEL_UPDATE=auto
unset DOCKER_HOST DOCKER_CONTEXT COMPOSE_PROJECT_NAME
cp "$root/docker-compose.baota.yml" "$config"
sed -i 's/:latest$/:v2.0.0/' "$config"
if bash "$fixture/install.sh" --enable-panel-update >/dev/null 2>&1; then fail 'pinned image accepted'; fi
[[ ! -e $worker ]] || fail 'installed updater for pinned image'
cp "$root/docker-compose.baota.yml" "$config"
bash "$fixture/install.sh" --enable-panel-update >/dev/null
bash "$fixture/install.sh" >/dev/null
[[ $(grep -Fc '/run/huzf-updater:/run/huzf-updater:ro' "$config") == 1 ]] || fail 'missing or duplicate read-only mount'
excludes "$config" docker.sock
contains "$fixture/units/huzf-update.socket" 'SocketMode=0600'
contains "$fixture/units/huzf-update@.service" 'StandardInput=socket'
contains "$fixture/units.log" 'enable --now huzf-update.socket'
contains "$config.bak."* 'image: ghcr.io/mr-huzhifei/huzfvpn:latest'
printf 'PASS: installer migrates a supported Compose project once and refuses pinned tags\n'

for request in 'other' 'update latest' 'update 2.0.0-dev' 'update 2.0.0 extra' 'update other/image:2.0.0' 'update 2.0'; do
    if bash "$worker" <<< "$request" > "$fixture/ack"; then fail "accepted $request"; fi
    [[ $(cat "$fixture/ack") == invalid && ! -e $status ]] || fail 'invalid request started an update'
done
(
    flock -n 8
    bash "$worker" <<< update > "$fixture/ack"
) 8>"$fixture/state/lock"
[[ $(cat "$fixture/ack") == busy && ! -e $status ]] || fail 'concurrent update accepted'
printf 'PASS: updater rejects invalid and concurrent requests\n'

run_case() {
    export scenario=$1
    local result=0 run_id
    : > "$log"
    echo "$original" > "$fixture/image"
    echo 0 > "${worker%/*}/last"
    for data in db cert acme; do echo original > "$deployment/$data/state"; done
    bash "$worker" <<< "${4:-update}" > "$fixture/ack" 2> "$fixture/error" || result=$?
    if [[ $result != "$2" ]]; then cat "$fixture/error" "$log" >&2; fail "$scenario returned $result, want $2"; fi
    run_id=$(cat "$fixture/ack")
    [[ $run_id =~ ^[0-9]{19}$ ]] || fail 'invalid acknowledgement'
    contains "$status" "\"runId\":\"$run_id\",\"state\":\"$3\",\"exitCode\":$2,"
    excludes "$log" 'huzfapi'
    excludes "$log" ' down'
    if [[ ${standard:-} == yes ]]; then
        excludes "$log" 'huzf-baota'
        excludes "$log" 'postgres'
    else
        excludes "$log" 'huzf_app'
    fi
    if [[ $scenario != success ]]; then
        for data in db cert acme; do contains "$deployment/$data/state" original; done
    fi
    if [[ $scenario == success || $2 == 21 ]]; then
        for data in db cert acme; do contains "$deployment/.huzf-backups/$run_id/$data/state" original; done
    fi
    printf 'PASS: host update %s reports %s (%s)\n' "$scenario" "$3" "$2"
}

check_version_choice() {
    local state=${worker%/*}
    run_case success 0 success 'update 2.0.0'
    contains "$log" 'pull ghcr.io/mr-huzhifei/huzfvpn:2.0.0'
    contains "$log" "-f $state/target.yml up -d"
    contains "$state/target.yml" 'image: ghcr.io/mr-huzhifei/huzfvpn:2.0.0'
    cmp -s "$config" "$state/approved.yml" || fail 'version selection rewrote the approved template'
    owner="$config,$state/target.yml" run_case success 0 success
    contains "$log" 'pull ghcr.io/mr-huzhifei/huzfvpn:latest'
    excludes "$log" 'target.yml up'
    run_case pull-fail 20 failed 'update 2.0.0'
    excludes "$log" ' stop '
    run_case up-fail 21 failed 'update 2.0.0'
    contains "$log" "-f $state/rollback.yml up -d"
    excludes "$log" 'target.yml -f'
    contains "$fixture/image" "$original"
    printf 'PASS: versioned update, return to latest, pull failure and rollback\n'
}

check_version_choice
run_case unchanged 0 success
excludes "$log" ' stop '
bash "$worker" <<< update > "$fixture/ack"
[[ $(cat "$fixture/ack") == busy ]] || fail 'rate limit missing'
run_case pull-fail 20 failed
excludes "$log" ' stop '
owner=/other/project.yml run_case wrong-owner 20 failed
excludes "$log" 'pull '
printf '# modified\n' >> "$config"
run_case changed-config 20 failed
[[ ! -s $log ]] || fail 'modified Compose file was used'
cp "$fixture/state/approved.yml" "$config"
run_case success 0 success
contains "$fixture/image" "$replacement"
contains "$log" 'up -d --no-deps --no-build --pull never --force-recreate huzf'
run_case up-fail 21 failed
contains "$fixture/image" "$original"
run_case not-ready 21 failed
contains "$fixture/image" "$original"
run_case rollback-fail 22 failed

export standard=yes scenario=unchanged
deployment="$fixture/site with spaces/standard"
config="$deployment/docker-compose.yml"
worker="$fixture/compose-state/worker.sh"
status="$fixture/compose-runtime/status.json"
mkdir -p "$deployment"
cd -- "$deployment"
echo "$original" > "$fixture/image"
reject_standard() {
    : > "$log"
    cp "$config" "$fixture/before.yml"
    if bash "$fixture/install.sh" --compose >/dev/null 2>&1; then fail "accepted $1"; fi
    cmp -s "$config" "$fixture/before.yml" || fail "changed configuration for $1"
    excludes "$log" ' up '
    excludes "$log" ' stop '
    [[ ! -e $worker ]] || fail "installed updater for $1"
}
sed 's/:latest$/:v2.0.0/' "$root/docker-compose.yml" > "$config"
reject_standard pinned
sed '/^  huzf:$/a\    privileged: true' "$root/docker-compose.yml" > "$config"
reject_standard privileged
sed '/^      # HUZF_DB_TYPE:/s/# //' "$root/docker-compose.yml" > "$config"
reject_standard postgres
sed 's|[$]PWD/db/|/other/|' "$root/docker-compose.yml" > "$config"
reject_standard custom-mount
cp "$root/docker-compose.yml" "$config"
touch .env
reject_standard dotenv
rm .env
touch docker-compose.override.yml
reject_standard override
rm docker-compose.override.yml
project=unrelated reject_standard wrong-project
owner=/other/file.yml reject_standard wrong-owner
database=postgres reject_standard live-postgres
data_dir=/other/db reject_standard wrong-live-mount
scenario=pull-fail reject_standard pull-fail
printf 'PASS: Compose refuses incompatible files, unexpected live settings and failed pulls without rewriting the deployment\n'

fresh=yes bash "$fixture/install.sh" --compose >/dev/null
bash "$fixture/install.sh" --compose --enable-panel-update >/dev/null
[[ $(grep -Fc '/run/huzf-compose-updater:/run/huzf-updater:ro' "$config") == 1 ]] || fail 'standard updater mount count'
sed '/huzf-compose-updater/d' "$config" | cmp -s - "$root/docker-compose.yml" || fail 'changed non-updater settings'
excludes "$config" docker.sock
contains "$fixture/units/huzf-compose-update.socket" "ListenStream=$fixture/compose-runtime/control.sock"
contains "$fixture/units/huzf-compose-update@.service" "ExecStart=/bin/bash $worker"
contains "$fixture/units/huzf-update@.service" "ExecStart=/bin/bash $fixture/state/worker.sh"
contains "$fixture/units.log" 'enable --now huzf-compose-update.socket'
contains "$log" ' up -d --no-deps --no-build --pull never huzf'
contains "$log" 'http://127.0.0.1:2053/.well-known/appspecific/com.chrome.devtools.json'
excludes "$log" 'huzf-baota'
excludes "$log" 'postgres'
printf 'PASS: standard Compose preserves the template and has an isolated, idempotent socket and worker\n'

sed -i 's/"2053:2053"/"127.0.0.1:8443:8080"/;s/# HUZF_PORT: /HUZF_PORT: /' "$config"
bash "$fixture/install.sh" --compose >/dev/null
contains "$log" 'http://127.0.0.1:8080/.well-known/appspecific/com.chrome.devtools.json'
cd -- "$fixture"
check_version_choice
run_case unchanged 0 success
excludes "$log" ' stop '
run_case pull-fail 20 failed
excludes "$log" ' stop '
data_dir=/other/db run_case wrong-live-mount 20 failed
excludes "$log" 'pull '
database=postgres run_case wrong-database 20 failed
excludes "$log" 'pull '
printf '# modified\n' >> "$config"
run_case changed-config 20 failed
[[ ! -s $log ]] || fail 'modified Compose file was used'
cp "$fixture/compose-state/approved.yml" "$config"
run_case success 0 success
contains "$fixture/image" "$replacement"
contains "$log" 'huzf_app-rollback:previous'
run_case up-fail 21 failed
contains "$fixture/image" "$original"
contains "$fixture/compose-state/rollback.yml" 'image: huzf_app-rollback:previous'
run_case not-ready 21 failed
run_case rollback-fail 22 failed
