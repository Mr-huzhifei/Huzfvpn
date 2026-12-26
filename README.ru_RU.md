<div align="center">

<img src="./frontend/src/assets/login-logo.png" alt="Логотип Huzf" width="120">

<h1 align="center">Huzf</h1>
<h3 align="center">Самостоятельно размещаемая панель управления прокси-сервисами</h3>

<p align="center"><strong>Одна панель для входящих подключений, клиентов, подписок и нескольких серверных узлов.</strong><br>Размещайте её на собственной инфраструктуре; Huzf настраивает и обслуживает Xray-core как отдельный runtime.</p>

<p>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn-new?style=for-the-badge&logo=github&logoColor=white" alt="Последний стабильный релиз"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white&label=CI" alt="Статус CI"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white&label=Docker" alt="Сборка Docker"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white" alt="Лицензия GPL-3.0"></a>
</p>

[中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[Быстрый старт](#быстрый-старт) · [Возможности](#основные-возможности) · [Архитектура](#архитектура-кратко) · [Документация](#документация-и-поддержка) · [Участие](#участие-в-разработке)

</div>

<p align="center">
  <img src="./media/huzf-dashboard-overview.png" alt="Обзор состояния системы Huzf" width="100%">
</p>

## Панель управления с первого взгляда

Huzf объединяет настройку прокси, управление жизненным циклом клиентов, просмотр трафика и подписки в самостоятельно размещаемой веб-панели. Начните с одного сервера и управляйте несколькими узлами из центральной панели. Панель управления и прокси-runtime имеют отдельные жизненные циклы, что упрощает эксплуатацию и обновления.

## Основные возможности

| Область | Возможности |
| --- | --- |
| **Протоколы** | VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto и другие |
| **Транспорт и маршрутизация** | TLS, REALITY, WebSocket, gRPC, XHTTP, исходящие подключения, правила маршрутизации и балансировка нагрузки |
| **Управление клиентами** | Трафик и квоты, срок действия, ограничения IP/устройств, подписки, ссылки и QR-коды |
| **Несколько серверов** | Централизованная синхронизация и управление узлами |
| **Автоматизация** | REST API, обновления в реальном времени через WebSocket, интеграции с Telegram и Discord |
| **Хранилище** | SQLite по умолчанию; также поддерживается PostgreSQL |

<details>
<summary><strong>Интерфейс панели</strong></summary>

### Управление входящими подключениями

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png">
  <img src="./media/02-inbounds-light.png" alt="Управление входящими подключениями Huzf" width="100%">
</picture>

### Управление клиентами

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png">
  <img src="./media/03-client-light.png" alt="Управление клиентами Huzf" width="100%">
</picture>

### Управление узлами

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png">
  <img src="./media/05-nodes-light.png" alt="Управление узлами Huzf" width="100%">
</picture>

### Документация API

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png">
  <img src="./media/08-api-docs-light.png" alt="Документация API Huzf" width="100%">
</picture>

</details>

## Быстрый старт

Выберите подходящий способ развёртывания. Установочные скрипты запускайте от имени `root` на поддерживаемом дистрибутиве Linux.

### Общий установщик для Linux

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

Чтобы установить конкретный релиз, укажите его тег после команды, например `v2.0.0`. Для постоянно обновляемой версии разработки используйте `dev-latest`. Установщик создаёт начальные учётные данные; получите их из вывода установки или защищённого файла результатов и смените пароль после первого входа.

### Нативный HTTPS: Debian / Ubuntu / Alpine

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-native.sh)
```

Установщик настраивает HTTPS на локальном TCP-порту `443` и создаёт самоподписанный сертификат с IP SAN. Этот нативный установщик использует фиксированные учётные данные `huzf` / `huzf`; сразу после первого входа смените пароль и не открывайте панель в интернете с паролем по умолчанию. Если провайдер перенаправляет другой внешний порт на локальный `443`, задайте этот внешний порт в `HUZF_SSL_PUBLIC_PORT`. Браузеры по умолчанию не доверяют самоподписанным сертификатам; явно добавьте сертификат в доверенные на клиентских устройствах.

### Docker + Baota

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-docker-baota.sh)
```

Запустите установщик из каталога, где нужно создать `huzf-baota/`. Он запускает Compose и выводит конфигурацию обратного прокси Nginx для Baota. Панель (`2053/tcp`) и подписки (`2096/tcp`) по умолчанию привязаны только к loopback хоста; данные сохраняются в `db/`, `cert/` и `acme/`. Публикуйте только те входящие порты прокси, которые нужны клиентам.

## Архитектура кратко

```text
Браузер / REST API
        │
        ▼
    Панель Huzf ───────── SQLite / PostgreSQL
        │
        ├── Xray-core (отдельный процесс)
        ├── MTProto / mtg-multi (отдельный runtime)
        └── Управление узлами (mTLS)
```

Панель отвечает за управление и эксплуатацию, а прокси-runtime работают в собственных жизненных циклах. Потребление ресурсов зависит от включённых протоколов, числа подключений и масштаба узлов; выделите достаточно памяти панели и прокси-процессам.

## Основы безопасности

- Смените созданные установщиком учётные данные после первого входа. Не публикуйте пароли, приватные ключи, API-токены и ссылки подписки.
- Настройте HTTPS или доверенный обратный прокси до открытия панели в интернете.
- В Docker оставьте панель и подписки привязанными к loopback. Доверяйте только отдельному IP реального шлюза Docker, а не всей подсети контейнеров.
- Открывайте только необходимые клиентам TCP/UDP-порты входящих подключений и настройте соответствующие правила межсетевого экрана.
- Самоподписанный сертификат шифрует соединение, но клиентам нужно явно доверять ему, чтобы браузер не показывал предупреждение.

## Документация и поддержка

| Тема | Материалы |
| --- | --- |
| Установка и первый вход | [Руководство по установке](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/guide/installation/) · [Первый вход](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/guide/first-login/) |
| Протоколы и подписки | [Настройка входящих подключений](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/config/inbounds/) · [Подписки](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/config/subscription/) |
| Обратный прокси и узлы | [Обратный прокси](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/operations/reverse-proxy/) · [Несколько узлов](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/operations/multi-node/) |
| Справка и устранение неполадок | [Переменные окружения](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/reference/env-vars/) · [API](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/reference/api/) · [FAQ](https://mr-huzhifei.github.io/Huzfvpn-new/ru/docs/help/faq/) |

Инструменты настройки в браузере работают локально. Примеры автоматического облачного развёртывания находятся в [`deploy/cloud-init/`](deploy/cloud-init/); общий установщик запускается без вопросов при отсутствии TTY или с `XUI_NONINTERACTIVE=1`.

## Участие в разработке

- [Руководство для участников](CONTRIBUTING.md)
- [Политика безопасности](SECURITY.md)
- [Релизы](https://github.com/Mr-huzhifei/Huzfvpn-new/releases)
- [Ошибки и предложения](https://github.com/Mr-huzhifei/Huzfvpn-new/issues)

## Лицензия

Huzf распространяется по лицензии [GNU GPL-3.0](LICENSE). На сторонние компоненты и данные могут распространяться отдельные лицензии; см. приложенные уведомления.
