#!/bin/bash

# 🤖 Script de Configuración Automática - Bots de Telegram Panacea
# Ecosistema Panacea Icono S.A. - Clínica Vaser

echo "🏥 Configurando Ecosistema Panacea - Bots de Telegram"
echo "=================================================="

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para mostrar mensajes
show_message() {
    echo -e "${GREEN}✅ $1${NC}"
}

show_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

show_error() {
    echo -e "${RED}❌ $1${NC}"
}

show_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Verificar si estamos en el directorio correcto
if [ ! -f "wp-content/vaser-metadata/token.json" ]; then
    show_error "No se encontró el archivo token.json. Ejecuta este script desde la raíz del proyecto."
    exit 1
fi

show_info "Iniciando configuración del ecosistema Panacea..."

# 1. Crear archivo .env si no existe
if [ ! -f ".env" ]; then
    show_info "Creando archivo .env..."
    cat > .env << 'EOF'
# Telegram Bot Tokens
VASER_BOT_TOKEN=7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao
PLASTIC_SURGEON_BOT_TOKEN=7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4
LIPOSUCCION_BOT_TOKEN=8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis
KUCHIUYAS_BOT_TOKEN=7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4

# OpenAI API Keys (configure in environment variables)
OPENAI_API_KEY_FIBONACCI="${OPENAI_API_KEY_FIBONACCI:-your_openai_api_key_here}"
OPENAI_API_KEY_KUCHIUYAS="${OPENAI_API_KEY_KUCHIUYAS:-your_openai_api_key_here}"

# Telegram Channel IDs
VASER_CHANNEL_ID=-1002155388339
PANAS_TOKEN_CHANNEL=@PANAS_TOKEN
KUCHI_COIN_CHANNEL=@KUCHI_COIN
NFT_KUCHIUYA_CHANNEL=@NFT_KUCHIUYA

# Heroku Apps
HEROKU_FIBONACCI=https://fibonacci-b33f2f33a8ad.herokuapp.com
HEROKU_KUCHIUYAS_ALGORAND=https://kuchiuyas-algorand-d0bd2e62d823.herokuapp.com
HEROKU_BACKEND_DEVELOPER=https://backend-developer-d160b40c29bc.herokuapp.com
HEROKU_API_PANACEA=https://api-panacea-638dc550fab6.herokuapp.com
HEROKU_TON_TELEGRAM=https://ton-telegram-orquestador-185e533131f8.herokuapp.com
HEROKU_KUCHIUYAS_72=https://kuchiuyas-72a39bde11fc.herokuapp.com

# Contact Information
WHATSAPP=+59169674560
PHONE=+59177122210
TECHNICAL=+59176123237
EMAIL=repositorios.panacea@gmail.com

# Wallet Addresses
DR_IGNACIO_WALLET=FrsW6JC2Em2iEjNyKtEmFpw5jRdjcuZ1Gbx4kAK4xX1S
GS_WALLET=A1keUDicm5qfjipjjwhabK5eQtvBKkcdWGvDXMqvbZ3w
ECOSYSTEM_WALLET_3=3JaHy92QMnXuaQ63toKjMQVnGFP1ttpYFBi2HfDtGEDd
EOF
    show_message "Archivo .env creado exitosamente"
else
    show_warning "El archivo .env ya existe. Saltando creación..."
fi

# 2. Configurar webhooks de Telegram
show_info "Configurando webhooks de Telegram..."

# Función para configurar webhook
setup_webhook() {
    local bot_token=$1
    local bot_name=$2
    local webhook_url="https://token.drtapiavargas.com/wp-json/vaser-telegram-bot/v1/webhook"

    show_info "Configurando webhook para $bot_name..."

    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/setWebhook" \
        -d "url=$webhook_url")

    if echo "$response" | grep -q '"ok":true'; then
        show_message "Webhook configurado exitosamente para $bot_name"
    else
        show_error "Error al configurar webhook para $bot_name: $response"
    fi
}

# Configurar webhooks para todos los bots
setup_webhook "7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao" "Vaser Token Bot"
setup_webhook "7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4" "Plastic Surgeon Bot"
setup_webhook "8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis" "Liposuccion Bot"

# 3. Verificar configuración de bots
show_info "Verificando configuración de bots..."

