[简体中文](README.zh_CN.md) · [English](README.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="150">
</p>

<h1 align="center">Huzf</h1>

<p align="center">自托管的代理服务、客户端、订阅与多服务器管理面板</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=flat-square&logo=github" alt="最新版本"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/ci.yml?style=flat-square&logo=githubactions&label=CI" alt="CI 状态"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/docker.yml?style=flat-square&logo=docker&label=Docker" alt="Docker 构建"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="GPL-3.0 许可证"></a>
</p>

<p align="center">
  <a href="#quick-start">快速开始</a> ·
  <a href="https://mr-huzhifei.github.io/Huzfvpn/docs/">项目文档</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases">版本发布</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/issues">反馈问题</a>
</p>

Huzf 是一个自托管管理面板，可在统一的 Web 界面中管理代理入站、客户端、订阅和多台服务器。先从单台服务器开始，之后按需扩展节点。

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./media/01-overview-dark.png">
    <img src="./media/01-overview-light.png" alt="面板总览及资源、流量监控界面" width="100%">
  </picture>
</p>

## ✨ 核心能力

| | |
| --- | --- |
| **协议** | VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC、Hysteria2、MTProto 和 MASQUE |
| **客户端管理** | 流量限额、到期时间、IP/设备限制、分享链接、二维码和订阅 |
| **运维能力** | 流量监控、路由、多节点管理、REST API、Telegram/Discord 集成及 PWA |
| **数据存储** | 默认使用 SQLite，也支持 PostgreSQL |

<details>
<summary>🖼️ 查看截图</summary>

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

<a id="quick-start"></a>

## 🚀 快速开始与部署

### 推荐：通用安装器

大多数受支持的 Linux 服务器直接使用通用安装器即可。以 `root` 运行；安装器会生成随机面板凭据并显示访问地址，首次登录时需要用到，请妥善保存：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

安装指定版本时可在命令后附加版本标签，例如 `v2.0.0`；滚动开发版本使用 `dev-latest`。

### Debian / Alpine 原生 HTTPS

合并入口会自动识别 Debian 或 Alpine，选择对应的包管理器与服务管理方式，设置系统时区为 `Asia/Shanghai`，并配置 root 的 shell 提示符。脚本需要 root 权限，且仅用于**全新安装**。面板在本机 TCP `443` 提供 HTTPS，并生成包含服务器 IP SAN 的自签证书。输入映射到本机 `443` 的公网高端口；浏览器默认不信任自签证书。

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

无人值守安装请将 `HUZF_SSL_PUBLIC_PORT` 设为映射到本机 TCP `443` 的公网端口。

### Docker + 宝塔

在希望保存持久化目录 `huzf-baota/` 的位置运行。脚本启动 Docker Compose，并输出可粘贴到宝塔的 Nginx `location` 配置。**脚本不会修改宝塔文件或申请证书；站点和 TLS 由你在宝塔面板中配置。**

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

面板 (`2053/tcp`) 和订阅 (`2096/tcp`) 仅绑定宿主机 loopback；数据持久化在 `db/`、`cert/`、`acme/`。只映射客户端实际需要的代理入站 TCP/UDP 端口。转发客户端 IP 时，只信任真实 Docker gateway 的单 IP CIDR，不要信任整个子网。

## 🛡️ 安全提示

- 首次登录后修改安装器生成的凭据。
- 面板对公网开放前，必须配置 HTTPS 或可信反向代理。
- 自签证书可加密连接，但客户端默认不信任；需显式信任后才不会显示警告。
- 只开放实际使用的入站 TCP/UDP 端口，并配置对应防火墙规则。

## 📚 文档

| 内容 | 文档 |
| --- | --- |
| 安装和首次登录安全 | [安装指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/installation/) · [首次登录](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/) |
| 协议和客户端 | [入站配置](https://mr-huzhifei.github.io/Huzfvpn/docs/config/inbounds/) · [订阅](https://mr-huzhifei.github.io/Huzfvpn/docs/config/subscription/) |
| 反向代理与多服务器 | [反向代理](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/reverse-proxy/) · [多节点](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/multi-node/) |
| 配置参考和支持 | [环境变量](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/env-vars/) · [API](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/api/) · [常见问题](https://mr-huzhifei.github.io/Huzfvpn/docs/help/faq/) |

浏览器内配置工具在本地运行。不要把凭据、私钥、令牌或订阅地址粘贴到公开 issue 或截图中。云端无人值守部署可使用 [`deploy/cloud-init/`](deploy/cloud-init/)；通用安装器在无 TTY 或设置 `XUI_NONINTERACTIVE=1` 时自动运行。

## 📄 项目信息

- **许可证：** [GNU GPL-3.0](LICENSE)。第三方组件或数据可能另有许可，请查看随附声明。
- **贡献：** [CONTRIBUTING.md](CONTRIBUTING.md)
- **安全问题：** [SECURITY.md](SECURITY.md)
- **发布与反馈：** [所有版本](https://github.com/Mr-huzhifei/Huzfvpn/releases) · [问题反馈](https://github.com/Mr-huzhifei/Huzfvpn/issues)
