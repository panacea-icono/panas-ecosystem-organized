#!/bin/bash

echo "🚀 Iniciando Kuchiuyas Bots localmente..."

# Verificar si existe .env
if [ ! -f .env ]; then
    echo "⚠️  Archivo .env no encontrado. Copiando desde env.local.example..."
    cp env.local.example .env
    echo "📝 Edita .env con tus tokens reales antes de continuar"
    echo "   Ejecuta: nano .env"
    exit 1
fi

# Cargar variables de entorno
export $(cat .env | grep -v '^#' | xargs)

echo "🐳 Construyendo contenedores Docker..."
docker-compose build

echo "🚀 Iniciando servicios..."
docker-compose up -d

echo "✅ Bots iniciados!"
echo ""
echo "🌐 URLs locales:"
echo "- Discord: http://localhost:3000"
echo "- WhatsApp: http://localhost:3001"
echo "- Messenger: http://localhost:3002"
echo ""
echo "📱 Para webhooks (usa ngrok o similar):"
echo "- Discord: https://tu-dominio.ngrok.io/interactions"
echo "- WhatsApp: https://tu-dominio.ngrok.io/webhook"
echo "- Messenger: https://tu-dominio.ngrok.io/webhook"
echo ""
echo "📊 Ver logs: docker-compose logs -f"
echo "🛑 Parar: docker-compose down"
