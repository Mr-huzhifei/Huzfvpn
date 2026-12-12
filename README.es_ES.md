[English](/README.md) | [فارسی](/README.fa_IR.md) | [العربية](/README.ar_EG.md) | [中文](/README.zh_CN.md) | [Español](/README.es_ES.md) | [Русский](/README.ru_RU.md) | [Türkçe](/README.tr_TR.md)

<p align="center">
  <img alt="Huzf" src="./frontend/src/assets/login-logo.png">
</p>

<p align="center">
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn" alt="Release"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/actions"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn/release.yml.svg" alt="Build"></a>
  <a href="https://img.shields.io/github/go-mod/go-version/mr-huzhifei/huzfvpn.svg"><img src="https://img.shields.io/github/go-mod/go-version/mr-huzhifei/huzfvpn.svg" alt="Go version"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn/releases/latest"><img src="https://img.shields.io/github/downloads/mr-huzhifei/huzfvpn/total.svg" alt="Downloads"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0.en.html"><img src="https://img.shields.io/badge/license-GPL%20V3-blue.svg?longCache=true" alt="License: GPL-3.0"></a>
</p>

**Huzf** es un panel web de código abierto para administrar servidores proxy y VPN basados en [Xray-core](https://github.com/XTLS/Xray-core). Como producto Huzf, reúne en una sola interfaz la configuración, las cuentas de cliente y la operación de tus servidores.

## Funciones principales

- Entradas VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2 y MTProto, entre otras.
- Transportes modernos y TLS, REALITY y opciones relacionadas.
- Gestión de clientes, cuotas, caducidad, límites de IP y enlaces de suscripción.
- Estadísticas de tráfico, enrutamiento, salidas y administración multinodo.
- Interfaz multilingüe, API, bots y almacenamiento SQLite o PostgreSQL.

## Inicio rápido

Instalación general en Linux:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install.sh)
```

El instalador admite modo no interactivo con `XUI_NONINTERACTIVE=1` o cuando la entrada estándar no tiene TTY. Genera credenciales aleatorias; consulta las instrucciones de instalación para recuperarlas y proteger el acceso.

## Instaladores de despliegue

Cada comando es una opción independiente.

### Debian: HTTPS nativo

Solo para una instalación nueva en Debian y ejecutado como `root`. El panel escucha por TCP HTTPS en el puerto local `443`; el script crea un certificado autofirmado con IP SAN y pregunta qué puerto público alto se reenviará al `443` local. Los navegadores no confiarán en ese certificado de forma predeterminada. En modo no interactivo, define explícitamente `HUZF_SSL_PUBLIC_PORT`.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-debian.sh)
```

### Alpine: HTTPS nativo

Solo para una instalación nueva en Alpine y ejecutado como `root`. Usa TCP HTTPS local `443`, un certificado autofirmado con IP SAN y pregunta el puerto público alto que debe reenviarse al `443` local. Los navegadores no confían en el certificado de forma predeterminada. En modo no interactivo, define explícitamente `HUZF_SSL_PUBLIC_PORT`.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-alpine.sh)
```

### Docker con Baota

Ejecuta el comando desde el directorio donde quieras guardar `huzf-baota/`. El script solo inicia el despliegue de Compose: el panel `2053` y las suscripciones `2096` quedan enlazados a loopback. La base de datos, los certificados y el estado ACME se guardan de forma persistente. El script imprime bloques `location` de Nginx para que los añadas manualmente en Baota; no modifica sus archivos. Publica por separado los puertos TCP/UDP de las entradas que necesiten acceso desde clientes.

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn/main/install-docker-baota.sh)
```

## Despliegue seguro

- Cambia las credenciales iniciales y protege el panel mediante HTTPS y controles de acceso.
- En el despliegue nativo, reenvía el puerto HTTPS público alto elegido al TCP `443` local. El certificado autofirmado con IP SAN requiere confianza explícita en el cliente.
- En Docker con Baota, conserva los enlaces de panel y suscripciones en loopback. Configura el proxy de confianza solo con la dirección IP individual real del gateway Docker; no confíes en toda la subred.
- Expón únicamente los puertos TCP/UDP de entrada que vayas a usar y configura también el firewall.

## Documentación y comunidad

- [Documentación de instalación (en inglés)](https://mr-huzhifei.github.io/Huzfvpn/en/docs/guide/installation/)
- [Licencia GPL-3.0](https://www.gnu.org/licenses/gpl-3.0.en.html) · [LICENSE](LICENSE)
- [Contribuir](CONTRIBUTING.md)
- [Política de seguridad](SECURITY.md)
