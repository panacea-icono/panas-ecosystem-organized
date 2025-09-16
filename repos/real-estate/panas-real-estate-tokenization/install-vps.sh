#!/bin/bash

# Script de instalación para VPS Hostinger
# PANAS Real Estate Tokenization

echo "🚀 Instalando PANAS Real Estate Tokenization en VPS..."

# Actualizar sistema
echo "📦 Actualizando sistema..."
sudo apt update && sudo apt upgrade -y

# Instalar Node.js 20
echo "📦 Instalando Node.js 20..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# Instalar MongoDB
echo "📦 Instalando MongoDB..."
wget -qO - https://www.mongodb.org/static/pgp/server-7.0.asc | sudo apt-key add -
echo "deb [ arch=amd64,arm64 ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list
sudo apt-get update
sudo apt-get install -y mongodb-org
sudo systemctl start mongod
sudo systemctl enable mongod

# Instalar PM2 para gestión de procesos
echo "📦 Instalando PM2..."
sudo npm install -g pm2

# Instalar Nginx
echo "📦 Instalando Nginx..."
sudo apt install -y nginx
sudo systemctl start nginx
sudo systemctl enable nginx

# Instalar Certbot para SSL
echo "📦 Instalando Certbot..."
sudo apt install -y certbot python3-certbot-nginx

# Crear usuario para la aplicación
echo "👤 Creando usuario panas..."
sudo useradd -m -s /bin/bash panas
sudo usermod -aG sudo panas

# Crear directorio de la aplicación
echo "📁 Creando directorio de aplicación..."
sudo mkdir -p /opt/panas-real-estate
sudo chown panas:panas /opt/panas-real-estate

# Instalar dependencias del sistema
echo "📦 Instalando dependencias del sistema..."
sudo apt install -y git curl wget unzip build-essential python3

echo "✅ Instalación base completada!"
echo "🔧 Ahora ejecuta el script de configuración..."
