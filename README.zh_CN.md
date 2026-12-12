[English](README.md) | [فارسی](README.fa_IR.md) | [العربية](README.ar_EG.md) | [中文](README.zh_CN.md) | [Español](README.es_ES.md) | [Русский](README.ru_RU.md) | [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="200">
</p>

<h1 align="center">Huzf</h1>

<p align="center">面向自托管环境的多协议服务管理面板</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn" alt="最新版本"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg" alt="构建状态"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases/latest"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg" alt="下载量"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/License-GPL--3.0-blue.svg" alt="GPL-3.0"></a>
</p>

Huzf 将代理服务配置、客户端管理、流量统计、订阅和多服务器运维集中在一个 Web 面板中。它面向由你自行管理的服务器，默认使用 SQLite，也支持 PostgreSQL。

## 功能概览

- 管理 VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC、Hysteria2、MTProto 等服务。
- 配置 TLS、REALITY、WebSocket、gRPC、XHTTP 等传输和安全选项。
- 管理客户端流量额度、到期时间、IP/设备限制，生成分享链接、二维码和订阅。
- 统一运维多台服务器，查看流量，配置出站与路由。
- 提供 REST API、Telegram/Discord 集成及可安装的 PWA 面板。

<details>
<summary>查看截图</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/01-overview-dark.png">
  <img alt="Huzf 总览" src="./media/01-overview-light.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-add-inbound-dark.png">
  <img alt="入站配置" src="./media/02-add-inbound-light.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-add-client-dark.png">
  <img alt="客户端配置" src="./media/03-add-client-light.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-add-nodes-dark.png">
  <img alt="多服务器配置" src="./media/05-add-nodes-light.png">
</picture>

</details>

## 安装

### 通用安装器

在受支持的 Linux 服务器上以 root 身份运行：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

此安装器仍是通用默认入口。安装后请首次登录并更改随机密码；对外开放面板前，应配置 HTTPS 或可信反向代理。详见[首次登录与安全加固指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/)。

### 独立部署脚本

Debian 和 Alpine 可使用原生安装脚本。它们用于**全新安装**，将面板配置为本机 TCP `443` 上的 HTTPS，并生成带服务器 IP SAN 的自签证书。脚本会询问映射到本机 `443` 的公网高端口；浏览器默认不信任自签证书，需要你自行决定是否将其加入受信任证书。需要 root 权限，且不会升级或覆盖已有安装。

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
```

Docker + 宝塔入口会在当前目录创建 `huzf-baota/` 并启动 Docker Compose。面板 `2053/tcp` 和订阅 `2096/tcp` 只绑定到宿主机 loopback。脚本会打印可复制到宝塔站点的 Nginx 配置，**由你自行在宝塔面板配置；脚本不会修改宝塔文件或申请证书**。数据库、证书和 ACME 状态保存在 `db/`、`cert/`、`acme/`；升级前请备份。客户端需要的代理入站 TCP/UDP 端口须按需单独发布。面板的可信代理设置只添加实际 Docker 网关的单 IP CIDR，不要信任整个子网。

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## 文档

[Huzf 在线文档](https://mr-huzhifei.github.io/Huzfvpn/)提供安装、配置、安全、运维、API 和故障排查指南。可从[安装指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/installation/)开始。

浏览器内的配置工具在本地运行。不要在公开 issue 或截图中粘贴密码、令牌、私钥或完整订阅地址。

无人值守部署可使用 [`deploy/cloud-init/`](deploy/cloud-init/)。通用 `install.sh` 在无 TTY 或设置 `XUI_NONINTERACTIVE=1` 时不提示；Debian/Alpine 原生入口在无人值守模式还必须显式设置 `HUZF_SSL_PUBLIC_PORT`。

## 支持平台

**操作系统：** Ubuntu、Debian、Armbian、Fedora、CentOS、RHEL、AlmaLinux、Rocky Linux、Oracle Linux、Amazon Linux、Virtuozzo、Arch、Manjaro、Parch、openSUSE、Alpine 和 Windows。

**架构：** `amd64` · `386` · `arm64` · `armv7` · `armv6` · `armv5` · `s390x`。

## 许可证与贡献

本项目依据 [GNU GPL-3.0](LICENSE) 授权。随项目或发布包附带的第三方组件和数据可能有各自许可，请查看对应的许可文件。

欢迎贡献，请先阅读[贡献指南](CONTRIBUTING.md)。安全问题请按 [SECURITY.md](SECURITY.md) 中的方式报告。

[查看所有发布版本](https://github.com/Mr-huzhifei/Huzfvpn/releases) · [反馈问题](https://github.com/Mr-huzhifei/Huzfvpn/issues)
