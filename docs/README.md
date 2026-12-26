<p align="center">
  <img src="public/huzf-login-logo.png" alt="Huzf" width="180" />
</p>

<h1 align="center">Huzf 文档站</h1>

<p align="center">
  Huzf 的安装、配置与运维指南，以及可在浏览器中使用的配置工具。
</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/tree/main/docs/content/docs"><img src="https://img.shields.io/badge/文档-GitHub-181717?style=flat-square&logo=github" alt="文档源码" /></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/docs-ci.yml"><img src="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/docs-ci.yml/badge.svg" alt="文档 CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
  <img src="https://img.shields.io/badge/Next.js-16-black?style=flat-square&logo=next.js" alt="Next.js 16" />
  <img src="https://img.shields.io/badge/Fumadocs-16-0ea5e9?style=flat-square" alt="Fumadocs 16" />
</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/tree/main/docs/content/docs/zh"><b>浏览中文文档源码 →</b></a>
</p>

---

## Overview

This directory contains the source for the Huzf documentation site — a static-first
documentation and product site built with [Fumadocs](https://fumadocs.dev) on Next.js.
Pages are prerendered, and interactive configuration tools run entirely in the browser.
The public site is available at <https://mr-huzhifei.github.io/Huzfvpn-new/>.

## What's inside

The documentation covers Huzf from initial installation through day-to-day
operation, including Docker deployment and Baota reverse proxy setup:

- **Getting Started** — installation, first login, and updating or uninstalling the panel.
- **Configuration** — the panel, inbounds, REALITY, transports, clients, subscriptions, and share links.
- **Operations** — reverse proxy, multi-node setups, outbounds & routing, backup/restore, Telegram and Discord bots, and security.
- **Reference** — environment variables, the database, ports & firewall, and the HTTP API.
- **Help** — troubleshooting, FAQ, migration, and how to contribute.

## Interactive tools

The site ships with in-browser helpers that generate configuration for you — **no data
ever leaves your browser**:

| Tool                         | What it does                                            |
| ---------------------------- | ------------------------------------------------------- |
| **REALITY Config Generator** | Build a valid REALITY inbound configuration.            |
| **Share Link Inspector**     | Decode and inspect `vless://` / `vmess://` share links. |
| **Install Command Builder**  | Assemble the right install command for your setup.      |
| **Reverse Proxy Generator**  | Generate reverse-proxy configs (Nginx / Caddy).         |
| **Protocol Wizard**          | Pick and configure the right protocol for your needs.   |
| **Firewall Rules Generator** | Produce firewall rules for your ports.                  |

## Tech stack

| Layer     | Technology                                                  |
| --------- | ----------------------------------------------------------- |
| Framework | [Next.js 16](https://nextjs.org) (App Router) · React 19    |
| Docs      | [Fumadocs](https://fumadocs.dev) (`-ui` / `-core` / `-mdx`) |
| Styling   | [Tailwind CSS v4](https://tailwindcss.com)                  |
| Search    | [Orama](https://orama.com) static index                     |
| Language  | TypeScript (strict)                                         |
| Tests     | [Vitest](https://vitest.dev) for the pure `lib/xray` logic  |
| Tooling   | pnpm · oxlint · oxfmt                                       |

## Quick start

This project uses **[pnpm](https://pnpm.io)** (npm lockfiles are gitignored). Run everything
from the `docs/` directory:

```bash
cd docs
pnpm install
pnpm dev        # http://localhost:3000
```

Useful scripts:

| Script           | Description                                 |
| ---------------- | ------------------------------------------- |
| `pnpm dev`       | Start the dev server                        |
| `pnpm build`     | Production build (also typechecks)          |
| `pnpm typecheck` | Generate MDX/route types and `tsc --noEmit` |
| `pnpm lint`      | Run oxlint (`.oxlintrc.json`)               |
| `pnpm test`      | Run unit tests (Vitest)                     |

See [`CONTRIBUTING.md`](./CONTRIBUTING.md) for the full list and project conventions.

## Project structure

```
app/             # Next.js App Router — layouts, home, docs, OG images, search, llms.txt
components/      # React components — interactive tools, home sections, MDX bindings
content/docs/    # MDX documentation, one folder per locale (en · fa · ru · zh)
lib/             # source config, i18n, GitHub stats, and the unit-tested lib/xray logic
public/          # static assets — logos, favicon, openapi.json, CNAME
scripts/         # build-time scripts (API reference generation)
source.config.ts # Fumadocs MDX schema & collection config
next.config.mjs  # Next.js config (static-export gating)
proxy.ts         # i18n middleware
```

## Internationalization

Chinese (`zh`) is the default locale and owns the unprefixed `/docs` URLs. English,
Persian (`fa`, RTL), and Russian (`ru`) are available under `/en`, `/fa`, and `/ru`.
Untranslated pages fall back to Chinese so they never 404.

## Deployment

The site builds for two targets:

- **Vercel / Node** — `pnpm build` (static search index + prerendered OG images).
- **GitHub Pages (static export)** — `DEPLOY_TARGET=static pnpm build` → `out/`.

## Contributing

Contributions are welcome! Setup, scripts, and project conventions live in
[`CONTRIBUTING.md`](./CONTRIBUTING.md).

## License

Licensed under [GPL-3.0](./LICENSE).
