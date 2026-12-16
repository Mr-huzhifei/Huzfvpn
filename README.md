[简体中文](README.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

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

[简体中文](README.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

Huzf 将服务配置、客户端管理、流量统计和订阅整合在一个运行于自有服务器上的 Web 面板中。既可管理单台服务器，也可从一个面板运维多个节点。

## ✨ 核心能力

| | |
| --- | --- |
| **协议** | VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC、Hysteria2、MTProto 等 |
| **运维** | 客户端额度与到期、IP/设备限制、流量统计、路由和多节点管理 |
| **访问** | 内置订阅、分享链接、二维码、REST API、Telegram/Discord 集成及 PWA |
| **存储** | 默认 SQLite，也支持 PostgreSQL |

<details>
<summary>🖼️ 查看截图</summary>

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

## 🚀 部署

### 通用安装器

在受支持的 Linux 服务器上以 `root` 运行；安装过程中会生成面板凭据并显示访问地址：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

安装指定版本时可在命令后附加版本标签，例如 `v2.0.0`；滚动开发版本使用 `dev-latest`。

### Debian / Ubuntu / Alpine 原生 HTTPS

统一入口会自动安装依赖、设置上海时区、配置 root 登录提示符、探测公网 IPv4，并生成包含 IP SAN 的自签证书后安装面板。可用于全新安装或更新已有 Huzfvpn 安装；已有数据目录会按主安装器的更新逻辑保留。面板在本机 TCP `443` 提供 HTTPS，`HUZF_SSL_PUBLIC_PORT` 默认 `443`，仅在云厂商端口映射时设置为实际公网端口。此原生安装入口使用固定登录凭据 `huzf` / `huzf`，首次登录后必须立即修改密码；不要在公网直接暴露未改默认密码的面板。浏览器默认不信任自签证书，如有需要，请在客户端设备上手动信任。

支持的系统会自动识别 Debian/Ubuntu 或 Alpine：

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
