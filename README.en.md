<div align="center">

<img src="./frontend/src/assets/login-logo.png" alt="Huzf logo" width="120">

# Huzf

### Self-hosted proxy service control panel

Manage inbounds, clients, subscriptions, and multiple nodes from one panel. Huzf handles configuration and operations while Xray-core and other proxy runtimes run as separate processes.

[![Latest release](https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn-new?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Mr-huzhifei/Huzfvpn-new/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/ci.yml)
[![Docker](https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white)](https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/docker.yml)
[![License](https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white)](./LICENSE)

[简体中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[Quick start](#quick-start) · [Updates and uninstall](#updates-and-uninstall) · [Security baseline](#security-baseline) · [Documentation](#documentation-and-support)

[Online docs](https://mr-huzhifei.github.io/Huzfvpn-new/en/) · [Releases](https://github.com/Mr-huzhifei/Huzfvpn-new/releases) · [Issues](https://github.com/Mr-huzhifei/Huzfvpn-new/issues)

</div>

<p align="center">
  <img src="./media/huzf-dashboard-overview.png" alt="Huzf system overview" width="100%">
</p>

## What Huzf solves

Huzf brings proxy configuration, client lifecycle, traffic and quota management, subscriptions, and multi-node operations into a self-hosted web panel. Start with one server and add nodes later. The control plane and proxy runtimes have separate lifecycles, which makes upgrades and troubleshooting easier.

## Core capabilities

| Area | Features |
| --- | --- |
| Protocols | VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto, and more |
| Transport and routing | TLS, REALITY, WebSocket, gRPC, XHTTP, outbounds, routing rules, and load balancing |
| Client operations | Traffic and quota limits, expiry, IP/device limits, subscriptions, share links, and QR codes |
| Multi-node | Central control plane with node synchronization |
| Automation | REST API, WebSocket status, and Telegram/Discord integrations |
| Storage | SQLite by default, PostgreSQL optional |

<details>
<summary><strong>Product screenshots</strong></summary>

### Inbound management
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png"><img src="./media/02-inbounds-light.png" alt="Huzf inbound management" width="100%"></picture>

### Client management
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png"><img src="./media/03-client-light.png" alt="Huzf client management" width="100%"></picture>

### Multi-node management
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png"><img src="./media/05-nodes-light.png" alt="Huzf multi-node management" width="100%"></picture>

### API documentation
<picture><source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png"><img src="./media/08-api-docs-light.png" alt="Huzf API documentation" width="100%"></picture>

</details>

## Quick start

### 1. Choose a deployment method

| Method | Best for | Entry point |
| --- | --- | --- |
| Linux installer | Recommended general setup with stable, pinned, and development releases | [`install.sh`](#general-linux-installer) |
| Native HTTPS | Debian, Ubuntu, or Alpine with HTTPS on 443 by default, high ports and DNS-01 supported | [`install-native.sh`](#native-https-debian--ubuntu--alpine) |
| Docker + Baota | Baota Nginx as the reverse proxy | [`install-docker-baota.sh`](#docker--baota) |
| Docker Compose | Existing Docker Engine and Compose v2 users | [`docker-compose.yml`](#docker-compose) |
| cloud-init | Unattended cloud deployment | [`deploy/cloud-init/`](deploy/cloud-init/) |

The Linux scripts require `root` or `sudo`. Before you start, make sure the server can reach GitHub, the required ports are available, and your host firewall and cloud security group are ready.

### 2. Install

#### General Linux installer

Install the latest stable release:

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

For an auditable install, download the script first, review it, then run it:

```bash
curl -fL https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh -o install.sh
less install.sh
bash install.sh
```

Append a release tag such as `v2.0.0` to pin a version. `dev-latest` follows `main` and is not recommended for production:

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh) v2.0.0
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh) dev-latest
```

The installer generates random credentials, a panel port, and a web base path. It writes them to `/etc/huzf/install-result.env` with mode `600`. Save the values and change the password immediately.

#### Native HTTPS: Debian / Ubuntu / Alpine

Download and review this standalone script as root. It verifies and installs the release archive directly. A fresh installation uses SQLite and the username `huzf`. The random password is saved in `/etc/huzf/install-result.env` (mode `0600`). Restrict access to your management devices.

```sh
curl -fLsS https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-native.sh -o install-native.sh
sh install-native.sh --help
```

**Choose a port.** The local listener defaults to TCP `443`. If only high ports are available, choose one line to match your network, then select a certificate option in the same shell.

```sh
# The provider forwards public 24443 to local 443
export HUZF_SSL_PUBLIC_PORT=24443
# Or listen directly on 24443 with the same public port
export HUZF_PANEL_PORT=24443
```

`HUZF_SSL_PUBLIC_PORT` only changes the advertised URL. Configure forwarding and firewall rules separately. A certificate identifies a hostname or IP address independently of the port.

**Domain with high ports only.** Use DNS-01. Point the hostname at the server and install Certbot with the matching DNS plugin. This example uses the [Cloudflare plugin](https://certbot-dns-cloudflare.readthedocs.io/en/stable/). Limit the token to DNS updates for the relevant zone. Keep the root-owned credentials file (mode `0600`) for renewal. Review the [CA terms](https://letsencrypt.org/repository/) and run this command only if you agree, replacing the example hostname and email.

```sh
HUZF_TLS_MODE=dns HUZF_DOMAIN=panel.example.org \
  HUZF_DNS_CREDENTIALS=/root/cloudflare.ini \
  HUZF_ACME_EMAIL=admin@example.org HUZF_ACME_AGREE_TOS=1 \
  sh install-native.sh
```

The default plugin is `cloudflare`. Use `HUZF_DNS_PLUGIN` for plugins with the same credentials and propagation options. For other providers, issue with your own client and use `files`. Visit the certified hostname, for example `https://panel.example.org:24443/`.

**Existing certificate.** Supply a full PEM chain and matching unencrypted private key (prefer mode `0600`). For an IP certificate, replace `HUZF_DOMAIN` with `HUZF_SERVER_IP`. For a private CA, set `HUZF_CA_FILE` and configure clients to trust that CA.

```sh
HUZF_TLS_MODE=files HUZF_DOMAIN=panel.example.org \
  HUZF_CERT_FILE=/etc/ssl/panel/fullchain.pem \
  HUZF_KEY_FILE=/etc/ssl/panel/privkey.pem \
  sh install-native.sh
```

**Public IPv4 only.** If public TCP `80` reaches an unused local port `80`, use Certbot with IP support (5.4+ recommended) for a [short-lived IP certificate](https://letsencrypt.org/2026/03/11/shorter-certs-certbot/). Set a real email after accepting the terms. Set `HUZF_SERVER_IP` if automatic detection returns an outbound gateway address.

```sh
HUZF_TLS_MODE=http HUZF_ACME_EMAIL=admin@example.org \
  HUZF_ACME_AGREE_TOS=1 sh install-native.sh
```

If both public `80` and `443` are blocked and you have only an IP, [DNS-01 cannot validate it](https://letsencrypt.org/docs/challenge-types/). Running `sh install-native.sh` on a new server creates a self-signed server certificate with an IP SAN, valid for 365 days. Browsers require explicit trust. Verify the SHA-256 fingerprint over a trusted channel, configure client trust, and rerun within 30 days of expiry to rotate and update client trust. For automatic browser trust, use a domain with DNS-01.

- Append `--check` to validate inputs and existing certificates without placing an order or testing public reachability. Issuance and verification failures never trigger a downgrade to self-signed TLS.
- `dns` and `http` use Certbot renewal through a Certbot timer on Debian/Ubuntu or crond on Alpine. Test with `certbot renew --dry-run`. For `files`, renew with your existing tool and restart `huzf` after replacement.
- Rerunning on a standard SQLite installation repairs HTTPS and ports while keeping the account, API tokens and base path. The panel's `cert` command also updates the subscription certificate. Back up `/etc/huzf/` and certificates first and allow a short interruption. Use the update command for binary upgrades.

#### Docker + Baota

```bash
bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-docker-baota.sh)
```

The installer creates `huzf-baota/` and starts a host-network Compose stack. Panel port `2053/tcp` and subscription port `2096/tcp` bind to `127.0.0.1` by default. Data is stored in `db/`, `cert/`, and `acme/`. The first login is `huzf` / `huzf`; change it immediately. Inbound TCP/UDP ports created in the panel listen directly on the host, so avoid ports used by Baota Nginx and allow only the ports you need in Baota Firewall and your cloud security group.

#### Docker Compose

```bash
mkdir huzf && cd huzf &&
curl -fLsS https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/docker-compose.yml -o docker-compose.yml &&
docker compose pull huzf && docker compose up -d --no-build huzf
```

Compose pulls the prebuilt `ghcr.io/mr-huzhifei/huzfvpn-new:latest` image. No checkout or local build is needed. It uses SQLite and publishes port `2053` on every host interface. Restrict access before starting the panel. Change the initial `huzf` / `huzf` login immediately. Existing databases keep their credentials.

To enable the bundled PostgreSQL service, uncomment `HUZF_DB_TYPE` and `HUZF_DB_DSN` in `docker-compose.yml`, then run:

```bash
docker compose --profile postgres up -d
```

### 3. First login

Follow the [first-login guide](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/first-login/) to:

1. Retrieve the panel URL and credentials from the installer output or `/etc/huzf/install-result.env`.
2. Change the password and enable 2FA.
3. Configure HTTPS or a trusted reverse proxy before public access.
4. Open only the panel, subscription, and proxy inbound ports you actually use.

## Unattended and cloud-init

The installer automatically becomes non-interactive when stdin is not a TTY. You can also set `XUI_NONINTERACTIVE=1`. This is a legacy compatibility variable retained by the installer; use `HUZF_*` names for runtime configuration.

```bash
XUI_NONINTERACTIVE=1 bash <(curl -fLs https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

Generated credentials are written to `/etc/huzf/install-result.env`. See [`deploy/`](https://github.com/Mr-huzhifei/Huzfvpn-new/tree/main/deploy) for cloud-init examples. Pass secrets through a secret manager and never commit passwords, API tokens, or subscription URLs.

## Updates and uninstall

### Linux installer

```bash
huzf update       # latest stable release
huzf update-dev   # rolling development build
huzf status       # service status
huzf restart      # restart the panel service
```

Back up `/etc/huzf/` and custom certificates before updating. Read the [update and uninstall guide](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/update-uninstall/) before a major upgrade. `huzf uninstall` removes the installation and database, so back up first.

### Docker

Back up your Compose file first. For older installs, replace the `huzf` service’s old `image:` or `build:` section with `image: ghcr.io/mr-huzhifei/huzfvpn-new:latest`, preserving your ports, volumes, and environment. For Baota, rerun the installer from the parent of `huzf-baota/` to migrate supported configurations without changing the tag.

```bash
docker compose pull huzf && docker compose up -d --no-build huzf
```

Back up `db/`, certificates, and `acme/` before upgrading Docker. Do not run `huzf update` inside a container. Pull the image and recreate the stack instead.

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

The panel handles configuration and operations. Proxy runtimes follow their own lifecycle. Resource usage depends on enabled protocols, connection count, and node scale.

## Security baseline

- Change the default or installer-generated password immediately and enable 2FA.
- Configure HTTPS or a trusted reverse proxy before exposing the panel publicly.
- Never publish passwords, private keys, API tokens, node tokens, or subscription URLs.
- Keep panel and subscription services on loopback where possible. Baota host networking uses `HUZF_WEB_LISTEN` / `HUZF_SUB_LISTEN` with `127.0.0.1`; bridge deployments should trust only the actual Docker gateway IP as a single CIDR.
- Open only the TCP/UDP inbound ports you use, and configure both the host firewall and cloud security group.
- Read the [environment variable reference](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/env-vars/) before enabling node-token encryption.

## Documentation and support

| Topic | Documentation |
| --- | --- |
| Installation and first login | [Installation guide](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/installation/) · [First login](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/first-login/) |
| Updates and uninstall | [Update and uninstall](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/update-uninstall/) |
| Protocols and subscriptions | [Inbounds](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/config/inbounds/) · [Subscriptions](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/config/subscription/) |
| Reverse proxy and nodes | [Reverse proxy](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/operations/reverse-proxy/) · [Multi-node](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/operations/multi-node/) |
| Reference and troubleshooting | [Environment variables](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/env-vars/) · [API docs](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/api/) · [FAQ](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/help/faq/) |

## Contributing

- [Contributing guide](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [Releases](https://github.com/Mr-huzhifei/Huzfvpn-new/releases)
- [Issues](https://github.com/Mr-huzhifei/Huzfvpn-new/issues)

## License

Huzf is licensed under [GNU GPL-3.0](LICENSE). Third-party components and data may have their own licenses; see the included notices.
