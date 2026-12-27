#!/bin/bash
# Huzf 宝塔 Nginx 反向代理安装脚本
#
# 使用前请先安装宝塔面板（www.bt.cn）并准备好一个已解析到本机的域名。
# 脚本会：
#   1. 读取 Huzf 面板的当前端口和 Web 基础路径（可手动传入覆盖）
#   2. 检查并安装/启用宝塔 Nginx（基于宝塔默认安装路径）
#   3. 将生成的 Nginx 配置写入宝塔站点目录
#   4. 校验配置语法并重载 Nginx
#
# 用法：
#   ./bt-reverse-proxy-huzf.sh                       # 自动读取面板设置
#   HZ_DOMAIN=panel.example.com ./bt-reverse-proxy-huzf.sh
#   HZ_DOMAIN=panel.example.com HZ_PORT=2053 HZ_BASE=/panel ./bt-reverse-proxy-huzf.sh
#
# 可选环境变量：
#   HZ_DOMAIN  域名（默认从 Huzf 面板设置读取，读不到则报错退出）
#   HZ_PORT    面板监听端口（默认从面板设置读取）
#   HZ_BASE    Web 基础路径（默认从面板设置读取，例如 /panel）
#   HZ_SSL     是否启用 HTTPS 反代（yes/no，默认 no；启用前请先在宝塔申请证书）

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()  { printf "${GREEN}[INFO]${NC} %s\n" "$*"; }
warn()  { printf "${YELLOW}[WARN]${NC} %s\n" "$*"; }
die()   { printf "${RED}[ERROR]${NC} %s\n" "$*" >&2; exit 1; }

BT_NGINX_BIN="${HZ_BT_NGINX_BIN:-/www/server/nginx/sbin/nginx}"
BT_VHOST_DIR="${HZ_BT_VHOST_DIR:-/www/server/panel/vhost/nginx}"
BT_CERT_DIR="${HZ_BT_CERT_DIR:-/www/server/panel/vhost/cert}"

# ---------- 读取 Huzf 面板设置 ----------
PANEL_CLI="${HZ_PANEL_CLI:-/usr/bin/huzf}"
if [ ! -x "${PANEL_CLI}" ] && [ -z "${HZ_PANEL_CLI:-}" ]; then
    PANEL_CLI="/usr/local/huzf/huzf"
fi
[ -x "${PANEL_CLI}" ] || die "未找到 huzf 面板程序（尝试了 /usr/bin/huzf 与 /usr/local/huzf/huzf）"

SETTINGS="$("${PANEL_CLI}" setting -show true 2>/dev/null || true)"

panel_port=""
panel_base=""
if [ -n "${SETTINGS}" ]; then
    panel_port="$(printf '%s\n' "${SETTINGS}" | grep -Eo 'port: [0-9]+' | awk '{print $2}' | head -n1)"
    panel_base="$(printf '%s\n' "${SETTINGS}" | grep -Eo 'webBasePath: [^ ]+' | awk '{print $2}' | head -n1)"
fi

DOMAIN="${HZ_DOMAIN:-}"
PORT="${HZ_PORT:-${panel_port:-2053}}"
BASE="${HZ_BASE:-${panel_base:-/}}"
SSL="${HZ_SSL:-no}"

[ -n "${DOMAIN}" ] || die "无法确定域名，请通过 HZ_DOMAIN=你的域名 指定"
[[ "${DOMAIN}" =~ ^[A-Za-z0-9.-]+$ && "${DOMAIN}" != .* && "${DOMAIN}" != *. && "${DOMAIN}" != *..* ]] || die "域名格式无效：${DOMAIN}"
read -r -a DOMAIN_LABELS <<< "${DOMAIN//./ }"
for label in "${DOMAIN_LABELS[@]}"; do
    [[ "${#label}" -le 63 && "${label}" =~ ^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?$ ]] || die "域名格式无效：${DOMAIN}"
done
[[ "${#DOMAIN}" -le 253 ]] || die "域名长度无效：${DOMAIN}"
[[ "${PORT}" =~ ^[0-9]{1,5}$ ]] || die "面板端口无效：${PORT}"
PORT_NUMBER=$((10#${PORT}))
(( PORT_NUMBER >= 1 && PORT_NUMBER <= 65535 )) || die "面板端口超出范围：${PORT}"
PORT="${PORT_NUMBER}"
[[ "${BASE}" = "/" || "${BASE}" =~ ^(/[A-Za-z0-9._~-]+)*/?$ ]] || die "Web 基础路径包含不支持的字符：${BASE}"
case "${SSL}" in yes|1|true) SSL=yes;; *) SSL=no;; esac
[ "${BASE}" = "/" ] || BASE="/${BASE#/}"
BASE="${BASE%/}"
[ -n "${BASE}" ] || BASE="/"
read -r -a BASE_SEGMENTS <<< "${BASE//\// }"
for segment in "${BASE_SEGMENTS[@]}"; do
    [[ "${segment}" != "." && "${segment}" != ".." ]] || die "Web 基础路径不能包含 . 或 .. 路径段：${BASE}"
done
BASE_PATH="${BASE%/}"
LOCATION_PATH="${BASE_PATH}/"

info "目标：${DOMAIN} -> 127.0.0.1:${PORT}${BASE}（SSL=${SSL}）"

# ---------- 检查宝塔 Nginx ----------
if [ -x "${BT_NGINX_BIN}" ]; then
    info "检测到宝塔 Nginx：${BT_NGINX_BIN}"
elif command -v nginx >/dev/null 2>&1; then
    warn "未在宝塔默认路径找到 Nginx，使用系统 Nginx；配置将写入宝塔站点目录，语法校验仍可用"
else
    die "未检测到 Nginx。请先在宝塔面板「软件商店」安装 Nginx"
