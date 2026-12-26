#!/bin/sh
# Single-file native Huzf installer. Run with sh or bash, including on Alpine.
set -eu
export LC_ALL=C
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
usage() {
    cat <<'HELP'
Usage: sh install-native.sh [vX.Y.Z | dev-latest | --check | --help]
  Fresh install: verified release, SQLite, HTTPS. Existing: TLS/port repair
  only, preserving the installed version, credentials, API tokens and path.
  --check validates the configuration and local certificate without installing
  packages, requesting a certificate, writing settings or restarting services.
  HUZF_PANEL_PORT=443         Local TCP listener (e.g. 24443 for direct access)
  HUZF_SSL_PUBLIC_PORT=...    External port in URL only, defaults to local port
  HUZF_DOMAIN=panel.example.org  or  HUZF_SERVER_IP=<public IPv4>
  HUZF_TLS_MODE=auto | files | dns | http | self-signed
    files: HUZF_CERT_FILE and HUZF_KEY_FILE (absolute paths to PEM files)
           HUZF_CA_FILE optional private trust anchor on the server
    dns:   domain, HUZF_DNS_CREDENTIALS (root-only Certbot plugin INI)
           HUZF_DNS_PLUGIN=cloudflare by default. No inbound 80/443 required.
    http:  domain or public IP. Requires public TCP 80 routed here and free.
    dns/http: installed Certbot, HUZF_ACME_EMAIL and HUZF_ACME_AGREE_TOS=1.
    self-signed: encrypted but not publicly trusted. Check the fingerprint.
  Auto uses provided files, DNS credentials, saved configuration, or a local
  IP certificate for a new IP-only install. No fallback on validation failure.
  New login: huzf plus a random password in /etc/huzf/install-result.env.
  A high external port requires a real TCP mapping or matching local port.
HELP
}
valid_port() {
    case "$1" in ''|0*|*[!0-9]*|??????*) return 1 ;; esac
    [ "$1" -le 65535 ]
}
valid_domain() {
    case "$1" in ''|*[!a-zA-Z0-9.-]*|*..*|.*|*.|*.-*|*-.*|-*|*-) return 1 ;; esac
    printf '%s\n' "$1" | awk -F. '
        NF < 2 || length($0) > 253 || $NF !~ /[a-zA-Z]/ {exit 1}
        {for(i=1;i<=NF;i++) if(length($i)>63) exit 1}'
}
safe_path() {
    case "$1" in /|*//*|*/../*|*/..|*/./*|*/.|*[!a-zA-Z0-9_./@+-]*) return 1 ;; /*) return 0 ;; *) return 1 ;; esac
}

shell_quote() {
    escaped=$(printf '%s' "$1" | sed "s/'/'\\\\''/g") || return 1
    printf "'%s'" "$escaped"
}

valid_public_ipv4() {
    printf '%s\n' "${1:-}" | awk -F. '
        NR != 1 || NF != 4 { exit 1 }
        {
            for (i = 1; i <= 4; i++) {
                if ($i !~ /^[0-9]+$/ || $i ~ /^0[0-9]/ || $i + 0 > 255) exit 1
                octet[i] = $i + 0
            }
            a = octet[1]; b = octet[2]; c = octet[3]; d = octet[4]
            if (a == 0 || a == 10 || a == 127 || a >= 224 ||
                (a == 100 && b >= 64 && b <= 127) ||
                (a == 169 && b == 254) ||
                (a == 172 && b >= 16 && b <= 31) ||
                (a == 192 && b == 168) ||
                (a == 192 && b == 0 && (c == 0 || c == 2)) ||
                (a == 192 && b == 88 && c == 99) ||
                (a == 198 && (b == 18 || b == 19)) ||
                (a == 198 && b == 51 && c == 100) ||
                (a == 203 && b == 0 && c == 113) ||
                (a == 255 && b == 255 && c == 255 && d == 255)) exit 1
        }
    '
}

detect_public_ipv4() {
    if [ -n "${HUZF_SERVER_IP:-}" ]; then
        valid_public_ipv4 "$HUZF_SERVER_IP" || fail 'HUZF_SERVER_IP must be a public IPv4 address.'
        printf '%s\n' "$HUZF_SERVER_IP"
        return 0
    fi
    for ip_url in \
        https://api4.ipify.org \
        https://ipv4.icanhazip.com \
        https://v4.api.ipinfo.io/ip \
        https://ipv4.myexternalip.com/raw \
        https://4.ident.me \
        https://check-host.net/ip; do
        ip_response=$(curl -4 -fsS --connect-timeout 5 --max-time 8 "$ip_url" 2>/dev/null) || ip_response=''
        ip_response=$(printf '%s' "$ip_response" | tr -d '[:space:]')
        if valid_public_ipv4 "$ip_response"; then
            printf '%s\n' "$ip_response"
            return 0
        fi
    done
    fail 'Could not detect the public IPv4 address. Set HUZF_SERVER_IP and retry.'
}

append_managed_block() {
    managed_file=$1
    managed_marker=$2
    managed_block=$3
    touch "$managed_file" || return 1
    managed_target=$(readlink -f -- "$managed_file") || return 1
    if grep -Fq "$managed_marker" "$managed_target"; then
        return 0
    fi
    managed_temp=$(mktemp "${managed_target}.tmp.XXXXXX") || return 1
    if ! cp -p -- "$managed_target" "$managed_temp" ||
        ! printf '\n%s\n' "$managed_marker" >> "$managed_temp" ||
        ! cat -- "$managed_block" >> "$managed_temp"; then
        rm -f -- "$managed_temp"
        return 1
    fi
    if ! mv -f -- "$managed_temp" "$managed_target"; then
        rm -f -- "$managed_temp"
        return 1
    fi
}

