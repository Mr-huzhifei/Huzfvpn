[English](README.md) | [فارسی](README.fa_IR.md) | [العربية](README.ar_EG.md) | [中文](README.zh_CN.md) | [Español](README.es_ES.md) | [Русский](README.ru_RU.md) | [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="200">
</p>

<h1 align="center">Huzf</h1>

<p align="center">
  Kendi sunucunuzda barındırabileceğiniz çok protokollü ağ hizmetleri yönetim paneli
</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?label=Release" alt="Son sürüm"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg?label=Build" alt="Derleme durumu"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg?label=Downloads" alt="İndirme sayısı"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/License-GPL--3.0-blue.svg" alt="GPL-3.0 lisansı"></a>
</p>

<p align="center">
  <a href="https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/">Belgeler ve kurulum</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases">Sürümler</a> ·
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/issues">Sorunlar</a> ·
  <a href="SECURITY.md">Güvenlik</a>
</p>

---

**Huzf**, Xray-core sunucularını yönetmek için kendi sunucunuzda çalıştırabileceğiniz açık kaynaklı bir web panelidir. Tek bir sunucudan çok düğümlü kurulumlara kadar çeşitli proxy ve VPN hizmetlerini yapılandırmanıza ve izlemenize yardımcı olur.

## Temel özellikler

- VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2 ve MTProto dahil çok sayıda protokol.
- İstemci başına trafik kotası, süre sonu, IP ve cihaz sınırları.
- Paylaşım bağlantıları, QR kodları ve abonelikler.
- Çok düğümlü yönetim, trafik istatistikleri, çıkış ve yönlendirme kuralları.
- REST API, Telegram ve Discord botları; varsayılan SQLite veya isteğe bağlı PostgreSQL depolaması.

## Hızlı başlangıç

Desteklenen bir Linux sunucusunda genel amaçlı yükleyiciyi çalıştırın:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

Yükleyici rastgele oturum açma bilgileri oluşturur ve panel adresini gösterir. Yönetim menüsünü açmak için kurulumdan sonra `huzf` komutunu kullanın. Belirli bir sürümü yüklemek için komuta sürüm etiketini (ör. `v2.0.0`) veya sürekli güncellenen geliştirme sürümü için `dev-latest` değerini ekleyebilirsiniz. Etkileşimsiz genel kurulumda `XUI_NONINTERACTIVE=1` kullanın veya TTY olmadan çalıştırın.

### Bağımsız dağıtım yükleyicileri

Debian ve Alpine yükleyicileri root yetkisi ve temiz bir kurulum gerektirir. Paneli yerel TCP `443` üzerinde HTTPS ile çalıştırır, sunucunun IP adresini SAN olarak içeren kendinden imzalı bir sertifika oluşturur ve kullanıcıdan internetteki yüksek portun yerel `443` portuna yönlendirildiğini belirtmesini ister. Tarayıcılar bu sertifikaya varsayılan olarak güvenmez ve uyarı gösterir. Etkileşimsiz çalıştırmada `HUZF_SSL_PUBLIC_PORT` değerini belirtmek zorunludur.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
```

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
```

Docker + Baota yükleyicisini, `huzf-baota/` veri klasörünün oluşturulmasını istediğiniz dizinden çalıştırın. Bu betik yalnızca Docker Compose dağıtımını başlatır; Baota yapılandırmasını değiştirmez. Panel `2053` ve abonelik `2096` portları ana makinenin loopback adresine bağlanır. Veritabanı, sertifikalar ve ACME verileri sırasıyla `db/`, `cert/` ve `acme/` dizinlerinde kalıcıdır. Betiğin yazdırdığı Nginx `location` bloklarını Baota'ya kendiniz yapıştırın. İstemcilerin kullanacağı proxy giriş portlarını ayrıca yayımlayın. Güvenilir proxy ayarına yalnızca gerçek Docker gateway adresini tek IP CIDR olarak ekleyin; tüm alt ağı güvenilir saymayın.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## Önemli güvenlik notları

- Paneli internete açmadan önce güçlü oturum açma bilgileri kullanın ve HTTPS ya da doğru yapılandırılmış, güvenilir bir ters proxy sağlayın.
- Kendinden imzalı sertifika bağlantıyı şifreler ancak tarayıcı tarafından varsayılan olarak güvenilir değildir. Uyarıyı yok saymak yerine sertifikayı kullandığınız cihazda doğrulayın ve güvenin.
- Ters proxy kullanırken yalnızca gerçek proxy/gateway IP adreslerini güvenilir olarak tanımlayın. Proxy giriş portlarını ve güvenlik duvarı kurallarını ayrıca gözden geçirin.
- Yükleyicileri çalıştırmadan önce inceleyin; sürümleri ve yedekleri düzenli olarak kontrol edin.

## Belgeler ve proje bağlantıları

Türkçe belge sitesi bulunmadığından kurulum ve kullanım kılavuzları için [İngilizce kurulum belgelerine](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/) bakın.

- [GPL-3.0 lisansı](LICENSE) · [Lisans metni](https://www.gnu.org/licenses/gpl-3.0.en.html)
- [Katkıda bulunma kılavuzu](CONTRIBUTING.md)
- [Güvenlik politikası ve güvenlik açığı bildirimi](SECURITY.md)
