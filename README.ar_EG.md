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
  <a href="https://mr-huzhifei.github.io/Huzfvpn/"><img src="https://img.shields.io/badge/docs-Huzf-22d3ee" alt="وثائق Huzf"></a>
</p>

**Huzf** لوحة ويب لإدارة خوادم [Xray-core](https://github.com/XTLS/Xray-core)، تجمع إدارة اتصالات الوكيل وVPN والعملاء والاشتراكات والتوجيه في واجهة متعددة اللغات، من خادم واحد إلى عدة عقد.

## الميزات

- اتصالات واردة متعددة البروتوكولات، تشمل VLESS وVMess وTrojan وShadowsocks وWireGuard وAmneziaWG وTUIC وHysteria2 وMTProto.
- وسائل نقل وأمان تشمل TCP وWebSocket وgRPC وXHTTP وTLS وREALITY.
- إدارة العملاء والحصص وتواريخ الانتهاء وحدود IP وإحصائيات حركة المرور.
- إدارة متعددة العقد، واتصالات صادرة وقواعد توجيه وموازنات تحميل.
- خادم اشتراكات مدمج، وروابط مشاركة وQR، وواجهة REST API.

## البدء السريع

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

يُنشئ المثبّت بيانات دخول عشوائية. بعد التثبيت شغّل `huzf` لفتح قائمة الإدارة.

### مثبّتات النشر المستقلة

للتثبيت الأصلي الجديد على Debian أو Alpine، شغّل المثبّت المناسب بصلاحية root. يستمع Huzf على TCP HTTPS المحلي `443`، وينشئ شهادة ذاتية التوقيع تتضمن عنوان IP في SAN. سيطلب المثبّت إدخال منفذ HTTPS عام مرتفع لتحويله إلى TCP `443` المحلي. المتصفحات لا تثق بالشهادة الذاتية افتراضيًا. هذه المثبّتات مخصصة للتثبيت الجديد فقط.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
```

عند تشغيل أحد مثبّتَي النظام الأصلي دون طرفية، عيّن `HUZF_SSL_PUBLIC_PORT` إلى المنفذ العام المرتفع المُحوّل إلى المنفذ المحلي `443`.

لنشر Docker مع Baota، شغّل النص البرمجي من المجلد الذي تريد إنشاء مجلد `huzf-baota/` فيه. ينشئ النص نشر Compose ويشغّله فقط؛ ويربط واجهة اللوحة `2053` والاشتراكات `2096` بعنوان loopback للمضيف، مع حفظ قاعدة البيانات والشهادات وحالة ACME في مجلدات دائمة. يطبع إعدادات `location` لتلصقها بنفسك في Baota؛ ولا يعدّل ملفات Baota. انشر منافذ اتصالات الوكيل الواردة بشكل منفصل عند الحاجة.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## الأمان والنشر

- يعمل `install.sh` دون تفاعل عند ضبط `XUI_NONINTERACTIVE=1` أو عند تشغيله بإدخال قياسي غير متصل بطرفية. أما مثبّتات النظام الأصلي أعلاه فتحتاج `HUZF_SSL_PUBLIC_PORT` عند تشغيلها دون تفاعل.
- قيّد الوصول إلى لوحة الإدارة ومنافذ الوكيل بجدار ناري، واستخدم بيانات اعتماد قوية.
- عند استخدام وكيل عكسي، لا تثق إلا بعنوان IP واحد فعلي لبوابة Docker؛ لا تضف الشبكة الفرعية بأكملها إلى قائمة الوكلاء الموثوقين.

## الوثائق والروابط

- [وثائق Huzf — دليل التثبيت](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/) (بالإنجليزية)
- [الترخيص GPL-3.0](LICENSE) · [GNU GPL-3.0](https://www.gnu.org/licenses/gpl-3.0.en.html)
- [المساهمة](CONTRIBUTING.md)
- [سياسة الأمان والإبلاغ عن الثغرات](SECURITY.md)
