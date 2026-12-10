<p align="center">
  <img alt="Huzf" src="../frontend/src/assets/login-logo.png" width="200">
</p>

<h1 align="center">Huzf</h1>

<p align="center">
  面向自托管环境的多协议网络服务管理面板
</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?label=Release" alt="最新版本"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg?label=Build" alt="构建状态"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg?label=Downloads" alt="下载量"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/License-GPL--3.0-blue.svg" alt="GPL-3.0 许可证"></a>
</p>

<p align="center">
  <a href="../README.zh_CN.md">项目介绍</a> ·
  <a href="https://mr-huzhifei.github.io/Huzfvpn/">在线文档</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases">版本下载</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/issues">问题反馈</a> ·
  <a href="../SECURITY.md">安全说明</a>
</p>

---

Huzf 将服务配置、客户端管理、流量统计与多节点运维集中在一个简洁的 Web 面板中。支持多种网络协议和部署方式，适合在自己的服务器上安装与管理。

## 使用文档

按任务快速进入详细指南：

| 任务 | 指南 |
| --- | --- |
| 安装、首次登录与安全加固 | [安装](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/installation/) · [首次登录](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/) · [安全](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/security/) |
| 配置协议、入站与客户端 | [入站](https://mr-huzhifei.github.io/Huzfvpn/docs/config/inbounds/) · [REALITY](https://mr-huzhifei.github.io/Huzfvpn/docs/config/reality/) · [客户端](https://mr-huzhifei.github.io/Huzfvpn/docs/config/clients/) |
| 使用订阅或反向代理 | [订阅](https://mr-huzhifei.github.io/Huzfvpn/docs/config/subscription/) · [宝塔 / Nginx 反代](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/reverse-proxy/) |
| 管理多节点、数据库与备份 | [多节点](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/multi-node/) · [数据库](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/database/) · [备份与恢复](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/backup-restore/) |
| 查阅 API 或排查问题 | [API 参考](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/api/) · [故障排查](https://mr-huzhifei.github.io/Huzfvpn/docs/help/troubleshooting/) · [常见问题](https://mr-huzhifei.github.io/Huzfvpn/docs/help/faq/) |

文档站还提供分享链接检查、协议配置、防火墙规则和反向代理生成器。生成器在浏览器本地运行；不要公开密码、令牌、私钥或完整订阅地址。

## 功能一览

- **多协议管理**：支持 VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC、Hysteria2、MTProto 等协议。
- **传输与安全配置**：集中配置 TLS、REALITY、WebSocket、gRPC、XHTTP 等选项。
- **客户端管理**：设置流量额度、到期时间、IP 与设备数限制，并生成分享链接、二维码和订阅。
- **节点与流量运维**：管理多台节点，查看流量统计，并配置出站与路由规则。
- **自动化与集成**：提供 REST API、Telegram / Discord 机器人及 Docker 部署方式。
- **灵活存储**：默认使用 SQLite，也支持 PostgreSQL。

## 快速安装

在受支持的 Linux 服务器上以 root 身份运行：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

安装程序会生成随机登录凭据并显示面板访问地址。首次登录后请更改凭据；对外提供访问前，请配置 HTTPS 或可信反向代理，并按需开放服务端口。详细步骤见[首次登录指南](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/first-login/)。

## Docker 部署

宝塔反向代理推荐使用固定稳定版、仅绑定宿主机 loopback 的 Compose 示例：

```bash
mkdir -p huzf-baota && cd huzf-baota
curl -fLo docker-compose.baota.yml https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/docker-compose.baota.yml
mkdir -p db cert acme
docker compose -f docker-compose.baota.yml pull
docker compose -f docker-compose.baota.yml up -d
```

面板和订阅端口不会通过该配置直接暴露到公网；需要远程客户端使用的代理入站 TCP/UDP 端口应另行发布。请按[宝塔反向代理指南](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/reverse-proxy/)配置 Nginx 与可信代理 CIDR。升级前先备份数据，再明确更新 Compose 文件中的镜像标签。

## 项目链接

- [完整介绍](../README.zh_CN.md)
- [所有版本与更新记录](https://github.com/Mr-huzhifei/Huzfvpn/releases)
- [问题反馈与功能建议](https://github.com/Mr-huzhifei/Huzfvpn/issues)
- [安全问题报告方式](../SECURITY.md)
