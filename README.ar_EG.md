<div align="center" dir="rtl">

<img src="./frontend/src/assets/login-logo.png" alt="شعار Huzf" width="120">

<h1 align="center">Huzf</h1>
<h3 align="center">لوحة تحكم ذاتية الاستضافة لخدمات البروكسي</h3>

<p align="center"><strong>لوحة واحدة لإدارة الاتصالات الواردة والعملاء والاشتراكات والعُقد المتعددة.</strong><br>شغّلها على بنيتك الخاصة؛ يتولى Huzf إعداد Xray-core وإدارته كبيئة تشغيل مستقلة.</p>

<p>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn-new?style=for-the-badge&logo=github&logoColor=white" alt="أحدث إصدار مستقر"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white&label=CI" alt="حالة CI"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white&label=Docker" alt="بناء Docker"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white" alt="ترخيص GPL-3.0"></a>
</p>

[中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[البدء السريع](#البدء-السريع) · [القدرات](#القدرات-الأساسية) · [المعمارية](#لمحة-عن-المعمارية) · [التوثيق](#التوثيق-والدعم) · [المساهمة](#المساهمة)

</div>

<p align="center">
  <img src="./media/huzf-dashboard-overview.png" alt="نظرة عامة على حالة نظام Huzf" width="100%">
</p>

## لوحة التحكم في لمحة

يجمع Huzf إعداد البروكسي وإدارة دورة حياة العملاء ومراقبة الحركة وإدارة الاشتراكات في لوحة ويب ذاتية الاستضافة. ابدأ بخادم واحد، ثم أدر عدة عُقد من لوحة مركزية. تعمل لوحة التحكم وبيئات البروكسي بدورتي حياة منفصلتين لتسهيل التشغيل والترقيات.

## القدرات الأساسية

| المجال | القدرات |
| --- | --- |
| **البروتوكولات** | VLESS وVMess وTrojan وShadowsocks وWireGuard وAmneziaWG وTUIC وHysteria2 وMTProto وغيرها |
| **النقل والتوجيه** | TLS وREALITY وWebSocket وgRPC وXHTTP والاتصالات الصادرة وقواعد التوجيه وموازنة الحمل |
| **إدارة العملاء** | الحركة والحصص والانتهاء وقيود IP/الأجهزة والاشتراكات وروابط المشاركة ورموز QR |
| **تعدد الخوادم** | مزامنة العُقد وإدارتها مركزيًا |
| **الأتمتة** | REST API وتحديثات WebSocket الفورية وتكامل Telegram وDiscord |
| **التخزين** | SQLite افتراضيًا مع دعم PostgreSQL |

<details>
<summary><strong>استكشف واجهة الاستخدام</strong></summary>

### إدارة الاتصالات الواردة

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png">
  <img src="./media/02-inbounds-light.png" alt="إدارة الاتصالات الواردة في Huzf" width="100%">
</picture>

### إدارة العملاء

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png">
  <img src="./media/03-client-light.png" alt="إدارة العملاء في Huzf" width="100%">
</picture>

### إدارة العُقد المتعددة

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png">
  <img src="./media/05-nodes-light.png" alt="إدارة عُقد Huzf" width="100%">
</picture>

### توثيق API

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png">
  <img src="./media/08-api-docs-light.png" alt="توثيق API في Huzf" width="100%">
</picture>

</details>

## البدء السريع

اختر طريقة النشر المناسبة لبيئتك. شغّل برامج التثبيت بصلاحية `root` على توزيعة Linux مدعومة.

### برنامج تثبيت Linux العام

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

لتثبيت إصدار محدد، أضف وسم الإصدار إلى الأمر، مثل `v2.0.0`. استخدم `dev-latest` لإصدار التطوير المتجدد. ينشئ المثبّت بيانات دخول أولية؛ احصل عليها من مخرجات التثبيت أو ملف النتائج المحمي، ثم غيّر كلمة المرور بعد أول تسجيل دخول.

### HTTPS أصلي: Debian / Ubuntu / Alpine

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-native.sh)
```

يضبط المثبّت HTTPS على منفذ TCP المحلي `443` وينشئ شهادة ذاتية التوقيع تتضمن IP SAN. يستخدم هذا المثبّت الأصلي بيانات الدخول الثابتة `huzf` / `huzf`؛ غيّر كلمة المرور فور تسجيل الدخول الأول ولا تعرّض اللوحة للإنترنت بكلمة المرور الافتراضية. إذا كان مزوّد الخدمة يوجّه منفذًا عامًا مختلفًا إلى `443` المحلي، فاضبط `HUZF_SSL_PUBLIC_PORT` على ذلك المنفذ العام. لا تثق المتصفحات بالشهادات الذاتية افتراضيًا؛ أضف الثقة صراحةً على أجهزة العملاء.

### Docker + Baota

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-docker-baota.sh)
```

شغّل المثبّت من المجلد الذي تريد إنشاء `huzf-baota/` فيه. يبدأ مكدس Compose ويطبع إعداد reverse proxy لـ Nginx في Baota. يرتبط كل من اللوحة (`2053/tcp`) وخدمة الاشتراكات (`2096/tcp`) افتراضيًا بواجهة loopback للمضيف؛ وتبقى البيانات في `db/` و`cert/` و`acme/`. انشر فقط منافذ الاتصالات الواردة التي يحتاج إليها العملاء.

## لمحة عن المعمارية

```text
المتصفح / REST API
        │
        ▼
    لوحة Huzf ───────── SQLite / PostgreSQL
        │
        ├── Xray-core (عملية مستقلة)
        ├── MTProto / mtg-multi (بيئة تشغيل مستقلة)
        └── إدارة العُقد (mTLS)
```

تتولى اللوحة التحكم والتشغيل، بينما تعمل بيئات البروكسي بدورات حياة مستقلة. يعتمد استهلاك الموارد على البروتوكولات المفعّلة وعدد الاتصالات وحجم العُقد؛ وفّر ذاكرة كافية للوحة وعمليات البروكسي.

## أساسيات الأمان

- غيّر بيانات الدخول التي أنشأها المثبّت بعد أول تسجيل دخول. لا تنشر بيانات الدخول أو المفاتيح الخاصة أو API tokens أو روابط الاشتراك.
- اضبط HTTPS أو reverse proxy موثوقًا قبل إتاحة اللوحة عبر الإنترنت.
- أبقِ اللوحة والاشتراكات مرتبطتين بـ loopback في Docker. لا تثق إلا بعنوان IP منفرد للبوابة الفعلية لـ Docker، ولا تثق بالشبكة الفرعية كاملة.
- افتح فقط منافذ TCP/UDP الواردة التي يحتاج إليها العملاء واضبط قواعد الجدار الناري المناسبة.
- تشفّر الشهادة الذاتية الاتصال، لكن يجب أن يثق بها العميل صراحةً لإزالة تحذيرات المتصفح.

## التوثيق والدعم

| الموضوع | الموارد |
| --- | --- |
| التثبيت وتسجيل الدخول الأول | [دليل التثبيت](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/installation/) · [تسجيل الدخول الأول](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/first-login/) |
| البروتوكولات والاشتراكات | [إعداد الاتصالات الواردة](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/config/inbounds/) · [الاشتراكات](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/config/subscription/) |
| reverse proxy والعُقد | [Reverse proxy](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/operations/reverse-proxy/) · [تعدد العُقد](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/operations/multi-node/) |
| المرجع واستكشاف الأخطاء | [متغيرات البيئة](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/env-vars/) · [API](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/api/) · [الأسئلة الشائعة](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/help/faq/) |

تعمل أدوات الإعداد داخل المتصفح محليًا. أمثلة النشر السحابي دون تدخل موجودة في [`deploy/cloud-init/`](deploy/cloud-init/)؛ ويعمل المثبّت العام دون تفاعل عند غياب TTY أو ضبط `XUI_NONINTERACTIVE=1`.

## المساهمة

- [دليل المساهمة](CONTRIBUTING.md)
- [سياسة الأمان](SECURITY.md)
- [الإصدارات](https://github.com/Mr-huzhifei/Huzfvpn-new/releases)
- [المشكلات والملاحظات](https://github.com/Mr-huzhifei/Huzfvpn-new/issues)

## الترخيص

يصدر Huzf بموجب [GNU GPL-3.0](LICENSE). قد تخضع مكونات وبيانات الجهات الخارجية لتراخيص منفصلة؛ راجع الإشعارات المرفقة.