configure_root_shell() {
    if [ "$native_os" = alpine ]; then
        shell_block=$(mktemp) || return 1
        printf '%s\n' 'PS1="\[\e[1;36m\]\t\[\e[0m\] \[\e[1;35m\]\u\[\e[1;34m\]@hzf\[\e[0m\]:\[\e[1;37m\]\w\[\e[0m\]\$ "' > "$shell_block" || {
            rm -f "$shell_block"
            return 1
        }
        append_managed_block /root/.ashrc '# Huzf managed Alpine ash prompt' "$shell_block" || {
            rm -f "$shell_block"
            return 1
        }
        printf 'export ENV="/root/.ashrc"\n' > "$shell_block" || {
            rm -f "$shell_block"
            return 1
        }
        append_managed_block /root/.profile '# Huzf managed Alpine ash prompt' "$shell_block"
        shell_status=$?
        rm -f "$shell_block"
        return "$shell_status"
    fi

    shell_block=$(mktemp) || return 1
    printf '%s\n' 'case "$-" in *i*) PS1="root@\h:\w# ";; esac' > "$shell_block" || {
        rm -f "$shell_block"
        return 1
    }
    append_managed_block /root/.bashrc '# Huzf managed root prompt' "$shell_block" || {
        rm -f "$shell_block"
        return 1
    }
    if ! cat > "$shell_block" <<'PROFILE'
if [ -n "${BASH_VERSION:-}" ] && [ -f /root/.bashrc ]; then . /root/.bashrc; fi
PROFILE
    then
        rm -f "$shell_block"
        return 1
    fi
    printf 'case "$-" in *i*) PS1="root@%s:\\w# "; export PS1;; esac\n' "$(hostname)" >> "$shell_block" || {
        rm -f "$shell_block"
        return 1
    }
    append_managed_block /root/.profile '# Huzf managed root prompt' "$shell_block" || {
        rm -f "$shell_block"
        return 1
    }
    append_managed_block /root/.bash_profile '# Huzf managed root prompt' "$shell_block"
    shell_status=$?
    rm -f "$shell_block"
    return "$shell_status"
}

configure_timezone() {
    [ -r /usr/share/zoneinfo/Asia/Shanghai ] || fail 'Shanghai timezone data is unavailable.'
    ln -snf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime || fail 'Could not select Asia/Shanghai timezone.'
    printf 'Asia/Shanghai\n' > /etc/timezone || fail 'Could not save the timezone setting.'
    configure_root_shell || fail 'Could not configure the root login prompt.'
}

is_port_in_use() {
    port=${1:-}
    case "$port" in
        ''|*[!0-9]*) return 1 ;;
    esac
    [ "$port" -ge 1 ] 2>/dev/null && [ "$port" -le 65535 ] 2>/dev/null || return 1
    if command -v ss >/dev/null 2>&1; then
        ss -H -ltn 2>/dev/null | awk -v port="$port" '
            function endpoint_port(endpoint) {
                if (endpoint ~ /]:[0-9]+$/) { sub(/^.*]:/, "", endpoint); return endpoint + 0 }
                sub(/^.*:/, "", endpoint); return endpoint + 0
            }
            endpoint_port($4) == port { busy=1 }
            END { exit !busy }
        '
        return
    fi
    if command -v netstat >/dev/null 2>&1; then
        netstat -lnt 2>/dev/null | awk -v port="$port" '
            function endpoint_port(endpoint) {
                if (endpoint ~ /]:[0-9]+$/) { sub(/^.*]:/, "", endpoint); return endpoint + 0 }
                sub(/^.*:/, "", endpoint); return endpoint + 0
            }
            endpoint_port($4) == port { busy=1 }
            END { exit !busy }
        '
        return
    fi
    command -v lsof >/dev/null 2>&1 && lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1
}

