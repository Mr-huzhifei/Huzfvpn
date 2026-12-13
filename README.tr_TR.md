[English](README.md) | [فارسی](README.fa_IR.md) | [العربية](README.ar_EG.md) | [中文](README.zh_CN.md) | [Español](README.es_ES.md) | [Русский](README.ru_RU.md) | [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="180">
</p>

<h1 align="center">Huzf</h1>

<p align="center">Xray-core hizmetlerini yönetmek için kendi sunucunuzda barındırabileceğiniz Huzf paneli.</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=flat-square" alt="Son sürüm"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg?style=flat-square" alt="Derleme durumu"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg?style=flat-square" alt="İndirmeler"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/lisans-GPL--3.0-blue.svg?style=flat-square" alt="GPL-3.0 lisansı"></a>
</p>

<p align="center">
  <a href="https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/">Belgeler</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases">Sürümler</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/issues">Sorunlar</a>
</p>

## ✨ Özellikler

- VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2 ve MTProto yapılandırma ve yönetimi.
- İstemci kotaları, süre sonu, paylaşım bağlantıları ve abonelikler.
- Çok sunuculu yönetim, trafik izleme, yönlendirme ve çıkış kuralları.
- SQLite veya PostgreSQL; REST API ve Telegram/Discord entegrasyonları.

## 🚀 Kurulum

Genel Linux yükleyicisi:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

Etkileşimsiz çalıştırmak için `XUI_NONINTERACTIVE=1` kullanın veya komutu TTY bulunmayan bir ortamda çalıştırın.

**Debian / Alpine:** Yalnızca root olarak ve yeni kurulumlarda kullanın. Birleşik yükleyici Debian veya Alpine'ı otomatik algılar, `Asia/Shanghai` saat dilimini ayarlar ve root shell istemini düzenler. Panel, IP SAN içeren kendinden imzalı sertifikayla yerel HTTPS TCP `443` portunda çalışır. İnternete açık yüksek portu yerel `443` portuna yönlendirin. Tarayıcılar bu sertifikaya varsayılan olarak güvenmez ve sertifika uyarısı gösterebilir. TTY olmadan veya etkileşimsiz çalıştırırken `HUZF_SSL_PUBLIC_PORT` değerini belirtin.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

**Docker + Baota:** yükleyici yalnızca Compose hizmetini başlatır. Panel `2053` ve abonelik `2096` portları yalnızca loopback'e bağlanır; `db/`, `cert/` ve `acme/` kalıcı dizinlerdir. Çıktıdaki `location` bloklarını Baota'ya elle ekleyin; betik Baota'yı düzenlemez ve sertifika almaz. İstemcilerin kullandığı proxy inbound portlarını ayrıca yayımlayın. Güvenilir proxy olarak yalnızca Docker gateway'in tek IP adresini tanımlayın.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## 🔒 Güvenlik

Paneli internete açmadan önce güçlü bir parola ve HTTPS ya da doğru yapılandırılmış güvenilir ters proxy kullanın. Kendinden imzalı sertifika varsayılan olarak güvenilir değildir. Güvenilir proxy listesine yalnızca gerçek proxy/gateway IP'sini ekleyin; kimlik bilgilerini, anahtarları veya tokenları herkese açık sorunlarda paylaşmayın.

## 📚 Belgeler ve proje

Türkçe belge sitesi yoktur; [İngilizce kurulum belgelerine](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/) göz atın.

- [Lisans](LICENSE) · Proje GNU GPL-3.0 altında lisanslanmıştır; üçüncü taraf bileşenler ve veriler ek lisanslara tabi olabilir.
- [Katkıda bulunma](CONTRIBUTING.md)
- [Güvenlik politikası ve bildirim](SECURITY.md)
