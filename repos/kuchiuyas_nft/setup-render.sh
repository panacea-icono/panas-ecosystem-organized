#!/bin/bash

# Script para configurar tokens en Render
# Ejecutar después de crear los servicios en Render

echo "🚀 Configurando tokens en Render..."

# Discord Configuration
echo "📱 Configurando Discord..."
# Usar tus tokens de Discord aquí
# APP_ID, PUBLIC_KEY, DISCORD_TOKEN

# WhatsApp Configuration  
echo "📱 Configurando WhatsApp..."
# WHATSAPP_TOKEN, WHATSAPP_PHONE_NUMBER_ID, META_VERIFY_TOKEN

# Messenger Configuration
echo "📱 Configurando Messenger..."
# MESSENGER_PAGE_TOKEN, META_VERIFY_TOKEN

# Telegram Configuration
echo "🤖 Configurando Telegram..."
# TELEGRAM_BOT_TOKEN (usar uno de tus 20+ bots)

# Meta Configuration
echo "🔐 Configurando Meta..."
# META_VERIFY_TOKEN (mismo para WhatsApp y Messenger)

# OpenAI Configuration
echo "🧠 Configurando OpenAI..."
# OPENAI_API_KEY (usar una de tus claves)

echo "✅ Configuración completada!"
echo ""
echo "📋 Próximos pasos:"
echo "1. Conectar repo a Render"
echo "2. Crear servicios desde render.yaml"
echo "3. Configurar variables de entorno en cada servicio"
echo "4. Configurar webhooks en Discord/Meta"
echo ""
echo "🔗 URLs de webhook:"
echo "- Discord: https://kuchiuyas-discord-bot.onrender.com/interactions"
echo "- WhatsApp: https://kuchiuyas-whatsapp-bot.onrender.com/webhook"
echo "- Messenger: https://kuchiuyas-messenger-bot.onrender.com/webhook"