# Verify the leaf, chain, validity interval, server purpose and matching key.
# Public certificates must chain to the OS store, never to the supplied leaf.
valid_pair() (
    chain=$1 key=$2 trust=$3
    [ -f "$chain" ] && [ -s "$chain" ] && [ -f "$key" ] && [ -s "$key" ] || return 1
    case "$(stat -Lc '%a' "$key")" in 400|440|600|640) ;; *) return 1 ;; esac
    openssl x509 -in "$chain" -noout -checkend "$4" >/dev/null || return 1
    openssl x509 -in "$chain" -noout -ext basicConstraints | grep -q 'CA:TRUE' && return 1
    openssl x509 -in "$chain" -noout -ext subjectAltName | grep -q "$san_type" || return 1
    pub=$(openssl x509 -in "$chain" -pubkey -noout) || return 1
    priv=$(openssl pkey -in "$key" -passin pass: -pubout) || return 1
    [ -n "$pub" ] && [ "$pub" = "$priv" ] || return 1
    set -- -purpose sslserver "$verify_flag" "$host" -untrusted "$chain"
    if [ -n "$trust" ]; then set -- "$@" -CAfile "$trust"; fi
    openssl verify "$@" "$chain" >/dev/null
)
fingerprint() {
    openssl x509 -in "$1" -noout -sha256 -fingerprint
}
check_listener() (
    set -- -connect "127.0.0.1:$local_port" -verify_return_error "$verify_flag" "$host" -showcerts
    if [ "$kind" = DNS ]; then set -- "$@" -servername "$host"; fi
    if [ -n "$ca_file" ]; then set -- "$@" -CAfile "$ca_file"; fi
    timeout 6 openssl s_client "$@" </dev/null >"$tmp/peer" 2>"$tmp/tls.log" || return 1
    served=$(fingerprint "$tmp/peer") || return 1
    [ -n "$served" ] && [ "$served" = "$expected_fp" ]
)
prepare_self_signed() {
    cert_dir=${HUZF_SELF_SIGNED_CERT_DIR:-/root/cert/huzf-self-signed}
    safe_path "$cert_dir" || fail 'Unsafe HUZF_SELF_SIGNED_CERT_DIR.'
    cert_file="$cert_dir/current/fullchain.pem"
    key_file="$cert_dir/current/privkey.pem"
    ca_file=$cert_file
    for path in "$cert_dir" "$cert_dir/current" "$cert_file" "$key_file"; do
        [ ! -L "$path" ] || fail "Symlink refused in self-signed path: $path"
    done
    [ ! -e "$cert_dir/current" ] || [ -d "$cert_dir/current" ] || fail 'Expected a certificate directory.'
    if [ -d "$cert_dir/current" ] && valid_pair "$cert_file" "$key_file" "$ca_file" 2592000 2>/dev/null &&
        openssl x509 -in "$cert_file" -noout -ext basicConstraints | grep -q 'CA:FALSE' &&
        openssl x509 -in "$cert_file" -noout -ext extendedKeyUsage | grep -q 'TLS Web Server Authentication'; then
        return
    fi
    if [ "$check_only" = 1 ]; then
        printf 'Self-signed certificate would be generated or rotated.\n'
        return
    fi
    [ ! -e "$cert_dir" ] || [ "$(stat -c '%u:%a' "$cert_dir")" = 0:700 ] ||
        fail 'Use a dedicated self-signed directory owned by root, mode 0700.'
    mkdir -p "$cert_dir"
    stage=$(mktemp -d "$cert_dir/.new.XXXXXXXX")
    cat >"$tmp/ssl.cnf" <<EOF
[req]
prompt=no
distinguished_name=subject
x509_extensions=server
[subject]
CN=Huzf Panel
[server]
basicConstraints=critical,CA:FALSE
keyUsage=critical,digitalSignature
extendedKeyUsage=serverAuth
subjectAltName=$kind:$host
subjectKeyIdentifier=hash
EOF
    openssl req -config "$tmp/ssl.cnf" -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
        -nodes -sha256 -days 365 -keyout "$stage/privkey.pem" -out "$stage/fullchain.pem" ||
        fail 'OpenSSL failed to generate the server certificate.'
    chmod 600 "$stage/privkey.pem"
    chmod 644 "$stage/fullchain.pem"
    valid_pair "$stage/fullchain.pem" "$stage/privkey.pem" "$stage/fullchain.pem" 2592000 ||
        fail 'Generated TLS certificate or key failed verification.'
}
prepare_acme() {
    command -v certbot >/dev/null 2>&1 || fail 'Install Certbot and the selected DNS plugin (for dns) before running this mode.'
    acme_name=huzf-$host
    lineage=/etc/letsencrypt/live/$acme_name
    cert_file=$lineage/fullchain.pem
    key_file=$lineage/privkey.pem
    set -- certonly --non-interactive --cert-name "$acme_name" --keep-until-expiring
    if [ "$mode" = dns ]; then
        [ "$kind" = DNS ] || fail 'DNS-01 requires a domain. It cannot validate an IP address.'
        plugin=${HUZF_DNS_PLUGIN:-cloudflare}
        case "$plugin" in ''|*[!a-z0-9-]*) fail 'Invalid Certbot DNS plugin name.' ;; esac
        ini=${HUZF_DNS_CREDENTIALS:-}
        if ! { safe_path "$ini" && [ -f "$ini" ] && [ -s "$ini" ] && [ ! -L "$ini" ]; }; then
            fail 'Set HUZF_DNS_CREDENTIALS to an absolute, persistent Certbot INI file.'
        fi
        case "$(stat -c '%u:%a' "$ini")" in 0:400|0:600) ;; *) fail 'Certbot INI must be root-owned and mode 0600 or 0400.' ;; esac
        wait_dns=${HUZF_DNS_WAIT:-60}
        case "$wait_dns" in ''|*[!0-9]*|?????*) fail 'Invalid HUZF_DNS_WAIT.' ;; esac
        set -- "$@" "--dns-$plugin" "--dns-$plugin-credentials" "$ini" \
            "--dns-$plugin-propagation-seconds" "$wait_dns" -d "$host"
    else
        [ "$local_port" != 80 ] || fail 'Standalone ACME needs TCP 80 at every renewal.'
        is_port_in_use 80 && fail 'TCP 80 is occupied. Use dns or files instead.'
        set -- "$@" --standalone --preferred-challenges http
        if [ "$kind" = IP ]; then
            certbot --help all | grep -q -- '--ip-address' || fail 'Use Certbot with --ip-address support (5.4+ recommended).'
            set -- "$@" --preferred-profile shortlived --ip-address "$host"
        else
            set -- "$@" -d "$host"
        fi
    fi
    if ! { [ -n "${HUZF_ACME_EMAIL:-}" ] && [ "${HUZF_ACME_AGREE_TOS:-}" = 1 ]; }; then
        fail 'Provide HUZF_ACME_EMAIL and accept the CA terms with HUZF_ACME_AGREE_TOS=1.'
    fi
    [ "$check_only" = 0 ] || return 0
    certbot "$@" --agree-tos --email "$HUZF_ACME_EMAIL" || fail 'ACME issuance failed. No downgrade to self-signed TLS.'
}

