#!/bin/sh
set -eu

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || fail 'Run this installer as root.'
[ -r /etc/os-release ] || fail 'Cannot identify the operating system.'
# shellcheck disable=SC1091
. /etc/os-release

case "${ID:-}" in
    debian | ubuntu) native_os=debian ;;
    alpine) native_os=alpine ;;
    *) fail "This entry point supports Debian/Ubuntu and Alpine (detected ${ID:-unknown})." ;;
esac

case "$native_os" in
    debian)
        apt-get update || fail 'Could not refresh Debian package indexes.'
        DEBIAN_FRONTEND=noninteractive apt-get install -y bash curl openssl ca-certificates tzdata iproute2 util-linux ||
            fail 'Could not install Bash, curl, OpenSSL, timezone data, and port tools.'
        ;;
    alpine)
        command -v apk >/dev/null 2>&1 || fail 'apk is required on Alpine.'
        apk add --no-cache bash curl openssl ca-certificates tzdata iproute2 ||
            fail 'Could not install Bash, curl, OpenSSL, timezone data, and port tools.'
        ;;
esac

set_native_panel_credentials() {
    panel_username=huzf
    panel_password=huzf
}

shell_quote() {
    escaped=$(printf '%s' "$1" | sed "s/'/'\\\\''/g") || return 1
    printf "'%s'" "$escaped"
}

valid_credential() {
    [ -n "$1" ] || return 1
    case "$1" in
        *[![:print:]]*) return 1 ;;
    esac
    return 0
}

