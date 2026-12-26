<div align="center">

<img src="./frontend/src/assets/login-logo.png" alt="Huzf logosu" width="120">

<h1 align="center">Huzf</h1>
<h3 align="center">Kendi sunucunuzda barındırabileceğiniz proxy kontrol paneli</h3>

<p align="center"><strong>Gelen bağlantıları, istemcileri, abonelikleri ve çok sunuculu düğümleri tek panelden yönetin.</strong><br>Kendi altyapınızda çalıştırın; Huzf, Xray-core'u ayrı bir runtime olarak yapılandırıp yönetir.</p>

<p>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn-new?style=for-the-badge&logo=github&logoColor=white" alt="En son kararlı sürüm"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white&label=CI" alt="CI durumu"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white&label=Docker" alt="Docker derlemesi"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white" alt="GPL-3.0 lisansı"></a>
</p>

[中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[Hızlı başlangıç](#hızlı-başlangıç) · [Özellikler](#temel-özellikler) · [Mimari](#mimariye-genel-bakış) · [Belgeler](#belgeler-ve-destek) · [Katkı](#katkıda-bulunma)

</div>

<p align="center">
  <img src="./media/huzf-dashboard-overview.png" alt="Huzf sistem durumu genel görünümü" width="100%">
</p>

## Kontrol paneline genel bakış

Huzf; proxy yapılandırmasını, istemci yaşam döngüsünü, trafik görünürlüğünü ve abonelik yönetimini kendi sunucunuzda barındırabileceğiniz bir web panelinde bir araya getirir. Tek sunucuyla başlayıp birden fazla düğümü merkezi panelden yönetebilirsiniz. Kontrol paneli ve proxy runtime'ları ayrı yaşam döngülerine sahip olduğundan işletim ve güncellemeler daha kolay yönetilir.

## Temel özellikler

| Alan | Özellikler |
| --- | --- |
| **Protokoller** | VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto ve daha fazlası |
| **Aktarımlar ve yönlendirme** | TLS, REALITY, WebSocket, gRPC, XHTTP, çıkışlar, yönlendirme kuralları ve yük dengeleme |
| **İstemci yönetimi** | Trafik ve kotalar, süre sonu, IP/cihaz kısıtlamaları, abonelikler, paylaşım bağlantıları ve QR kodları |
| **Çoklu sunucu** | Düğümlerin merkezi eşitlemesi ve yönetimi |
| **Otomasyon** | REST API, gerçek zamanlı WebSocket güncellemeleri, Telegram ve Discord entegrasyonları |
| **Depolama** | Varsayılan olarak SQLite; PostgreSQL desteği de vardır |

<details>
<summary><strong>Arayüzü keşfedin</strong></summary>

### Gelen bağlantı yönetimi

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png">
  <img src="./media/02-inbounds-light.png" alt="Huzf gelen bağlantı yönetimi" width="100%">
</picture>

### İstemci yönetimi

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png">
  <img src="./media/03-client-light.png" alt="Huzf istemci yönetimi" width="100%">
</picture>

### Çoklu düğüm yönetimi

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png">
  <img src="./media/05-nodes-light.png" alt="Huzf düğüm yönetimi" width="100%">
</picture>

### API belgeleri

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png">
  <img src="./media/08-api-docs-light.png" alt="Huzf API belgeleri" width="100%">
</picture>

</details>

## Hızlı başlangıç

Ortamınıza uygun dağıtım yöntemini seçin. Kurulum betiklerini desteklenen bir Linux dağıtımında `root` olarak çalıştırın.

### Genel Linux kurulum aracı

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

Belirli bir sürümü kurmak için komuta sürüm etiketini ekleyin; örneğin `v2.0.0`. Sürekli güncellenen geliştirme sürümü için `dev-latest` kullanın. Kurulum aracı ilk giriş bilgilerini oluşturur; bunları kurulum çıktısından veya korumalı sonuç dosyasından alın ve ilk girişten sonra parolayı değiştirin.

### Yerel HTTPS: Debian / Ubuntu / Alpine

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-native.sh)
```

Kurulum aracı yerel TCP `443` portunda HTTPS yapılandırır ve IP SAN içeren kendinden imzalı bir sertifika oluşturur. Bu yerel kurulum aracı sabit `huzf` / `huzf` giriş bilgilerini kullanır; ilk girişten hemen sonra parolayı değiştirin ve varsayılan parolayla paneli internete açmayın. Sağlayıcınız başka bir genel portu yerel `443` portuna yönlendiriyorsa `HUZF_SSL_PUBLIC_PORT` değerini bu genel porta ayarlayın. Tarayıcılar kendinden imzalı sertifikalara varsayılan olarak güvenmez; sertifikayı istemci cihazlarda açıkça güvenilir olarak işaretleyin.

### Docker + Baota

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-docker-baota.sh)
```

`huzf-baota/` dizininin oluşturulmasını istediğiniz klasörden çalıştırın. Kurulum aracı Compose yığınını başlatır ve Baota Nginx için ters proxy yapılandırmasını gösterir. Panel (`2053/tcp`) ve abonelik hizmeti (`2096/tcp`) varsayılan olarak yalnızca ana makinenin loopback arayüzüne bağlanır; veriler `db/`, `cert/` ve `acme/` dizinlerinde saklanır. Yalnızca istemcilerinizin ihtiyaç duyduğu proxy giriş portlarını yayımlayın.

## Mimariye genel bakış

```text
Tarayıcı / REST API
        │
        ▼
    Huzf paneli ───────── SQLite / PostgreSQL
        │
        ├── Xray-core (ayrı süreç)
        ├── MTProto / mtg-multi (ayrı runtime)
        └── Düğüm yönetimi (mTLS)
```

Panel kontrol ve işletimden sorumludur; proxy runtime'ları kendi yaşam döngülerini izler. Kaynak kullanımı etkin protokollere, bağlantı sayısına ve düğüm ölçeğine bağlıdır; panel ve proxy süreçleri için yeterli bellek ayırın.

## Güvenlik temeli

- İlk girişten sonra kurulum aracının oluşturduğu parolayı değiştirin. Kimlik bilgilerini, özel anahtarları, API token'larını veya abonelik URL'lerini herkese açık paylaşmayın.
- Paneli internete açmadan önce HTTPS veya güvenilir bir ters proxy yapılandırın.
- Docker'da panel ve abonelik hizmetlerinin loopback bağlantısını koruyun. Yalnızca gerçek Docker ağ geçidinin tekil IP CIDR değerine güvenin; tüm container alt ağına güvenmeyin.
- İstemcilerin ihtiyaç duyduğu TCP/UDP giriş portlarını açın ve uygun güvenlik duvarı kurallarını yapılandırın.
- Kendinden imzalı sertifika bağlantıyı şifreler; tarayıcı uyarılarını kaldırmak için istemcilerin sertifikaya açıkça güvenmesi gerekir.

## Belgeler ve destek

| Konu | Kaynaklar |
| --- | --- |
| Kurulum ve ilk giriş | [Kurulum rehberi](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/installation/) · [İlk giriş](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/first-login/) |
| Protokoller ve abonelikler | [Gelen bağlantı yapılandırması](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/config/inbounds/) · [Abonelikler](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/config/subscription/) |
| Ters proxy ve düğümler | [Ters proxy](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/operations/reverse-proxy/) · [Çoklu düğüm](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/operations/multi-node/) |
| Başvuru ve sorun giderme | [Ortam değişkenleri](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/env-vars/) · [API](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/api/) · [SSS](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/help/faq/) |

Tarayıcı içindeki yapılandırma araçları yerel çalışır. Etkileşimsiz bulut dağıtım örnekleri [`deploy/cloud-init/`](deploy/cloud-init/) dizinindedir. Genel kurulum aracı TTY yoksa veya `XUI_NONINTERACTIVE=1` ayarlanmışsa etkileşimsiz çalışır.

## Katkıda bulunma

- [Katkı rehberi](CONTRIBUTING.md)
- [Güvenlik politikası](SECURITY.md)
- [Sürümler](https://github.com/Mr-huzhifei/Huzfvpn-new/releases)
- [Sorunlar ve geri bildirim](https://github.com/Mr-huzhifei/Huzfvpn-new/issues)

## Lisans

Huzf [GNU GPL-3.0](LICENSE) kapsamında lisanslanmıştır. Üçüncü taraf bileşenler ve veriler ayrı lisanslara tabi olabilir; birlikte gelen bildirimleri inceleyin.
