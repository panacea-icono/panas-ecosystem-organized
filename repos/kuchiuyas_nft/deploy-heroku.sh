#!/bin/bash

echo "🚀 Desplegando Kuchiuyas Bots en Heroku..."

# Verificar si Heroku CLI está instalado
if ! command -v heroku &> /dev/null; then
    echo "❌ Heroku CLI no está instalado"
    echo "Instala desde: https://devcenter.heroku.com/articles/heroku-cli"
    exit 1
fi

# Login a Heroku
echo "🔐 Iniciando sesión en Heroku..."
heroku login

echo "📱 Selecciona la app de Heroku para desplegar:"
echo "1) fibonacci-b33f2f33a8ad (Fibonacci)"
echo "2) kuchiuyas-algorand-d0bd2e62d823 (Kuchiuyas Algorand)"
echo "3) backend-developer-d160b40c29bc (Backend Developer)"
echo "4) api-panacea-638dc550fab6 (API Panacea)"
echo "5) Crear nueva app"

read -p "Opción (1-5): " choice

case $choice in
    1)
        APP_NAME="fibonacci-b33f2f33a8ad"
        ;;
    2)
        APP_NAME="kuchiuyas-algorand-d0bd2e62d823"
        ;;
    3)
        APP_NAME="backend-developer-d160b40c29bc"
        ;;
    4)
        APP_NAME="api-panacea-638dc550fab6"
        ;;
    5)
        read -p "Nombre de la nueva app: " APP_NAME
        heroku create $APP_NAME
        ;;
    *)
        echo "❌ Opción inválida"
        exit 1
        ;;
esac

echo "🔗 Conectando a app: $APP_NAME"
heroku git:remote -a $APP_NAME

echo "⚙️  Configurando variables de entorno..."
echo "📝 Configura estas variables en Heroku Dashboard:"
echo ""
echo "DISCORD_APP_ID=tu_app_id"
echo "DISCORD_PUBLIC_KEY=tu_public_key"
echo "DISCORD_TOKEN=tu_discord_token"
echo "WHATSAPP_TOKEN=tu_whatsapp_token"
echo "WHATSAPP_PHONE_NUMBER_ID=tu_phone_number_id"
echo "MESSENGER_PAGE_TOKEN=tu_messenger_token"
echo "META_VERIFY_TOKEN=tu_verify_token"
echo ""

read -p "¿Configuraste las variables? (y/n): " configured

if [ "$configured" != "y" ]; then
    echo "⚠️  Configura las variables primero en:"
    echo "https://dashboard.heroku.com/apps/$APP_NAME/settings"
    exit 1
fi

echo "🚀 Desplegando..."
git add .
git commit -m "Deploy bots multicanal"
git push heroku main

echo "📊 Escalando workers..."
heroku ps:scale web=1 worker=1

echo "✅ Desplegado en: https://$APP_NAME.herokuapp.com"
echo ""
echo "🔗 URLs de webhook:"
echo "- Discord: https://$APP_NAME.herokuapp.com/interactions"
echo "- WhatsApp: https://$APP_NAME.herokuapp.com/webhook"
echo "- Messenger: https://$APP_NAME.herokuapp.com/webhook"
echo ""
echo "📱 Ver logs: heroku logs --tail -a $APP_NAME"