valid_public_ipv4() {
    printf '%s\n' "${1:-}" | awk -F. '
        NF != 4 { exit 1 }
        {
            for (i = 1; i <= 4; i++) {
                if ($i !~ /^[0-9]+$/ || $i + 0 > 255) exit 1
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

stop_panel() {
    if [ "$native_os" = alpine ]; then
        rc-service huzf stop >/dev/null 2>&1 || true
        rc-service x-ui stop >/dev/null 2>&1 || true
    else
        systemctl stop huzf >/dev/null 2>&1 || true
        systemctl stop x-ui >/dev/null 2>&1 || true
    fi
}

prepare_self_signed_certificate() {
    [ ! -L "$cert_dir" ] || fail 'Certificate directory must not be a symlink.'
    mkdir -p "$cert_dir" || fail 'Could not create certificate directory.'
    chmod 700 "$cert_dir" || fail 'Could not secure certificate directory.'
    [ ! -L "$cert_dir/current" ] || fail 'Current certificate directory must not be a symlink.'

    if [ -s "$cert_file" ] && [ -s "$key_file" ] &&
        openssl x509 -in "$cert_file" -noout -checkip "$server_ip" >/dev/null 2>&1; then
        cert_pub=$(openssl x509 -in "$cert_file" -pubkey -noout 2>/dev/null) || cert_pub=''
        key_pub=$(openssl pkey -in "$key_file" -pubout 2>/dev/null) || key_pub=''
        expiry=$(openssl x509 -in "$cert_file" -noout -enddate 2>/dev/null) || expiry=''
        expiry_year=$(printf '%s\n' "${expiry#notAfter=}" | awk '{print $(NF-1)}')
        minimum_year=$(($(date +%Y) + 99))
        case "$expiry_year" in
            [0-9][0-9][0-9][0-9]) expiry_valid=1 ;;
            *) expiry_valid=0 ;;
        esac
        if [ -n "$cert_pub" ] && [ "$cert_pub" = "$key_pub" ] && [ "$expiry_valid" -eq 1 ] &&
            [ "$expiry_year" -ge "$minimum_year" ]; then
            chmod 700 "$cert_dir/current" || fail 'Could not secure the existing certificate directory.'
            chmod 600 "$key_file" || fail 'Could not secure the existing private key.'
            chmod 644 "$cert_file" || fail 'Could not secure the existing certificate.'
            return 0
        fi
    fi

    cert_stage=$(mktemp -d "$cert_dir/.self-signed.XXXXXXXX") || fail 'Could not stage the self-signed certificate.'
    chmod 700 "$cert_stage" || fail 'Could not secure the certificate staging directory.'
    if ! openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes \
        -days 36500 -subj '/CN=Huzf Panel' -addext "subjectAltName=IP:${server_ip}" \
        -keyout "$cert_stage/privkey.pem" -out "$cert_stage/fullchain.pem" >/dev/null 2>&1; then
        rm -rf -- "$cert_stage"
        fail 'OpenSSL could not create the 100-year self-signed certificate.'
    fi
    if ! chmod 600 "$cert_stage/privkey.pem" || ! chmod 644 "$cert_stage/fullchain.pem"; then
        rm -rf -- "$cert_stage"
        fail 'Could not set certificate permissions.'
    fi
    if ! openssl x509 -in "$cert_stage/fullchain.pem" -noout -checkip "$server_ip" >/dev/null 2>&1; then
        rm -rf -- "$cert_stage"
        fail 'Generated certificate IP SAN verification failed.'
    fi
    cert_pub=$(openssl x509 -in "$cert_stage/fullchain.pem" -pubkey -noout) || {
        rm -rf -- "$cert_stage"
        fail 'Could not read generated certificate public key.'
    }
    key_pub=$(openssl pkey -in "$cert_stage/privkey.pem" -pubout 2>/dev/null) || {
        rm -rf -- "$cert_stage"
        fail 'Could not read generated private key.'
    }
    if [ "$cert_pub" != "$key_pub" ]; then
        rm -rf -- "$cert_stage"
        fail 'Generated certificate and key do not match.'
    fi

    if [ -e "$cert_dir/current" ]; then
        cert_backup="$cert_dir/.self-signed-backup.$$"
        [ ! -e "$cert_backup" ] || { rm -rf -- "$cert_stage"; fail 'Certificate backup path already exists.'; }
        mv -- "$cert_dir/current" "$cert_backup" || { rm -rf -- "$cert_stage"; fail 'Could not stage the previous certificate.'; }
        if ! mv -- "$cert_stage" "$cert_dir/current"; then
            mv -- "$cert_backup" "$cert_dir/current" || printf 'Previous certificate remains at %s\n' "$cert_backup" >&2
            rm -rf -- "$cert_stage"
            fail 'Could not install the new certificate.'
        fi
        rm -rf -- "$cert_backup"
    else
        mv -- "$cert_stage" "$cert_dir/current" || { rm -rf -- "$cert_stage"; fail 'Could not install the certificate.'; }
    fi
}

select_native_port() {
    local configured_port=${HUZF_NATIVE_PORT:-443}
    case "$configured_port" in ''|*[!0-9]*) printf 'HUZF_NATIVE_PORT must be a decimal port from 1 to 65535.\n' >&2; return 1 ;; esac
    awk -v port="$configured_port" 'BEGIN { if (port + 0 < 1 || port + 0 > 65535) exit 1; printf "%.0f\n", port + 0 }'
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

write_panel_port_environment() {
    case "$native_os" in
        debian) env_file=/etc/default/huzf ;;
        alpine) env_file=/etc/conf.d/huzf ;;
    esac
    install -d -m 755 "${env_file%/*}" || return 1
    env_temp=$(mktemp "${env_file}.tmp.XXXXXX") || return 1
    if [ -f "$env_file" ]; then
        awk '!/^(HUZF_PORT|XUI_PORT)=/' "$env_file" > "$env_temp" || { rm -f "$env_temp"; return 1; }
    fi
    printf 'HUZF_PORT=%s\nXUI_PORT=%s\n' "$panel_port" "$panel_port" >> "$env_temp" || { rm -f "$env_temp"; return 1; }
    if ! chmod 600 "$env_temp" || ! mv -f "$env_temp" "$env_file"; then
        rm -f "$env_temp"
        return 1
    fi
}

panel_port=$(select_native_port) || fail 'Could not select the native panel port.'
server_ip=$(detect_public_ipv4)
configure_timezone
stop_panel
if is_port_in_use "$panel_port"; then
    fail "TCP $panel_port is occupied. Stop its listener or set HUZF_NATIVE_PORT before running the installer."
fi
cert_dir=${HUZF_SELF_SIGNED_CERT_DIR:-/root/cert/huzf-self-signed}
cert_file="$cert_dir/current/fullchain.pem"
key_file="$cert_dir/current/privkey.pem"
installer_url=https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/7c92ad0af93051ade52f253ba73751cb51ef95ac/install.sh
script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
if [ -f "$script_dir/install.sh" ]; then
    installer=$script_dir/install.sh
