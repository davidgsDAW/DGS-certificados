# Práctica 1.4: HTTPS con certificado autofirmado en Apache

Despliegue automatizado de un servidor web Apache con soporte HTTPS mediante un certificado autofirmado con extensión **SAN (Subject Alternative Name)** en una instancia EC2 de AWS.

## 1. Requisitos previos y entorno
* **Cloud:** AWS Academy (Learner Lab) — Instancia EC2 Ubuntu Server LTS (tipo `t2.micro` / `t3.micro`).
* **Control de versiones:** Git y GitHub (`DGS-certificados`).
* **IP Elástica asociada:** `54.84.166.1`.
* **Dominio de pruebas:** `practica-https.test` (el TLD `.test` está reservado para pruebas y evita conflictos con mDNS).
* **Puertos abiertos en Security Group:** TCP `22` (SSH), `80` (HTTP) y `443` (HTTPS).

## 2. Estructura del repositorio
El repositorio sigue la estructura indicada, separando las plantillas de configuración y los scripts de automatización, y protegiendo los datos sensibles mediante `.gitignore` (excluyendo `scripts/.env` y `*.key`):

```text
DGS-certificados/
├── README.md
├── .gitignore
├── conf/
│   ├── 000-default.conf
│   └── practica-https-ssl.conf
└── scripts/
    ├── .env.example
    ├── install_apache.sh
    └── setup_selfsigned_certificate.sh
```

* **`.gitignore`:** evita subir al repositorio el archivo `scripts/.env` y cualquier clave privada (`*.key`).
* **`conf/000-default.conf`:** plantilla del Virtual Host HTTP (puerto 80) con la regla de reescritura para redirigir permanentemente (`301`) todo el tráfico a HTTPS.
* **`conf/practica-https-ssl.conf`:** plantilla del Virtual Host HTTPS (puerto 443) con `SSLEngine on` y las rutas al certificado y clave privada.
* **`scripts/.env.example`:** plantilla con las variables de ejemplo (dominio, IP elástica, datos del sujeto, días de validez y rutas).
* **`scripts/install_apache.sh`:** comprueba con `dpkg -s apache2` si Apache ya está instalado; si no lo está, lo instala con `apt` sin intervención del usuario y deja el servicio habilitado y activo.
* **`scripts/setup_selfsigned_certificate.sh`:** comprueba que Apache esté instalado, carga las variables de `.env`, genera el certificado autofirmado con `openssl` incluyendo `subjectAltName` (dominio e IP elástica), copia las plantillas de `conf/` a `/etc/apache2/sites-available/`, sustituye el dominio con `sed`, habilita `ssl`, `rewrite` y el sitio HTTPS, valida con `apache2ctl configtest` y reinicia Apache.

## 3. Pasos realizados
1. **Preparación en AWS:** creación de la instancia EC2 Ubuntu Server LTS, configuración del Security Group (puertos `22`, `80` y `443`), asociación de la Elastic IP (`54.84.166.1`) y clonado del repositorio.
2. **Instalación de Apache:** ejecución de `sudo ./scripts/install_apache.sh` para instalar el servicio de forma idempotente (una segunda ejecución detecta que ya está instalado y no hace nada).
3. **Configuración de HTTPS:** creación de `scripts/.env` (a partir de `.env.example`) y ejecución de `sudo ./scripts/setup_selfsigned_certificate.sh`.
4. **Resolución local:** adición de la línea `54.84.166.1 practica-https.test` en el archivo `hosts` del equipo cliente (`/etc/hosts` en Linux/macOS o `C:\Windows\System32\drivers\etc\hosts` en Windows).
5. **Verificación:** comprobación del acceso por `http://` (redirección `301`) y por `https://` tanto con el dominio como con la IP.

## 4. Fundamentos clave
* **Certificado autofirmado vs. CA:** el cifrado es igual de fuerte, pero al estar firmado por el propio servidor el navegador muestra un aviso de seguridad porque no confía en el emisor.
* **Importancia del SAN:** los navegadores modernos validan el dominio/IP en la extensión `subjectAltName` (SAN) y no en el campo `CN` (*Common Name*).
* **Seguridad de la clave privada:** nunca debe salir del servidor; se guarda en `/etc/ssl/private/` con permisos restringidos y no se sube a GitHub.

## 5. Verificación y evidencias
| Nº | Comprobación | Comando o acción | Resultado esperado |
| :--- | :--- | :--- | :--- |
| **1** | Instalación de Apache | `sudo ./scripts/install_apache.sh` y `systemctl status apache2` | Apache instalado sin preguntas; servicio `active (running)` y `enabled`. |
| **2** | Reejecución del script | `sudo ./scripts/install_apache.sh` (segunda vez) | Mensaje `Apache ya está instalado.` sin reinstalar nada. |
| **3** | Sujeto, validez y SAN | `openssl x509 -in /etc/ssl/certs/apache-selfsigned.crt -noout -subject -dates -ext subjectAltName` | Datos del `.env`, 365 días de validez y dominio + IP en el SAN. |
| **4** | Sintaxis de Apache | `sudo apache2ctl configtest` | `Syntax OK`. |
| **5** | Puertos a la escucha | `sudo ss -tlnp \| grep apache2` | Apache escuchando en los puertos `80` y `443`. |
| **6** | Redirección HTTP → HTTPS | `curl -I http://practica-https.test` | `HTTP/1.1 301` y cabecera `Location: https://...`. |
| **7** | Respuesta HTTPS | `curl -kI https://practica-https.test` | `HTTP/1.1 200 OK`. |
| **8** | Negociación TLS | `openssl s_client -connect practica-https.test:443 -servername practica-https.test < /dev/null` | Versión TLS, cifrado y certificado presentado. |
| **9** | Navegador | Acceso a `https://practica-https.test` | Aviso de CA no confiable; tras aceptarlo se muestra la web y el detalle del certificado. |