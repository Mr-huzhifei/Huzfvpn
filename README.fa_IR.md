<div align="center" dir="rtl">

<img src="./frontend/src/assets/login-logo.png" alt="نشان Huzf" width="120">

<h1 align="center">Huzf</h1>
<h3 align="center">پنل خودمیزبان مدیریت سرویس‌های پروکسی</h3>

<p align="center"><strong>یک پنل برای مدیریت اینباندها، کلاینت‌ها، اشتراک‌ها و نودهای چندسروری.</strong><br>روی زیرساخت خودتان اجرا کنید؛ Huzf، Xray-core را به‌عنوان runtime مستقل پیکربندی و مدیریت می‌کند.</p>

<p>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn-new?style=for-the-badge&logo=github&logoColor=white" alt="آخرین نسخه پایدار"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white&label=CI" alt="وضعیت CI"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white&label=Docker" alt="ساخت Docker"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white" alt="مجوز GPL-3.0"></a>
</p>

[中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[شروع سریع](#شروع-سریع) · [قابلیت‌ها](#قابلیتهای-اصلی) · [معماری](#نمای-کلی-معماری) · [مستندات](#مستندات-و-پشتیبانی) · [مشارکت](#مشارکت)

</div>

<picture>
  <img src="./media/huzf-dashboard-overview.png" alt="نمای کلی وضعیت سیستم Huzf" width="100%">
</picture>

## نمای کلی کنترل پنل

Huzf پیکربندی پروکسی، چرخهٔ عمر کلاینت‌ها، مشاهدهٔ ترافیک و مدیریت اشتراک‌ها را در یک پنل وب خودمیزبان جمع می‌کند. با یک سرور شروع کنید و سپس چند نود را از پنل مرکزی مدیریت کنید. پنل کنترل و runtimeهای پروکسی چرخهٔ عمر جداگانه دارند تا عملیات و به‌روزرسانی‌ها شفاف‌تر باشند.

## قابلیت‌های اصلی

| حوزه | قابلیت‌ها |
| --- | --- |
| **پروتکل‌ها** | VLESS، VMess، Trojan، Shadowsocks، WireGuard، AmneziaWG، TUIC، Hysteria2، MTProto و موارد دیگر |
| **انتقال و مسیریابی** | TLS، REALITY، WebSocket، gRPC، XHTTP، outboundها، قواعد مسیریابی و توزیع بار |
| **مدیریت کلاینت** | ترافیک و سهمیه، انقضا، محدودیت IP/دستگاه، اشتراک‌ها، لینک اشتراک‌گذاری و QR |
| **چندسروری** | همگام‌سازی و مدیریت متمرکز نودها |
| **خودکارسازی** | REST API، به‌روزرسانی زنده با WebSocket و اتصال به Telegram و Discord |
| **ذخیره‌سازی** | SQLite به‌صورت پیش‌فرض؛ PostgreSQL نیز پشتیبانی می‌شود |

<details>
<summary><strong>مشاهدهٔ محیط پنل</strong></summary>

### مدیریت اینباندها

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png">
  <img src="./media/02-inbounds-light.png" alt="مدیریت اینباندهای Huzf" width="100%">
</picture>

### مدیریت کلاینت‌ها

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png">
  <img src="./media/03-client-light.png" alt="مدیریت کلاینت‌های Huzf" width="100%">
</picture>

### مدیریت چندنودی

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png">
  <img src="./media/05-nodes-light.png" alt="مدیریت نودهای Huzf" width="100%">
</picture>

### مستندات API

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png">
  <img src="./media/08-api-docs-light.png" alt="مستندات API در Huzf" width="100%">
</picture>

</details>

## شروع سریع

روش استقرار متناسب با محیط خود را انتخاب کنید. اسکریپت‌ها را روی توزیع Linux پشتیبانی‌شده با دسترسی `root` اجرا کنید.

### نصب‌کنندهٔ عمومی Linux

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

برای نصب نسخهٔ مشخص، برچسب انتشار را پس از دستور وارد کنید؛ برای نمونه `v2.0.0`. نسخهٔ توسعهٔ چرخشی با `dev-latest` ارائه می‌شود. نصب‌کننده اطلاعات ورود اولیه می‌سازد؛ آن را از خروجی نصب یا فایل نتیجهٔ محافظت‌شده دریافت کنید و پس از ورود اول گذرواژه را عوض کنید.

### HTTPS بومی: Debian / Ubuntu / Alpine

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-native.sh)
```

نصب‌کننده HTTPS را روی TCP محلی `443` راه‌اندازی و گواهی خودامضایی با IP SAN ایجاد می‌کند. این نصب‌کنندهٔ بومی از نام کاربری و گذرواژهٔ ثابت `huzf` / `huzf` استفاده می‌کند؛ بلافاصله پس از اولین ورود گذرواژه را عوض کنید و پنل را با گذرواژهٔ پیش‌فرض در معرض اینترنت نگذارید. اگر ارائه‌دهندهٔ شما پورت عمومی دیگری را به `443` محلی نگاشت می‌کند، مقدار `HUZF_SSL_PUBLIC_PORT` را روی همان پورت عمومی بگذارید. مرورگرها به‌صورت پیش‌فرض به گواهی خودامضا اعتماد نمی‌کنند؛ آن را در دستگاه‌های کلاینت صریحاً مورد اعتماد قرار دهید.

### Docker + Baota

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-docker-baota.sh)
```

نصب‌کننده در پوشهٔ جاری `huzf-baota/` را می‌سازد، Compose را اجرا می‌کند و قطعهٔ reverse proxy برای Nginx در Baota را نمایش می‌دهد. پنل (`2053/tcp`) و سرویس اشتراک (`2096/tcp`) به‌صورت پیش‌فرض فقط روی loopback میزبان در دسترس‌اند؛ داده‌ها در `db/`، `cert/` و `acme/` باقی می‌مانند. فقط پورت‌های ورودی پروکسی موردنیاز کلاینت‌ها را منتشر کنید.

## نمای کلی معماری

```text
مرورگر / REST API
        │
        ▼
    پنل Huzf ───────── SQLite / PostgreSQL
        │
        ├── Xray-core (فرایند مستقل)
        ├── MTProto / mtg-multi (runtime مستقل)
        └── مدیریت چندنودی (mTLS)
```

پنل وظیفهٔ کنترل و عملیات را بر عهده دارد و runtimeهای پروکسی چرخهٔ عمر خود را دارند. مصرف منابع به پروتکل‌های فعال، تعداد اتصال‌ها و مقیاس نودها بستگی دارد؛ برای پنل و فرایندهای پروکسی حافظهٔ کافی در نظر بگیرید.

## مبانی امنیت

- پس از ورود اول، اطلاعات ورود ساخته‌شده توسط نصب‌کننده را عوض کنید. اطلاعات ورود، کلید خصوصی، API token یا لینک اشتراک را عمومی نکنید.
- پیش از دسترسی اینترنتی به پنل، HTTPS یا reverse proxy مورد اعتماد را پیکربندی کنید.
- در Docker اتصال پنل و اشتراک را روی loopback نگه دارید. فقط IP تکی gateway واقعی Docker را به‌عنوان CIDR مورد اعتماد ثبت کنید؛ کل subnet کانتینر را مورد اعتماد ندانید.
- فقط پورت‌های TCP/UDP ورودی موردنیاز کلاینت‌ها را باز کنید و قواعد firewall متناسب قرار دهید.
- گواهی خودامضا ارتباط را رمزنگاری می‌کند، اما برای حذف هشدار مرورگر باید در کلاینت‌ها صریحاً مورد اعتماد باشد.

## مستندات و پشتیبانی

| موضوع | منابع |
| --- | --- |
| نصب و ورود نخست | [راهنمای نصب](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/guide/installation/) · [ورود نخست](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/guide/first-login/) |
| پروتکل و اشتراک | [پیکربندی اینباند](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/config/inbounds/) · [اشتراک‌ها](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/config/subscription/) |
| reverse proxy و نودها | [Reverse proxy](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/operations/reverse-proxy/) · [چندنودی](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/operations/multi-node/) |
| مرجع و عیب‌یابی | [متغیرهای محیطی](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/reference/env-vars/) · [API](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/reference/api/) · [پرسش‌های رایج](https://mr-huzhifei.github.io/Huzfvpn-new/fa/docs/help/faq/) |

ابزارهای پیکربندی داخل مرورگر به‌صورت محلی اجرا می‌شوند. نمونه‌های استقرار ابری بدون تعامل در [`deploy/cloud-init/`](deploy/cloud-init/) قرار دارند؛ نصب‌کنندهٔ عمومی بدون TTY یا با تنظیم `XUI_NONINTERACTIVE=1` غیرتعاملی اجرا می‌شود.

## مشارکت

- [راهنمای مشارکت](CONTRIBUTING.md)
- [سیاست امنیتی](SECURITY.md)
- [نسخه‌ها](https://github.com/Mr-huzhifei/Huzfvpn-new/releases)
- [گزارش مشکل و پیشنهاد](https://github.com/Mr-huzhifei/Huzfvpn-new/issues)

## مجوز

Huzf تحت [GNU GPL-3.0](LICENSE) منتشر می‌شود. اجزا و داده‌های شخص ثالث ممکن است مجوزهای جداگانه داشته باشند؛ اعلان‌های همراه را ببینید.