else
    installer_tmp=$(mktemp)
    trap 'rm -f "$installer_tmp"' EXIT
    trap 'exit 129' HUP
    trap 'exit 130' INT
    trap 'exit 143' TERM
    curl -fLsS "$installer_url" -o "$installer_tmp" || fail 'Could not download install.sh.'
    installer=$installer_tmp
fi

installer_log=$(mktemp) || fail 'Could not create installer log.'
trap 'rm -f "$installer_log"; [ -z "${installer_tmp:-}" ] || rm -f "$installer_tmp"' EXIT
prepare_self_signed_certificate

set_native_panel_credentials
valid_credential "$panel_username" || fail 'Panel username must not contain control characters.'
valid_credential "$panel_password" || fail 'Panel password must not contain control characters.'
printf 'WARNING: native install uses the fixed credentials huzf/huzf; change the password immediately after first login.\n' >&2
printf 'Installing Huzf for %s; public IPv4: %s\n' "$native_os" "$server_ip"
printf 'Final panel settings: https://%s:%s/ — SQLite for new installs.\n' "$server_ip" "$panel_port"

status=0
XUI_NONINTERACTIVE=1 HUZF_NONINTERACTIVE=1 \
XUI_NATIVE_SELF_SIGNED=0 HUZF_NATIVE_SELF_SIGNED=0 \
XUI_SSL_MODE=none HUZF_SSL_MODE=none \
XUI_PANEL_PORT=$panel_port HUZF_PANEL_PORT=$panel_port \
XUI_USERNAME="$panel_username" HUZF_USERNAME="$panel_username" \
XUI_PASSWORD="$panel_password" HUZF_PASSWORD="$panel_password" \
XUI_WEB_BASE_PATH=/ HUZF_WEB_BASE_PATH=/ \
XUI_SERVER_IP="$server_ip" HUZF_SERVER_IP="$server_ip" \
XUI_DB_TYPE=sqlite HUZF_DB_TYPE=sqlite \
XUI_DB_DSN='' HUZF_DB_DSN='' \
    bash "$installer" "$@" >"$installer_log" 2>&1 || status=$?
if [ "$status" -ne 0 ]; then
    cat "$installer_log" >&2
    fail "Base installer failed with exit status $status."
fi

if [ -n "${HUZF_MAIN_FOLDER:-${XUI_MAIN_FOLDER:-}}" ]; then
    panel_folder=${HUZF_MAIN_FOLDER:-${XUI_MAIN_FOLDER}}
elif [ -d /usr/local/x-ui ] && [ ! -d /usr/local/huzf ]; then
    panel_folder=/usr/local/x-ui
else
    panel_folder=/usr/local/huzf
fi
panel="$panel_folder/huzf"
[ -x "$panel" ] || { cat "$installer_log" >&2; fail "Panel binary not found at $panel."; }

stop_panel
if is_port_in_use "$panel_port"; then
    cat "$installer_log" >&2
    fail "TCP $panel_port is occupied by another process; stop it and retry."
fi

settings_output=$("$panel" setting -username "$panel_username" -password "$panel_password" -port "$panel_port" -webBasePath / 2>&1) || {
    cat "$installer_log" >&2
    printf '%s\n' "$settings_output" >&2
    fail "Could not apply the generated account, root path, and TCP $panel_port."
}
for expected in "Port set successfully: $panel_port" 'Username and password updated successfully' 'Base URI path set successfully'; do
    printf '%s\n' "$settings_output" | grep -Fxq "$expected" || {
        printf '%s\n' "$settings_output" >&2
        fail "Panel did not confirm: $expected"
    }
done
"$panel" cert -webCert "$cert_file" -webCertKey "$key_file" >/dev/null 2>&1 || fail 'Could not set the generated self-signed certificate.'
[ -s "$cert_file" ] && [ -s "$key_file" ] || fail 'The generated certificate or key is missing.'
openssl x509 -in "$cert_file" -noout -checkip "$server_ip" >/dev/null 2>&1 || fail 'Certificate IP SAN verification failed.'
cert_expiry=$(openssl x509 -in "$cert_file" -noout -enddate | cut -d= -f2-)
printf 'Generated certificate expires: %s\n' "$cert_expiry"