download() {
    curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 15 \
        --max-time 600 -o "$2" "$1" || fail "Download failed: $1"
}
prepare_release() {
    case "$(uname -m)" in
        x86_64|amd64) arch=amd64 ;; i?86|x86) arch=386 ;;
        aarch64|arm64) arch=arm64 ;; armv7*|armv8*) arch=armv7 ;;
        armv6*) arch=armv6 ;; armv5*) arch=armv5 ;; s390x) arch=s390x ;;
        *) fail 'Unsupported CPU architecture.' ;;
    esac
    repo=Mr-huzhifei/Huzfvpn-new
    releases=https://github.com/$repo/releases
    if [ -z "$version" ]; then
        effective=$(curl -fsSIL --proto '=https' --proto-redir '=https' --retry 3 --max-time 60 \
            -o /dev/null -w '%{url_effective}' "$releases/latest") || fail 'Could not find the latest release. Specify a version tag.'
        version=${effective##*/tag/}
    fi
    valid_version "$version" || fail 'Invalid release tag.'
    asset=huzf-linux-$arch.tar.gz
    printf 'Downloading Huzf %s (%s)...\n' "$version" "$arch"
    download "$releases/download/$version/$asset.sha256" "$tmp/checksum"
    sum=$(awk 'NR==1 {print $1}' "$tmp/checksum")
    [ "${#sum}" = 64 ] || fail 'Malformed release checksum.'
    case "$sum" in *[!0-9a-fA-F]*) fail 'Malformed release checksum.' ;; esac
    download "$releases/download/$version/$asset" "$tmp/release.tgz"
    (cd "$tmp" && printf '%s  release.tgz\n' "$sum" | sha256sum -c -) || fail 'Release checksum mismatch.'
    mkdir "$tmp/release"
    tar -xzf "$tmp/release.tgz" -C "$tmp/release" --no-same-owner || fail 'Could not extract the release.'
    pkg=$tmp/release/huzf
    for file in huzf huzf.sh "bin/xray-linux-$arch"; do
        if ! { [ -s "$pkg/$file" ] && [ ! -L "$pkg/$file" ]; }; then
            fail "Release is missing $file."
        fi
        chmod 755 "$pkg/$file"
    done
    if [ -f "$pkg/bin/mtg-linux-$arch" ]; then chmod 755 "$pkg/bin/mtg-linux-$arch"; fi
    case "$arch" in
        armv*) mv "$pkg/bin/xray-linux-$arch" "$pkg/bin/xray-linux-arm32"
            if [ -f "$pkg/bin/mtg-linux-$arch" ]; then mv "$pkg/bin/mtg-linux-$arch" "$pkg/bin/mtg-linux-arm"; fi ;;
    esac
    if [ "$native_os" = alpine ]; then
        ref=$version
        if [ "$ref" = dev-latest ]; then ref=main; fi
        # The Linux archive includes systemd units but not the OpenRC service.
        download "https://raw.githubusercontent.com/$repo/$ref/huzf.rc" "$tmp/huzf.rc"
        if [ "$version" = v2.0.0 ]; then
            printf '%s  %s\n' 7b98fbea31419201a5f7586ddf7b9716fccb40be00e5058749593b93e567253c "$tmp/huzf.rc" | sha256sum -c - || fail 'OpenRC service checksum mismatch.'
        fi
        grep -q '^#!/sbin/openrc-run' "$tmp/huzf.rc" || fail 'Invalid OpenRC service.'
        sh -n "$tmp/huzf.rc" || fail 'Invalid OpenRC script.'
    else
        [ -s "$pkg/huzf.service.debian" ] || fail 'Missing systemd unit.'
    fi
}
valid_version() {
    case "$1" in *[!a-zA-Z0-9.+-]*) return 1 ;; esac
    printf '%s\n' "$1" | grep -Eq '^(v[0-9]+\.[0-9]+\.[0-9]+([-+][a-zA-Z0-9.-]+)?|dev-latest)$'
}
service_cmd() {
    if [ "$native_os" = alpine ]; then
        rc-service huzf "$1"
    elif [ "$1" = status ]; then
        systemctl is-active --quiet huzf
    else
        systemctl "$1" huzf
    fi
}
install_release() {
    install -d -m 755 /usr/local /var/log/huzf
    mv "$pkg" "$folder"
    install -m 755 "$folder/huzf.sh" /usr/bin/huzf
    if [ "$native_os" = alpine ]; then
        install -m 755 "$tmp/huzf.rc" "$service_file"
    else
        install -m 644 "$folder/huzf.service.debian" "$service_file"
        systemctl daemon-reload
    fi
}
persist_port() {
    env_stage=$(mktemp "$env_file.tmp.XXXXXXXX")
    if [ -f "$env_file" ]; then
        awk '!/^[[:space:]]*(export[[:space:]]+)?(HUZF_PORT|XUI_PORT)=/' "$env_file" >"$env_stage"
    fi
    printf 'HUZF_PORT=%s\nXUI_PORT=%s\n' "$local_port" "$local_port" >>"$env_stage"
    chmod 600 "$env_stage"
    mv -f "$env_stage" "$env_file"
}

