<div align="center">

<img src="./frontend/src/assets/login-logo.png" alt="Huzf 标志" width="120">

<h1 align="center">Huzf</h1>
<h3 align="center">自托管的代理服务控制台</h3>

<p align="center"><strong>一个面板，管理入站、客户端、订阅与多服务器节点。</strong><br>在自己的服务器上部署；Xray-core 作为独立运行时，由 Huzf 统一配置和运维。</p>

<p>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=for-the-badge&logo=github&logoColor=white" alt="最新稳定版"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white&label=CI" alt="CI 状态"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white&label=Docker" alt="Docker 构建"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white" alt="GPL-3.0 许可证"></a>
</p>

[简体中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[快速开始](#快速开始) · [核心能力](#核心能力) · [架构](#架构概览) · [文档](#文档与支持) · [贡献](#参与贡献)

[在线文档](https://mr-huzhifei.github.io/Huzfvpn/) · [发布版本](https://github.com/Mr-huzhifei/Huzfvpn/releases) · [提交问题](https://github.com/Mr-huzhifei/Huzfvpn/issues)

</div>

<p align="center">
  <img src="./media/huzf-dashboard-overview.png" alt="Huzf 系统状态总览" width="100%">
</p>

## 控制平面，一览全局

Huzf 将代理服务配置、客户端生命周期、流量统计与订阅管理整合到自托管 Web 面板中。既可管理单台服务器，也可从一个主面板管理多个节点。控制面板与代理运行时分离，便于集中配置和持续运维。

## 核心能力

| 能力域 | 功能 |
| --- | --- |
| **协议接入** | VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC、Hysteria2、MTProto 等 |
| **传输与路由** | TLS、REALITY、WebSocket、gRPC、XHTTP、出站、路由规则与负载均衡 |
| **客户端运维** | 流量与额度、到期时间、IP/设备限制、订阅、分享链接与二维码 |
| **多服务器** | 主面板与节点同步，集中管理分布式部署 |
| **自动化接口** | REST API、WebSocket 实时状态、Telegram/Discord 集成 |
| **数据存储** | 默认 SQLite；可选 PostgreSQL |

<details>
<summary><strong>查看产品界面</strong></summary>

### 入站管理

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png">
  <img src="./media/02-inbounds-light.png" alt="Huzf 入站管理界面" width="100%">
</picture>

### 客户端管理

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png">
  <img src="./media/03-client-light.png" alt="Huzf 客户端管理界面" width="100%">
</picture>

### 多节点管理

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png">
  <img src="./media/05-nodes-light.png" alt="Huzf 多节点管理界面" width="100%">
</picture>

### API 文档

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png">
  <img src="./media/08-api-docs-light.png" alt="Huzf API 文档界面" width="100%">
</picture>

</details>

## 快速开始

先按部署方式选择入口，再阅读[首次登录指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/)完成改密、2FA 和 HTTPS 配置。安装脚本面向受支持的 Linux 发行版，请以 `root` 运行。

| 方式 | 适用场景 | 入口 |
| --- | --- | --- |
| **Linux 安装器** | 推荐的通用安装方式，支持稳定版、指定版本和开发版 | [`install.sh`](#通用-linux-安装器) |
| **原生 HTTPS** | Debian、Ubuntu 或 Alpine，希望直接获得本机 443 HTTPS | [`install-native.sh`](#原生-httpsdebian--ubuntu--alpine) |
| **Docker + 宝塔** | 使用宝塔 Nginx 作为反向代理 | [`install-docker-baota.sh`](#docker--宝塔) |
| **Docker Compose** | 已有 Docker 环境，想自行管理 Compose | [`docker-compose.yml`](#docker-compose) |
| **cloud-init** | 云服务器无人值守部署 | [`deploy/cloud-init/`](deploy/cloud-init/) |

### 通用 Linux 安装器

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

安装指定版本时，在命令后附加版本标签，例如 `v2.0.0`；滚动开发版本为 `dev-latest`。首次安装会生成随机登录凭据、端口和 Web 根路径，请从安装输出或 `/etc/huzf/install-result.env`（权限 `600`）获取，并在首次登录后立即修改密码。

无人值守部署：

```bash
XUI_NONINTERACTIVE=1 bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

### 原生 HTTPS：Debian / Ubuntu / Alpine

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

安装器配置本机 TCP `443`，并生成包含 IP SAN 的自签证书。此入口使用固定登录凭据 `huzf` / `huzf`，首次登录后必须立即修改密码；不要在公网直接暴露未改默认密码的面板。若云厂商将其他公网端口映射到本机 `443`，请设置 `HUZF_SSL_PUBLIC_PORT` 为公网端口。浏览器默认不信任自签证书，需要在客户端设备上显式信任。

### Docker + 宝塔

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

安装器在当前目录创建 `huzf-baota/`，以 host 网络模式启动 Compose，并输出宝塔 Nginx 反向代理配置。面板 `2053/tcp` 与订阅 `2096/tcp` 仅绑定 `127.0.0.1`，数据保存在 `db/`、`cert/` 与 `acme/`。Docker 首次启动使用固定登录 `huzf` / `huzf`，首次登录后请立即在面板设置中修改密码。面板里创建的 TCP/UDP 入站端口会直接在宿主机生效，请避开宝塔 Nginx 已占用的端口，并在宝塔防火墙与云安全组中放行。

### Docker Compose

仓库中的 Compose 默认构建本地镜像并发布 `2053` 面板端口：

```bash
git clone https://github.com/Mr-huzhifei/Huzfvpn.git
cd Huzfvpn
docker compose up -d
```

新建数据库首次启动使用固定登录 `huzf` / `huzf`；已有数据库会保留原凭据。生产环境建议固定镜像版本、限制面板访问来源，并在首次登录后立即改密。使用 PostgreSQL 时，取消 `docker-compose.yml` 中 `HUZF_DB_TYPE` 与 `HUZF_DB_DSN` 的注释，然后运行 `docker compose --profile postgres up -d`。

## 架构概览

```text
浏览器 / REST API
        │
        ▼
     Huzf 面板 ───────── SQLite / PostgreSQL
        │
        ├── Xray-core（独立进程）
        ├── MTProto / mtg-multi（独立运行时）
        └── 多节点控制（mTLS）
```

面板负责控制和运维；代理运行时按各自生命周期工作。实际资源占用取决于启用的协议、连接数和节点规模，部署时请为面板及代理进程预留足够内存。

## 安全基线

- 首次登录后更换安装器生成的密码；不要公开分享凭据、私钥、API token 或订阅链接。
- 面板对公网开放前，配置 HTTPS 或可信反向代理。
- Docker 部署保留面板与订阅服务的 loopback 绑定：宝塔 host 网络模式通过 `HUZF_WEB_LISTEN`/`HUZF_SUB_LISTEN` 绑定 `127.0.0.1`，桥接模式只信任实际 Docker gateway 的单 IP CIDR，不要信任整个容器子网。
- 只开放客户端实际需要的代理入站 TCP/UDP 端口，并设置对应防火墙规则。
- 自签证书可以加密连接，但客户端需要显式信任后才会消除浏览器警告。

## 文档与支持

| 主题 | 文档 |
| --- | --- |
| 安装与首次登录 | [安装指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/installation/) · [首次登录](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/) |
| 协议与订阅 | [入站配置](https://mr-huzhifei.github.io/Huzfvpn/docs/config/inbounds/) · [订阅配置](https://mr-huzhifei.github.io/Huzfvpn/docs/config/subscription/) |
| 反向代理与节点 | [反向代理](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/reverse-proxy/) · [多节点](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/multi-node/) |
| 参考与排错 | [环境变量](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/env-vars/) · [API 文档](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/api/) · [常见问题](https://mr-huzhifei.github.io/Huzfvpn/docs/help/faq/) |

浏览器中的配置工具在本地运行。云端无人值守部署示例见 [`deploy/cloud-init/`](deploy/cloud-init/)；通用安装器在无 TTY 或设置 `XUI_NONINTERACTIVE=1` 时自动运行。

## 参与贡献

- [贡献指南](CONTRIBUTING.md)
- [安全策略](SECURITY.md)
- [发布版本](https://github.com/Mr-huzhifei/Huzfvpn/releases)
- [问题与建议](https://github.com/Mr-huzhifei/Huzfvpn/issues)

## 许可证

Huzf 使用 [GNU GPL-3.0](LICENSE)。第三方组件和数据可能适用各自的许可证，请查看随附声明。
