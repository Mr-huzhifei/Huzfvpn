[English](README.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [中文](README.zh_CN.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png" width="200">
</p>

<h1 align="center">Huzf</h1>

<p align="center">Panel web de Huzf para administrar servicios Xray-core, clientes y servidores.</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn?style=flat-square" alt="Última versión"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg?style=flat-square" alt="Compilación"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases/latest"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg?style=flat-square" alt="Descargas"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg?style=flat-square" alt="Licencia GPL-3.0"></a>
</p>

Huzf es un panel de control web propio para configurar y operar servicios basados en [Xray-core](https://github.com/XTLS/Xray-core). El panel administra el servicio y sus clientes; Xray-core es un componente independiente.

## ✨ Funciones

- Gestiona entradas como VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2 y MTProto.
- Configura transportes y seguridad, incluidos TLS y REALITY.
- Administra clientes, cuotas, caducidad, límites de IP, tráfico, suscripciones y varios servidores.

## 🚀 Instalación rápida

Elige una opción. Ejecuta los instaladores en Linux como `root` cuando corresponda.

### Instalador general

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

Funciona sin interacción con `XUI_NONINTERACTIVE=1` o si la entrada estándar no tiene TTY.

### Instalación nativa nueva: Debian o Alpine

El instalador unificado detecta si el sistema es Debian o Alpine, selecciona los gestores de paquetes y servicios adecuados, configura la zona horaria `Asia/Shanghai` y el prompt de la shell de `root`. Ejecútalo como `root`; solo sirve para instalaciones nuevas. El panel usa HTTPS en el TCP local `443` con un certificado autofirmado cuyo SAN incluye la dirección IP. Mapea un puerto TCP público alto al TCP local `443`. Los navegadores no confían en el certificado de forma predeterminada; para ejecutarlo sin interacción, especifica `HUZF_SSL_PUBLIC_PORT`.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-native.sh)
```

### Docker con Baota

Ejecuta el comando en el directorio donde quieras crear `huzf-baota/`. Inicia únicamente Compose, con el panel `2053` y las suscripciones `2096` enlazados a loopback; persiste los datos en `db/`, `cert/` y `acme/`. Imprime bloques `location` para pegarlos manualmente en Baota: no modifica su configuración ni solicita certificados. Publica por separado los puertos TCP/UDP de cada entrada que necesite acceso de clientes.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## 🔒 Seguridad

Cambia las credenciales generadas y protege el panel con HTTPS y controles de acceso. Con el certificado autofirmado nativo, configura la confianza explícita en los clientes. En Docker, conserva los enlaces loopback y confía únicamente en la IP individual de la puerta de enlace real de Docker, nunca en toda la subred. Expón solo los puertos de entrada necesarios y protégelos con el firewall.

## 📚 Documentación y proyecto

La documentación no está traducida al español; consulta la [guía de instalación en inglés](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/).

- [Licencia GPL-3.0](LICENSE) · [Texto de GPL-3.0](https://www.gnu.org/licenses/gpl-3.0.en.html)
- [Contribuir](CONTRIBUTING.md)
- [Seguridad](SECURITY.md)
