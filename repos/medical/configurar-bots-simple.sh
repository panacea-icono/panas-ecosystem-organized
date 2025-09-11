#!/bin/bash

# 🤖 Script Simple de Configuración de Bots de Telegram
# Ecosistema Panacea Icono S.A. - Clínica Vaser

echo "🤖 Configurando Bots de Telegram Panacea"
echo "========================================"

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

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

# Configuración
SERVER_URL="https://token.drtapiavargas.com"
WEBHOOK_URL="$SERVER_URL/wp-json/vaser-telegram-bot/v1/webhook"

# Bots
VASER_BOT="7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao"
PLASTIC_BOT="7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4"
LIPO_BOT="8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis"
CPR_BOT="8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg"

echo ""
show_info "1. Verificando Bot Principal (Vaser Token Bot)..."
echo "---------------------------------------------------"

# Verificar bot principal
response=$(curl -s "https://api.telegram.org/bot$VASER_BOT/getMe")
if echo "$response" | grep -q '"ok":true'; then
    username=$(echo "$response" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
    show_message "Bot Principal ACTIVO: @$username"
else
    show_error "Bot Principal NO DISPONIBLE: $response"
fi

echo ""
show_info "2. Configurando Webhook del Bot Principal..."
echo "----------------------------------------------"

# Configurar webhook
webhook_response=$(curl -s -X POST "https://api.telegram.org/bot$VASER_BOT/setWebhook" \
    -d "url=$WEBHOOK_URL")

if echo "$webhook_response" | grep -q '"ok":true'; then
    show_message "Webhook configurado: $WEBHOOK_URL"
else
    show_warning "Error al configurar webhook: $webhook_response"
fi

echo ""
show_info "3. Configurando Comandos del Bot..."
echo "-------------------------------------"

# Configurar comandos
commands='[
    {"command": "start", "description": "Iniciar bot"},
    {"command": "help", "description": "Ayuda general"},
    {"command": "clinic_info", "description": "Información de Clínica Vaser"},
    {"command": "comprar_kuchi", "description": "Comprar Kuchi Coin (150 Bs)"},
    {"command": "precios_kuchi", "description": "Ver precios de Kuchi Coin"},
    {"command": "sorteo_mundial", "description": "Sorteo Mundial 2026"},
    {"command": "dr_ignacio", "description": "Dr. Ignacio Tapia Vargas"},
    {"command": "token_status", "description": "Estado del ecosistema"}
]'

commands_response=$(curl -s -X POST "https://api.telegram.org/bot$VASER_BOT/setMyCommands" \
    -H "Content-Type: application/json" \
    -d "{\"commands\": $commands}")

if echo "$commands_response" | grep -q '"ok":true'; then
    show_message "Comandos configurados correctamente"
else
    show_warning "Error al configurar comandos: $commands_response"
fi

echo ""
show_info "4. Verificando otros bots..."
echo "-------------------------------"

# Verificar bot 2
response2=$(curl -s "https://api.telegram.org/bot$PLASTIC_BOT/getMe")
if echo "$response2" | grep -q '"ok":true'; then
    username2=$(echo "$response2" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
    show_message "Plastic Surgeon Bot: @$username2"
else
    show_error "Plastic Surgeon Bot NO DISPONIBLE"
fi

# Verificar bot 3
response3=$(curl -s "https://api.telegram.org/bot$LIPO_BOT/getMe")
if echo "$response3" | grep -q '"ok":true'; then
    username3=$(echo "$response3" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
    show_message "Liposuccion Bot: @$username3"
else
    show_error "Liposuccion Bot NO DISPONIBLE"
fi

# Verificar bot 4 (CPR Bot)
response4=$(curl -s "https://api.telegram.org/bot$CPR_BOT/getMe")
if echo "$response4" | grep -q '"ok":true'; then
    username4=$(echo "$response4" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
    show_message "CPR Bot: @$username4"
else
    show_error "CPR Bot NO DISPONIBLE"
fi

echo ""
show_info "5. Creando script de prueba..."
echo "--------------------------------"

# Crear script de prueba
cat > probar-bot.js << 'EOF'
const https = require('https');

const botToken = '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao';

function testBot() {
    console.log('🧪 Probando Bot Principal...');

    const options = {
        hostname: 'api.telegram.org',
        port: 443,
        path: `/bot${botToken}/getMe`,
        method: 'GET'
    };

    const req = https.request(options, (res) => {
        let data = '';
        res.on('data', (chunk) => {
            data += chunk;
        });
        res.on('end', () => {
            try {
                const response = JSON.parse(data);
                if (response.ok) {
                    console.log('✅ Bot Principal ACTIVO');
                    console.log(`   Username: @${response.result.username}`);
                    console.log(`   ID: ${response.result.id}`);
                    console.log(`   Nombre: ${response.result.first_name}`);
                    console.log('');
                    console.log('🔗 Enlaces para probar:');
                    console.log(`   • Bot: https://t.me/${response.result.username}`);
                    console.log('   • Comandos: /start, /comprar_kuchi, /precios_kuchi');
                } else {
                    console.log('❌ Bot no disponible:', data);
                }
            } catch (e) {
                console.log('❌ Error:', e.message);
            }
        });
    });

    req.on('error', (e) => {
        console.log('❌ Error de conexión:', e.message);
    });

    req.end();
}

testBot();
EOF

show_message "Script de prueba creado: probar-bot.js"

echo ""
show_info "6. Ejecutando prueba final..."
echo "-------------------------------"

# Ejecutar prueba
node probar-bot.js

echo ""
echo "========================================"
show_info "🎉 CONFIGURACIÓN COMPLETADA"
echo "========================================"
echo ""
show_info "📱 Para probar el bot:"
echo "   1. Abre: https://t.me/CLINICA_VASER_BOT"
echo "   2. Envía: /start"
echo "   3. Prueba: /comprar_kuchi"
echo "   4. Verifica: Debe mostrar Kuchi Coin a 150 Bs"
echo ""
show_info "🎯 Comandos disponibles:"
echo "   /comprar_kuchi - Comprar Kuchi Coin (150 Bs)"
echo "   /precios_kuchi - Ver precios con descuentos"
echo "   /sorteo_mundial - Sorteo Mundial 2026"
echo "   /dr_ignacio - Dr. Ignacio Tapia Vargas"
echo "   /clinic_info - Información de Clínica Vaser"
echo ""
show_info "📞 Soporte: +591 69674560"
echo ""
show_message "¡El bot está listo para usar! 🚀"
