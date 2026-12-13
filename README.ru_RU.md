[English](README.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [中文](README.zh_CN.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="200">
</p>

<h1 align="center">Huzf</h1>

<p align="center">Веб-панель Huzf для управления службами Xray-core, клиентами и серверами.</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=flat-square" alt="Последний выпуск"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg?style=flat-square" alt="Сборка"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases/latest"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg?style=flat-square" alt="Загрузки"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg?style=flat-square" alt="Лицензия GPL-3.0"></a>
</p>

Huzf — собственная веб-панель управления для настройки и эксплуатации служб на базе [Xray-core](https://github.com/XTLS/Xray-core). Панель управляет службой и её клиентами; Xray-core — отдельный компонент.

## ✨ Возможности

- Управление входящими подключениями VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto и другими.
- Настройка транспортов и защиты, включая TLS и REALITY.
- Управление клиентами, квотами, сроками действия, IP-лимитами, трафиком, подписками и несколькими серверами.

## 🚀 Быстрая установка

Выберите вариант. Если требуется, запускайте установщик Linux от имени `root`.

### Общий установщик

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

Неинтерактивный режим включается через `XUI_NONINTERACTIVE=1` или автоматически, если у стандартного ввода нет TTY.

### Новая нативная установка: Debian или Alpine

Единый установщик определяет, установлена ли Debian или Alpine, выбирает соответствующие менеджеры пакетов и служб, устанавливает часовой пояс `Asia/Shanghai` и настраивает приглашение командной оболочки `root`. Запускайте от имени `root`; установщик предназначен только для новой установки. Панель использует HTTPS на локальном TCP-порту `443` с самоподписанным сертификатом, в SAN которого указан IP-адрес. Перенаправьте внешний TCP-порт с высоким номером на локальный TCP-порт `443`. Браузеры по умолчанию не доверяют сертификату; при неинтерактивном запуске явно задайте `HUZF_SSL_PUBLIC_PORT`.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

### Docker с Baota

Выполните команду в каталоге, где нужно создать `huzf-baota/`. Скрипт запускает только Compose: панель `2053` и подписки `2096` доступны через loopback; данные хранятся в `db/`, `cert/` и `acme/`. Он выводит блоки `location`, которые нужно вручную вставить в Baota. Скрипт не меняет конфигурацию Baota и не запрашивает сертификаты. Порты TCP/UDP входящих подключений для клиентов публикуйте отдельно.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## 🔒 Безопасность

Смените созданные учётные данные и защитите панель с помощью HTTPS и ограничений доступа. Для нативного самоподписанного сертификата настройте явное доверие на клиентских устройствах. В Docker оставьте привязки loopback и доверяйте только отдельному IP-адресу реального шлюза Docker, а не всей подсети. Открывайте только необходимые порты входящих подключений и настройте межсетевой экран.

## 📚 Документация и проект

Документация не переведена на русский язык; используйте [руководство по установке на английском](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/).

- [Лицензия GPL-3.0](LICENSE) · [Текст GPL-3.0](https://www.gnu.org/licenses/gpl-3.0.en.html)
- [Участие в разработке](CONTRIBUTING.md)
- [Безопасность](SECURITY.md)