verify_bot() {
    local bot_token=$1
    local bot_name=$2

    show_info "Verificando $bot_name..."

    response=$(curl -s "https://api.telegram.org/bot$bot_token/getMe")

    if echo "$response" | grep -q '"ok":true'; then
        bot_username=$(echo "$response" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
        show_message "$bot_name está activo: @$bot_username"
    else
        show_error "Error al verificar $bot_name: $response"
    fi
}

verify_bot "7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao" "Vaser Token Bot"
verify_bot "7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4" "Plastic Surgeon Bot"
verify_bot "8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis" "Liposuccion Bot"

# 4. Crear archivo de prueba
show_info "Creando archivo de prueba..."

cat > test-telegram-bots.js << 'EOF'
// 🧪 Script de Prueba - Bots de Telegram Panacea
// Ecosistema Panacea Icono S.A.

const https = require('https');

// Configuración de bots
const bots = {
    vaser: {
        token: '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao',
        name: 'Vaser Token Bot',
        channel: '-1002155388339'
    },
    plastic: {
        token: '7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4',
        name: 'Plastic Surgeon Bot',
        channel: '-1002155388339'
    },
    lipo: {
        token: '8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis',
        name: 'Liposuccion Bot',
        channel: '-1002155388339'
    }
};

// Función para enviar mensaje de prueba
function sendTestMessage(botToken, channelId, message) {
    const data = JSON.stringify({
        chat_id: channelId,
        text: message,
        parse_mode: 'HTML'
    });

    const options = {
        hostname: 'api.telegram.org',
        port: 443,
        path: `/bot${botToken}/sendMessage`,
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'Content-Length': data.length
        }
    };

    const req = https.request(options, (res) => {
        console.log(`✅ Mensaje enviado: ${message.substring(0, 50)}...`);
    });

    req.on('error', (e) => {
        console.error(`❌ Error: ${e.message}`);
    });

    req.write(data);
    req.end();
}

// Mensajes de prueba
const testMessages = [
    "🏥 <b>Ecosistema Panacea - Prueba del Sistema</b>\n\n✅ Bot configurado correctamente\n🌐 Plataforma: https://token.drtapiavargas.com\n👨‍⚕️ Dr. Ignacio Tapia Vargas - Clínica Vaser",

    "💰 <b>Kuchi Coin - Token Premium</b>\n\n🪙 Precio: $21.43 USD (150 Bs)\n📦 Packs disponibles con descuentos\n🛒 PancakeSwap: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91",

    "🎯 <b>Comandos Disponibles</b>\n\n/comprar_kuchi - Comprar Kuchi Coin\n/precios_kuchi - Ver precios\n/sorteo_mundial - Sorteo Mundial 2026\n/dr_ignacio - Info del Doctor"
];

// Ejecutar pruebas
console.log('🧪 Iniciando pruebas de bots...\n');

Object.entries(bots).forEach(([key, bot], index) => {
    console.log(`🤖 Probando ${bot.name}...`);

    // Enviar mensaje de prueba
    const message = testMessages[index % testMessages.length];
    sendTestMessage(bot.token, bot.channel, message);

    // Pequeña pausa entre mensajes
    setTimeout(() => {}, 1000);
});

console.log('\n✅ Pruebas completadas. Revisa los canales de Telegram.');
EOF

show_message "Archivo de prueba creado: test-telegram-bots.js"

# 5. Crear script de monitoreo
show_info "Creando script de monitoreo..."

cat > monitor-bots.sh << 'EOF'
#!/bin/bash

# 📊 Script de Monitoreo - Bots de Telegram Panacea

echo "📊 Monitoreando Bots de Telegram Panacea"
echo "======================================="

