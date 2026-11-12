# Práctica 1.4: HTTPS con certificado autofirmado en Apache 

Despliegue automatizado de un servidor web Apache con soporte HTTPS mediante un certificado autofirmado con extensión SAN (Subject Alternative Name) en una instancia EC2 de AWS

---

## 📋 1. Requisitos Previos y Entorno
* **Cloud:** AWS Academy (Learner Lab) - Instancia EC2 Ubuntu Server LTS (tipo `t2.micro` / `t3.micro`)
* **Control de versiones:** Git y GitHub (`DGS-certificados`)
* **IP Elástica asociada:** `54.84.166.1`
* **Dominio de pruebas:** `practica-https.test`

---

## 📁 2. Estructura del Repositorio
El repositorio cumple estrictamente con la estructura solicitada, aislando las plantillas de configuración, los scripts de automatización y protegiendo los datos sensibles mediante `.gitignore`:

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
