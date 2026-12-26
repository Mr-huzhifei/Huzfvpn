<h1 align="center"><img src="./frontend/src/assets/login-logo.png" width="38" alt=""> Huzf</h1>

<p align="center">自托管的代理管理面板，在一个界面管理入站、客户端、订阅和多台服务器。</p>

<p align="center">
  <a href="#快速安装"><strong>快速安装</strong></a>　·　<a href="https://mr-huzhifei.github.io/Huzfvpn-new/">中文文档</a>　·　<a href="https://github.com/Mr-huzhifei/Huzfvpn-new/wiki/ZH-Home">中文 Wiki</a>　·　<a href="https://github.com/Mr-huzhifei/Huzfvpn-new/releases/latest">下载稳定版</a>　·　<a href="#更新与备份">更新与备份</a>
</p>

<img src="./media/huzf-dashboard-overview.png" alt="Huzf 面板：服务器状态、流量趋势与运行服务" width="100%">

## 快速安装

已有宝塔和 Nginx，选 **宝塔反向代理**。只用 Docker，选 **标准 Compose**。两种方式都直接拉取预构建镜像，不需要 Git、Go 或 Node.js，也不会在服务器上编译。

### 宝塔反向代理

准备好 Linux、Docker 和 Compose v2，在要存放数据的目录执行：

```bash
bash <(curl -fLsS https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-docker-baota.sh)
```

