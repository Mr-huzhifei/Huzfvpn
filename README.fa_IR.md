[English](/README.md) | [فارسی](/README.fa_IR.md) | [العربية](/README.ar_EG.md) | [中文](/README.zh_CN.md) | [Español](/README.es_ES.md) | [Русский](/README.ru_RU.md) | [Türkçe](/README.tr_TR.md)

<p align="center">
  <img alt="huzf" src="./frontend/src/assets/login-logo.png">
</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn" alt="Release"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg" alt="Build"></a>
  <a href="https://go.dev/doc/install"><img src="https://img.shields.io/github/go-mod/go-version/mr-huzhifei/huzfvpn.svg" alt="Go Version"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases/latest"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg" alt="Downloads"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL%20V3-blue.svg?longCache=true" alt="License: GPL-3.0"></a>
  <a href="https://mr-huzhifei.github.io/Huzfvpn/"><img src="https://img.shields.io/badge/docs-Huzf-22d3ee" alt="مستندات Huzf"></a>
</p>

**Huzf** یک پنل وب برای مدیریت سرورهای [Xray-core](https://github.com/XTLS/Xray-core) است. مدیریت پروکسی و VPN، کلاینت‌ها، اشتراک‌ها و مسیریابی را در رابطی چندزبانه گرد هم می‌آورد؛ از یک سرور تا چند نود.

## ویژگی‌ها

- اینباندهای چندپروتکلی، از جمله VLESS، VMess، Trojan، Shadowsocks، WireGuard، AmneziaWG، TUIC، Hysteria2 و MTProto.
- ترنسپورت‌ها و امنیت شامل TCP، WebSocket، gRPC، XHTTP، TLS و REALITY.
- مدیریت کلاینت‌ها، سهمیه‌ها، تاریخ انقضا، محدودیت IP و آمار ترافیک.
- مدیریت چندنودی، اوتباندها، قوانین مسیریابی و متعادل‌سازی بار.
- سرور سابسکریپشن داخلی، لینک‌های اشتراک‌گذاری و QR، و REST API.

## شروع سریع

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

نصب‌کننده اطلاعات ورود تصادفی می‌سازد. پس از نصب، برای باز کردن منوی مدیریت دستور `huzf` را اجرا کنید.

### نصب‌کننده‌های مستقل استقرار

برای نصب بومی و تازه روی Debian یا Alpine، نصب‌کنندهٔ مربوط به سیستم‌عامل را با دسترسی root اجرا کنید. پنل روی TCP HTTPS محلی `443` گوش می‌دهد و گواهی خودامضایی با IP در SAN می‌سازد. نصب‌کننده از شما می‌خواهد یک پورت HTTPS عمومیِ بالاتر وارد کنید که به TCP `443` محلی هدایت می‌شود. مرورگرها به‌طور پیش‌فرض به گواهی خودامضا اعتماد نمی‌کنند. این نصب‌کننده‌ها فقط برای نصب تازه هستند.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
```

اگر یکی از نصب‌کننده‌های بومی را بدون ترمینال اجرا می‌کنید، `HUZF_SSL_PUBLIC_PORT` را با پورت عمومیِ بالایی که به پورت محلی `443` هدایت می‌شود تنظیم کنید.

برای Docker + Baota، اسکریپت را از مسیری اجرا کنید که می‌خواهید پوشهٔ `huzf-baota/` در آن ساخته شود. اسکریپت فقط استقرار Compose را ایجاد و اجرا می‌کند؛ پورت‌های پنل `2053` و سابسکریپشن `2096` فقط به loopback میزبان متصل‌اند و دادهٔ پایگاه‌داده، گواهی‌ها و وضعیت ACME در پوشه‌های ماندگار ذخیره می‌شوند. اسکریپت تنظیمات `location` را چاپ می‌کند تا خودتان در Baota جای‌گذاری کنید؛ فایل‌های Baota را تغییر نمی‌دهد. در صورت نیاز، پورت‌های TCP/UDP اینباندهای پروکسی را جداگانه منتشر کنید.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## امنیت و استقرار

- `install.sh` در حالت بدون تعامل اجرا می‌شود اگر `XUI_NONINTERACTIVE=1` تنظیم شده باشد یا ورودی استاندارد آن به ترمینال متصل نباشد. نصب‌کننده‌های بومی بالا برای اجرای بدون تعامل به `HUZF_SSL_PUBLIC_PORT` نیاز دارند.
- دسترسی به پنل مدیریت و پورت‌های پروکسی را با فایروال محدود کنید و از اطلاعات ورود قوی استفاده کنید.
- در صورت استفاده از reverse proxy، فقط IP تکیِ واقعیِ gateway داکر را به‌عنوان پروکسی مورد اعتماد اضافه کنید؛ کل subnet را مورد اعتماد قرار ندهید.

## مستندات و پیوندها

- [مستندات Huzf — راهنمای نصب](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/) (انگلیسی)
- [مجوز GPL-3.0](LICENSE) · [GNU GPL-3.0](https://www.gnu.org/licenses/gpl-3.0.en.html)
- [مشارکت](CONTRIBUTING.md)
- [سیاست امنیت و گزارش آسیب‌پذیری](SECURITY.md)
