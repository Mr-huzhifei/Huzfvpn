[English](README.md) | [فارسی](README.fa_IR.md) | [العربية](README.ar_EG.md) | [中文](README.zh_CN.md) | [Español](README.es_ES.md) | [Русский](README.ru_RU.md) | [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="200">
</p>

<h1 align="center">Huzf</h1>

<p align="center">A self-hosted control panel for managing proxy services, clients, subscriptions, and servers.</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn" alt="Latest release"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg" alt="Build status"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases/latest"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg" alt="Downloads"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="GPL-3.0"></a>
</p>

Huzf brings service configuration, client management, traffic monitoring, subscriptions, and multi-server operations into one web interface. It is designed to run on infrastructure you control, with SQLite or PostgreSQL storage.

## Features

- Manage VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto, and other inbound types.
- Configure transports and security options including TLS, REALITY, WebSocket, gRPC, and XHTTP.
- Manage client quotas, expiry, IP and device limits, online status, share links, QR codes, and subscriptions.
- Operate multiple servers, monitor traffic, and configure outbounds, routing, and load balancing.
- Use the built-in REST API, Telegram/Discord integrations, and browser-installable PWA.
- Store panel data in SQLite by default or PostgreSQL when needed.

<details>
<summary>Screenshots</summary>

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

## Installation

### General installer

Run the existing installer on a supported Linux server as root:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

It generates panel credentials during installation. After signing in, change the generated password and configure HTTPS or a trusted reverse proxy before exposing panel access publicly. See the [installation guide](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/) and [first-login security guide](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/first-login/).

### Dedicated deployment installers

For a **fresh native installation** on Debian or Alpine, these entry points configure the panel for local HTTPS on TCP `443` with an IP-SAN self-signed certificate. They ask for the public high port forwarded to local `443`; browsers do not trust the generated certificate unless you explicitly trust it. Run as root; existing installations are not upgraded by these entry points.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
```

For Docker with Baota, run the script from the directory where you want the persistent `huzf-baota/` deployment. It starts the loopback-only Compose stack and prints Nginx `location` blocks for you to paste into Baota. It does not edit Baota configuration or request certificates; configure the site and TLS in Baota yourself.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

The Baota Compose file binds the panel (`2053/tcp`) and subscription service (`2096/tcp`) to host loopback and stores data under `db/`, `cert/`, and `acme/`. Publish only the proxy inbound TCP/UDP ports your clients need. For client IP handling, trust only the actual Docker gateway address as a single-IP CIDR, not the whole Docker subnet.

## Documentation

The [Huzf documentation site](https://mr-huzhifei.github.io/Huzfvpn/) has installation, configuration, security, operations, API, and troubleshooting guides. Start here:

- [Installation](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/) · [First login and security](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/first-login/)
- [Inbound configuration](https://mr-huzhifei.github.io/Huzfvpn/en/docs/config/inbounds/) · [Subscriptions](https://mr-huzhifei.github.io/Huzfvpn/en/docs/config/subscription/)
- [Reverse proxy](https://mr-huzhifei.github.io/Huzfvpn/en/docs/operations/reverse-proxy/) · [Multi-server operations](https://mr-huzhifei.github.io/Huzfvpn/en/docs/operations/multi-node/)
- [Environment variables](https://mr-huzhifei.github.io/Huzfvpn/en/docs/reference/env-vars/) · [Database](https://mr-huzhifei.github.io/Huzfvpn/en/docs/reference/database/) · [API](https://mr-huzhifei.github.io/Huzfvpn/en/docs/reference/api/)

Browser-based configuration tools run locally in your browser. Do not paste credentials, private keys, tokens, or subscription URLs into public issues or screenshots.

For unattended cloud installs, use [`deploy/cloud-init/`](deploy/cloud-init/). The general installer runs without prompts when stdin has no TTY or `XUI_NONINTERACTIVE=1` is set; generated credentials are saved to `/etc/huzf/install-result.env` with mode `0600`. The dedicated Debian/Alpine installers additionally require `HUZF_SSL_PUBLIC_PORT` in non-interactive mode.

## Supported platforms

**Operating systems:** Ubuntu, Debian, Armbian, Fedora, CentOS, RHEL, AlmaLinux, Rocky Linux, Oracle Linux, Amazon Linux, Virtuozzo, Arch, Manjaro, Parch, openSUSE (Tumbleweed/Leap), Alpine, and Windows.

**Architectures:** `amd64`, `386`, `arm64`, `armv7`, `armv6`, `armv5`, and `s390x`.

## License

This repository is licensed under [GNU GPL-3.0](LICENSE). Third-party components and data may carry additional licenses; see the license files distributed with the project and releases.

## Contributing and security

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md). To report a security issue, follow [SECURITY.md](SECURITY.md).

For other languages, select a README above. For releases and support, use [GitHub Releases](https://github.com/Mr-huzhifei/Huzfvpn/releases) and [Issues](https://github.com/Mr-huzhifei/Huzfvpn/issues).