脚本创建 `huzf-baota/`，使用宿主机网络。按[宝塔反向代理指南](https://mr-huzhifei.github.io/Huzfvpn-new/docs/operations/reverse-proxy/)配置回源：

| 服务 | 宝塔反向代理目标 | 访问范围 |
| --- | --- | --- |
| 管理面板 | `http://127.0.0.1:2053` | 仅管理员访问，启用 HTTPS |
| 订阅服务 | `http://127.0.0.1:2096` | 如需订阅，使用独立域名 |

面板和订阅端口不需要对公网放行。入站端口直接在宿主机监听，请避开 Nginx 已用的端口，只放行需要的 TCP 或 UDP 端口。

### 标准 Compose

默认配置会在所有网卡发布 `2053`。**先在防火墙限制管理来源**，再执行新装命令：

```bash
mkdir huzf && cd huzf &&
curl -fLsS https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/docker-compose.yml -o docker-compose.yml &&
docker compose pull huzf && docker compose up -d --no-build huzf
```

启动后执行 `docker compose ps` 查看状态。镜像为 `ghcr.io/mr-huzhifei/huzfvpn-new:latest`，拉取失败时命令会停止，不会退回本地构建。默认使用 SQLite；如需 PostgreSQL，请参考[数据库配置](https://mr-huzhifei.github.io/Huzfvpn-new/docs/reference/database/)。

> [!IMPORTANT]
> Docker 新建数据库的初始用户名和密码均为 `huzf`，已有数据库沿用原账号。请在受限网络中[首次登录](https://mr-huzhifei.github.io/Huzfvpn-new/docs/guide/first-login/)，立即改密并启用双重验证，再开放 HTTPS 访问。

<details>
<summary><strong>不使用 Docker：Linux 安装器</strong></summary>

快速安装最新稳定版：

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

更适合生产环境的审阅式安装：

```bash
curl -fL https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh -o install.sh
less install.sh
bash install.sh
```

安装指定版本时，在命令末尾附加发布标签，例如 `v2.0.0`。`dev-latest` 是来自 `main` 的滚动开发版，不建议生产环境使用：

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh) v2.0.0
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh) dev-latest
```

安装器会生成随机用户名、密码、面板端口和 Web 根路径，并将结果写入 `/etc/huzf/install-result.env`。该文件权限为 `600`，请保存后立即修改密码。

</details>

<details>
<summary><strong>原生 HTTPS：Debian、Ubuntu、Alpine 与证书配置</strong></summary>

独立脚本会直接校验并安装发布包。以 root 身份下载并审阅，执行时只需这个文件。新装使用 SQLite，用户名为 `huzf`，随机密码保存在 `/etc/huzf/install-result.env`（`0600`）。仅允许管理设备访问面板。

```sh
curl -fLsS https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-native.sh -o install-native.sh
sh install-native.sh --help
```

**先选端口。** 默认本机监听 TCP `443`。如果公网只开放高端口，按实际网络选一行，在同一个终端继续选择证书。

```sh
# 云厂商已将公网 24443 转发到本机 443
export HUZF_SSL_PUBLIC_PORT=24443
# 或者本机直接监听 24443，公网端口相同
export HUZF_PANEL_PORT=24443
```

`HUZF_SSL_PUBLIC_PORT` 只改变访问地址。端口转发和防火墙由你配置。证书校验的是域名或 IP，换端口不需要重新签发。

**有域名，只开放高端口。** 推荐 DNS-01。将域名解析到服务器，安装 Certbot 和对应的 DNS 插件。以下示例使用 [Cloudflare 插件](https://certbot-dns-cloudflare.readthedocs.io/en/stable/)。仅授予目标区域所需的 DNS 权限，凭据文件归 root 所有，权限为 `0600`，续期时保留。确认接受[证书机构条款](https://letsencrypt.org/repository/)后，用真实域名和邮箱替换示例值。

```sh
HUZF_TLS_MODE=dns HUZF_DOMAIN=panel.example.org \
  HUZF_DNS_CREDENTIALS=/root/cloudflare.ini \
  HUZF_ACME_EMAIL=admin@example.org HUZF_ACME_AGREE_TOS=1 \
  sh install-native.sh
```

默认插件为 `cloudflare`。`HUZF_DNS_PLUGIN` 适用于支持相同凭据文件和传播等待参数的插件。其他 DNS 服务商可自行签发后选 `files`。访问时使用证书中的域名，例如 `https://panel.example.org:24443/`。

**已有证书。** 传入完整 PEM 证书链和配套的无口令私钥，私钥建议 `0600`。IP 证书用 `HUZF_SERVER_IP` 替换 `HUZF_DOMAIN`。私有 CA 可另设 `HUZF_CA_FILE`，客户端也要信任该 CA。

```sh
HUZF_TLS_MODE=files HUZF_DOMAIN=panel.example.org \
  HUZF_CERT_FILE=/etc/ssl/panel/fullchain.pem \
  HUZF_KEY_FILE=/etc/ssl/panel/privkey.pem \
  sh install-native.sh
```

**只有公网 IPv4。** 若公网 TCP `80` 能直达本机空闲的 `80`，可用支持 IP 的 Certbot（建议 5.4+）申请[短期 IP 证书](https://letsencrypt.org/2026/03/11/shorter-certs-certbot/)。同意条款后设置实际邮箱。若探测到的是出口 IP，另设 `HUZF_SERVER_IP`。

```sh
HUZF_TLS_MODE=http HUZF_ACME_EMAIL=admin@example.org \
  HUZF_ACME_AGREE_TOS=1 sh install-native.sh
```

若只有 IP 且公网 `80/443` 均不可达，[DNS-01 无法验证 IP](https://letsencrypt.org/docs/challenge-types/)。新装直接运行 `sh install-native.sh` 会生成带 IP SAN 的自签服务器证书，有效期 365 天。浏览器不会自动信任它。请通过可信渠道核对 SHA-256 指纹，在客户端配置信任，到期前 30 天内重跑并更新客户端信任。需要浏览器默认信任时，优先使用域名和 DNS-01。

- 在命令末尾加 `--check` 可预检参数和已有证书，不会申请证书或测试公网连通性。签发或校验失败时不会自动退回自签。
- `dns` 和 `http` 使用 Certbot 续期。Debian/Ubuntu 需要 Certbot 定时器，Alpine 使用 crond。安装后用 `certbot renew --dry-run` 验证续期。`files` 由原工具续期，换证后重启 `huzf`。
- 已安装的标准 SQLite 实例重跑只修复 HTTPS 和端口，保留账号、API 令牌和访问路径。面板的 `cert` 命令也会修改订阅证书。先备份 `/etc/huzf/` 和证书，预留短暂停机时间。升级程序请使用更新命令。

</details>

<details>
<summary><strong>无人值守部署与 cloud-init</strong></summary>

没有 TTY 时安装器会自动进入无人值守模式。也可以显式设置 `XUI_NONINTERACTIVE=1`：这是安装器保留的兼容变量，运行时配置仍建议使用 `HUZF_*` 变量。

```bash
XUI_NONINTERACTIVE=1 bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

生成的凭据写入 `/etc/huzf/install-result.env`。云端示例见 [`deploy/`](https://github.com/Mr-huzhifei/Huzfvpn-new/tree/main/deploy)。自动化部署时请通过安全的 secret 管理方式传递敏感变量，不要把密码、API token 或订阅链接提交到仓库。

</details>

## 更新与备份

更新前备份数据库、证书和 `acme/`。使用 PostgreSQL 时另做数据库备份。选择与首次安装相同的方式，**不要在容器内运行 `huzf update`**。

**宝塔**：首次迁移到新镜像时，请在包含 `huzf-baota/` 的上级目录重新运行上方的宝塔安装脚本。脚本保留原镜像标签，拉取成功后备份并更新受支持的 Compose 配置。已使用新镜像的用户可在 `huzf-baota/` 内执行：

```bash
docker compose -f docker-compose.baota.yml pull huzf &&
docker compose -f docker-compose.baota.yml up -d --no-build huzf
```

**标准 Compose**：在原部署目录执行：

```bash
docker compose pull huzf && docker compose up -d --no-build huzf
```

如果使用旧版 Compose 文件，先备份配置，再把 `huzf` 服务的旧 `image:` 或 `build:` 及其子项替换为 `image: ghcr.io/mr-huzhifei/huzfvpn-new:latest`，保留原端口、挂载和环境变量。固定版本可用 `:v2.0.0`。

**Linux 原生安装**：备份 `/etc/huzf/` 和自定义证书，执行 `huzf update` 更新稳定版，`huzf status` 查看状态。`huzf update-dev` 切换到滚动开发版。卸载会删除数据，请先阅读[更新与卸载指南](https://mr-huzhifei.github.io/Huzfvpn-new/docs/guide/update-uninstall/)。

## 功能与界面

| 管理对象 | 可以做什么 |
| --- | --- |
| 入站与路由 | 配置 VLESS、VMess、Trojan、Shadowsocks、WireGuard、TUIC、Hysteria2、MTProto 等协议，以及 TLS、REALITY、出站与负载均衡。 |
| 客户端与订阅 | 设置额度、到期时间和设备限制，生成订阅链接、分享链接和二维码。 |
| 服务器与节点 | 查看资源用量和流量趋势，在主面板管理多台服务器。 |
| 自动化 | 使用 REST API 管理配置，通过 WebSocket 查看实时状态，接入 Telegram 或 Discord 通知。 |

<details>
<summary><strong>查看入站、客户端、节点与 API 界面</strong></summary>

### 入站管理
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png"><img src="./media/02-inbounds-light.png" alt="Huzf 入站管理界面" width="100%"></picture>

### 客户端管理
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png"><img src="./media/03-client-light.png" alt="Huzf 客户端管理界面" width="100%"></picture>

### 多节点管理
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png"><img src="./media/05-nodes-light.png" alt="Huzf 多节点管理界面" width="100%"></picture>

### API 文档
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png"><img src="./media/08-api-docs-light.png" alt="Huzf API 文档界面" width="100%"></picture>

</details>

## 架构概览

<img src="./media/huzf-architecture.svg" alt="浏览器和自动化工具访问 Huzf 面板。面板读写 SQLite 或 PostgreSQL，管理本机 Xray-core 和 MTProto，并通过 mTLS 与远程节点同步。" width="100%">

面板负责保存配置、下发变更和汇总状态。客户端流量由实际接入的代理服务处理，不经过管理页面。单机部署无需添加远程节点。

## 文档与支持

| 主题 | 文档 |
| --- | --- |
| 安装与首次登录 | [安装指南](https://mr-huzhifei.github.io/Huzfvpn-new/docs/guide/installation/) · [首次登录](https://mr-huzhifei.github.io/Huzfvpn-new/docs/guide/first-login/) |
| 更新与卸载 | [更新与卸载](https://mr-huzhifei.github.io/Huzfvpn-new/docs/guide/update-uninstall/) |
| 协议与订阅 | [入站配置](https://mr-huzhifei.github.io/Huzfvpn-new/docs/config/inbounds/) · [订阅配置](https://mr-huzhifei.github.io/Huzfvpn-new/docs/config/subscription/) |
| 反向代理与多节点 | [反向代理](https://mr-huzhifei.github.io/Huzfvpn-new/docs/operations/reverse-proxy/) · [多节点](https://mr-huzhifei.github.io/Huzfvpn-new/docs/operations/multi-node/) |
| 参考与排错 | [环境变量](https://mr-huzhifei.github.io/Huzfvpn-new/docs/reference/env-vars/) · [API 文档](https://mr-huzhifei.github.io/Huzfvpn-new/docs/reference/api/) · [常见问题](https://mr-huzhifei.github.io/Huzfvpn-new/docs/help/faq/) |

请勿在公开问题中粘贴密码、私钥、令牌或完整订阅链接。安全问题按[安全策略](SECURITY.md)报告。

[提交问题](https://github.com/Mr-huzhifei/Huzfvpn-new/issues) · [贡献指南](CONTRIBUTING.md) · [GPL-3.0 许可证](LICENSE) · [第三方声明](.github/geodata-THIRD-PARTY-NOTICES.txt)

---

[简体中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)
