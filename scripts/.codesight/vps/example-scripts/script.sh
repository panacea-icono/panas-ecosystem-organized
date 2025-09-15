#!/bin/bash
# Actualiza el sistema
apt update && apt upgrade -y

# Instala Docker y Docker Compose
apt install -y docker.io docker-compose

# Habilita e inicia Docker
systemctl enable docker
systemctl start docker

# Instala utilidades útiles
apt install -y git curl nano

echo "Automatización completada con éxito."
