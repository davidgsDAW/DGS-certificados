#!/bin/bash
set -e

if ! dpkg -s apache2 &> /dev/null; then
    echo "Error: Apache no está instalado. Ejecuta primero install_apache.sh" >&2
    exit 1
fi

if [ -f "$(dirname "$0")/.env" ]; then
    source "$(dirname "$0")/.env"
else
    echo "Error: No se encuentra el archivo .env en scripts/" >&2
    exit 1
fi

echo "Generando certificado autofirmado..."
sudo openssl req -x509 -nodes -days "$DAYS_VALID" -newkey rsa:2048 \
    -keyout "$KEY_PATH" \
    -out "$CERT_PATH" \
    -subj "$SUBJ" \
    -addext "subjectAltName=DNS:$DOMAIN, IP:$ELASTIC_IP"

echo "Configurando Virtual Hosts..."
sudo cp "$(dirname "$0")/../conf/000-default.conf" /etc/apache2/sites-available/000-default.conf
sudo cp "$(dirname "$0")/../conf/practica-https-ssl.conf" /etc/apache2/sites-available/practica-https-ssl.conf

sudo sed -i "s/__DOMAIN__/$DOMAIN/g" /etc/apache2/sites-available/000-default.conf
sudo sed -i "s/__DOMAIN__/$DOMAIN/g" /etc/apache2/sites-available/practica-https-ssl.conf

sudo a2enmod ssl rewrite
sudo a2ensite practica-https-ssl.conf

if sudo apache2ctl configtest; then
    echo "Sintaxis de Apache correcta. Reiniciando servicio..."
    sudo systemctl restart apache2
else
    echo "Error en la configuración de Apache. Abortando." >&2
    exit 1
fi