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

[English](README.md) · [简体中文](README.zh_CN.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

Huzf brings service configuration, client management, traffic monitoring, and subscriptions into one web panel you run on your own server. Use it for a single host or manage multiple nodes from one place.

## ✨ Highlights

| | |
| --- | --- |
| **Protocols** | VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto, and more |
| **Operations** | Client quotas and expiry, IP/device limits, traffic statistics, routing, and multi-node management |
| **Access** | Built-in subscriptions, share links, QR codes, REST API, Telegram/Discord integrations, and installable PWA |
| **Storage** | SQLite by default, with PostgreSQL support |

<details>
<summary>🖼️ Screenshots</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/01-overview-dark.png">
  <img alt="Huzf overview" src="./media/01-overview-light.png">
</picture>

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

## 🚀 Deploy

### General installer

Run on a supported Linux server as `root`. The installer creates panel credentials and prints the access address:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

For a specific release, append its tag (for example, `v2.0.0`). To use the rolling development build, pass `dev-latest`.

### Native HTTPS on Debian or Alpine

These dedicated installers are for **fresh installations only**. They configure the panel for local HTTPS on TCP `443` and create a self-signed certificate containing the server IP. Enter the public high port forwarded to local `443` when prompted. Browsers do not trust self-signed certificates by default; trust the certificate on your client device if required.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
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