# Back up only the paths touched by this operation, with the SQLite writer stopped.
snapshot() {
    for target in "$@"; do
        [ ! -L "$target" ] || fail "Refusing to replace a symlink: $target"
        if [ -e "$target" ]; then
            [ -f "$target" ] || fail "Expected a regular file: $target"
            mkdir -p "$backup${target%/*}"
            cp -p "$target" "$backup$target"
        fi
        printf '%s\n' "$target" >>"$backup/paths"
    done
}
restore_listener() {
    service_cmd start 9>&- || return 1
    [ -s "$state" ] || return 0
    local_port=$(saved local)
    host=$(saved host)
    kind=$(saved kind)
    ca_file=$(saved ca)
    if [ "$kind" = DNS ]; then verify_flag=-verify_hostname; else verify_flag=-verify_ip; fi
    expected_fp=$(fingerprint "$(saved cert)") || return 1
    n=0
    until check_listener; do
        n=$((n+1))
        [ "$n" -lt 20 ] || return 1
        sleep 1
    done
    printf 'Previous TLS listener verified on TCP %s.\n' "$local_port" >&2
}
cleanup() {
    rc=$?
    trap - EXIT HUP INT TERM
    set +e
    if [ "$committed" != 1 ]; then
        if [ "$changing" = 1 ]; then
            warn 'Deployment failed. Rolling back panel settings.'
            ok=1
            if service_cmd status >/dev/null 2>&1; then service_cmd stop || ok=0; fi
            if [ "$ok" = 1 ]; then
                while IFS= read -r path; do
                    if [ -f "$backup$path" ]; then
                        cp -p "$backup$path" "$path" || ok=0
                    else
                        rm -f "$path" || ok=0
                    fi
                done <"$backup/paths"
                if [ "$rotating" = 1 ]; then
                    if [ -d "$cert_dir/current" ]; then mv "$cert_dir/current" "$cert_dir/.failed-$$" || ok=0; fi
                    if [ -d "$previous" ]; then mv "$previous" "$cert_dir/current" || ok=0; fi
                fi
                if [ "$fresh" = 1 ] && [ -d "$folder" ]; then
                    mv "$folder" "$backup/failed-install" || ok=0
                    if [ "$native_os" = debian ]; then systemctl daemon-reload || ok=0; fi
                fi
            fi
            if [ "$ok" != 1 ]; then
                warn "Rollback incomplete. Inspect $backup before restarting."
                was_active=0
            fi
        fi
        if [ "$was_active" = 1 ]; then restore_listener || warn 'Could not verify the previous service. Check its logs.'; fi
        if [ -n "$backup" ]; then warn "Recovery data: $backup"; fi
    elif [ -n "$backup" ]; then
        rm -rf -- "$backup"
    fi
    if [ -n "$stage" ]; then rm -rf -- "$stage"; fi
    if [ -n "$env_stage" ]; then rm -f "$env_stage"; fi
    rm -rf -- "$tmp"
    exit "$rc"
}
configure_renewal() {
    # Keep the hook scoped to the current lineage. A switch to files or
    # self-signed mode clears the lineage from the state file.
    mkdir -p /etc/letsencrypt/renewal-hooks/deploy
    cat >"$tmp/deploy" <<'HOOK'
#!/bin/sh
# Managed by Huzf native TLS
set -eu
state=/etc/huzf/native-tls.conf
[ -s "$state" ] && [ -n "${RENEWED_LINEAGE:-}" ] || exit 0
grep -Fxq "lineage=$RENEWED_LINEAGE" "$state" || exit 0
if [ -f /etc/alpine-release ]; then
    rc-service huzf status >/dev/null 2>&1 || exit 0
    exec rc-service huzf restart
else
    systemctl is-active --quiet huzf || exit 0
    exec systemctl restart huzf
fi
HOOK
    install -m 700 "$tmp/deploy" "$hook"
    if [ "$native_os" = alpine ]; then
        mkdir -p /etc/periodic/hourly
        cat >"$tmp/renew" <<'CRON'
#!/bin/sh
# Managed by Huzf native TLS
set -eu
state=/etc/huzf/native-tls.conf
[ -s "$state" ] || exit 0
lineage=$(sed -n 's/^lineage=//p' "$state")
[ -n "$lineage" ] || exit 0
exec certbot renew --quiet --cert-name "${lineage##*/}"
CRON
        install -m 700 "$tmp/renew" "$periodic"
        rc-update add crond default
        rc-service crond status >/dev/null 2>&1 || rc-service crond start
    elif systemctl cat certbot.timer >/dev/null 2>&1; then
        systemctl enable --now certbot.timer
    elif ! systemctl is-active --quiet snap.certbot.renew.timer; then
        fail 'No supported Certbot renewal timer detected. Enable certbot.timer or use files with your own renewer.'
    fi
}
save_results() {
    base_path=$(printf '%s\n' "$settings" | sed -n 's/^webBasePath: //p')
    case "$base_path" in /*) ;; *) fail 'Invalid panel base path.' ;; esac
    access_url=https://$host:$public_port$base_path
    {
        if [ "$fresh" = 1 ]; then
            for prefix in HUZF XUI; do
                printf '%s_USERNAME=%s\n%s_PASSWORD=%s\n%s_DB_TYPE=sqlite\n' \
                    "$prefix" "$(shell_quote "$panel_username")" "$prefix" "$(shell_quote "$panel_password")" "$prefix"
                if [ -n "$api_token" ]; then printf '%s_API_TOKEN=%s\n' "$prefix" "$(shell_quote "$api_token")"; fi
            done
        elif [ -f "$result" ]; then
            awk '!/^(HUZF|XUI)_(PANEL_PORT|WEB_BASE_PATH|ACCESS_URL|SSL_PUBLIC_PORT)=/' "$result"
        fi
        for prefix in HUZF XUI; do
            printf '%s_PANEL_PORT=%s\n%s_SSL_PUBLIC_PORT=%s\n' "$prefix" "$local_port" "$prefix" "$public_port"
            printf '%s_WEB_BASE_PATH=%s\n%s_ACCESS_URL=%s\n' "$prefix" "$(shell_quote "$base_path")" "$prefix" "$(shell_quote "$access_url")"
        done
    } >"$tmp/result"
    {
        printf 'mode=%s\nhost=%s\nkind=%s\nlocal=%s\npublic=%s\n' "$mode" "$host" "$kind" "$local_port" "$public_port"
        printf 'cert=%s\nkey=%s\nca=%s\nlineage=%s\n' "$cert_file" "$key_file" "$ca_file" "$lineage"
    } >"$tmp/state"
    install -m 600 "$tmp/state" "$state"
    install -m 600 "$tmp/result" "$result"
}
saved() {
    if [ -s "$state" ]; then sed -n "s/^$1=//p" "$state"; fi
}

main() {
    [ "$#" -le 1 ] || fail 'Expected at most one version or option. See --help.'
    check_only=0 version=''
    case "${1:-}" in
        --help|-h) usage; return ;;
        --check) check_only=1 ;;
        '') ;;
        *) version=$1; valid_version "$version" || fail 'Use vX.Y.Z, dev-latest or --check.' ;;
    esac
    [ "$(id -u)" -eq 0 ] || fail 'Run as root.'
    [ -r /etc/os-release ] || fail 'Missing /etc/os-release.'
    # shellcheck disable=SC1091
    . /etc/os-release
    case "${ID:-}" in
        debian|ubuntu) native_os=debian; env_file=/etc/default/huzf; service_file=/etc/systemd/system/huzf.service ;;
        alpine) native_os=alpine; env_file=/etc/conf.d/huzf; service_file=/etc/init.d/huzf ;;
        *) fail 'Supported systems: Debian, Ubuntu, Alpine with OpenRC.' ;;
    esac
    folder=/usr/local/huzf
    panel=$folder/huzf
    state=/etc/huzf/native-tls.conf
    result=/etc/huzf/install-result.env
    hook=/etc/letsencrypt/renewal-hooks/deploy/80-huzf-native
    periodic=/etc/periodic/hourly/huzf-native-certbot
    fresh=1
    for path in /etc/huzf "$state" "$folder" "$env_file"; do
        [ ! -L "$path" ] || fail "Refusing a symlink at $path."
    done
    if [ -x "$panel" ]; then
        fresh=0
        [ -z "$version" ] || fail 'Existing panel: use the updater separately, then rerun without a version for TLS repair.'
        if ! { [ -f "$service_file" ] && [ -f /etc/huzf/huzf.db ]; }; then
            fail 'Expected an existing native service and /etc/huzf/huzf.db.'
        fi
    else
        for path in "$folder" /usr/local/x-ui /etc/x-ui/x-ui.db /etc/huzf/huzf.db "$service_file" /usr/bin/huzf "$result" "$state"; do
            if ! { [ ! -e "$path" ] && [ ! -L "$path" ]; }; then
                fail "Existing or partial installation found at $path. No files were replaced."
            fi
        done
    fi
    if ! { [ "${HUZF_DB_TYPE:-${XUI_DB_TYPE:-sqlite}}" = sqlite ] && [ "${HUZF_DB_FOLDER:-${XUI_DB_FOLDER:-/etc/huzf}}" = /etc/huzf ] && [ "${HUZF_MAIN_FOLDER:-${XUI_MAIN_FOLDER:-$folder}}" = "$folder" ]; }; then
        fail 'Only a standard native SQLite installation is supported.'
    fi
    for path in "$env_file" "${env_file%/*}/x-ui" "$folder/.env"; do
        if [ -f "$path" ] && grep -Eq '^[[:space:]]*(export[[:space:]]+)?(HUZF|XUI)_(DB_TYPE|DB_FOLDER|MAIN_FOLDER|DB_DSN)=' "$path"; then
            if grep -E '^[[:space:]]*(export[[:space:]]+)?(HUZF|XUI)_(DB_TYPE|DB_FOLDER|MAIN_FOLDER|DB_DSN)=' "$path" |
                grep -Evq '_(DB_TYPE=sqlite|DB_FOLDER=/etc/huzf|MAIN_FOLDER=/usr/local/huzf|DB_DSN=)$'; then
                fail "Custom database or folder configuration in $path. Refusing to change an unrelated database."
            fi
        fi
    done
    local_port=${HUZF_PANEL_PORT:-${XUI_PANEL_PORT:-}}
    public_port=${HUZF_SSL_PUBLIC_PORT:-${XUI_SSL_PUBLIC_PORT:-}}
    if [ -z "$local_port" ]; then
        local_port=$(saved local)
        if [ -z "$public_port" ]; then public_port=$(saved public); fi
    fi
    local_port=${local_port:-443}
    public_port=${public_port:-$local_port}
    if ! valid_port "$local_port" || ! valid_port "$public_port"; then fail 'Ports must be decimal numbers in 1..65535, without leading zeroes.'; fi
    mode=${HUZF_TLS_MODE:-auto}
    domain=${HUZF_DOMAIN:-}
    cert_file=${HUZF_CERT_FILE:-}
    key_file=${HUZF_KEY_FILE:-}
    ca_file=${HUZF_CA_FILE:-}
    lineage='' saved_acme=0
    if [ "$mode" = auto ]; then
        if [ -n "$cert_file$key_file" ]; then mode=files
        elif [ -n "${HUZF_DNS_CREDENTIALS:-}" ]; then mode=dns
        elif [ -s "$state" ]; then
            mode=$(saved mode)
            case "$mode" in
                files) cert_file=$(saved cert); key_file=$(saved key); ca_file=${ca_file:-$(saved ca)} ;;
                dns|http) saved_acme=1; lineage=$(saved lineage); cert_file=$lineage/fullchain.pem; key_file=$lineage/privkey.pem ;;
                self-signed) old_cert=$(saved cert); HUZF_SELF_SIGNED_CERT_DIR=${HUZF_SELF_SIGNED_CERT_DIR:-${old_cert%/current/fullchain.pem}} ;;
            esac
        elif [ -n "$domain" ]; then
            fail 'For a domain, supply a PEM pair, DNS credentials or explicit HUZF_TLS_MODE=http or self-signed.'
        else mode=self-signed
        fi
    fi
    case "$mode" in
        files) if ! safe_path "$cert_file" || ! safe_path "$key_file"; then fail 'Provide absolute HUZF_CERT_FILE and HUZF_KEY_FILE paths.'; fi
            if [ -n "$ca_file" ] && { ! safe_path "$ca_file" || [ ! -s "$ca_file" ]; }; then
                fail 'Invalid HUZF_CA_FILE.'
            fi ;;
        dns|http|self-signed) [ -z "$ca_file" ] || fail 'HUZF_CA_FILE is only for files mode.'
            if [ "$saved_acme" = 0 ] && [ -n "$cert_file$key_file" ]; then fail 'Certificate paths require files mode.'; fi ;;
        *) fail 'Unknown HUZF_TLS_MODE. See --help.' ;;
    esac
    if [ -z "$domain${HUZF_SERVER_IP:-}" ] && [ -s "$state" ]; then
        case "$(saved kind)" in DNS) domain=$(saved host) ;; IP) HUZF_SERVER_IP=$(saved host) ;; esac
    fi
    if [ -n "$domain" ]; then valid_domain "$domain" || fail 'Use a DNS name without protocol, wildcard, port or path.'; fi
    if [ -n "${HUZF_SERVER_IP:-}" ]; then valid_public_ipv4 "$HUZF_SERVER_IP" || fail 'Invalid public IPv4.'; fi
    if [ "$mode" = dns ] && [ -z "$domain" ]; then fail 'DNS-01 needs HUZF_DOMAIN.'; fi
    if [ "$check_only" = 0 ]; then
        case "$native_os" in
            debian)
                if ! { command -v systemctl >/dev/null && [ -d /run/systemd/system ]; }; then
                    fail 'systemd is required.'
                fi
                apt-get update
                DEBIAN_FRONTEND=noninteractive TZ=Asia/Shanghai apt-get install -y bash curl openssl ca-certificates tzdata iproute2 util-linux tar
                ;;
            alpine)
                if ! command -v rc-service >/dev/null || ! command -v rc-update >/dev/null; then fail 'OpenRC is required.'; fi
                apk add --no-cache bash curl openssl ca-certificates tzdata iproute2 iproute2-ss tar coreutils flock
                ;;
        esac
    fi
    command -v openssl >/dev/null || fail 'Install OpenSSL for validation.'
    umask 077
    tmp=$(mktemp -d /tmp/huzf-install.XXXXXXXX)
    committed=0 changing=0 was_active=0 rotating=0 stage='' previous='' backup='' env_stage=''
    trap cleanup EXIT
    trap 'exit 129' HUP
    trap 'exit 130' INT
    trap 'exit 143' TERM
    if [ "$check_only" = 0 ]; then
        exec 9>/run/huzf-native-install.lock
        flock -n 9 || fail 'Another native installation is running.'
        ss -H -ltn >/dev/null || fail 'Cannot inspect listening ports.'
        if [ "$fresh" = 1 ] && is_port_in_use "$local_port"; then fail "TCP $local_port is already in use."; fi
    fi
    if [ -n "$domain" ]; then
        host=$(printf '%s' "$domain" | tr '[:upper:]' '[:lower:]')
        kind=DNS verify_flag=-verify_hostname san_type='DNS:'
    else
        host=$(detect_public_ipv4)
        kind=IP verify_flag=-verify_ip san_type='IP Address:'
    fi
    printf 'TLS mode: %s | host: %s | local TCP: %s | public TCP: %s\n' "$mode" "$host" "$local_port" "$public_port"
    case "$mode" in
        self-signed)
            warn 'Self-signed TLS is not publicly trusted. Verify the fingerprint on each client.'
            prepare_self_signed ;;
        dns|http)
            if [ "$saved_acme" = 1 ]; then
                [ "$lineage" = "/etc/letsencrypt/live/huzf-$host" ] || fail 'Host changed. Provide explicit ACME settings to issue a new certificate.'
            else
                prepare_acme
            fi ;;
    esac
    if [ "$mode" = files ] || [ "$saved_acme" = 1 ] || { [ "$check_only" = 0 ] && [ -z "$stage" ]; }; then
        valid_pair "$cert_file" "$key_file" "$ca_file" 3600 ||
            fail 'TLS validation failed. Check SAN, dates, full chain, CA trust, private key permissions (0600/0640) and key match.'
    fi
    if [ "$check_only" = 1 ]; then
        printf 'Preflight passed. No certificate was requested and no service was changed.\n'
        return
    fi
    if [ "$fresh" = 1 ]; then prepare_release; fi
    if [ "$fresh" = 0 ] && [ -n "$lineage" ] && [ "$native_os" = debian ]; then
        if ! systemctl cat certbot.timer >/dev/null 2>&1 && ! systemctl is-active --quiet snap.certbot.renew.timer; then
            fail 'Configure the Certbot renewal timer before changing the existing panel.'
        fi
    fi
    if [ -n "$lineage" ]; then
        for path in "$hook" "$periodic"; do
            if [ -e "$path" ] && ! grep -Fxq '# Managed by Huzf native TLS' "$path"; then fail "Unmanaged file: $path"; fi
        done
    fi
    if [ "$fresh" = 0 ] && service_cmd status >/dev/null 2>&1; then
        was_active=1
        service_cmd stop || fail 'Could not stop the existing panel safely.'
    fi
    if is_port_in_use "$local_port"; then fail "TCP $local_port is occupied by another process."; fi
    install -d -m 700 /etc/huzf
    backup=$(mktemp -d /etc/huzf/.native-backup.XXXXXXXX)
    snapshot "$env_file" "$result" "$state" /etc/huzf/huzf.db /etc/huzf/huzf.db-wal /etc/huzf/huzf.db-shm /etc/huzf/huzf.db-journal
    if [ "$fresh" = 1 ]; then snapshot /usr/bin/huzf "$service_file"; fi
    if [ -n "$lineage" ]; then snapshot "$hook" "$periodic"; fi
    changing=1
    if [ "$fresh" = 1 ]; then install_release; fi
    cd "$folder"
    if [ "$fresh" = 0 ] && [ "${HUZF_TLS_MODE:-auto}" = auto ] && [ "$mode" = self-signed ]; then
        old=$("$panel" setting -getCert | sed -n 's/^cert: //p')
        [ -z "$old" ] || [ "$old" = "$cert_file" ] || fail 'An existing certificate is configured. Supply files or explicitly select a TLS mode.'
    fi
    if [ -n "$stage" ]; then
        previous=$cert_dir/.previous-$$
        if ! { [ ! -e "$previous" ] && [ ! -L "$previous" ]; }; then
            fail 'Certificate backup path exists.'
        fi
        if [ -d "$cert_dir/current" ]; then mv "$cert_dir/current" "$previous"; fi
        rotating=1
        mv "$stage" "$cert_dir/current"
        stage=''
    fi
    expected_fp=$(fingerprint "$cert_file")
    if [ "$fresh" = 1 ]; then
        "$panel" migrate || fail 'Database migration failed.'
        panel_username=huzf
        panel_password=$(openssl rand -hex 18)
        [ "${#panel_password}" = 36 ] || fail 'Failed to generate a password.'
        login=$("$panel" setting -username "$panel_username" -password "$panel_password" -webBasePath /)
        printf '%s\n' "$login" | grep -Fxq 'Username and password updated successfully' || fail 'Could not set the initial login.'
        api_token=$("$panel" setting -getApiToken | sed -n 's/^apiToken: //p')
    fi
    # The CLI may report a failed write on stdout with status zero.
    applied=$("$panel" cert -webCert "$cert_file" -webCertKey "$key_file")
    for msg in 'set certificate public key success' 'set certificate private key success' \
        'set certificate for subscription public key success' 'set certificate for subscription private key success'; do
        printf '%s\n' "$applied" | grep -Fxq "$msg" || fail 'Panel did not confirm the TLS settings.'
    done
    persist_port
    applied=$("$panel" setting -port "$local_port")
    printf '%s\n' "$applied" | grep -Fxq "Port set successfully: $local_port" || fail 'Could not set the panel port.'
    settings=$("$panel" setting -show -getCert)
    for msg in "cert: $cert_file" "key: $key_file" "port: $local_port"; do
        printf '%s\n' "$settings" | grep -Fxq "$msg" || fail "Panel read-back failed: $msg"
    done
    if [ "$fresh" = 1 ]; then
        printf '%s\n' "$settings" | grep -Fxq 'hasDefaultCredential: false' || fail 'Default credentials still active.'
    fi
    # Do not leak the installer lock to the OpenRC daemon.
    service_cmd start 9>&- || fail 'Could not start Huzf.'
    attempt=0
    until check_listener; do
        attempt=$((attempt+1))
        if [ "$attempt" -ge 20 ]; then
            tail -n 6 "$tmp/tls.log" >&2
            fail "Local TLS handshake or leaf fingerprint check failed on $local_port."
        fi
        sleep 1
    done
    save_results
    if [ -n "$lineage" ]; then configure_renewal 9>&-; fi
    if [ "$fresh" = 1 ]; then
        if [ "$native_os" = alpine ]; then rc-update add huzf default; else systemctl enable huzf; fi
    fi
    committed=1
    if [ "$fresh" = 1 ]; then
        (configure_timezone) || warn 'TLS is working but timezone or prompt setup failed.'
    fi
    printf '\nVerified local TLS on TCP %s\nAccess URL: %s\nCertificate: %s\n%s\n' "$local_port" "$access_url" "$cert_file" "$expected_fp"
    openssl x509 -in "$cert_file" -noout -enddate
    if [ "$fresh" = 1 ]; then
        printf 'Login: huzf. Random password saved in %s (0600).\n' "$result"
    else
        printf 'Existing login, base path and API tokens preserved.\n'
    fi
    if [ "$local_port" != "$public_port" ]; then
        printf 'External mapping required: TCP %s -> %s. No NAT or firewall rules were changed.\n' "$public_port" "$local_port"
    fi
    if [ -n "$previous" ] && [ -d "$previous" ]; then printf 'Previous certificate retained in %s\n' "$previous"; fi
}
main "$@"
