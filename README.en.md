<div align="center">

<img src="./frontend/src/assets/login-logo.png" alt="Huzf logo" width="120">

<h1 align="center">Huzf</h1>
<h3 align="center">Self-hosted proxy service control plane</h3>

<p align="center"><strong>One panel for inbounds, clients, subscriptions, and multi-server nodes.</strong><br>Run it on your own infrastructure; Huzf configures and operates Xray-core as a separate runtime.</p>

<p>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=for-the-badge&logo=github&logoColor=white" alt="Latest stable release"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white&label=CI" alt="CI status"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white&label=Docker" alt="Docker build"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white" alt="GPL-3.0 license"></a>
</p>

[中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[Quick start](#quick-start) · [Capabilities](#core-capabilities) · [Architecture](#architecture-at-a-glance) · [Documentation](#documentation--support) · [Contributing](#contributing)

[Online docs](https://mr-huzhifei.github.io/Huzfvpn/en/) · [Releases](https://github.com/Mr-huzhifei/Huzfvpn/releases) · [Issues](https://github.com/Mr-huzhifei/Huzfvpn/issues)

</div>

<p align="center">
  <img src="./media/huzf-dashboard-overview.png" alt="Huzf system status overview" width="100%">
</p>

## Control plane, at a glance

Huzf brings proxy configuration, client lifecycle, traffic visibility, and subscription management into a self-hosted web panel. Start with one server, then manage multiple nodes from a central panel. The control plane and proxy runtimes have separate lifecycles for clearer operations and upgrades.

## Core capabilities

| Area | Capabilities |
| --- | --- |
| **Protocols** | VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto, and more |
| **Transports & routing** | TLS, REALITY, WebSocket, gRPC, XHTTP, outbounds, routing rules, and load balancing |
| **Client operations** | Traffic and quotas, expiry, IP/device limits, subscriptions, share links, and QR codes |
| **Multi-server** | Centralized node synchronization and management |
| **Automation** | REST API, real-time WebSocket updates, Telegram and Discord integrations |
| **Storage** | SQLite by default; PostgreSQL is also supported |

<details>
<summary><strong>Explore the interface</strong></summary>

### Inbound management

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png">
  <img src="./media/02-inbounds-light.png" alt="Huzf inbound management" width="100%">
</picture>

### Client management

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png">
  <img src="./media/03-client-light.png" alt="Huzf client management" width="100%">
</picture>

### Multi-node management

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png">
  <img src="./media/05-nodes-light.png" alt="Huzf multi-node management" width="100%">
</picture>

### API documentation

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png">
  <img src="./media/08-api-docs-light.png" alt="Huzf API documentation" width="100%">
</picture>

</details>

## Quick start

Choose the deployment method that fits your environment, then follow the [first-login guide](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/first-login/) to change credentials, enable 2FA, and configure HTTPS. Run installation scripts as `root` on a supported Linux distribution.

| Method | Best for | Entry point |
| --- | --- | --- |
| **Linux installer** | Recommended general installation, with stable, pinned, and development releases | [`install.sh`](#general-linux-installer) |
| **Native HTTPS** | Debian, Ubuntu, or Alpine with HTTPS directly on local port 443 | [`install-native.sh`](#native-https-debian--ubuntu--alpine) |
| **Docker + Baota** | Baota Nginx as the reverse proxy | [`install-docker-baota.sh`](#docker--baota) |
| **Docker Compose** | Existing Docker environments managed directly with Compose | [`docker-compose.yml`](#docker-compose) |
| **cloud-init** | Unattended cloud-server provisioning | [`deploy/cloud-init/`](deploy/cloud-init/) |

### General Linux installer

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

To install a specific release, pass its tag after the command, for example `v2.0.0`. Use `dev-latest` for the rolling development build. The installer generates random credentials, a panel port, and a web base path; retrieve them from the installer output or `/etc/huzf/install-result.env` (mode `600`), then change the password after your first login.

For unattended provisioning:

```bash
XUI_NONINTERACTIVE=1 bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

### Native HTTPS: Debian / Ubuntu / Alpine

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

The installer configures HTTPS on local TCP port `443` and creates a self-signed certificate with an IP SAN. This native installer uses the fixed login `huzf` / `huzf`; change the password immediately after the first login and never expose the panel publicly with the default password. If your provider maps a different public port to local `443`, set `HUZF_SSL_PUBLIC_PORT` to that public port. Browsers do not trust self-signed certificates by default; explicitly trust the certificate on client devices.

### Docker + Baota

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

Run the installer from the directory where you want `huzf-baota/` created. It starts a host-network Compose stack and prints an Nginx reverse-proxy snippet for Baota. The panel (`2053/tcp`) and subscription service (`2096/tcp`) bind only to `127.0.0.1`; data persists in `db/`, `cert/`, and `acme/`. Docker starts with the fixed login `huzf` / `huzf`; change the password in Panel Settings immediately after the first login. Every TCP/UDP inbound created in the panel is exposed directly on the host, so avoid ports used by Baota and allow required ports in both the Baota firewall and cloud security group.

### Docker Compose

The repository Compose file builds the image locally and publishes the panel on port `2053`:

```bash
git clone https://github.com/Mr-huzhifei/Huzfvpn.git
cd Huzfvpn
docker compose up -d
```

A new database starts with the fixed login `huzf` / `huzf`; an existing database keeps its current credentials. For production, pin the image version, restrict panel access, and change the password immediately after the first login. To use PostgreSQL, uncomment `HUZF_DB_TYPE` and `HUZF_DB_DSN` in `docker-compose.yml`, then run `docker compose --profile postgres up -d`.

## Architecture at a glance

```text
Browser / REST API
        │
        ▼
    Huzf panel ───────── SQLite / PostgreSQL
        │
        ├── Xray-core (separate process)
        ├── MTProto / mtg-multi (separate runtime)
        └── Multi-node control (mTLS)
```

The panel handles control and operations while proxy runtimes follow their own lifecycles. Resource usage depends on enabled protocols, connection count, and node scale; provision enough memory for both the panel and its proxy processes.

## Security baseline

- Change installer-generated credentials after the first login. Never share credentials, private keys, API tokens, or subscription URLs publicly.
- Configure HTTPS or a trusted reverse proxy before exposing the panel to the internet.
- Keep the panel and subscription service bound to loopback in Docker: the Baota host-network deployment uses `HUZF_WEB_LISTEN`/`HUZF_SUB_LISTEN` to bind `127.0.0.1`, while bridge deployments should trust only the actual Docker gateway IP as a single CIDR, never the entire container subnet.
- Expose only the proxy inbound TCP/UDP ports clients need and configure the corresponding firewall rules.
- A self-signed certificate encrypts the connection, but clients must explicitly trust it to avoid browser warnings.

## Documentation & support

| Topic | Resources |
| --- | --- |
| Installation & first login | [Installation guide](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/) · [First login](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/first-login/) |
| Protocols & subscriptions | [Inbound configuration](https://mr-huzhifei.github.io/Huzfvpn/en/docs/config/inbounds/) · [Subscriptions](https://mr-huzhifei.github.io/Huzfvpn/en/docs/config/subscription/) |
| Reverse proxy & nodes | [Reverse proxy](https://mr-huzhifei.github.io/Huzfvpn/en/docs/operations/reverse-proxy/) · [Multi-node](https://mr-huzhifei.github.io/Huzfvpn/en/docs/operations/multi-node/) |
| Reference & troubleshooting | [Environment variables](https://mr-huzhifei.github.io/Huzfvpn/en/docs/reference/env-vars/) · [API](https://mr-huzhifei.github.io/Huzfvpn/en/docs/reference/api/) · [FAQ](https://mr-huzhifei.github.io/Huzfvpn/en/docs/help/faq/) |

Browser-based configuration tools run locally. Unattended cloud deployment examples are in [`deploy/cloud-init/`](deploy/cloud-init/); the general installer runs non-interactively without a TTY or when `XUI_NONINTERACTIVE=1` is set.

## Contributing

- [Contribution guide](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [Releases](https://github.com/Mr-huzhifei/Huzfvpn/releases)
- [Issues and feedback](https://github.com/Mr-huzhifei/Huzfvpn/issues)

## License

Huzf is licensed under [GNU GPL-3.0](LICENSE). Third-party components and data may have separate licenses; see the accompanying notices.
