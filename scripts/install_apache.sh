#!/bin/bash
set -e

if dpkg -s apache2 &> /dev/null; then
    echo "Apache ya está instalado."
    exit 0
fi

echo "Instalando Apache..."
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y apache2

sudo systemctl enable apache2
sudo systemctl start apache2
echo "Apache instalado y en marcha correctamente."