# Función para verificar estado del bot
check_bot_status() {
    local bot_token=$1
    local bot_name=$2

    echo "🔍 Verificando $bot_name..."

    response=$(curl -s "https://api.telegram.org/bot$bot_token/getMe")

    if echo "$response" | grep -q '"ok":true'; then
        echo "✅ $bot_name: ACTIVO"
        bot_username=$(echo "$response" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
        echo "   Username: @$bot_username"
    else
        echo "❌ $bot_name: ERROR"
        echo "   Response: $response"
    fi
    echo ""
}

# Verificar todos los bots
check_bot_status "7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao" "Vaser Token Bot"
check_bot_status "7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4" "Plastic Surgeon Bot"
check_bot_status "8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis" "Liposuccion Bot"

echo "📈 Monitoreo completado"
EOF

chmod +x monitor-bots.sh
show_message "Script de monitoreo creado: monitor-bots.sh"

# 6. Crear documentación de comandos
show_info "Creando documentación de comandos..."

cat > wp-content/vaser-metadata/telegram-commands-reference.md << 'EOF'
# 📋 Referencia de Comandos - Bots de Telegram Panacea

## 🤖 Vaser Token Bot (Principal)

### Información General
- `/start` - Iniciar bot
- `/help` - Ayuda general
- `/clinic_info` - Información de Clínica Vaser
- `/accommodation` - Alojamiento y catering
- `/token_status` - Estado del ecosistema
- `/bot_status` - Estado del bot

### Servicios Médicos
- `/medical_tip` - Consejo médico del día
- `/surgery_guide` - Guía de cirugía plástica
- `/book_consultation` - Agendar consulta

### Compras de Tokens
- `/comprar` - Ver opciones de compra
- `/comprar_vaser` - Comprar VASER Token
- `/comprar_kuchi` - Comprar Kuchi Coin (150 Bs)
- `/comprar_panas` - Comprar PANAS Token
- `/comprar_nft` - Comprar NFTs Kuchiuya

### Precios
- `/precios` - Ver precios del ecosistema
- `/precios_vaser` - Precios VASER Token
- `/precios_kuchi` - Precios Kuchi Coin
- `/precios_panas` - Precios PANAS Token
- `/precios_nft` - Precios NFTs Kuchiuya

### Sorteo Mundial
- `/sorteo_mundial` - Información del sorteo
- `/registrar_sorteo` - Registrar para el sorteo
- `/mi_boleto` - Ver mi boleto

### Información del Doctor
- `/dr_ignacio` - Dr. Ignacio Tapia Vargas
- `/gs_wallet` - Wallet principal del ecosistema
- `/ecosystem_wallet_3` - Wallet secundaria

## 🏥 Plastic Surgeon Bot

### Comandos Médicos
- `/consultation` - Consulta médica
- `/simulation` - Simulación quirúrgica
- `/procedure_info` - Información de procedimientos
- `/recovery_guide` - Guía de recuperación

## 💉 Liposuccion Bot

### Comandos Especializados
- `/liposuction_info` - Información de liposucción
- `/preparation` - Preparación pre-operatoria
- `/post_care` - Cuidados post-operatorios
- `/pricing` - Precios de procedimientos

## 🎨 Kuchiuyas Bot

### Comandos de NFTs
- `/nft_collection` - Ver colección de NFTs
- `/buy_nft` - Comprar NFT
- `/my_nfts` - Mis NFTs
- `/art_gallery` - Galería de arte
EOF

show_message "Documentación de comandos creada"

# 7. Resumen final
echo ""
echo "🎉 ¡Configuración Completada!"
echo "============================="
echo ""
show_message "✅ Archivo .env creado con todas las variables"
show_message "✅ Webhooks configurados para todos los bots"
show_message "✅ Scripts de prueba y monitoreo creados"
show_message "✅ Documentación completa generada"
echo ""
show_info "📱 Bots de Telegram listos:"
echo "   • Vaser Token Bot: @VaserTokenBot"
echo "   • Plastic Surgeon Bot: @vaser_plastic_surgeon_bot"
echo "   • Liposuccion Bot: @Liposuccion_bot"
echo ""
show_info "🌐 URLs importantes:"
echo "   • Sitio principal: https://token.drtapiavargas.com"
echo "   • Clínica: https://drtapiavargas.com"
echo "   • Alojamiento: https://bomgo.club"
echo ""
show_info "🧪 Para probar el sistema:"
echo "   • Ejecuta: node test-telegram-bots.js"
echo "   • Monitorea: ./monitor-bots.sh"
echo ""
show_warning "⚠️  Recuerda:"
echo "   • Verificar que el servidor web esté funcionando"
echo "   • Confirmar que los webhooks estén activos"
echo "   • Probar los comandos en los canales"
echo ""
echo "🚀 ¡El ecosistema Panacea está listo para usar!"
