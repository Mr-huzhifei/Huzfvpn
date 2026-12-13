[English](README.md) | [فارسی](README.fa_IR.md) | [العربية](README.ar_EG.md) | [中文](README.zh_CN.md) | [Español](README.es_ES.md) | [Русский](README.ru_RU.md) | [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="180">
</p>

<h1 align="center">Huzf</h1>

<p align="center" dir="rtl">لوحة تحكم ويب من Huzf لإدارة خدمات Xray-core والعملاء والاشتراكات والتوجيه، من خادم واحد إلى عدة عقد.</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=flat-square&logo=github&logoColor=white" alt="الإصدار"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml?style=flat-square&logo=githubactions&logoColor=white" alt="حالة البناء"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/pkgs/container/huzfvpn"><img src="https://img.shields.io/badge/container-GHCR-2496ED?style=flat-square&logo=docker&logoColor=white" alt="صورة Docker"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square&logo=gnu&logoColor=white" alt="GNU GPL-3.0"></a>
</p>

## ✨ المزايا

- إدارة اتصالات VLESS وVMess وTrojan وShadowsocks وWireGuard وAmneziaWG وTUIC وHysteria2 وMTProto.
- إعداد وسائل النقل والأمان مثل TCP وWebSocket وgRPC وXHTTP وTLS وREALITY.
- إدارة العملاء والحصص والانتهاء وحدود IP وحركة المرور، مع الاشتراكات وروابط المشاركة وQR.
- إدارة متعددة العقد، واتصالات صادرة، وتوجيه وموازنة تحميل وREST API.

## 🚀 التثبيت السريع

اختر طريقة واحدة. يتطلب المثبّت العام صلاحية root على خادم Linux مدعوم.

### المثبّت العام

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

ينشئ المثبّت بيانات دخول عشوائية. شغّل `huzf` بعد التثبيت لفتح قائمة الإدارة.

### تثبيت أصلي جديد على Debian أو Alpine

شغّل هذا المثبّت الموحد بصلاحية root لتثبيت جديد على Debian أو Alpine. يكتشف تلقائيًا ما إذا كان النظام Debian أو Alpine، ويضبط المنطقة الزمنية `Asia/Shanghai` وprompt لصدفة root. يستمع HTTPS على TCP المحلي `443`، وينشئ شهادة ذاتية التوقيع تتضمن IP في SAN. وجّه منفذ HTTPS عامًّا مرتفعًا إلى TCP المحلي `443`؛ لا تثق المتصفحات بالشهادة ذاتية التوقيع افتراضيًا. للتشغيل دون تفاعل، عيّن `HUZF_SSL_PUBLIC_PORT` إلى رقم المنفذ العام المرتفع المُحوّل.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

### Docker مع Baota

شغّل هذا الأمر من المجلد الذي تريد إنشاء `huzf-baota/` فيه. يبدأ فقط مكدس Compose المرتبط بـ loopback: لوحة التحكم `2053` والاشتراكات `2096`، مع حفظ `db/` و`cert/` و`acme/`. يطبع مقاطع `location` لتلصقها يدويًا في Baota؛ لا يغيّر ملفات Baota ولا يطلب شهادات. انشر منافذ TCP/UDP لاتصالات الوكيل الواردة بشكل منفصل عند الحاجة.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## 🛡️ الأمان

| الحالة | الإعداد الآمن |
| --- | --- |
| تثبيت Debian/Alpine دون تفاعل | عيّن `HUZF_SSL_PUBLIC_PORT` إلى المنفذ العام المرتفع المحوّل إلى TCP `443` المحلي. |
| المثبّت العام دون تفاعل | اضبط `XUI_NONINTERACTIVE=1` أو شغّله دون TTY. |
| وكيل عكسي أمام Docker | ثق بعنوان IP الفعلي لبوابة Docker فقط، كعنوان مفرد؛ لا تثق بالشبكة الفرعية كاملة. |
| الوصول إلى اللوحة والمنافذ | قيّده بجدار ناري واستخدم بيانات دخول قوية. |

## 📚 الوثائق

[دليل التثبيت (بالإنجليزية)](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/)

## 📄 الترخيص

هذا المستودع مرخّص بموجب [GNU GPL-3.0](LICENSE). قد تخضع المكونات والبيانات التابعة لجهات خارجية لتراخيص إضافية.

## 🤝 المساهمة

نرحب بالمساهمات؛ راجع [دليل المساهمة](CONTRIBUTING.md).

## 🔐 الأمان والإبلاغ

لإبلاغنا عن مشكلة أمنية، اتبع [سياسة الأمان](SECURITY.md).
