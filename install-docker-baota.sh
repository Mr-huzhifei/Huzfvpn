#!/usr/bin/env bash
set -Eeuo pipefail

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
        /^      - \.\/(db|cert|acme):\/[^[:space:]]+$/ { if (!allowed["volumes"]) bad=1; next }
        /^      HUZF_USERNAME: "huzf"$/ { if (!allowed["environment"] || username++) bad=1; next }
        /^      HUZF_PASSWORD: "huzf"$/ { if (!allowed["environment"] || password++) bad=1; next }
        /^      XRAY_VMESS_AEAD_FORCED: "false"$/ { if (!allowed["environment"]) bad=1; next }
        /^      HUZF_ENABLE_FAIL2BAN: "(true|false)"$/ { if (!allowed["environment"]) bad=1; next }
        /^      HUZF_WEB_LISTEN: "127\.0\.0\.1"$/ { if (!allowed["environment"] || web_listen++) bad=1; next }
        /^      HUZF_SUB_LISTEN: "127\.0\.0\.1"$/ { if (!allowed["environment"] || sub_listen++) bad=1; next }
        { bad=1 }
        END { if (top != 1 || service != 1 || image != 1 || container_name != 1 || restart != 1 || network_mode != 1 || tty != 1 || username > 1 || password > 1 || web_listen != 1 || sub_listen != 1 || bad) exit 1 }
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
        /^      XRAY_VMESS_AEAD_FORCED: "false"$/ { if (!allowed["environment"]) bad=1; next }
        /^      HUZF_ENABLE_FAIL2BAN: "(true|false)"$/ { if (!allowed["environment"]) bad=1; next }
        /^      - "127\.0\.0\.1:2053:2053\/tcp"$/ { if (!allowed["ports"] || panel++) bad=1; next }
        /^      - "127\.0\.0\.1:2096:2096\/tcp"$/ { if (!allowed["ports"] || subpage++) bad=1; next }
        /^      - "39000-39999:39000-39999\/(tcp|udp)"$/ { if (!allowed["ports"]) bad=1; next }
        /^      - "127\.0\.0\.1:[0-9]{1,5}:[0-9]{1,5}(\/(tcp|udp))?"$/ { if (!allowed["ports"]) bad=1; next }
        { bad=1 }
        END { if (top != 1 || service != 1 || image != 1 || container_name != 1 || restart != 1 || tty != 1 || panel != 1 || subpage != 1 || !allowed["environment"] || bad) exit 1 }
    ' "$1"
}

upgrade_compose() {
    awk -v legacy="$2" '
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

command -v docker >/dev/null 2>&1 || fail 'Docker CLI is required.'
command -v curl >/dev/null 2>&1 || fail 'curl is required for panel readiness checks.'
docker compose version >/dev/null 2>&1 || fail 'Docker Compose plugin is required.'
docker info >/dev/null 2>&1 || fail 'Docker daemon is unavailable.'

if container_owner=$(docker inspect --format '{{ index .Config.Labels "com.docker.compose.project.config_files" }}' huzf-baota 2>/dev/null); then
    [[ "$container_owner" == "$compose_file" ]] || fail "Container huzf-baota already exists and is not owned by ${compose_file}; leaving it untouched."
fi

mkdir -p -- "$install_dir" "$install_dir/db" "$install_dir/cert" "$install_dir/acme"

if [[ -e "$compose_file" || -L "$compose_file" ]]; then
    [[ -f "$compose_file" && ! -L "$compose_file" ]] || fail "${compose_file} must be a regular file, not a symlink."
    if validate_host_compose "$compose_file"; then
        legacy=0
    elif validate_legacy_compose "$compose_file"; then
        legacy=1
    else
        fail 'Compose file contains unsupported or privileged configuration; only reviewed container settings are accepted.'
    fi
    candidate_compose="$compose_file"
    if ((legacy)) || grep -q '^    image: ghcr\.io/mr-huzhifei/huzfvpn-new:' "$compose_file"; then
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
      HUZF_USERNAME: "huzf"
      HUZF_PASSWORD: "huzf"
      HUZF_WEB_LISTEN: "127.0.0.1"
      HUZF_SUB_LISTEN: "127.0.0.1"
      XRAY_VMESS_AEAD_FORCED: "false"
      HUZF_ENABLE_FAIL2BAN: "true"
    tty: true
COMPOSE
fi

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

docker compose -f "$candidate_compose" config --quiet || fail 'Docker Compose configuration validation failed; no containers were changed.'
docker compose -f "$candidate_compose" pull || fail 'Image pull failed; existing containers were left running.'

if [[ -n "$temporary_compose" ]]; then
    if [[ -e "$compose_file" ]]; then
        backup_file="${compose_file}.bak.$(date +%Y%m%d%H%M%S)"
        cp -p -- "$compose_file" "$backup_file" || fail 'Could not back up the existing Compose file; leaving it untouched.'
        mv -f -- "$temporary_compose" "$compose_file" || fail 'Could not install the upgraded Compose file; backup retained.'
    else
        mv -n -- "$temporary_compose" "$compose_file" || fail 'Could not install the Compose file.'
        [[ ! -e "$temporary_compose" ]] || fail 'A Compose file appeared during setup; leaving it untouched.'
    fi
    temporary_compose=''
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
