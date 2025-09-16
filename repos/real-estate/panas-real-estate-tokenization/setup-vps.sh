#!/bin/bash

# Script de configuración para VPS Hostinger
# PANAS Real Estate Tokenization

echo "🔧 Configurando PANAS Real Estate Tokenization..."

# Cambiar al usuario panas
sudo su - panas

# Ir al directorio de la aplicación
cd /opt/panas-real-estate

# Clonar el repositorio (asumiendo que ya está subido a GitHub)
echo "📥 Clonando repositorio..."
git clone https://github.com/panas-ecosystem/real-estate-tokenization.git .

# Instalar dependencias
echo "📦 Instalando dependencias de Node.js..."
npm install

# Compilar TypeScript
echo "🔨 Compilando TypeScript..."
npm run build

# Crear archivo .env de producción
echo "⚙️ Configurando variables de entorno..."
cat > .env << EOF
# Configuración del Servidor
PORT=5000
NODE_ENV=production

# Base de Datos MongoDB
MONGODB_URI=mongodb://localhost:27017/panas-real-estate

# JWT
JWT_SECRET=panas_real_estate_jwt_secret_2024_very_secure_key

# Algorand
ALGORAND_NETWORK=testnet
ALGORAND_ALGOD_TOKEN=
ALGORAND_ALGOD_SERVER=https://testnet-api.algonode.cloud
ALGORAND_ALGOD_PORT=443
ALGORAND_INDEXER_SERVER=https://testnet-idx.algonode.cloud
ALGORAND_INDEXER_PORT=443
ALGORAND_CREATOR_MNEMONIC=

# TON
TON_NETWORK=testnet
TON_API_KEY=
TON_RPC_ENDPOINT=https://testnet.toncenter.com/api/v2/jsonrpc
TON_WALLET_MNEMONIC=

# Archivos y Uploads
UPLOAD_DIR=/opt/panas-real-estate/uploads
MAX_FILE_SIZE=10485760
ALLOWED_FILE_TYPES=image/jpeg,image/png,image/webp,application/pdf

# CORS
CORS_ORIGIN=*

# Rate Limiting
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=100
EOF

# Crear directorio de uploads
mkdir -p uploads
chmod 755 uploads

# Configurar PM2
echo "⚙️ Configurando PM2..."
cat > ecosystem.config.js << EOF
module.exports = {
  apps: [{
    name: 'panas-real-estate',
    script: 'dist/index.js',
    instances: 1,
    exec_mode: 'cluster',
    env: {
      NODE_ENV: 'production',
      PORT: 5000
    },
    error_file: '/var/log/panas-real-estate/error.log',
    out_file: '/var/log/panas-real-estate/out.log',
    log_file: '/var/log/panas-real-estate/combined.log',
    time: true
  }]
};
EOF

# Crear directorio de logs
sudo mkdir -p /var/log/panas-real-estate
sudo chown panas:panas /var/log/panas-real-estate

# Iniciar aplicación con PM2
echo "🚀 Iniciando aplicación..."
pm2 start ecosystem.config.js
pm2 save
pm2 startup

echo "✅ Configuración completada!"
echo "🌐 La aplicación está corriendo en el puerto 5000"
echo "📊 Usa 'pm2 status' para ver el estado"
echo "📝 Usa 'pm2 logs' para ver los logs"