settings=$("$panel" setting -show true 2>&1) || fail 'Could not read back panel settings.'
printf '%s\n' "$settings" | grep -Fxq "port: $panel_port" || fail 'Panel port verification failed.'
printf '%s\n' "$settings" | grep -Fxq 'webBasePath: /' || fail 'Panel root path verification failed.'
printf '%s\n' "$settings" | grep -Fxq 'hasDefaultCredential: false' || fail 'Generated credentials were not saved.'
cert_settings=$("$panel" setting -getCert true 2>&1) || fail 'Could not read back certificate settings.'
printf '%s\n' "$cert_settings" | grep -Fxq "cert: $cert_file" || fail 'Panel certificate path verification failed.'
printf '%s\n' "$cert_settings" | grep -Fxq "key: $key_file" || fail 'Panel private key path verification failed.'
write_panel_port_environment || fail "Could not persist panel port $panel_port in the service configuration."

if [ "$native_os" = alpine ]; then
    rc-update add huzf default >/dev/null 2>&1 || true
    rc-service huzf restart || fail "Could not restart Huzf on TCP $panel_port."
else
    systemctl restart huzf || fail "Could not restart Huzf on TCP $panel_port."
fi

attempt=0
while [ "$attempt" -lt 20 ]; do
    if openssl s_client -connect 127.0.0.1:$panel_port -CAfile "$cert_file" -verify_ip "$server_ip" \
        -verify_return_error -brief </dev/null >/dev/null 2>&1; then
        break
    fi
    attempt=$((attempt + 1))
    sleep 1
done
[ "$attempt" -lt 20 ] || fail "HTTPS did not become ready on TCP $panel_port with the IP-SAN certificate."

api_token=$("$panel" setting -getApiToken 2>/dev/null | awk -F': ' '/^apiToken: / {print $2; exit}')
username_env=$(shell_quote "$panel_username") || fail 'Could not encode panel username for the installation result.'
password_env=$(shell_quote "$panel_password") || fail 'Could not encode panel password for the installation result.'
result_file=/etc/huzf/install-result.env
saved_db_type=sqlite
if [ -r "$result_file" ]; then
    saved_db_type=$(awk -F= '$1 == "HUZF_DB_TYPE" {print $2; exit}' "$result_file")
fi
case "$saved_db_type" in sqlite|postgres) ;; *) saved_db_type=sqlite ;; esac
install -d -m 700 /etc/huzf || fail 'Could not create installation result directory.'
result_tmp=$(mktemp /etc/huzf/install-result.env.tmp.XXXXXX) || fail 'Could not stage installation result.'
(
    umask 077
    {
        printf 'HUZF_USERNAME=%s\nHUZF_PASSWORD=%s\n' "$username_env" "$password_env"
        printf 'HUZF_PANEL_PORT=%s\nHUZF_WEB_BASE_PATH=/\n' "$panel_port"
        printf 'HUZF_ACCESS_URL=%s\nHUZF_API_TOKEN=%s\nHUZF_DB_TYPE=%s\n' \
            "https://${server_ip}:$panel_port/" "$(shell_quote "$api_token")" "$saved_db_type"
        printf 'XUI_USERNAME=%s\nXUI_PASSWORD=%s\n' "$username_env" "$password_env"
        printf 'XUI_PANEL_PORT=%s\nXUI_WEB_BASE_PATH=/\n' "$panel_port"
        printf 'XUI_ACCESS_URL=%s\nXUI_API_TOKEN=%s\nXUI_DB_TYPE=%s\n' \
            "https://${server_ip}:$panel_port/" "$(shell_quote "$api_token")" "$saved_db_type"
    } > "$result_tmp"
) || fail 'Could not write installation result.'
if ! chmod 600 "$result_tmp" || ! mv -f "$result_tmp" "$result_file"; then
    rm -f "$result_tmp"
    fail 'Could not save installation result.'
fi

printf '\nInstallation complete.\nAccess URL: https://%s:%s/\nPort: %s\nUsername: %s\nCredentials: /etc/huzf/install-result.env (mode 600)\nDatabase: %s\nSelf-signed certificate: 100-year validity.\n' \
    "$server_ip" "$panel_port" "$panel_port" "$panel_username" "$saved_db_type"
