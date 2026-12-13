[English](README.md) | [فارسی](README.fa_IR.md) | [العربية](README.ar_EG.md) | [中文](README.zh_CN.md) | [Español](README.es_ES.md) | [Русский](README.ru_RU.md) | [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="180">
</p>

<h1 align="center">Huzf</h1>

<p align="center">پنل وب اختصاصی Huzf برای مدیریت سرویس‌های Xray-core، کلاینت‌ها، اشتراک‌ها و مسیریابی؛ از یک سرور تا چند نود.</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=flat-square&logo=github&logoColor=white" alt="نسخه"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml?style=flat-square&logo=githubactions&logoColor=white" alt="وضعیت ساخت"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/pkgs/container/huzfvpn"><img src="https://img.shields.io/badge/container-GHCR-2496ED?style=flat-square&logo=docker&logoColor=white" alt="تصویر Docker"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square&logo=gnu&logoColor=white" alt="GNU GPL-3.0"></a>
</p>

## ✨ امکانات

- مدیریت اینباندهای VLESS، VMess، Trojan، Shadowsocks، WireGuard، AmneziaWG، TUIC، Hysteria2 و MTProto.
- پیکربندی انتقال و امنیت مانند TCP، WebSocket، gRPC، XHTTP، TLS و REALITY.
- مدیریت کلاینت‌ها، سهمیه، انقضا، محدودیت IP و ترافیک؛ همراه با اشتراک‌ها، لینک اشتراک‌گذاری و QR.
- مدیریت چندنودی، اوتباندها، مسیریابی، توازن بار و REST API.

## 🚀 نصب سریع

یک روش را انتخاب کنید. نصب‌کنندهٔ عمومی روی سرور لینوکس پشتیبانی‌شده به دسترسی root نیاز دارد.

### نصب‌کنندهٔ عمومی

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

نصب‌کننده اطلاعات ورود تصادفی می‌سازد. پس از نصب، برای باز کردن منوی مدیریت `huzf` را اجرا کنید.

### نصب بومی تازه روی Debian یا Alpine

این ورودی واحد به‌طور خودکار Debian یا Alpine را تشخیص می‌دهد، مدیر بسته و سرویس مناسب را انتخاب می‌کند، منطقهٔ زمانی را روی `Asia/Shanghai` می‌گذارد و prompt پوستهٔ root را تنظیم می‌کند. با دسترسی root اجرا کنید؛ فقط برای نصب تازه است. پنل روی TCP HTTPS محلی `443` گوش می‌دهد و گواهی خودامضایی با IP در SAN می‌سازد. پورت HTTPS عمومیِ بالاتر را به TCP محلی `443` هدایت کنید؛ مرورگرها به‌طور پیش‌فرض به گواهی اعتماد نمی‌کنند. برای اجرای بدون تعامل، `HUZF_SSL_PUBLIC_PORT` را روی شمارهٔ پورت عمومیِ بالاتری که هدایت شده تنظیم کنید.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

### Docker همراه Baota

این دستور را از مسیری اجرا کنید که می‌خواهید `huzf-baota/` در آن ساخته شود. فقط استک Compose متصل به loopback را اجرا می‌کند: پنل `2053` و اشتراک‌ها `2096`؛ داده‌ها در `db/`، `cert/` و `acme/` ماندگار می‌شوند. بخش‌های `location` چاپ می‌شوند تا دستی در Baota جای‌گذاری کنید؛ فایل‌های Baota تغییر نمی‌کنند و گواهی درخواست نمی‌شود. در صورت نیاز، پورت‌های TCP/UDP اینباندهای ورودی پروکسی را جداگانه منتشر کنید.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## 🛡️ امنیت

| وضعیت | پیکربندی امن |
| --- | --- |
| اجرای بدون تعامل نصب‌کنندهٔ Debian/Alpine | `HUZF_SSL_PUBLIC_PORT` را روی پورت عمومیِ بالایی که به TCP محلی `443` هدایت می‌شود تنظیم کنید. |
| اجرای بدون تعامل نصب‌کنندهٔ عمومی | `XUI_NONINTERACTIVE=1` تنظیم کنید یا آن را بدون TTY اجرا کنید. |
| پراکسی معکوس جلوی Docker | فقط IP واقعی gateway داکر را به‌صورت یک IP مورد اعتماد قرار دهید؛ کل subnet را مجاز نکنید. |
| دسترسی به پنل و پورت‌ها | دسترسی را با فایروال محدود و از اطلاعات ورود قوی استفاده کنید. |

## 📚 مستندات

[راهنمای نصب (انگلیسی)](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/)

## 📄 مجوز

این مخزن تحت [GNU GPL-3.0](LICENSE) منتشر می‌شود. اجزا و داده‌های اشخاص ثالث ممکن است مجوزهای دیگری داشته باشند.

## 🤝 مشارکت

از مشارکت‌ها استقبال می‌کنیم؛ [راهنمای مشارکت](CONTRIBUTING.md) را ببینید.

## 🔐 امنیت و گزارش آسیب‌پذیری

برای گزارش مشکل امنیتی، [سیاست امنیتی](SECURITY.md) را دنبال کنید.
