[English](README.md) | [فارسی](README.fa_IR.md) | [العربية](README.ar_EG.md) | [中文](README.zh_CN.md) | [Español](README.es_ES.md) | [Русский](README.ru_RU.md) | [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="huzf" src="./frontend/src/assets/login-logo.png">
</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn" alt="Release"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg" alt="Build"></a>
  <a href="https://go.dev/doc/install"><img src="https://img.shields.io/github/go-mod/go-version/mr-huzhifei/huzfvpn.svg" alt="Go 版本"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases/latest"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg" alt="Downloads"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL%20V3-blue.svg?longCache=true" alt="License"></a>
  <a href="https://pkg.go.dev/github.com/Mr-huzhifei/Huzfvpn/v3"><img src="https://pkg.go.dev/badge/github.com/Mr-huzhifei/Huzfvpn/v3.svg" alt="Go Reference"></a>
  <a href="https://mr-huzhifei.github.io/Huzfvpn/"><img src="https://img.shields.io/badge/文档-在线-22d3ee" alt="在线文档"></a>
</p>

**huzf** 是基于上游 [3x-ui](https://github.com/MHSanaei/3x-ui) 的本地品牌化版本，用于管理 [Xray-core](https://github.com/XTLS/Xray-core) 服务器。它提供简洁、多语言的 Web 面板，帮助你部署、配置和监控各种代理与 VPN 协议——从单台 VPS 到多节点部署。

此构建保留上游 3X-UI 的核心架构、协议和兼容接口，仅应用 huzf 品牌。

> [!IMPORTANT]
> 本项目仅供个人使用。请勿将其用于非法目的，也请勿在生产环境中使用。

## 功能特性

- **多协议入站** — VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC v5、Hysteria2、MTProto、HTTP、SOCKS (Mixed)、Dokodemo-door / Tunnel 和 TUN。
- **现代传输与安全** — TCP (Raw)、mKCP、WebSocket、gRPC、HTTPUpgrade 和 XHTTP，并通过 TLS、XTLS 和 REALITY 加密。
- **内置 AmneziaWG** — 抗 DPI 的 WireGuard 直接在面板内的用户态网络栈上运行，无需内核模块、DKMS 或额外软件包。
- **内置 TUIC v5** — 进程内 Go QUIC 服务器，接入 Xray 路由并按客户端统计流量；服务端支持 BBR 与 New Reno。
- **MTProto 代理** — 按客户端配置 FakeTLS 密钥、广告标签和配额，实时生效且不会断开已有连接。
- **回落 (Fallback)** — 通过 Xray 的 fallback 功能在单个端口上提供多种协议（例如在 443 端口上同时使用 VLESS 和 Trojan）。
- **按客户端管理** — 流量配额、到期日期、可豁免受信任地址的 IP 限制、HWID 设备数限制、定时续期周期、实时在线状态，以及一键分享链接、二维码和订阅。
- **流量统计** — 按入站、按客户端、按出站统计，并支持重置控制。
- **多节点支持** — 从单一面板管理并扩展到多台服务器，并可将入站克隆到其他节点。
- **出站与路由** — WARP、NordVPN、PIA、自定义路由规则、支持均衡器间回退的负载均衡器，以及出站代理链。内置的 geosite 与 geoip 分类可直接在规则编辑器中浏览。
- **内置订阅服务器** — 提供 raw、JSON 和 Clash 输出，可依据客户端 User-Agent 自动选择，并支持[自定义页面模板](docs/custom-subscription-templates.md)。
- **Telegram 和 Discord 机器人**，用于远程监控和管理。
- **RESTful API**，支持带作用域、可设置有效期的令牌，并提供面板内置的 API 参考文档。
- **可安装面板 (PWA)** — 将 huzf 固定到桌面或手机主屏幕。
- **灵活的存储** — SQLite（默认）或 PostgreSQL。
- **14 种界面语言**，支持深色和浅色主题。
- **Fail2ban 集成**，用于强制执行按客户端的 IP 限制。

## 截图

<details>
<summary>点击展开</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/01-overview-dark.png">
  <img alt="总览" src="./media/01-overview-light.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-add-inbound-dark.png">
  <img alt="添加入站" src="./media/02-add-inbound-light.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-add-client-dark.png">
  <img alt="添加客户端" src="./media/03-add-client-light.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-add-nodes-dark.png">
  <img alt="配置" src="./media/05-add-nodes-light.png">
</picture>

</details>

## 快速开始

一行命令安装：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

安装完成后会生成随机用户名、密码和访问路径。默认端口为 **2053**；若使用面板自签证书的 HTTPS 模式，请以安装脚本输出为准。运行 `huzf` 打开管理菜单，可查看/重置登录凭据、管理 SSL 证书、启停服务等。

安装器的 SSL 菜单新增了“为 IP 生成 100 年自签证书”选项，无需域名或开放 80 端口，证书包含服务器 IP。自签证书会加密连接，但浏览器默认不信任它并显示警告；要消除警告，需在自己的设备上手动信任该证书。无人值守安装可设置 `HUZF_SSL_MODE=self-signed`。

若要安装特定版本，请在命令后附加对应的标签（例如 `v2.0.0`）：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh) v2.0.0
```

若要安装滚动更新的 **dev** 版本（来自 `main` 的最新逐次提交预发布版本，而非稳定版本），请传入 `dev-latest`：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh) dev-latest
```

安装过程中会生成随机的用户名、密码和访问路径。安装完成后，运行 `huzf` 打开管理菜单，您可以在其中启动/停止服务、查看或重置登录凭据、管理 SSL 证书等。

每个发布资源都会在其旁边附带一个 `.sha256` 校验和。`install.sh` 和更新程序都会据此校验压缩包，不匹配时中止。

## 文档导航

访问 **[Huzf 在线文档](https://mr-huzhifei.github.io/Huzfvpn/)**，查找安装、协议配置、运维流程和 API 参考；文档站内含搜索和浏览器端配置工具。首次部署建议从[安装指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/installation/)开始，再按[首次登录与安全加固](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/)完成面板保护。

| 你要做什么 | 相关文档 |
| --- | --- |
| 安装、更新或安全开放面板 | [安装](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/installation/) · [首次登录与加固](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/) · [更新与卸载](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/update-uninstall/) |
| 添加入站、协议和客户端 | [入站](https://mr-huzhifei.github.io/Huzfvpn/docs/config/inbounds/) · [REALITY](https://mr-huzhifei.github.io/Huzfvpn/docs/config/reality/) · [客户端](https://mr-huzhifei.github.io/Huzfvpn/docs/config/clients/) · [传输方式](https://mr-huzhifei.github.io/Huzfvpn/docs/config/transports/) |
| 配置协议特性与分享链接 | [AmneziaWG](https://mr-huzhifei.github.io/Huzfvpn/docs/config/amneziawg/) · [TUIC](https://mr-huzhifei.github.io/Huzfvpn/docs/config/tuic/) · [分享链接](https://mr-huzhifei.github.io/Huzfvpn/docs/config/share-links/) |
| 设置订阅、反向代理和备份 | [订阅](https://mr-huzhifei.github.io/Huzfvpn/docs/config/subscription/) · [反向代理](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/reverse-proxy/) · [备份与恢复](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/backup-restore/) |
| 运维多台服务器和安全防护 | [多节点](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/multi-node/) · [出站与路由](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/outbounds-routing/) · [安全加固](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/security/) |
| 查询配置、API 或排查问题 | [环境变量](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/env-vars/) · [数据库](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/database/) · [API 参考](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/api/) · [故障排查](https://mr-huzhifei.github.io/Huzfvpn/docs/help/troubleshooting/) · [常见问题](https://mr-huzhifei.github.io/Huzfvpn/docs/help/faq/) |

文档站还提供分享链接检查、协议配置、防火墙规则、安装命令和反向代理等浏览器工具；内容在本地浏览器中生成。请勿将真实密码、令牌或订阅地址粘贴到 issue 或截图中。

### 无人值守安装

安装程序也可以**非交互式**运行，适用于 cloud-init。
设置 `XUI_NONINTERACTIVE=1`（或在无 TTY 的情况下通过管道传入），它就会全程
零提示地完成端到端安装，生成随机凭据并写入
`/etc/huzf/install-result.env`。请参阅 [`deploy/`](deploy/)：

- [Cloud-init user-data](deploy/cloud-init/) — 在任意云平台上无人值守安装（Hetzner/AWS/DO/Vultr/GCP/Azure/Oracle）
- [Hetzner Cloud 说明](deploy/marketplace/hetzner/) — 在 Hetzner 上基于 cloud-init 的部署

## 支持的平台

**操作系统：** Ubuntu、Debian、Armbian、Fedora、CentOS、RHEL、AlmaLinux、Rocky Linux、Oracle Linux、Amazon Linux、Virtuozzo、Arch、Manjaro、Parch、openSUSE (Tumbleweed / Leap)、Alpine 和 Windows。

**架构：** `amd64` · `386` · `arm64` (aarch64) · `armv7` · `armv6` · `armv5` · `s390x`。

## 数据库选项

Huzf 支持两种后端，可在安装时选择：

- **SQLite**（默认）— 位于 `/etc/huzf/huzf.db` 的单个文件。无需配置，适合中小型部署。
- **PostgreSQL** — 推荐用于大量客户端或多节点设置。安装程序可以为您在本地安装 PostgreSQL，或接受指向现有服务器的 DSN。

运行时通过环境变量选择后端（安装程序会为您写入 `/etc/default/huzf`）：

```
HUZF_DB_TYPE=postgres
HUZF_DB_DSN=postgres://xui:password@127.0.0.1:5432/xui?sslmode=disable
```

### 将现有的 SQLite 安装迁移到 PostgreSQL

```bash
huzf migrate-db --dsn "postgres://xui:password@127.0.0.1:5432/xui?sslmode=disable"
# 然后在 /etc/default/huzf 中设置 HUZF_DB_TYPE 和 HUZF_DB_DSN 并重启：
systemctl restart huzf
```

源 SQLite 文件保持不变；在确认新后端正常工作后，请手动删除它。

### Docker

默认 `docker compose up -d` 会从工作树构建镜像、使用 SQLite，并将面板端口 `2053` 发布到所有宿主机网卡；只在你明确需要直接开放面板时使用。

宝塔反代推荐使用固定版本、端口仅绑定回环的 [`docker-compose.baota.yml`](docker-compose.baota.yml)。它将面板 `2053` 和订阅 `2096` 绑定到宿主机 loopback。可在独立部署目录运行：

```bash
mkdir -p huzf-baota && cd huzf-baota
curl -fLo docker-compose.baota.yml https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/docker-compose.baota.yml
mkdir -p db cert acme
docker compose -f docker-compose.baota.yml pull
docker compose -f docker-compose.baota.yml up -d
```

示例固定使用镜像 `v2.0.0`；升级前备份持久化数据，再明确更新版本标签。代理入站的 TCP/UDP 端口需按需单独发布。完整说明见[中文安装指南](docs/content/docs/zh/guide/installation.mdx)和[宝塔反向代理指南](docs/content/docs/zh/operations/reverse-proxy.mdx)。

默认 `docker-compose.yml` 使用 SQLite。若要使用捆绑的 PostgreSQL 服务，请取消注释其中两行 `HUZF_DB_*` 环境变量，并使用对应 profile 启动：

```bash
docker compose --profile postgres up -d
```

该镜像捆绑 Fail2ban（默认启用），用于强制执行按客户端的 **IP 限制**。Fail2ban 使用 `iptables` 封禁，需要 `NET_ADMIN`（IPv6 还需 `NET_RAW`）；Compose 示例已授予所需权限。Docker 网络路径会影响面板实际看到的源 IP，请验证 Huzf 记录的源 IP 和 IP 限制封禁效果。

## 环境变量

优先使用 `HUZF_*` 变量。现有部署可继续使用对应的 `XUI_*` 变量，它们仍作为兼容回退保留。

| 变量 | 说明 | 默认值 |
| --- | --- | --- |
| `HUZF_DB_TYPE` | 数据库后端：`sqlite` 或 `postgres` | `sqlite` |
| `HUZF_DB_DSN` | PostgreSQL 连接字符串（当 `HUZF_DB_TYPE=postgres` 时） | — |
| `HUZF_DB_FOLDER` | SQLite 数据库文件所在目录 | `/etc/huzf` |
| `HUZF_DB_MAX_OPEN_CONNS` | 最大打开连接数（PostgreSQL 连接池；SQLite 默认 8，PostgreSQL 默认 25） | — |
| `HUZF_DB_MAX_IDLE_CONNS` | 最大空闲连接数（PostgreSQL 连接池；SQLite 默认 4，PostgreSQL 默认 25） | — |
| `HUZF_INIT_WEB_BASE_PATH` | Web 面板的初始 URI 路径 | `/` |
| `HUZF_ENABLE_FAIL2BAN` | 启用基于 Fail2ban 的 IP 限制 | `true` |
| `HUZF_LOG_LEVEL` | 日志级别（`debug`、`info`、`notice`、`warning`、`error`） | `info` |
| `HUZF_DEBUG` | 启用调试模式 | `false` |
| `HUZF_TUNNEL_HEALTH_MONITOR` | 启用隧道健康监控（探测某个 URL，在连续多次失败后重启 Xray；重启会断开所有客户端）。该组变量目前仅读取 `XUI_TUNNEL_HEALTH_*` 形式 | `false` |
| `HUZF_TUNNEL_HEALTH_PROXY` | 探测请求所经过的代理；将其指向本地 Xray 入站，使探测能够测试隧道（例如 `socks5://127.0.0.1:1080`）。留空表示探测仅检查主机连通性 | — |
| `HUZF_TUNNEL_HEALTH_URL` | 用于检测隧道健康状况的探测 URL | `https://www.cloudflare.com/cdn-cgi/trace` |
| `HUZF_TUNNEL_HEALTH_INTERVAL` | 两次探测之间的间隔 | `30s` |
| `HUZF_TUNNEL_HEALTH_TIMEOUT` | 单次探测的超时时间 | `10s` |
| `HUZF_TUNNEL_HEALTH_FAILURES` | 触发重启前的连续失败次数 | `3` |
| `HUZF_TUNNEL_HEALTH_COOLDOWN` | 两次连续重启之间的最小间隔 | `5m` |
| `NODE_TOKEN_ENCRYPTION` | 节点 API 令牌的静态加密：`off`、`migration` 或 `required`（注意：无 `HUZF_` 前缀） | `off` |
| `HUZF_NODE_TOKEN_KEY_FILE` | JSON 密钥环（权限 `0600`），包含活动密钥 ID 及其 base64 编码的 32 字节密钥 | `/etc/huzf/node_token_key.json` |
| `HUZF_NODE_TOKEN_KEY` | 单个 base64 编码的 32 字节密钥，在未设置 `HUZF_NODE_TOKEN_KEY_FILE` 时使用 | — |

完整列表请参阅[环境变量参考](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/env-vars/)。

## 从上游 3x-ui / x-ui 迁移

安装脚本会自动识别旧的 `/etc/x-ui`、`x-ui.db`、`/var/log/x-ui` 与旧环境文件，
继续使用原有数据，不会新建空库；`XUI_*` 环境变量仍作为兼容回退保留，新配置推荐使用
`HUZF_*`。

## 支持的语言

面板界面提供 14 种语言：

English · فارسی · العربية · 中文（简体） · 中文（繁體） · Español · Русский · Українська · Türkçe · Tiếng Việt · 日本語 · Bahasa Indonesia · Português (Brasil) · Slovenčina

## 贡献

欢迎贡献。在提交 issue 或 pull request 之前，请阅读[贡献指南](/CONTRIBUTING.md)。

## 特别感谢

- [alireza0](https://github.com/alireza0/)

## 致谢

- [Loyalsoldier v2ray rules dat](https://github.com/Loyalsoldier/v2ray-rules-dat) (许可证：**GPL-3.0**)：_为 V2Ray/Xray 及兼容客户端提供增强的 GeoIP 和 GeoSite 数据库。_
- [Iran v2ray rules](https://github.com/FDeghy/Iran-v2ray-rules) (许可证：**GPL-3.0**)：_增强的 v2ray/xray 和 v2ray/xray-clients 路由规则，内置伊朗域名，专注于安全性和广告拦截。_
- [Russia v2ray rules](https://github.com/runetfreedom/russia-v2ray-rules-dat) (许可证：**GPL-3.0**)：_此仓库包含基于俄罗斯被阻止域名和地址数据自动更新的 V2Ray 路由规则。_

安装包使用的 6 个 GeoIP/GeoSite 数据库镜像托管在本项目的 [geodata-latest 发布页](https://github.com/Mr-huzhifei/Huzfvpn/releases/tag/geodata-latest)，并附带上游许可证文本和 SHA-256 校验和。

## 社区工具

社区围绕 Huzf 上游 3x-ui 生态构建的工具和集成。

- [terraform-provider-3x-ui](https://github.com/batonogov/terraform-provider-threexui) (许可证: **MIT**): _使用 Terraform / OpenTofu 通过代码管理入站、客户端、面板设置和 Xray 配置。_
- [3X-UI Manager](https://github.com/yukh975/3X-UI-Manager) (许可证: **MIT**): _3x-ui 的原生 Android 客户端 — 仪表板、入站、带二维码分享的客户端、节点以及多面板管理。可在 F-Droid 获取。_
- [3x-ui-exporter](https://github.com/nike38rus/3x-ui-exporter) (许可证: **MIT**): _适用于 3x-ui 和 Xray Core 的轻量级 Prometheus 导出器和 Grafana 仪表板 — 实时流量吞吐、活跃客户端、打开的套接字、负载均衡器和延迟健康状况。_

## 支持项目

**如果这个项目对您有帮助，您可以给它一个**:star2:

<a href="https://www.huzf.cn/sponsor.html" target="_blank">
<img src="./media/default-yellow.png" alt="支持 Huzf" style="height: 70px !important;width: 277px !important;" >
</a>

</br>
<a href="https://www.huzf.cn/sponsor.html" target="_blank" rel="noreferrer noopener">
   <img src="./media/donation-button-black.svg" alt="支持 Huzf">
</a>

## 星标历史

以下展示的是上游 [3x-ui](https://github.com/MHSanaei/3x-ui) 仓库的历史数据，供参考本项目所基于的生态。

<a href="https://www.star-history.com/?repos=mhsanaei%2F3x-ui&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=mhsanaei/3x-ui&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=mhsanaei/3x-ui&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=mhsanaei/3x-ui&type=date&legend=top-left" />
 </picture>
</a>

<p align="center">
 <a href="https://www.star-history.com/mhsanaei/3x-ui">
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/badge?repo=MHSanaei/3x-ui&type=rank&theme=dark" /><source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/badge?repo=MHSanaei/3x-ui&type=rank" /><img alt="Star History Rank" src="https://api.star-history.com/badge?repo=MHSanaei/3x-ui&type=rank" /></picture> <picture><source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/badge?repo=MHSanaei/3x-ui&type=trending&theme=dark" /><source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/badge?repo=MHSanaei/3x-ui&type=trending" /><img alt="GitHub Trending Repository of the Day" src="https://api.star-history.com/badge?repo=MHSanaei/3x-ui&type=trending" /></picture>
 </a>
</p>