fi

[ -d "${BT_VHOST_DIR}" ] || die "未找到宝塔站点目录 ${BT_VHOST_DIR}，请确认宝塔面板已安装"

CONF_FILE="${BT_VHOST_DIR}/${DOMAIN}.conf"
if [ -e "${CONF_FILE}" ] || [ -L "${CONF_FILE}" ]; then
    die "站点配置已存在：${CONF_FILE}。为避免覆盖现有宝塔站点，请先备份并手动选择新域名或安全合并配置"
fi

if [ -x "${BT_NGINX_BIN}" ]; then
    NGINX_BIN="${BT_NGINX_BIN}"
else
    NGINX_BIN="$(command -v nginx)"
fi

TEMP_CONF_FILE=""
CONFIG_DEVICE_INODE=""
CONFIG_INSTALLED=no
NGINX_RELOAD_ATTEMPTED=no
cleanup() {
    local status=$?
    local current_device_inode=""
    local config_removed=no
    trap - EXIT
    if [ -n "${TEMP_CONF_FILE}" ]; then
        rm -f -- "${TEMP_CONF_FILE}"
    fi
    if [ -n "${CONFIG_DEVICE_INODE}" ] && [ "${CONFIG_INSTALLED}" != yes ]; then
        if [ -e "${CONF_FILE}" ] || [ -L "${CONF_FILE}" ]; then
            current_device_inode="$(stat -c '%d:%i' -- "${CONF_FILE}" 2>/dev/null || true)"
            if [ "${current_device_inode}" = "${CONFIG_DEVICE_INODE}" ]; then
                if rm -f -- "${CONF_FILE}"; then
                    config_removed=yes
                fi
            else
                warn "站点配置已被其他进程替换，未删除：${CONF_FILE}"
            fi
        else
            config_removed=yes
        fi
        if [ "${NGINX_RELOAD_ATTEMPTED}" = yes ] && [ "${config_removed}" = yes ]; then
            if "${NGINX_BIN}" -t >/dev/null 2>&1 && "${NGINX_BIN}" -s reload >/dev/null 2>&1; then
                warn "已删除失败配置并重新加载原有 Nginx 配置"
            else
                warn "已删除失败配置，但无法重新加载原有 Nginx 配置；请检查 Nginx 状态"
            fi
        fi
        if [ "${status}" -ne 0 ]; then
            warn "已删除生成的配置 ${CONF_FILE}；原有站点文件未被覆盖"
        fi
    fi
    return "${status}"
}
trap cleanup EXIT

TEMP_CONF_FILE="$(mktemp "${BT_VHOST_DIR}/.huzf-nginx.XXXXXX")" || die "无法在 ${BT_VHOST_DIR} 创建临时配置文件"

# ---------- 生成待安装配置 ----------
if [ "${SSL}" = "yes" ]; then
    CERT_PEM="${BT_CERT_DIR}/${DOMAIN}/fullchain.pem"
    KEY_PEM="${BT_CERT_DIR}/${DOMAIN}/privkey.pem"
    [ -f "${CERT_PEM}" ] || warn "未找到证书 ${CERT_PEM}，将生成配置但需先在宝塔申请证书"
    [ -f "${KEY_PEM}" ]  || warn "未找到私钥 ${KEY_PEM}，将生成配置但需先在宝塔申请证书"

    cat > "${TEMP_CONF_FILE}" <<EOF
# Huzf 反向代理站点（由 bt-reverse-proxy-huzf.sh 生成）
server {
    listen 80;
    listen [::]:80;
    server_name ${DOMAIN};
    return 301 https://\$host\$request_uri;
}

server {
    listen 443 ssl;
    listen [::]:443 ssl;
    http2 on;
    server_name ${DOMAIN};

    ssl_certificate     ${CERT_PEM};
    ssl_certificate_key ${KEY_PEM};
    ssl_protocols       TLSv1.2 TLSv1.3;

    location ${LOCATION_PATH} {
        proxy_pass http://127.0.0.1:${PORT}${LOCATION_PATH};
        proxy_http_version 1.1;
        proxy_set_header Host \$http_host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
    }
}
EOF
else
    cat > "${TEMP_CONF_FILE}" <<EOF
# Huzf 反向代理站点（由 bt-reverse-proxy-huzf.sh 生成）
server {
    listen 80;
    listen [::]:80;
    server_name ${DOMAIN};

    location ${LOCATION_PATH} {
        proxy_pass http://127.0.0.1:${PORT}${LOCATION_PATH};
        proxy_http_version 1.1;
        proxy_set_header Host \$http_host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
    }
}
EOF
fi

chmod 644 "${TEMP_CONF_FILE}"
CONFIG_DEVICE_INODE="$(stat -c '%d:%i' -- "${TEMP_CONF_FILE}")"
if ! ln -- "${TEMP_CONF_FILE}" "${CONF_FILE}"; then
    die "无法创建站点配置 ${CONF_FILE}；该路径可能已被其他进程占用"
fi
CONFIG_DEVICE_INODE="$(stat -c '%d:%i' -- "${CONF_FILE}")"
rm -f -- "${TEMP_CONF_FILE}"
TEMP_CONF_FILE=""
info "已安全创建配置：${CONF_FILE}"

# ---------- 校验并重载 ----------
if "${NGINX_BIN}" -t 2>/dev/null; then
    info "Nginx 配置校验通过，重载中…"
    NGINX_RELOAD_ATTEMPTED=yes
    "${NGINX_BIN}" -s reload 2>/dev/null || die "Nginx 重载失败，已尝试恢复原有配置"
    CONFIG_INSTALLED=yes
    info "完成：https://${DOMAIN}${LOCATION_PATH}"
else
    die "Nginx 配置校验失败，已清理新配置并保留原有站点"
fi
