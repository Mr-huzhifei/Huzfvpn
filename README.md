[English](README.md) · [简体中文](README.zh_CN.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="150">
</p>

<h1 align="center">Huzf</h1>

<p align="center">A self-hosted control panel for proxy services, clients, subscriptions, and multi-server operations.</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=flat-square&logo=github" alt="Latest release"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/ci.yml?style=flat-square&logo=githubactions&label=CI" alt="CI"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/docker.yml?style=flat-square&logo=docker&label=Docker" alt="Docker build"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="GPL-3.0 license"></a>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="https://mr-huzhifei.github.io/Huzfvpn/en/docs/">Documentation</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases">Releases</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/issues">Report an issue</a>
</p>

Huzf is a self-hosted control panel for managing proxy inbounds, clients, subscriptions, and multiple servers from one web interface. Start with one server, then add nodes as your setup grows.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./media/01-overview-dark.png">
    <img src="./media/01-overview-light.png" alt="Panel overview with resource and traffic monitoring" width="100%">
  </picture>
</p>

## ✨ Highlights

| | |
| --- | --- |
| **Protocols** | VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto, and MASQUE |
| **Client management** | Traffic quotas, expiry, IP/device limits, share links, QR codes, and subscriptions |
| **Operations** | Traffic monitoring, routing, multi-node management, REST API, Telegram/Discord integrations, and PWA |
| **Storage** | SQLite by default; PostgreSQL is also supported |

<details>
<summary>🖼️ Screenshots</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-add-inbound-dark.png">
  <img alt="Inbound configuration" src="./media/02-add-inbound-light.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-add-client-dark.png">
  <img alt="Client configuration" src="./media/03-add-client-light.png">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-add-nodes-dark.png">
  <img alt="Multi-server configuration" src="./media/05-add-nodes-light.png">
</picture>

</details>

<a id="quick-start"></a>

## 🚀 Quick start & deployment

### Recommended: General installer

For most supported Linux servers, run the installer as `root`. It creates random panel credentials and prints the access address; save those details for your first login.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

For a specific release, append its tag (for example, `v2.0.0`). To use the rolling development build, pass `dev-latest`.

### Native HTTPS on Debian or Alpine

This entry point detects Debian or Alpine and selects the matching package and service managers. It is for **fresh installations only** and configures local HTTPS on TCP `443` with an IP-SAN self-signed certificate. It also sets the system timezone to `Asia/Shanghai` and configures the root shell prompt for Bash or Alpine `ash`. Enter the public high port forwarded to local `443` when prompted. Browsers do not trust self-signed certificates by default.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

For unattended native installs, set `HUZF_SSL_PUBLIC_PORT` to the public port forwarded to local TCP `443`.

### Docker + Baota

Run this from the directory where you want the persistent `huzf-baota/` deployment. It starts the Docker Compose stack and prints Nginx `location` blocks for you to paste into Baota. **It does not edit Baota files or request certificates; configure the site and TLS in Baota yourself.**

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

The panel (`2053/tcp`) and subscription service (`2096/tcp`) bind to host loopback. Data persists under `db/`, `cert/`, and `acme/`. Publish only the proxy inbound TCP/UDP ports your clients need. For forwarded client IPs, trust only the actual Docker gateway as a single-IP CIDR, not the whole subnet.

## 🛡️ Security notes

- Change generated credentials after the first login.
- Do not expose the panel publicly without HTTPS or a correctly configured trusted reverse proxy.
- A self-signed certificate encrypts traffic but is not trusted by clients until you explicitly trust it.
- Open only the TCP/UDP inbound ports you use and apply matching firewall rules.

## 📚 Documentation

| Guide | Link |
| --- | --- |
| Install and secure the panel | [Installation](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/) · [First login](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/first-login/) |
| Configure protocols and clients | [Inbounds](https://mr-huzhifei.github.io/Huzfvpn/en/docs/config/inbounds/) · [Subscriptions](https://mr-huzhifei.github.io/Huzfvpn/en/docs/config/subscription/) |
| Proxy and operate servers | [Reverse proxy](https://mr-huzhifei.github.io/Huzfvpn/en/docs/operations/reverse-proxy/) · [Multi-node](https://mr-huzhifei.github.io/Huzfvpn/en/docs/operations/multi-node/) |
| Reference and support | [Environment variables](https://mr-huzhifei.github.io/Huzfvpn/en/docs/reference/env-vars/) · [API](https://mr-huzhifei.github.io/Huzfvpn/en/docs/reference/api/) · [FAQ](https://mr-huzhifei.github.io/Huzfvpn/en/docs/help/faq/) |

Browser-based tools run locally in your browser. Do not paste credentials, private keys, tokens, or subscription URLs into public issues or screenshots. For unattended cloud installs, see [`deploy/cloud-init/`](deploy/cloud-init/); the general installer runs without prompts when stdin has no TTY or `XUI_NONINTERACTIVE=1` is set.

## 📄 Project

- **License:** [GNU GPL-3.0](LICENSE). Third-party components and data may have separate licenses; see their accompanying notices.
- **Contributing:** [CONTRIBUTING.md](CONTRIBUTING.md)
- **Security reports:** [SECURITY.md](SECURITY.md)
- **Releases:** [GitHub Releases](https://github.com/Mr-huzhifei/Huzfvpn/releases) · [Issues](https://github.com/Mr-huzhifei/Huzfvpn/issues)
