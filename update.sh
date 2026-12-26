#!/bin/bash

red='\033[0;31m'
green='\033[0;32m'
blue='\033[0;34m'
yellow='\033[0;33m'
plain='\033[0m'

# Prefer HUZF_* settings while keeping existing XUI_* deployments compatible.
while IFS= read -r env_name; do
    case "$env_name" in
        HUZF_*)
            if [[ -n "${!env_name}" ]]; then
                legacy_name="XUI_${env_name#HUZF_}"
                printf -v "$legacy_name" '%s' "${!env_name}"
                export "$legacy_name"
            fi
            ;;
    esac
done < <(compgen -e)

xui_folder="${HUZF_MAIN_FOLDER:-${XUI_MAIN_FOLDER:-}}"
if [[ -z "$xui_folder" ]]; then
    if [[ -d /usr/local/x-ui && ! -e /usr/local/huzf ]]; then
        xui_folder=/usr/local/x-ui
    else
        xui_folder=/usr/local/huzf
    fi
fi
xui_service="${HUZF_SERVICE:-${XUI_SERVICE:-/etc/systemd/system}}"

# Don't edit this config
b_source="${BASH_SOURCE[0]}"
while [ -h "$b_source" ]; do
    b_dir="$(cd -P "$(dirname "$b_source")" > /dev/null 2>&1 && pwd || pwd -P)"
    b_source="$(readlink "$b_source")"
    [[ $b_source != /* ]] && b_source="$b_dir/$b_source"
done
cur_dir="$(cd -P "$(dirname "$b_source")" > /dev/null 2>&1 && pwd || pwd -P)"
script_name=$(basename "$0")

# Check command exist function
_command_exists() {
    type "$1" &> /dev/null
}

# Fail, log and exit script function
_fail() {
    local msg=${1}
    echo -e "${red}${msg}${plain}"
    exit 2
}

# Records this run's outcome for the panel's web updater to poll, since it
# launches this script detached and has no other way to learn whether it
# finished. Written to a fixed path outside XUI_MAIN_FOLDER so it survives
# the update regardless of what happens to that folder. The EXIT trap below
# covers every exit path in this file, including the bare `exit 1`/`exit 2`
# calls that don't go through _fail.
xui_update_run_id="${XUI_UPDATE_RUN_ID:-0}"
[[ "${xui_update_run_id}" =~ ^[0-9]+$ ]] || xui_update_run_id="0"
xui_update_status_file="${HUZF_UPDATE_STATUS_FILE:-${XUI_UPDATE_STATUS_FILE:-}}"
if [[ -z "$xui_update_status_file" ]]; then
    if [[ -d /etc/x-ui && ! -d /etc/huzf ]]; then xui_update_status_file=/etc/x-ui/update-status.json
    else xui_update_status_file=/etc/huzf/update-status.json
    fi
fi

_write_update_status() {
    local state="$1"
    local exit_code="$2"
    local status_dir
    status_dir="$(dirname "${xui_update_status_file}")"
    mkdir -p "${status_dir}" > /dev/null 2>&1
    local tmp_file="${xui_update_status_file}.tmp.$$"
    printf '{"runId":"%s","state":"%s","exitCode":%s,"finishedAt":%s}\n' \
        "${xui_update_run_id}" "${state}" "${exit_code}" "$(date +%s)" > "${tmp_file}" 2> /dev/null
    mv -f "${tmp_file}" "${xui_update_status_file}" > /dev/null 2>&1
}

_report_update_exit() {
    local code=$?
    if [[ -n "${huzf_stage_dir:-}" ]]; then
        rm -rf -- "$huzf_stage_dir"
    fi
    if [[ -n "${huzf_rc_stage:-}" ]]; then
        rm -f -- "$huzf_rc_stage"
    fi
    if [[ "${code}" -eq 0 ]]; then
        _write_update_status "success" "0"
    else
        _write_update_status "failed" "${code}"
    fi
}
huzf_stage_dir=
huzf_rc_stage=
trap _report_update_exit EXIT
trap 'exit 143' TERM
trap 'exit 130' INT

# check root
[[ $EUID -ne 0 ]] && _fail "FATAL ERROR: Please run this script with root privilege."

if _command_exists curl; then
    # Reuse these limits for metadata, checksums and unit files.
    curl_bin="$(command -v curl) --connect-timeout 10 --max-time 20 --retry 1 --retry-delay 2"
else
    _fail "ERROR: Command 'curl' not found."
fi
# The panel sets XUI_UPDATE_PROXY to its egress bridge's socks5h URL for the GitHub downloads.
# The IP lookups use plain curl so they still report this server's own address.
[[ -n "${XUI_UPDATE_PROXY}" ]] && curl_bin="${curl_bin} --proxy ${XUI_UPDATE_PROXY}"

# Check OS and set release variable
if [[ -f /etc/os-release ]]; then
    source /etc/os-release
    release=$ID
elif [[ -f /usr/lib/os-release ]]; then
    source /usr/lib/os-release
    release=$ID
else
    _fail "Failed to check the system OS, please contact the author!"
fi
echo "The OS release is: $release"

arch() {
    case "$(uname -m)" in
        x86_64 | x64 | amd64) echo 'amd64' ;;
        i*86 | x86) echo '386' ;;
        armv8* | armv8 | arm64 | aarch64) echo 'arm64' ;;
        armv7* | armv7 | arm) echo 'armv7' ;;
        armv6* | armv6) echo 'armv6' ;;
        armv5* | armv5) echo 'armv5' ;;
        s390x) echo 's390x' ;;
        *) echo -e "${red}Unsupported CPU architecture!${plain}" && rm -f "${cur_dir}/${script_name}" > /dev/null 2>&1 && exit 2 ;;
    esac
}

echo "Arch: $(arch)"

gen_random_string() {
    local length="$1"
    openssl rand -base64 $((length * 2)) \
        | tr -dc 'a-zA-Z0-9' \
        | head -c "$length"
}

xui_env_file_path() {
    local legacy_env new_env
    case "${release}" in
        ubuntu | debian | armbian) legacy_env=/etc/default/x-ui; new_env=/etc/default/huzf ;;
        arch | manjaro | parch | alpine) legacy_env=/etc/conf.d/x-ui; new_env=/etc/conf.d/huzf ;;
        *) legacy_env=/etc/sysconfig/x-ui; new_env=/etc/sysconfig/huzf ;;
    esac
    if [[ -f "$new_env" ]]; then echo "$new_env"
    elif [[ -f "$legacy_env" && "$xui_folder" == /usr/local/x-ui ]]; then echo "$legacy_env"
    else echo "$new_env"
    fi
}

load_xui_env() {
    local env_file
    env_file="$(xui_env_file_path)"
    if [[ -r "$env_file" ]]; then
        set -a
        # shellcheck disable=SC1090
        source "$env_file"
        set +a
        for env_name in $(compgen -e); do
            case "$env_name" in HUZF_*) if [[ -n "${!env_name}" ]]; then legacy_name="XUI_${env_name#HUZF_}"; printf -v "$legacy_name" '%s' "${!env_name}"; export "$legacy_name"; fi ;; esac
        done
    fi
}

install_base() {
    # Native updates use the already-installed tools. Do not refresh the
    # system package indexes on every run (especially on a web request).
    if _command_exists tar && _command_exists openssl && _command_exists sha256sum; then
        return 0
    fi
    echo -e "${green}Updating and install dependency packages...${plain}"
    case "${release}" in
        ubuntu | debian | armbian)
            apt-get update > /dev/null 2>&1 && apt-get install -y -q cron curl tar tzdata socat openssl > /dev/null 2>&1
            ;;
        fedora | amzn | virtuozzo | rhel | almalinux | rocky | ol)
            dnf makecache -y > /dev/null 2>&1 && dnf install -y -q cronie curl tar tzdata socat openssl > /dev/null 2>&1
            ;;
        centos)
            if [[ "${VERSION_ID}" =~ ^7 ]]; then
                yum makecache -y > /dev/null 2>&1 && yum install -y -q cronie curl tar tzdata socat openssl > /dev/null 2>&1
            else
                dnf makecache -y > /dev/null 2>&1 && dnf install -y -q cronie curl tar tzdata socat openssl > /dev/null 2>&1
            fi
            ;;
        arch | manjaro | parch)
            pacman -Sy --noconfirm cronie curl tar tzdata socat openssl > /dev/null 2>&1
            ;;
        opensuse-tumbleweed | opensuse-leap)
            zypper refresh > /dev/null 2>&1 && zypper -q install -y cron curl tar timezone socat openssl > /dev/null 2>&1
            ;;
        alpine)
            apk update > /dev/null 2>&1 && apk add dcron curl tar tzdata socat openssl > /dev/null 2>&1
            ;;
        *)
            apt-get update > /dev/null 2>&1 && apt install -y -q cron curl tar tzdata socat openssl > /dev/null 2>&1
            ;;
    esac
}

config_after_update() {
    local panel_needs_restart=0

    echo -e "${yellow}huzf settings:${plain}"
    ${xui_folder}/huzf setting -show true

    # Properly detect empty cert by checking if cert: line exists and has content after it
    local existing_cert=$(${xui_folder}/huzf setting -getCert true 2> /dev/null | grep 'cert:' | awk -F': ' '{print $2}' | tr -d '[:space:]')
    local settings existing_webBasePath
    if ! settings=$("${xui_folder}/huzf" setting -show true) ||
        ! existing_webBasePath=$(printf '%s\n' "$settings" | awk '
            /^get .* failed, error info:/ { failed = 1 }
            /^hasDefaultCredential: (true|false)$/ { credentials++ }
            /^port: [0-9]+$/ { ports++ }
            /^webBasePath:/ { paths++; sub(/^webBasePath: ?/, ""); path = $0 }
            END {
                if (failed || credentials != 1 || ports != 1 || paths != 1 || (path != "" && path !~ /^\//)) exit 1
                print path
            }'); then
        echo -e "${red}Unable to read webBasePath; leaving existing settings unchanged.${plain}" >&2
        return 1
    fi
    # A web update must keep its own status URL reachable. The native HTTPS
    # installer also explicitly records "/" as a valid login URL for CLI users.
    local keep_root=0
    if [[ "$existing_webBasePath" == / ]] &&
        [[ "${xui_update_run_id:-0}" != 0 || ( "$xui_folder" == /usr/local/huzf && -f /etc/huzf/native-tls.conf ) ]]; then
        keep_root=1
    fi
    existing_webBasePath=${existing_webBasePath#/}
    local existing_port=$(printf '%s\n' "$settings" | awk '/^port: / {print $2}')

    # Web updates already have the endpoint. Keep base path initialization
    # below, but skip the six public IP probes used only in the CLI summary.
    local server_ip=""
    if [[ "${xui_update_run_id:-0}" == 0 ]]; then
        # Get server IP
        local URL_lists=(
            "https://api4.ipify.org"
            "https://ipv4.icanhazip.com"
            "https://v4.api.ipinfo.io/ip"
            "https://ipv4.myexternalip.com/raw"
            "https://4.ident.me"
            "https://check-host.net/ip"
        )
        for ip_address in "${URL_lists[@]}"; do
            local response=$(curl -s -w "\n%{http_code}" --max-time 3 "${ip_address}" 2> /dev/null)
            local http_code=$(echo "$response" | tail -n1)
            local ip_result=$(echo "$response" | head -n-1 | tr -d '[:space:]"')
            if [[ "${http_code}" == "200" && "${ip_result}" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
                server_ip="${ip_result}"
                break
            fi
        done

        # Only used to print the access URL; never prompt, the web updater has no TTY.
        if [[ -z "$server_ip" ]]; then
            server_ip=$(hostname -I 2> /dev/null | awk '{print $1}')
            server_ip="${server_ip:-<server-ip>}"
        fi
    fi

    # Keep legacy CLI initialization for an unconfigured installation.
    if [[ -z "$existing_webBasePath" && "$keep_root" == 0 ]]; then
        echo -e "${yellow}WebBasePath is missing or set to root. Generating a new one...${plain}"
        local config_webBasePath=$(gen_random_string 18)
        ${xui_folder}/huzf setting -webBasePath "${config_webBasePath}"
        existing_webBasePath="${config_webBasePath}"
        panel_needs_restart=1
        echo -e "${green}New WebBasePath: ${config_webBasePath}${plain}"
    fi

    # An update only updates the panel: TLS stays exactly as configured. Set it up
    # explicitly from the Huzf menu (SSL Certificate Management).
    if [[ "${xui_update_run_id:-0}" == 0 ]]; then
        local access_scheme="http" access_host="${server_ip}"
        if [[ -n "$existing_cert" ]]; then
            access_scheme="https"
            access_host=$(basename "$(dirname "$existing_cert")")
        fi
        echo ""
        echo -e "${green}═══════════════════════════════════════════${plain}"
        echo -e "${green}     Panel Access Information              ${plain}"
        echo -e "${green}═══════════════════════════════════════════${plain}"
        echo -e "${green}Access URL: ${access_scheme}://${access_host}:${existing_port}/${existing_webBasePath}${plain}"
        echo -e "${green}═══════════════════════════════════════════${plain}"
        if [[ -z "$existing_cert" ]]; then
            echo -e "${yellow}No SSL certificate is configured; the panel is served over HTTP.${plain}"
            echo -e "${yellow}Run 'huzf' and choose SSL Certificate Management to set one up.${plain}"
        fi
    fi

    if [[ "$panel_needs_restart" -eq 1 ]]; then
        echo -e "${yellow}Restarting panel to apply the new web base path...${plain}"
        systemctl restart huzf 2> /dev/null || rc-service huzf restart 2> /dev/null
    fi
}

# Delegate only to releases that can honor and persist the administrator's choice.
setup_fail2ban() {
    if [[ ! -x /usr/bin/huzf ]] || ! grep -Fq 'setup_fail2ban_for_lifecycle()' /usr/bin/huzf; then
        echo -e "${yellow}This release does not support the persistent IP Limit setup policy. Skipping automatic setup.${plain}"
        return 0
    fi
    if ! /usr/bin/huzf setup-fail2ban update; then
        echo -e "${yellow}Fail2ban setup did not finish. Use the IP Limit menu to check its configuration.${plain}"
    fi
    return 0
}

# The hardened unit makes /usr, /boot, /efi and /etc read-only. The panel's own
# updater is expected to escape that sandbox by running this script through a
# transient systemd-run unit; when systemd-run is unavailable it starts this
# script as a plain child instead, and that child inherits the sandbox and then
# cannot write anything this update needs. Say so once, up front, instead of
# dying partway through with "Failed to download Huzf".
require_writable_update_paths() {
    local dir probe
    for dir in "${xui_folder%/*}" "/usr/bin"; do
        [[ -n "$dir" && -d "$dir" ]] || continue
        probe="${dir}/.huzf-write-test.$$"
        # A real write test rather than [[ -w ]]: this runs as root, where a
        # permission bit means little and the test only reflects the file mode
        # and the mount flags, not an immutable attribute or a full filesystem.
        if ! : > "$probe" 2> /dev/null; then
            _fail "ERROR: ${dir} is not writable for this process (read-only mount, attribute or full filesystem). The panel's fallback updater cannot run inside the hardened systemd sandbox; update from the panel UI (which uses systemd-run) or run 'huzf update' in a shell."
        fi
        rm -f "$probe"
    done
}

# Major version of the local systemd, 0 when it cannot be determined. The
# SystemCallFilter=@system-service group only exists from systemd 239 on (other
# @-named groups exist since 231); on older versions an unknown group is not
# ignored safely, the filter stays in force and leaves a whitelist the panel
# cannot run under.
_xui_systemd_major_version() {
    local version=""
    if command -v systemctl > /dev/null 2>&1; then
        version="$(systemctl --version 2>/dev/null | awk 'NR == 1 {print $2}')"
    fi
    if [[ ! "$version" =~ ^[0-9]+$ ]]; then
        echo 0
        return 0
    fi
    echo "$version"
}

# The shipped units list hardening that older systemd does not know: the
# directive is logged and ignored at load time rather than rejected, so the
# panel still starts, only without that protection. Each entry is the systemd
# release that introduced the directive (systemd.exec(5)); everything else in
# the unit predates the oldest systemd install.sh supports (CentOS 7 has 219).
# SystemCallFilter= is listed because the drop-in only writes it from 239 on.
_xui_warn_unsupported_hardening() {
    local version entry missing=""
    version="$(_xui_systemd_major_version)"
    [[ "$version" -gt 0 ]] || return 0
    for entry in RestrictRealtime:231 ReadWritePaths:231 ProtectKernelTunables:232 \
        ProtectKernelModules:232 RestrictNamespaces:233 LockPersonality:235 \
        SystemCallFilter:239 ProtectHostname:242 RestrictSUIDSGID:242 \
        ProtectKernelLogs:244 ProtectClock:245; do
        if [[ "$version" -lt "${entry##*:}" ]]; then
            missing="${missing:+$missing, }${entry%%:*} (${entry##*:})"
        fi
    done
    [[ -n "$missing" ]] || return 0
    echo -e "${yellow}Note: systemd ${version} ignores part of the hardening in huzf.service; the panel still starts.${plain}"
    echo "      Not applied, needs a newer systemd: ${missing}."
    if [[ "$version" -lt 231 ]]; then
        echo "      The panel's folders stay writable through ReadWriteDirectories=, the alias this script installs."
    fi
    echo "      The rest of the hardening is in force. Upgrade systemd to apply the above."
    return 0
}

# ProtectSystem=full makes /usr, /boot, /efi and /etc read-only. ProtectSystem=
# strict would make the whole hierarchy read-only (only the kernel API
# filesystems stay as they are), and that would break the panel's own use of
# /tmp. The panel's stores are configurable (XUI_DB_FOLDER, XUI_LOG_FOLDER,
# XUI_BIN_FOLDER), and XUI_MAIN_FOLDER is the folder install.sh/update.sh place
# the files in -- the unit's WorkingDirectory on a stock install, and what a
# relative XUI_BIN_FOLDER is resolved against. So a hard-coded list in the unit
# either misses a relocated store -- the panel then cannot write its own SQLite
# database and sits in a Restart=on-failure loop -- or forces the operator to
# edit a file that every install/update overwrites from the release tarball.
# install.sh and update.sh therefore regenerate the drop-in from the folders
# actually in use, and the unit's own ReadWritePaths only carry the
# plain-install defaults. A relocated store means re-running install or update:
# the drop-in is only written here.
_xui_service_write_paths_dropin() {
    # $1 is the env file to resolve the XUI_* folders from; callers pass nothing
    # and get the OS-specific path the unit itself uses.
    local env_file="${1:-}"
    local dropin_dir dropin temp_file
    local db_folder log_folder bin_folder main_folder
    local path line="" whitespace_paths="" seen_paths="" escaped_path

    if [[ -z "$env_file" ]]; then
        env_file="$(xui_env_file_path)"
    fi
    if [[ -r "$env_file" ]]; then
        set -a
        # shellcheck disable=SC1090
        source "$env_file"
        set +a
    fi

    # XUI_* wins over the script's own default: the unit hands that same env
    # file to the panel through EnvironmentFile=, so these are the folders it
    # will actually use.
    main_folder="${HUZF_MAIN_FOLDER:-${XUI_MAIN_FOLDER:-${xui_folder}}}"
    db_folder="${HUZF_DB_FOLDER:-${XUI_DB_FOLDER:-}}"
    log_folder="${HUZF_LOG_FOLDER:-${XUI_LOG_FOLDER:-}}"
    if [[ -z "$db_folder" ]]; then
        if [[ -f /etc/x-ui/x-ui.db && ! -f /etc/huzf/huzf.db ]]; then db_folder=/etc/x-ui; else db_folder=/etc/huzf; fi
    fi
    if [[ -z "$log_folder" ]]; then
        if [[ -d /var/log/x-ui && ! -d /var/log/huzf ]]; then log_folder=/var/log/x-ui; else log_folder=/var/log/huzf; fi
    fi
    bin_folder="${HUZF_BIN_FOLDER:-${XUI_BIN_FOLDER:-bin}}"
    if [[ "$bin_folder" != /* ]]; then
        bin_folder="${main_folder%/}/${bin_folder#./}"
    fi

    for path in "$db_folder" "$log_folder" "$bin_folder" "$main_folder"; do
        [[ "$path" == /* ]] || continue
        # ReadWritePaths= is a whitespace-separated list, and a folder whose
        # name contains whitespace cannot be written into it without relying on
        # quoting. A wrong entry makes systemd reject the whole drop-in and the
        # panel would not start, so leave such a folder out and say so instead.
        if [[ "$path" != "${path//[[:space:]]/}" ]]; then
            whitespace_paths="${whitespace_paths:+$whitespace_paths }$path"
            continue
        fi
        case " $seen_paths " in
            *" $path "*) continue ;;
        esac
        seen_paths="${seen_paths}${seen_paths:+ }$path"
        # systemd expands %-specifiers in unit files, so a folder name carrying
        # a literal % has to be written as %%, or the entry stops naming the
        # folder systemd is meant to keep writable.
        escaped_path="${path//%/%%}"
        line="${line} -${escaped_path}"
    done
    if [[ -n "$whitespace_paths" ]]; then
        echo "Warning: these folders contain whitespace and were left out of" >&2
        echo "         10-xui-sandbox.conf: $whitespace_paths" >&2
        echo "         The panel cannot write to them under the unit's sandbox." >&2
    fi
    line="${line# }"
    [[ -n "$line" ]] || return 1

    dropin_dir="${xui_service}/huzf.service.d"
    dropin="${dropin_dir}/10-xui-sandbox.conf"
    temp_file="${dropin}.tmp.$$"

    mkdir -p "$dropin_dir" || return 1
    cat > "$temp_file" << EOF
# Regenerated by install.sh/update.sh on every install and update: edits here
# are lost, and the list only reflects the HUZF_*/XUI_* variables read from
# ${env_file} at that moment. Re-run install/update after moving a store.
# It lists the folders the panel writes to. Put local additions in their own
# drop-in, for example 20-huzf-local.conf, which nothing here touches.
[Service]
EnvironmentFile=
EnvironmentFile=-${env_file:-$(xui_env_file_path)}
WorkingDirectory=${main_folder}
ExecStart=
ExecStart=${main_folder%/}/huzf
ReadWritePaths=${line}
ReadWriteDirectories=${line}
EOF
    if [[ "$(_xui_systemd_major_version)" -ge 239 ]]; then
        cat >> "$temp_file" << 'EOF'
# @system-service needs systemd >= 239; on older versions the unknown group
# would leave the panel with a filter it cannot start under (huzf.service.*).
SystemCallFilter=@system-service
SystemCallErrorNumber=EPERM
EOF
    fi
    if [[ ! -s "$temp_file" ]]; then
        rm -f "$temp_file"
        return 1
    fi
    chmod 644 "$temp_file"
    mv -f "$temp_file" "$dropin" || { rm -f "$temp_file"; return 1; }
    if command -v systemctl > /dev/null 2>&1; then
        systemctl daemon-reload > /dev/null 2>&1 || true
    fi
    return 0
}

# Lands a systemd unit file at ${xui_service}/huzf.service via a temp file +
# atomic mv, so a failed cp/curl or an interrupted mv never leaves a
# truncated unit file at the live path -- systemd would then fail to parse
# it on the next daemon-reload/start. Same pattern already used for
# /usr/bin/huzf elsewhere in this script. source_is_url picks cp (from a
# file already extracted from the release tarball) vs curl (GitHub fallback).
_install_xui_service_unit() {
    local source="$1"
    local source_is_url="$2"
    local dest="${xui_service}/huzf.service"
    local temp_file="${dest}.tmp.$$"

    rm -f "$temp_file"
    if [[ "$source_is_url" == "true" ]]; then
        ${curl_bin} -fLRo "$temp_file" "$source" > /dev/null 2>&1
    else
        cp -f "$source" "$temp_file" > /dev/null 2>&1
    fi
    if [[ $? -ne 0 ]]; then
        rm -f "$temp_file"
        return 1
    fi
    if [[ ! -s "$temp_file" ]]; then
        rm -f "$temp_file"
        return 1
    fi
    mv -f "$temp_file" "$dest"
    if [[ $? -ne 0 ]]; then
        rm -f "$temp_file"
        return 1
    fi
    if ! _xui_service_write_paths_dropin; then
        echo -e "${yellow}Warning: could not refresh ${xui_service}/huzf.service.d/10-xui-sandbox.conf.${plain}"
        echo -e "${yellow}If XUI_DB_FOLDER or XUI_LOG_FOLDER points outside /etc/x-ui and /var/log/x-ui, the panel may not be able to write to it under ProtectSystem=full.${plain}"
    fi
    _xui_warn_unsupported_hardening
    return 0
}

update_huzf() {
    local legacy_service_unit="" legacy_rc_unit=""
    cd "$(dirname "$xui_folder")/" || _fail "ERROR: Cannot access the Huzf install directory."

    load_xui_env

    if [[ -f "${xui_folder}/huzf" ]]; then
        current_xui_version=$("${xui_folder}/huzf" -v)
        echo -e "${green}Current Huzf version: ${current_xui_version}${plain}"
    elif [[ -f "${xui_folder}/x-ui" ]]; then
        current_xui_version=$("${xui_folder}/x-ui" -v)
        echo -e "${green}Current legacy Huzf version: ${current_xui_version}${plain}"
    else
        _fail "ERROR: Current Huzf version: unknown"
    fi

    echo -e "${green}Downloading new Huzf version...${plain}"

    # XUI_UPDATE_TAG lets the panel target a specific release tag (e.g. the
    # rolling dev-latest pre-release). Empty keeps the default latest-stable flow.
    if [[ -n "${XUI_UPDATE_TAG}" ]]; then
        tag_version="${XUI_UPDATE_TAG}"
        echo -e "${green}Using update tag: ${tag_version}${plain}"
    else
        tag_version=$(${curl_bin} -Ls "https://api.github.com/repos/Mr-huzhifei/Huzfvpn-new/releases/latest" 2> /dev/null | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')
        if [[ ! -n "$tag_version" ]]; then
            _fail "ERROR: Failed to fetch Huzf version, it may be due to GitHub API restrictions, please try it later"
        fi
    fi
    echo -e "Got Huzf latest version: ${tag_version}, beginning the installation..."
    # huzf.rc and the unit files must come from the binary's own release; only the
    # rolling dev build tracks main. huzf.sh ships in the archive and needs no GitHub check.
    script_ref="${tag_version}"
    if [[ "${tag_version}" == "dev-latest" ]]; then
        script_ref="main"
    fi
    # The unit files are only fetched when the release tarball lacks them, so
    # they are checked at that point instead of here.
    # The OpenRC file is fetched and checked for a nonempty response before stopping the service below.
    # A separate HEAD request can fail on hosts where a normal GET succeeds.
    ${curl_bin} -fLRo "huzf-linux-$(arch).tar.gz" "https://github.com/Mr-huzhifei/Huzfvpn-new/releases/download/${tag_version}/huzf-linux-$(arch).tar.gz" \
        --max-time 240 --retry-max-time 45 --speed-limit 1024 --speed-time 30
    if [[ $? -ne 0 ]]; then
        rm -f "huzf-linux-$(arch).tar.gz"
        _fail "ERROR: Failed to download Huzf. Check the network and access to GitHub release assets."
    fi
    if [[ ! -s huzf-linux-$(arch).tar.gz ]]; then
        rm huzf-linux-$(arch).tar.gz -f > /dev/null 2>&1
        _fail "ERROR: Downloaded Huzf release archive is empty, please be sure that your server can access GitHub"
    fi
    # Both the stable and rolling channels ship a checksum. A missing sidecar
    # can mean the rolling release is still uploading. Keep the old service up.
    archive="huzf-linux-$(arch).tar.gz"
    rm -f "${archive}.sha256"
    sidecar_code=$(${curl_bin} -sSL -o "${archive}.sha256" -w '%{http_code}' "https://github.com/Mr-huzhifei/Huzfvpn-new/releases/download/${tag_version}/huzf-linux-$(arch).tar.gz.sha256" 2> /dev/null)
    if [[ $? -eq 0 && "${sidecar_code}" == "200" ]]; then
        expected_sha256=$(awk 'NR == 1 {print $1}' "${archive}.sha256")
        actual_sha256=$(sha256sum "${archive}" | awk '{print $1}')
        rm -f "${archive}.sha256"
        if [[ ! "${expected_sha256}" =~ ^[0-9a-f]{64}$ || "${expected_sha256}" != "${actual_sha256}" ]]; then
            rm -f "${archive}"
            _fail "ERROR: Checksum mismatch for $(basename "${archive}"): expected ${expected_sha256:-<none>}, got ${actual_sha256}"
        fi
        echo -e "${green}Checksum verified: ${actual_sha256}${plain}"
    else
        rm -f "${archive}.sha256" "${archive}"
        _fail "ERROR: Failed to download the checksum for huzf-linux-$(arch).tar.gz (HTTP ${sidecar_code})"
    fi

    # Download everything before huzf stops, because its Xray and any panel egress bridge
    # stop with it. Alpine's init script is the only file the archive lacks.
    if [[ $release == "alpine" ]]; then
        echo -e "${green}Downloading startup unit huzf.rc...${plain}"
        xui_rc_temp="/etc/init.d/huzf.tmp.$$"
        huzf_rc_stage=$xui_rc_temp
        rm -f "${xui_rc_temp}"
        ${curl_bin} -fLRo "${xui_rc_temp}" "https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/${script_ref}/huzf.rc" > /dev/null 2>&1
        if [[ $? -ne 0 ]]; then
            rm -f "${xui_rc_temp}" "${archive}"
            _fail "ERROR: Failed to download startup unit huzf.rc, please be sure that your server can access GitHub"
        fi
        if [[ ! -s "${xui_rc_temp}" ]]; then
            rm -f "${xui_rc_temp}" "${archive}"
            _fail "ERROR: Downloaded startup unit huzf.rc is empty, please be sure that your server can access GitHub"
        fi
    fi

    local extract_dir item
    extract_dir=$(mktemp -d "$(dirname "$xui_folder")/.huzf-extract.XXXXXXXX") ||
        _fail "ERROR: Cannot create a release staging directory"
    huzf_stage_dir=$extract_dir
    if ! tar zxf "$archive" -C "$extract_dir" || [[ ! -d "$extract_dir/huzf" ]]; then
        rm -rf "$extract_dir"
        rm -f "$archive"
        _fail "ERROR: Failed to extract Huzf. The current installation is untouched."
    fi
    rm -f "$archive"
    for item in huzf huzf.sh "bin/xray-linux-$(arch)"; do
        if [[ ! -s "$extract_dir/huzf/$item" || ! -f "$extract_dir/huzf/$item" || -L "$extract_dir/huzf/$item" ]]; then
            rm -rf "$extract_dir"
            _fail "ERROR: Release is missing $item. The current installation is untouched."
        fi
    done

    if [[ -e ${xui_folder}/ ]]; then
        echo -e "${green}Stopping Huzf...${plain}"
        # Keep the stopped, disabled unit in place so an update can be retried
        # if migration fails before the replacement unit is installed.
        if [[ $release == "alpine" ]]; then
            if [[ -f /etc/init.d/x-ui ]]; then
                legacy_rc_unit=/etc/init.d/x-ui
            fi
            if [[ -f /etc/init.d/huzf ]]; then
                rc-service huzf stop > /dev/null 2>&1
                rc-update del huzf > /dev/null 2>&1
            elif [[ -f /etc/init.d/x-ui ]]; then
                rc-service x-ui stop > /dev/null 2>&1
                rc-update del x-ui > /dev/null 2>&1
            else
                rm huzf-linux-$(arch).tar.gz -f > /dev/null 2>&1
                _fail "ERROR: Huzf service unit not installed."
            fi
        else
            if [[ -f "${xui_service}/x-ui.service" ]]; then
                legacy_service_unit="${xui_service}/x-ui.service"
            fi
            if [[ -f "${xui_service}/huzf.service" ]]; then
                systemctl stop huzf > /dev/null 2>&1
                systemctl disable huzf > /dev/null 2>&1
            elif [[ -f "${xui_service}/x-ui.service" ]]; then
                systemctl stop x-ui > /dev/null 2>&1
                systemctl disable x-ui > /dev/null 2>&1
            else
                rm huzf-linux-$(arch).tar.gz -f > /dev/null 2>&1
                _fail "ERROR: Huzf systemd unit not installed."
            fi
        fi
        # Kill any leftover mtg (MTProto) sidecars. Huzf runs them outside its own
        # lifecycle, so on Linux a stale one can survive the stop and keep holding
        # an inbound port with an outdated secret, silently breaking new clients.
        # The new panel respawns a clean mtg per inbound on next start.
        pkill -f 'mtg-linux-[^ ]* run ' > /dev/null 2>&1 || true
        pkill -f 'tuic-server.*-c .*bin/tuic/tuic_[0-9]+\.json' > /dev/null 2>&1 || true
        echo -e "${green}Removing old Huzf version...${plain}"
        rm ${xui_folder} -f > /dev/null 2>&1
        local template
        for template in huzf.service huzf.service.debian huzf.service.arch huzf.service.rhel; do
            if [[ ! "${xui_folder}/${template}" -ef "${xui_service}/huzf.service" ]]; then
                rm -f "${xui_folder}/${template}" > /dev/null 2>&1
            fi
        done
        rm ${xui_folder}/huzf -f > /dev/null 2>&1
        rm ${xui_folder}/huzf.sh -f > /dev/null 2>&1
        echo -e "${green}Removing old mtg version...${plain}"
        rm ${xui_folder}/bin/mtg-linux-$(arch) -f > /dev/null 2>&1
        echo -e "${green}Removing old xray version...${plain}"
        rm ${xui_folder}/bin/xray-linux-$(arch) -f > /dev/null 2>&1
        echo -e "${green}Removing old README and LICENSE file...${plain}"
        rm ${xui_folder}/bin/README.md -f > /dev/null 2>&1
        rm ${xui_folder}/bin/LICENSE -f > /dev/null 2>&1
        rm ${xui_folder}/bin/tuic-server -f > /dev/null 2>&1
        rm ${xui_folder}/bin/tuic -rf > /dev/null 2>&1
    else
        rm huzf-linux-$(arch).tar.gz -f > /dev/null 2>&1
        _fail "ERROR: Huzf not installed."
    fi

    # Merge the release contents into the existing install directory. Moving
    # the extracted directory itself would nest it as $xui_folder/huzf because
    # the stopped installation directory is intentionally kept for user files.
    if ! cp -a "$extract_dir/huzf/." "$xui_folder/"; then
        rm -rf "$extract_dir"
        _fail "ERROR: failed to place the extracted panel contents"
    fi
    rm -rf "$extract_dir"
    huzf_stage_dir=
    cd "$xui_folder" > /dev/null 2>&1
    if [[ $? -ne 0 || ! -s huzf ]]; then
        _fail "ERROR: Extracted Huzf archive is missing the Huzf binary -- the previous installation has already been removed, so the panel will not start until this is fixed; try running the update again"
    fi
    chmod +x huzf > /dev/null 2>&1

    # Check the system's architecture and rename the file accordingly.
    # The panel binary maps GOARCH=arm to "arm32" (internal/xray/process.go),
    # so the Xray binary must be named xray-linux-arm32; mtg keeps plain "arm".
    if [[ $(arch) == "armv5" || $(arch) == "armv6" || $(arch) == "armv7" ]]; then
        mv bin/xray-linux-$(arch) bin/xray-linux-arm32 > /dev/null 2>&1
        chmod +x bin/xray-linux-arm32 > /dev/null 2>&1
        if [[ -f bin/mtg-linux-$(arch) ]]; then
            mv bin/mtg-linux-$(arch) bin/mtg-linux-arm > /dev/null 2>&1
            chmod +x bin/mtg-linux-arm > /dev/null 2>&1
        fi
    fi

    chmod +x huzf bin/xray-linux-$(arch) > /dev/null 2>&1
    if [[ -f bin/mtg-linux-arm ]]; then
        chmod +x bin/mtg-linux-arm > /dev/null 2>&1
    elif [[ -f bin/mtg-linux-$(arch) ]]; then
        chmod +x bin/mtg-linux-$(arch) > /dev/null 2>&1
    fi

    # The archive's huzf.sh is built from the same commit as the binary.
    echo -e "${green}Installing huzf.sh script...${plain}"
    local xui_script_temp="/usr/bin/huzf-temp.$$"
    if ! cp -f huzf.sh "${xui_script_temp}" || ! mv -f "${xui_script_temp}" /usr/bin/huzf; then
        rm -f "${xui_script_temp}"
        _fail "ERROR: Failed to install huzf.sh script"
    fi

    chmod +x ${xui_folder}/huzf.sh > /dev/null 2>&1
    chmod +x /usr/bin/huzf > /dev/null 2>&1
    mkdir -p /var/log/huzf > /dev/null 2>&1

    echo -e "${green}Changing owner...${plain}"
    chown -R root:root ${xui_folder} > /dev/null 2>&1

    if [ -f "${xui_folder}/bin/config.json" ]; then
        echo -e "${green}Changing on config file permissions...${plain}"
        chmod 640 ${xui_folder}/bin/config.json > /dev/null 2>&1
    fi

    # Finish the schema/data migrations before the service starts.
    echo -e "${green}Migrating database...${plain}"
    if ! "${xui_folder}/huzf" migrate; then
        if [[ $release == "alpine" ]]; then
            rm -f "${xui_rc_temp}"
        fi
        _fail "ERROR: Database migration failed; Huzf was not started. Fix the migration error and rerun the update."
    fi
    setup_fail2ban

    if [[ $release == "alpine" ]]; then
        echo -e "${green}Installing startup unit huzf.rc...${plain}"
        mv -f "${xui_rc_temp}" /etc/init.d/huzf
        if [[ $? -ne 0 ]]; then
            rm -f "${xui_rc_temp}"
            _fail "ERROR: Failed to install startup unit huzf.rc"
        fi
        chmod +x /etc/init.d/huzf > /dev/null 2>&1
        chown root:root /etc/init.d/huzf > /dev/null 2>&1
        rc-update add huzf > /dev/null 2>&1
        if ! rc-service huzf start > /dev/null 2>&1; then
            _fail "ERROR: Huzf startup failed; the disabled legacy init script was preserved for retry"
        fi
    else
        if [ -f "huzf.service" ]; then
            echo -e "${green}Installing systemd unit...${plain}"
            if ! _install_xui_service_unit "huzf.service" "false"; then
                echo -e "${red}Failed to copy huzf.service${plain}"
                exit 1
            fi
        else
            service_installed=false
            case "${release}" in
                ubuntu | debian | armbian)
                    if [ -f "huzf.service.debian" ]; then
                        echo -e "${green}Installing debian-like systemd unit...${plain}"
                        if _install_xui_service_unit "huzf.service.debian" "false"; then
                            service_installed=true
                        fi
                    fi
                    ;;
                arch | manjaro | parch)
                    if [ -f "huzf.service.arch" ]; then
                        echo -e "${green}Installing arch-like systemd unit...${plain}"
                        if _install_xui_service_unit "huzf.service.arch" "false"; then
                            service_installed=true
                        fi
                    fi
                    ;;
                *)
                    if [ -f "huzf.service.rhel" ]; then
                        echo -e "${green}Installing rhel-like systemd unit...${plain}"
                        if _install_xui_service_unit "huzf.service.rhel" "false"; then
                            service_installed=true
                        fi
                    fi
                    ;;
            esac

            # If service file not found in tar.gz, download from GitHub
            if [ "$service_installed" = false ]; then
                echo -e "${yellow}Service files not found in tar.gz, downloading from GitHub...${plain}"
                case "${release}" in
                    ubuntu | debian | armbian)
                        service_unit_url="https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/${script_ref}/huzf.service.debian"
                        ;;
                    arch | manjaro | parch)
                        service_unit_url="https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/${script_ref}/huzf.service.arch"
                        ;;
                    *)
                        service_unit_url="https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/${script_ref}/huzf.service.rhel"
                        ;;
                esac

                if ! _install_xui_service_unit "$service_unit_url" "true"; then
                    echo -e "${red}Failed to install huzf.service from GitHub (${script_ref}) -- the release tarball did not ship one either${plain}"
                    exit 1
                fi
            fi
        fi
        chown root:root ${xui_service}/huzf.service > /dev/null 2>&1
        chmod 644 ${xui_service}/huzf.service > /dev/null 2>&1
        systemctl daemon-reload > /dev/null 2>&1
        systemctl enable huzf > /dev/null 2>&1
        if ! systemctl start huzf > /dev/null 2>&1; then
            _fail "ERROR: Huzf startup failed; the disabled legacy service unit was preserved for retry"
        fi
    fi

    if [[ -n "$legacy_service_unit" ]]; then
        rm -f -- "$legacy_service_unit" || _fail "ERROR: Huzf updated, but could not remove the disabled legacy service unit"
        systemctl daemon-reload > /dev/null 2>&1
    fi
    if [[ -n "$legacy_rc_unit" ]]; then
        rm -f -- "$legacy_rc_unit" || _fail "ERROR: Huzf updated, but could not remove the disabled legacy init script"
    fi

    config_after_update
    # OpenRC may return while the new daemon is still starting. Native HTTPS
    # installations record the local listener separately from any public NAT port.
    local native_port wait_until
    if [[ "$xui_folder" == /usr/local/huzf && -r /etc/huzf/native-tls.conf ]] && command -v ss >/dev/null; then
        native_port=$(awk -F= '$1 == "local" {print $2; exit}' /etc/huzf/native-tls.conf)
        if [[ "$native_port" =~ ^[0-9]{1,5}$ && "$native_port" == "${HUZF_PORT:-${XUI_PORT:-}}" ]]; then
            wait_until=$((SECONDS + 60))
            until ss -H -ltn "sport = :$native_port" 2>/dev/null | grep -q .; do
                if ((SECONDS >= wait_until)); then
                    _fail "ERROR: Huzf did not resume listening on local TCP $native_port within 60 seconds. Check the service logs."
                fi
                sleep 1
            done
        fi
    fi
    echo -e "${green}huzf ${tag_version}${plain} updating finished, it is running now..."
    echo -e ""
    echo -e "┌───────────────────────────────────────────────────────┐
│  ${blue}huzf control menu usages (subcommands):${plain}              │
│                                                       │
│  ${blue}huzf${plain}              - Admin Management Script          │
│  ${blue}huzf start${plain}        - Start                            │
│  ${blue}huzf stop${plain}         - Stop                             │
│  ${blue}huzf restart${plain}      - Restart                          │
│  ${blue}huzf status${plain}       - Current Status                   │
│  ${blue}huzf settings${plain}     - Current Settings                 │
│  ${blue}huzf enable${plain}       - Enable Autostart on OS Startup   │
│  ${blue}huzf disable${plain}      - Disable Autostart on OS Startup  │
│  ${blue}huzf log${plain}          - Check logs                       │
│  ${blue}huzf banlog${plain}       - Check Fail2ban ban logs          │
│  ${blue}huzf update${plain}       - Update                           │
│  ${blue}huzf legacy${plain}       - Legacy version                   │
│  ${blue}huzf install${plain}      - Install                          │
│  ${blue}huzf uninstall${plain}    - Uninstall                        │
└───────────────────────────────────────────────────────┘"
}

echo -e "${green}Running...${plain}"
require_writable_update_paths
install_base
update_huzf $1
