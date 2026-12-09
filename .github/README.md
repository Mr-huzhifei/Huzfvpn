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
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/wiki">使用文档</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases">版本下载</a> ·
  <a href="../SECURITY.md">安全说明</a>
</p>

---

Huzf 将服务配置、客户端管理、流量统计与多节点运维集中在一个简洁的 Web 面板中。支持多种网络协议和部署方式，适合在自己的服务器上安装与管理。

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

安装程序会生成随机登录凭据并显示面板访问地址。首次登录后请及时修改凭据；对外提供访问时，请配置 HTTPS 或可信反向代理，并按需开放服务端口。

## Docker 部署

```bash
docker run -d \
  --name huzf \
  --restart unless-stopped \
  --cap-add=NET_ADMIN \
  --cap-add=NET_RAW \
  -v "$PWD/db:/etc/huzf" \
  -v "$PWD/cert:/root/cert" \
  -v "$PWD/acme:/root/.acme.sh" \
  -p 2053:2053 \
  ghcr.io/mr-huzhifei/huzfvpn:latest
```

此示例映射面板端口。若启用了网络入站服务，还需按配置映射对应的 TCP 或 UDP 端口。其他安装、配置与运维细节请查看 [Huzf Wiki](https://github.com/Mr-huzhifei/Huzfvpn/wiki)。

## 项目链接

- [完整介绍与配置说明](../README.zh_CN.md)
- [所有版本与更新记录](https://github.com/Mr-huzhifei/Huzfvpn/releases)
- [问题反馈与功能建议](https://github.com/Mr-huzhifei/Huzfvpn/issues)
- [安全问题报告方式](../SECURITY.md)
