<p align="center">
  <img alt="Huzf" src="../frontend/src/assets/login-logo.png" width="200">
</p>

<h1 align="center">Huzf</h1>

<p align="center">面向自托管环境的服务管理面板</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=flat-square&logo=github" alt="发布版本"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/ci.yml?style=flat-square&logo=githubactions&label=CI" alt="CI"></a>
  <a href="https://mr-huzhifei.github.io/Huzfvpn/"><img src="https://img.shields.io/badge/docs-Huzf-22d3ee?style=flat-square" alt="在线文档"></a>
</p>

<p align="center">
  <a href="../README.zh_CN.md">项目主页 README</a> ·
  <a href="../SECURITY.md">安全问题报告</a>
</p>

Huzf 用一个 Web 面板管理代理服务、客户端、订阅、流量和多台服务器。默认使用 SQLite，也支持 PostgreSQL。

## 快速部署

通用安装器（保持默认安装方式）：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

Debian / Alpine 原生全新安装：本机 HTTPS `443`，IP SAN 自签证书，输入公网映射高端口；浏览器默认不信任自签证书。需要 root，拒绝覆盖已有安装。

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
```

Docker + 宝塔：在目标目录运行，启动 loopback-only Compose 并输出宝塔 Nginx 配置供你手动粘贴；脚本不会编辑宝塔配置。面板 `2053`、订阅 `2096` 不会直接对公网开放，数据保存在 `huzf-baota/`。

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## 文档导航

- [安装与首次登录安全](https://mr-huzhifei.github.io/Huzfvpn/docs/guide/installation/) · [协议和入站](https://mr-huzhifei.github.io/Huzfvpn/docs/config/inbounds/)
- [订阅与反向代理](https://mr-huzhifei.github.io/Huzfvpn/docs/config/subscription/) · [多节点运维](https://mr-huzhifei.github.io/Huzfvpn/docs/operations/multi-node/)
- [数据库和备份](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/database/) · [API 参考](https://mr-huzhifei.github.io/Huzfvpn/docs/reference/api/) · [故障排查](https://mr-huzhifei.github.io/Huzfvpn/docs/help/troubleshooting/)

完整功能、支持平台、许可证和其他语言入口见[仓库主页](../README.zh_CN.md)。
