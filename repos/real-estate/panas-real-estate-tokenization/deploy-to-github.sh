#!/bin/bash

# Script para subir el proyecto a GitHub y desplegarlo
# PANAS Real Estate Tokenization

echo "🚀 Subiendo proyecto a GitHub y desplegando en VPS"
echo "================================================="

# Verificar si estamos en un repositorio git
if [ ! -d ".git" ]; then
    echo "📦 Inicializando repositorio Git..."
    git init
    git branch -M main
fi

# Agregar todos los archivos
echo "📁 Agregando archivos al repositorio..."
git add .

# Hacer commit
echo "💾 Haciendo commit..."
git commit -m "🚀 PANAS Real Estate Tokenization - Sistema completo de tokenización inmobiliaria multi-blockchain

✅ Características implementadas:
- Backend completo con TypeScript + Node.js + Express
- Integración con Algorand (ASA tokens) y TON (JETTON tokens)
- Base de datos MongoDB con Mongoose
- Autenticación JWT con roles
- API REST completa
- Interfaz web responsive
- Docker y Docker Compose
- Configuración para VPS Hostinger
- Scripts de instalación y monitoreo

🔗 Blockchains soportadas:
- Algorand (ASA tokens)
- TON (JETTON tokens)

🛠️ Tecnologías:
- Backend: Node.js, TypeScript, Express, MongoDB
- Frontend: HTML5, CSS3, JavaScript, Tailwind CSS
- Blockchain: Algorand SDK, TON SDK
- DevOps: Docker, Nginx, PM2, Heroku

📊 Estado: Listo para producción"

# Configurar remote origin (si no existe)
if ! git remote get-url origin &> /dev/null; then
    echo "🔗 Configurando remote origin..."
    git remote add origin https://github.com/panas-ecosystem/real-estate-tokenization.git
fi

# Subir a GitHub
echo "⬆️ Subiendo a GitHub..."
git push -u origin main

if [ $? -eq 0 ]; then
    echo "✅ Proyecto subido a GitHub exitosamente"
else
    echo "❌ Error subiendo a GitHub"
    exit 1
fi

echo ""
echo "🌐 Ahora puedes desplegar en tu VPS:"
echo ""
echo "1. Conectar al VPS:"
echo "   ssh root@31.97.166.138"
echo ""
echo "2. Clonar el repositorio:"
echo "   git clone https://github.com/panas-ecosystem/real-estate-tokenization.git"
echo "   cd real-estate-tokenization"
echo ""
echo "3. Ejecutar instalación automática:"
echo "   chmod +x *.sh"
echo "   ./install-master.sh"
echo ""
echo "4. O ejecutar paso a paso:"
echo "   ./install-vps.sh"
echo "   ./setup-vps.sh"
echo "   ./deploy-vps.sh"
echo "   ./configure-blockchain.sh"
echo ""
echo "🔗 URLs de acceso:"
echo "   - Aplicación: http://31.97.166.138"
echo "   - API: http://31.97.166.138/api"
echo "   - Health Check: http://31.97.166.138/api/health"
echo ""
echo "📚 Documentación:"
echo "   - README.md - Documentación principal"
echo "   - VPS-DEPLOYMENT.md - Guía de despliegue en VPS"
echo ""
echo "🎉 ¡Proyecto listo para desplegar!"
