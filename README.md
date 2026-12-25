<div align="center">

<img src="./frontend/src/assets/login-logo.png" alt="Huzf 标志" width="120">

# Huzf

### 自托管的代理服务控制台

一个面板，管理入站、客户端、订阅和多服务器节点。Huzf 负责配置与运维，Xray-core、MTProto 等代理运行时独立运行。

[![最新稳定版](https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Mr-huzhifei/Huzfvpn/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/Mr-huzhifei/Huzfvpn/actions/workflows/ci.yml)
[![Docker](https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white)](https://github.com/Mr-huzhifei/Huzfvpn/actions/workflows/docker.yml)
[![许可证](https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white)](./LICENSE)

[简体中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[快速开始](#快速开始) · [更新与卸载](#更新与卸载) · [安全基线](#安全基线) · [文档与支持](#文档与支持)

[在线文档](https://mr-huzhifei.github.io/Huzfvpn/) · [发布版本](https://github.com/Mr-huzhifei/Huzfvpn/releases) · [提交问题](https://github.com/Mr-huzhifei/Huzfvpn/issues)

</div>

<p align="center">
  <img src="./media/huzf-dashboard-overview.png" alt="Huzf 系统状态总览" width="100%">
</p>

## Huzf 解决什么问题

Huzf 将代理配置、客户端生命周期、流量与额度、订阅管理和多节点运维集中到一个自托管 Web 面板中。你可以先管理一台服务器，再从主面板管理多个节点。控制面板与代理运行时分离，便于升级和排错。

## 核心能力

| 能力域 | 功能 |
| --- | --- |
| 协议接入 | VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC、Hysteria2、MTProto 等 |
| 传输与路由 | TLS、REALITY、WebSocket、gRPC、XHTTP、出站、路由规则和负载均衡 |
| 客户端运维 | 流量与额度、到期时间、IP/设备限制、订阅、分享链接和二维码 |
| 多服务器 | 主面板与节点同步，集中管理分布式部署 |
| 自动化接口 | REST API、WebSocket 实时状态、Telegram/Discord 集成 |
| 数据存储 | 默认 SQLite，可选 PostgreSQL |

<details>
<summary><strong>查看产品界面</strong></summary>

### 入站管理
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png"><img src="./media/02-inbounds-light.png" alt="Huzf 入站管理界面" width="100%"></picture>

### 客户端管理
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png"><img src="./media/03-client-light.png" alt="Huzf 客户端管理界面" width="100%"></picture>

### 多节点管理
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png"><img src="./media/05-nodes-light.png" alt="Huzf 多节点管理界面" width="100%"></picture>

### API 文档
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png"><img src="./media/08-api-docs-light.png" alt="Huzf API 文档界面" width="100%"></picture>

</details>

## 快速开始

### 1. 先选部署方式

| 方式 | 适合场景 | 入口 |
| --- | --- | --- |
| Linux 安装器 | 推荐的通用安装方式，支持稳定版、指定版本和开发版 | [`install.sh`](#通用-linux-安装器) |
| 原生 HTTPS | Debian、Ubuntu 或 Alpine，需要本机 443 HTTPS | [`install-native.sh`](#原生-httpsdebian--ubuntu--alpine) |
| Docker + 宝塔 | 使用宝塔 Nginx 做反向代理 | [`install-docker-baota.sh`](#docker--宝塔) |
| Docker Compose | 已有 Docker Engine 和 Compose v2，希望自行管理容器 | [`docker-compose.yml`](#docker-compose) |
| cloud-init | 云服务器无人值守部署 | [`deploy/cloud-init/`](deploy/cloud-init/) |

安装脚本需要 Linux root 或 `sudo`。开始前确认服务器可以访问 GitHub、计划使用的端口没有冲突，并准备好防火墙和云安全组规则。

### 2. 安装

#### 通用 Linux 安装器

快速安装最新稳定版：

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

更适合生产环境的审阅式安装：

```bash
curl -fL https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh -o install.sh
less install.sh
bash install.sh
```

安装指定版本时，在命令末尾附加发布标签，例如 `v2.0.0`。`dev-latest` 是来自 `main` 的滚动开发版，不建议生产环境使用：

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh) v2.0.0
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh) dev-latest
```

安装器会生成随机用户名、密码、面板端口和 Web 根路径，并将结果写入 `/etc/huzf/install-result.env`。该文件权限为 `600`，请保存后立即修改密码。

#### 原生 HTTPS：Debian / Ubuntu / Alpine

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

该入口使用本机 TCP `443` 并生成带 IP SAN 的自签证书，首次登录凭据为 `huzf` / `huzf`。首次登录后必须立即改密，严禁将默认密码的面板直接暴露到公网。若云厂商把其他公网端口映射到本机 `443`，设置 `HUZF_SSL_PUBLIC_PORT`。浏览器默认不信任自签证书，需要在客户端设备上显式信任。

#### Docker + 宝塔

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

安装器会创建 `huzf-baota/` 并以 host 网络模式启动 Compose。面板 `2053/tcp` 和订阅 `2096/tcp` 默认只绑定 `127.0.0.1`，数据保存在 `db/`、`cert/` 和 `acme/`。首次启动使用 `huzf` / `huzf`，首次登录后立即改密。面板里创建的 TCP/UDP 入站会直接监听宿主机，请避开宝塔 Nginx 已占用的端口，并在宝塔防火墙和云安全组中放行实际需要的端口。

#### Docker Compose

```bash
git clone https://github.com/Mr-huzhifei/Huzfvpn.git
cd Huzfvpn
docker compose up -d
```

默认 Compose 会构建本地镜像、使用 SQLite，并将面板 `2053` 发布到所有宿主机网卡。新建数据库首次登录为 `huzf` / `huzf`，已有数据库会保留原凭据。生产环境请限制面板访问来源并立即改密。

启用内置 PostgreSQL：先取消 `docker-compose.yml` 中 `HUZF_DB_TYPE` 和 `HUZF_DB_DSN` 的注释，再执行：

```bash
docker compose --profile postgres up -d
```

### 3. 首次登录

按照[首次登录指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/)完成以下事项：

1. 从安装输出或 `/etc/huzf/install-result.env` 取得访问地址和凭据。
2. 立即修改密码并启用 2FA。
3. 为公网访问配置 HTTPS 或可信反向代理。
4. 只开放实际使用的面板、订阅和代理入站端口。

## 无人值守与 cloud-init

没有 TTY 时安装器会自动进入无人值守模式。也可以显式设置 `XUI_NONINTERACTIVE=1`：这是安装器保留的兼容变量，运行时配置仍建议使用 `HUZF_*` 变量。

```bash
XUI_NONINTERACTIVE=1 bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

生成的凭据写入 `/etc/huzf/install-result.env`。云端示例见 [`deploy/`](https://github.com/Mr-huzhifei/Huzfvpn/tree/main/deploy)。自动化部署时请通过安全的 secret 管理方式传递敏感变量，不要把密码、API token 或订阅链接提交到仓库。

## 更新与卸载

### Linux 安装器

```bash
huzf update       # 最新稳定版
huzf update-dev   # 滚动开发版
huzf status       # 查看服务状态
huzf restart      # 重启面板服务
```

更新前先备份 `/etc/huzf/` 和你自定义的证书。升级前请阅读[更新与卸载指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/update-uninstall/)。卸载命令为 `huzf uninstall`，它会删除安装目录和数据库，执行前务必完成备份。

### Docker

```bash
docker compose pull
docker compose up -d
```

升级 Docker 部署前先备份 `db/`、证书和 `acme/`。Compose 用户不要在容器里运行 `huzf update`，应通过拉取镜像并重新创建容器完成升级。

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

面板负责控制和运维，代理运行时按各自生命周期工作。实际资源占用取决于启用的协议、连接数和节点规模。

## 安全基线

- 首次登录后立即更换默认或安装器生成的密码并启用 2FA。
- 面板对公网开放前配置 HTTPS 或可信反向代理。
- 不要公开分享密码、私钥、API token、节点 token 或订阅链接。
- Docker 部署尽量保持面板和订阅服务的 loopback 绑定。宝塔 host 网络模式使用 `HUZF_WEB_LISTEN` / `HUZF_SUB_LISTEN` 绑定 `127.0.0.1`，桥接模式只信任实际 Docker gateway 的单 IP CIDR。
- 只开放实际使用的 TCP/UDP 入站端口，并同步配置系统防火墙和云安全组。
- 启用节点 token 静态加密前，先阅读[环境变量参考](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/env-vars/)。

## 文档与支持

| 主题 | 文档 |
| --- | --- |
| 安装与首次登录 | [安装指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/installation/) · [首次登录](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/) |
| 更新与卸载 | [更新与卸载](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/update-uninstall/) |
| 协议与订阅 | [入站配置](https://mr-huzhifei.github.io/Huzfvpn/docs/config/inbounds/) · [订阅配置](https://mr-huzhifei.github.io/Huzfvpn/docs/config/subscription/) |
| 反向代理与多节点 | [反向代理](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/reverse-proxy/) · [多节点](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/multi-node/) |
| 参考与排错 | [环境变量](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/env-vars/) · [API 文档](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/api/) · [常见问题](https://mr-huzhifei.github.io/Huzfvpn/docs/help/faq/) |

## 参与贡献

- [贡献指南](CONTRIBUTING.md)
- [安全策略](SECURITY.md)
- [发布版本](https://github.com/Mr-huzhifei/Huzfvpn/releases)
- [问题与建议](https://github.com/Mr-huzhifei/Huzfvpn/issues)

## 许可证

Huzf 使用 [GNU GPL-3.0](LICENSE)。第三方组件和数据可能适用各自的许可证，请查看随附声明。
