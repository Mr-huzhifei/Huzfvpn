<div align="center">

<img src="./frontend/src/assets/login-logo.png" alt="Logotipo de Huzf" width="120">

<h1 align="center">Huzf</h1>
<h3 align="center">Plano de control de proxy autohospedado</h3>

<p align="center"><strong>Un panel para gestionar entradas, clientes, suscripciones y nodos.</strong><br>Despliégalo en tu propia infraestructura; Huzf configura y opera Xray-core como un runtime independiente.</p>

<p>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/releases"><img src="https://img.shields.io/github/v/release/mr-huzhifei/huzfvpn-new?style=for-the-badge&logo=github&logoColor=white" alt="Última versión estable"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white&label=CI" alt="Estado de CI"></a>
  <a href="https://github.com/Mr-huzhifei/Huzfvpn-new/actions/workflows/docker.yml"><img src="https://img.shields.io/github/actions/workflow/status/mr-huzhifei/huzfvpn-new/docker.yml?branch=main&style=for-the-badge&logo=docker&logoColor=white&label=Docker" alt="Build de Docker"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2563EB?style=for-the-badge&logo=gnu&logoColor=white" alt="Licencia GPL-3.0"></a>
</p>

[中文](README.md) · [English](README.en.md) · [فارسی](README.fa_IR.md) · [العربية](README.ar_EG.md) · [Español](README.es_ES.md) · [Русский](README.ru_RU.md) · [Türkçe](README.tr_TR.md)

[Inicio rápido](#inicio-rápido) · [Funciones](#funciones-principales) · [Arquitectura](#arquitectura-de-un-vistazo) · [Documentación](#documentación-y-soporte) · [Contribuir](#contribuir)

</div>

<p align="center">
  <img src="./media/huzf-dashboard-overview.png" alt="Resumen del estado del sistema Huzf" width="100%">
</p>

## El plano de control, de un vistazo

Huzf reúne la configuración del proxy, el ciclo de vida de los clientes, la visibilidad del tráfico y la gestión de suscripciones en un panel web autohospedado. Empieza con un servidor y administra varios nodos desde un panel central. El plano de control y los runtimes del proxy tienen ciclos de vida independientes para facilitar las operaciones y las actualizaciones.

## Funciones principales

| Área | Capacidades |
| --- | --- |
| **Protocolos** | VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC, Hysteria2, MTProto y más |
| **Transportes y rutas** | TLS, REALITY, WebSocket, gRPC, XHTTP, salidas, reglas de enrutamiento y balanceo de carga |
| **Gestión de clientes** | Tráfico y cuotas, caducidad, límites de IP/dispositivos, suscripciones, enlaces y códigos QR |
| **Varios servidores** | Sincronización y administración centralizada de nodos |
| **Automatización** | REST API, actualizaciones en tiempo real por WebSocket e integración con Telegram y Discord |
| **Almacenamiento** | SQLite de forma predeterminada; también compatible con PostgreSQL |

<details>
<summary><strong>Explorar la interfaz</strong></summary>

### Gestión de entradas

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/02-inbounds-dark.png">
  <img src="./media/02-inbounds-light.png" alt="Gestión de entradas de Huzf" width="100%">
</picture>

### Gestión de clientes

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/03-client-dark.png">
  <img src="./media/03-client-light.png" alt="Gestión de clientes de Huzf" width="100%">
</picture>

### Gestión de varios nodos

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/05-nodes-dark.png">
  <img src="./media/05-nodes-light.png" alt="Gestión de nodos de Huzf" width="100%">
</picture>

### Documentación de la API

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/08-api-docs-dark.png">
  <img src="./media/08-api-docs-light.png" alt="Documentación de la API de Huzf" width="100%">
</picture>

</details>

## Inicio rápido

Elige el método de despliegue adecuado. Ejecuta los instaladores como `root` en una distribución Linux compatible.

### Instalador general para Linux

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh)
```

Para instalar una versión concreta, añade su etiqueta al comando, por ejemplo `v2.0.0`. Usa `dev-latest` para la versión de desarrollo continua. El instalador genera las credenciales iniciales; consúltalas en la salida o en el archivo de resultados protegido y cambia la contraseña tras el primer inicio de sesión.

### HTTPS nativo: Debian / Ubuntu / Alpine

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-native.sh)
```

