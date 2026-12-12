[English](/README.md) | [فارسی](/README.fa_IR.md) | [العربية](/README.ar_EG.md) | [中文](/README.zh_CN.md) | [Español](/README.es_ES.md) | [Русский](/README.ru_RU.md) | [Türkçe](/README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png">
</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn" alt="Release"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg" alt="Build"></a>
  <a href="https://img.shields.io/github/go-mod/go-version/mr-huzhifei/huzfvpn.svg"><img src="https://img.shields.io/github/go-mod/go-version/mr-huzhifei/huzfvpn.svg" alt="Версия Go"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases/latest"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg" alt="Загрузки"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL%20V3-blue.svg?longCache=true" alt="Лицензия: GPL-3.0"></a>
</p>

**Huzf** — веб-панель с открытым исходным кодом для управления прокси- и VPN-серверами на базе [Xray-core](https://github.com/XTLS/Xray-core). Это продукт Huzf, объединяющий настройку, управление клиентами и эксплуатацию серверов в одном интерфейсе.

## Основные возможности

- Входящие подключения VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto и другие.
- Современные транспорты, TLS, REALITY и связанные параметры защиты.
- Управление клиентами, квотами, сроками действия, IP-лимитами и ссылками подписок.
- Статистика трафика, маршрутизация, исходящие подключения и управление несколькими узлами.
- Многоязычный интерфейс, API, боты и хранилище SQLite или PostgreSQL.

## Быстрый старт

Общая установка в Linux:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

Установщик поддерживает неинтерактивный режим с `XUI_NONINTERACTIVE=1` или при запуске без TTY у стандартного ввода. Он создаёт случайные учётные данные; способы их получения и защиты доступа описаны в руководстве по установке.

## Скрипты развёртывания

Каждая команда — отдельный вариант установки.

### Debian: встроенный HTTPS

Только для новой установки на Debian, запускать от `root`. Панель использует локальный TCP HTTPS-порт `443`; скрипт создаёт самоподписанный сертификат с IP SAN и запрашивает внешний высокий порт, который будет перенаправляться на локальный `443`. Браузеры по умолчанию не доверяют этому сертификату. Для неинтерактивного режима явно задайте `HUZF_SSL_PUBLIC_PORT`.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
```

### Alpine: встроенный HTTPS

Только для новой установки на Alpine, запускать от `root`. Панель использует локальный TCP HTTPS-порт `443`; создаётся самоподписанный сертификат с IP SAN, а скрипт запрашивает внешний высокий порт для перенаправления на локальный `443`. Браузеры по умолчанию не доверяют сертификату. Для неинтерактивного режима явно задайте `HUZF_SSL_PUBLIC_PORT`.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
```

### Docker с Baota

Запустите команду из каталога, в котором должен находиться `huzf-baota/`. Скрипт только запускает Compose-развёртывание: панель `2053` и подписки `2096` привязаны к loopback. База данных, сертификаты и состояние ACME сохраняются на диске. Скрипт выводит блоки Nginx `location` для ручного добавления в Baota и не изменяет файлы Baota. Порты TCP/UDP клиентских входящих подключений необходимо публиковать отдельно.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## Безопасное развёртывание

- Смените начальные учётные данные и защитите доступ к панели с помощью HTTPS и ограничений доступа.
- При нативной установке перенаправляйте выбранный внешний высокий HTTPS-порт на локальный TCP `443`. Самоподписанному сертификату с IP SAN требуется явное доверие на клиентском устройстве.
- При использовании Docker с Baota оставьте панель и подписки привязанными к loopback. В список доверенных прокси добавляйте только реальный отдельный IP-адрес шлюза Docker, а не всю подсеть.
- Открывайте только нужные входящие порты TCP/UDP и настройте соответствующие правила межсетевого экрана.

## Документация и участие

- [Руководство по установке (на английском)](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/)
- [Лицензия GPL-3.0](https://www.gnu.org/licenses/gpl-3.0.en.html) · [LICENSE](LICENSE)
- [Участие в разработке](CONTRIBUTING.md)
- [Политика безопасности](SECURITY.md)
