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
    candidate_compose="$compose_file"
else
    temporary_compose="$(mktemp "${install_dir}/.docker-compose.baota.yml.XXXXXX")" || fail 'Could not create a temporary Compose file.'
    candidate_compose="$temporary_compose"
    cat > "$candidate_compose" <<'COMPOSE'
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
      HUZF_ENABLE_FAIL2BAN: "true"
    tty: true
    ports:
      - "127.0.0.1:2053:2053/tcp"
      - "127.0.0.1:2096:2096/tcp"
      - "39000-39999:39000-39999/tcp"
      - "39000-39999:39000-39999/udp"
COMPOSE
fi

for required in \
    '  huzf:' \
    'container_name: huzf-baota' \
    '"127.0.0.1:2053:2053/tcp"' \
    '"127.0.0.1:2096:2096/tcp"' \
    './db:/etc/huzf' \
    './cert:/root/cert' \
    './acme:/root/.acme.sh'; do
    grep -Fq -- "$required" "$candidate_compose" || fail "Compose file is missing required loopback binding or persistent mount: ${required}"
done
grep -Eq '^    image: ghcr\.io/mr-huzhifei/huzfvpn:(latest|v?[0-9]+\.[0-9]+\.[0-9]+)$' "$candidate_compose" || fail 'Compose file must use the Huzf image with latest or a stable semver tag.'

awk '
    /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
    /^services:$/ { if (top++) bad=1; next }
    /^  huzf:$/ { if (service++) bad=1; next }
    /^    image: ghcr\.io\/mr-huzhifei\/huzfvpn:(latest|v?[0-9]+\.[0-9]+\.[0-9]+)$/ { if (!service || image++) bad=1; next }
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
    /^      - "127\.0\.0\.1:2053:2053\/tcp"$/ { if (!allowed["ports"]) bad=1; panel++; next }
    /^      - "127\.0\.0\.1:2096:2096\/tcp"$/ { if (!allowed["ports"]) bad=1; subpage++; next }
    /^      - "39000-39999:39000-39999\/tcp"$/ { if (!allowed["ports"]) bad=1; next }
    /^      - "39000-39999:39000-39999\/udp"$/ { if (!allowed["ports"]) bad=1; next }
    /^      - "127\.0\.0\.1:[0-9]{1,5}:[0-9]{1,5}(\/(tcp|udp))?"$/ { if (!allowed["ports"]) bad=1; next }
    { bad=1 }
    END { if (top != 1 || service != 1 || image != 1 || container_name != 1 || restart != 1 || tty != 1 || panel != 1 || subpage != 1 || bad) exit 1 }
' "$candidate_compose" || fail 'Compose file contains unsupported or privileged configuration; only reviewed container settings and explicit port mappings are accepted.'

# Upgrade an existing installer Compose file without replacing unrelated settings.
# The accepted Compose schema above rejects unknown configuration before this edit.
if ! grep -Fq -- '"39000-39999:39000-39999/tcp"' "$candidate_compose" && ! grep -Fq -- '"39000-39999:39000-39999/udp"' "$candidate_compose"; then
    temporary_compose="$(mktemp "\${install_dir}/.docker-compose.baota.yml.XXXXXX")" || fail 'Could not create a temporary Compose upgrade file.'
    awk '
        { print }
        /^      - "127\.0\.0\.1:2096:2096\/tcp"$/ {
            print "      - \"39000-39999:39000-39999/tcp\""
            print "      - \"39000-39999:39000-39999/udp\""
        }
    ' "$candidate_compose" > "$temporary_compose" || fail 'Could not add the inbound port range.'
    candidate_compose="$temporary_compose"
fi

# Reject a partial TCP/UDP range configuration.
if grep -Fq -- '"39000-39999:39000-39999/tcp"' "$candidate_compose" && ! grep -Fq -- '"39000-39999:39000-39999/udp"' "$candidate_compose"; then
    fail 'Compose has the inbound TCP range but is missing its UDP range.'
fi
if grep -Fq -- '"39000-39999:39000-39999/udp"' "$candidate_compose" && ! grep -Fq -- '"39000-39999:39000-39999/tcp"' "$candidate_compose"; then
    fail 'Compose has the inbound UDP range but is missing its TCP range.'
fi

docker compose -f "$candidate_compose" config --quiet || fail 'Docker Compose configuration validation failed; no containers were changed.'

if [[ -n "$temporary_compose" ]]; then
    if [[ -e "$compose_file" ]]; then
        backup_file="\${compose_file}.bak.$(date +%Y%m%d%H%M%S)"
        cp -p -- "$compose_file" "$backup_file" || fail 'Could not back up the existing Compose file; leaving it untouched.'
        mv -f -- "$temporary_compose" "$compose_file" || fail 'Could not install the upgraded Compose file; backup retained.'
    else
        mv -n -- "$temporary_compose" "$compose_file" || fail 'Could not install the Compose file.'
        [[ ! -e "$temporary_compose" ]] || fail 'A Compose file appeared during setup; leaving it untouched.'
    fi
    temporary_compose=''
    candidate_compose="$compose_file"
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
printf 'Client inbound range: TCP and UDP 39000-39999 (same host/container ports).\n'
printf 'Set Huzf inbound listen ports within 39000-39999, then allow this range in Baota Firewall and your cloud security group.\n'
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
