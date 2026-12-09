[中文](/README.zh_CN.md) | [English](/README.md)

<p align="center">
  <img alt="huzf" src="../frontend/src/assets/login-logo.png" width="220">
</p>

# Huzf

Huzf 是基于上游 [3x-ui](https://github.com/MHSanaei/3x-ui) 的本地品牌化版本，用于管理 [Xray-core](https://github.com/XTLS/Xray-core) 服务器。它提供中文及多语言 Web 面板，帮助你配置入站、客户端、订阅、路由和多节点。

> [!IMPORTANT]
> 请遵守所在地法律法规。首次登录后请立即修改随机生成的账户凭据；生产环境请通过 HTTPS 或可信反向代理访问面板。

## 快速安装

在支持的 Linux 服务器上以 root 身份执行：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

安装完成后，安装程序会显示随机登录凭据和面板访问地址。运行 `huzf` 可打开管理菜单。面板默认端口为 `2053`，实际端口和访问路径以安装输出为准。

- [完整中文 README](../README.zh_CN.md)
- [中文文档站源码](../docs/content/docs/zh/index.mdx)
- [Huzfvpn Releases](https://github.com/Mr-huzhifei/Huzfvpn/releases)

## 主要功能

- VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC、Hysteria2、MTProto 等多协议入站
- REALITY、TLS、WebSocket、gRPC、XHTTP 等传输与安全配置
- 客户端流量、到期、IP 与设备数限制，以及链接、二维码和订阅
- 多节点、出站与路由、Telegram/Discord 机器人、REST API
- SQLite（默认）或 PostgreSQL；支持 Docker 部署

## Docker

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

此命令发布面板端口。使用代理入站时，还需按入站实际监听端口添加相应的 `-p 主机端口:容器端口/tcp` 或 `/udp` 映射。更多选项请参阅[完整中文 README](../README.zh_CN.md)。
