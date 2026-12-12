#!/usr/bin/env bash
set -Eeuo pipefail

compose_url='https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/docker-compose.baota.yml'
install_dir="$(pwd -P)/huzf-baota"
if [[ -d "$install_dir" ]]; then
    install_dir="$(cd -- "$install_dir" && pwd -P)"
fi
compose_file="${install_dir}/docker-compose.baota.yml"
temporary_compose=''

fail() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

cleanup() {
    if [[ -n "$temporary_compose" && -e "$temporary_compose" ]]; then
        rm -f -- "$temporary_compose"
    fi
}
trap cleanup EXIT

command -v docker >/dev/null 2>&1 || fail 'Docker CLI is required.'
command -v curl >/dev/null 2>&1 || fail 'curl is required.'
docker compose version >/dev/null 2>&1 || fail 'Docker Compose plugin is required.'
docker info >/dev/null 2>&1 || fail 'Docker daemon is unavailable.'

if container_owner=$(docker inspect --format '{{ index .Config.Labels "com.docker.compose.project.config_files" }}' huzf-baota 2>/dev/null); then
    [[ "$container_owner" == "$compose_file" ]] || fail "Container huzf-baota already exists and is not owned by ${compose_file}; leaving it untouched."
fi

mkdir -p -- "$install_dir" "$install_dir/db" "$install_dir/cert" "$install_dir/acme"

if [[ -e "$compose_file" || -L "$compose_file" ]]; then
    [[ -f "$compose_file" && ! -L "$compose_file" ]] || fail "${compose_file} must be a regular file, not a symlink."
else
    temporary_compose="$(mktemp "${install_dir}/.docker-compose.baota.yml.XXXXXX")" || fail 'Could not create a temporary Compose file.'
    curl --fail --location --silent --show-error --output "$temporary_compose" "$compose_url" || fail 'Could not download docker-compose.baota.yml.'
fi

candidate_compose="$compose_file"
if [[ -n "$temporary_compose" ]]; then
    candidate_compose="$temporary_compose"
fi

for required in \
    '  huzf:' \
    'image: ghcr.io/mr-huzhifei/huzfvpn:v2.0.0' \
    'container_name: huzf-baota' \
    '"127.0.0.1:2053:2053/tcp"' \
    '"127.0.0.1:2096:2096/tcp"' \
    './db:/etc/huzf' \
    './cert:/root/cert' \
    './acme:/root/.acme.sh'; do
    grep -Fq -- "$required" "$candidate_compose" || fail "Compose file is missing required loopback binding or persistent mount: ${required}"
done

active_service_count=$(awk '/^  [[:alnum:]_-]+:$/ { count++ } END { print count+0 }' "$candidate_compose")
[[ "$active_service_count" == 1 ]] || fail 'Compose file must define only the Huzf service.'
awk '
    /^[[:space:]]*ports:[[:space:]]*$/ { blocks++; in_ports=1; next }
    in_ports && /^[[:space:]]*-[[:space:]]*/ {
        line=$0
        sub(/^[[:space:]]*-[[:space:]]*/, "", line)
        gsub(/^["\047]|["\047]$/, "", line)
        if (line != "127.0.0.1:2053:2053/tcp" && line != "127.0.0.1:2096:2096/tcp") invalid=1
        count++
        next
    }
    in_ports && /^[[:space:]]*(#.*)?$/ { next }
    in_ports { in_ports=0 }
    END { if (blocks != 1 || count != 2 || invalid) exit 1 }
' "$candidate_compose" || fail 'Compose may publish only panel/subscription TCP on host loopback.'
if grep -Eq '^[[:space:]]*(privileged:[[:space:]]*true|network_mode:[[:space:]]*host|pid:[[:space:]]*host)' "$candidate_compose"; then
    fail 'Compose file contains a host-network or privileged override; refusing to deploy it.'
fi

docker compose -f "$candidate_compose" config --quiet || fail 'Docker Compose configuration validation failed; no containers were changed.'

if [[ -n "$temporary_compose" ]]; then
    mv -n -- "$temporary_compose" "$compose_file" || fail 'Could not install the Compose file.'
    [[ ! -e "$temporary_compose" ]] || fail 'A Compose file appeared during setup; leaving it untouched.'
    temporary_compose=''
fi

docker compose -f "$compose_file" pull || fail 'Image pull failed; existing containers were left running.'
docker compose -f "$compose_file" up -d || fail 'Compose up failed; no down or container removal was attempted.'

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
printf 'Subscriptions: http://127.0.0.1:2096 (host loopback only)\n'
printf 'Persistent directories: %s/db (database), %s/cert (certificates), %s/acme (ACME state).\n' "$install_dir" "$install_dir" "$install_dir"
printf 'Publish each client-facing inbound TCP/UDP port separately in the Compose ports section and firewall.\n'
printf 'In Baota, add the following location to the panel site server block. Do not replace Baota Nginx files.\n\n'
cat <<'PANEL_NGINX'
location / {
    proxy_pass http://127.0.0.1:2053;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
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
printf '\nIn Huzf Settings → General → Trusted Proxy CIDRs, preserve 127.0.0.1/32,::1/128 and append only the actual Docker network gateway as a single-IP CIDR (/32 IPv4 or /128 IPv6). Never trust the whole Docker subnet.\n'
