#!/bin/bash

echo "🔗 Configurando webhooks después de crear canales..."

# Bots
VASER_BOT="7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao"
CPR_BOT="8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg"
LIPO_BOT="8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis"

# URLs (cambiar cuando el dominio esté funcionando)
SERVER_URL="https://token.drtapiavargas.com"
VASER_WEBHOOK="$SERVER_URL/wp-json/vaser-telegram-bot/v1/webhook"
CPR_WEBHOOK="$SERVER_URL/wp-json/cpr-bot/v1/webhook"
LIPO_WEBHOOK="$SERVER_URL/wp-json/lipo-bot/v1/webhook"

echo "Configurando webhook para Vaser Token Bot..."
curl -s -X POST "https://api.telegram.org/bot$VASER_BOT/setWebhook" \
    -d "url=$VASER_WEBHOOK"

echo "Configurando webhook para CPR Bot..."
curl -s -X POST "https://api.telegram.org/bot$CPR_BOT/setWebhook" \
    -d "url=$CPR_WEBHOOK"

echo "Configurando webhook para Liposuccion Bot..."
curl -s -X POST "https://api.telegram.org/bot$LIPO_BOT/setWebhook" \
    -d "url=$LIPO_WEBHOOK"

echo "✅ Webhooks configurados"