El instalador configura HTTPS en el puerto TCP local `443` y crea un certificado autofirmado con IP SAN. Este instalador nativo usa las credenciales fijas `huzf` / `huzf`; cambia la contraseña inmediatamente después del primer acceso y no expongas el panel a Internet con la contraseña predeterminada. Si tu proveedor asigna otro puerto público al `443` local, configura `HUZF_SSL_PUBLIC_PORT` con ese puerto público. Los navegadores no confían en certificados autofirmados de forma predeterminada; confía explícitamente en el certificado desde los dispositivos cliente.

### Docker + Baota

```bash
bash <(curl -Ls https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install-docker-baota.sh)
```

Ejecuta el instalador desde el directorio donde quieras crear `huzf-baota/`. Inicia un stack Compose e imprime un fragmento de proxy inverso Nginx para Baota. El panel (`2053/tcp`) y las suscripciones (`2096/tcp`) se enlazan por defecto al loopback del host; los datos persisten en `db/`, `cert/` y `acme/`. Publica solo los puertos de entrada que necesiten tus clientes.

## Arquitectura de un vistazo

```text
Navegador / REST API
        │
        ▼
    Panel Huzf ───────── SQLite / PostgreSQL
        │
        ├── Xray-core (proceso independiente)
        ├── MTProto / mtg-multi (runtime independiente)
        └── Gestión de nodos (mTLS)
```

El panel controla y opera los servicios, mientras que los runtimes del proxy siguen ciclos de vida propios. El consumo de recursos depende de los protocolos habilitados, el número de conexiones y la escala de nodos; reserva memoria suficiente para el panel y sus procesos proxy.

## Seguridad básica

- Cambia las credenciales generadas por el instalador después del primer acceso. No publiques credenciales, claves privadas, tokens de API ni enlaces de suscripción.
- Configura HTTPS o un proxy inverso de confianza antes de exponer el panel a Internet.
- En Docker, conserva los enlaces loopback del panel y las suscripciones. Confía solo en la IP individual de la puerta de enlace real de Docker, nunca en toda la subred de contenedores.
- Expón únicamente los puertos TCP/UDP de entrada que necesiten los clientes y configura el firewall correspondiente.
- Un certificado autofirmado cifra la conexión, pero los clientes deben confiar explícitamente en él para evitar avisos del navegador.

## Documentación y soporte

| Tema | Recursos |
| --- | --- |
| Instalación y primer acceso | [Guía de instalación](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/installation/) · [Primer acceso](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/guide/first-login/) |
| Protocolos y suscripciones | [Configuración de entradas](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/config/inbounds/) · [Suscripciones](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/config/subscription/) |
| Proxy inverso y nodos | [Proxy inverso](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/operations/reverse-proxy/) · [Varios nodos](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/operations/multi-node/) |
| Referencia y solución de problemas | [Variables de entorno](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/env-vars/) · [API](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/reference/api/) · [Preguntas frecuentes](https://mr-huzhifei.github.io/Huzfvpn-new/en/docs/help/faq/) |

Las herramientas de configuración del navegador se ejecutan localmente. Los ejemplos de despliegue cloud sin interacción están en [`deploy/cloud-init/`](deploy/cloud-init/); el instalador general funciona sin interacción cuando no hay TTY o se establece `XUI_NONINTERACTIVE=1`.

## Contribuir

- [Guía de contribución](CONTRIBUTING.md)
- [Política de seguridad](SECURITY.md)
- [Versiones](https://github.com/Mr-huzhifei/Huzfvpn-new/releases)
- [Problemas y comentarios](https://github.com/Mr-huzhifei/Huzfvpn-new/issues)

## Licencia

Huzf se distribuye bajo [GNU GPL-3.0](LICENSE). Los componentes y datos de terceros pueden estar sujetos a licencias independientes; consulta los avisos incluidos.
