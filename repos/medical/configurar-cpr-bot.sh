#!/bin/bash

# 🤖 Script de Configuración del CPR Bot
# Ecosistema Panacea Icono S.A. - Clínica Vaser

echo "🫀 Configurando CPR Bot - Emergencias Médicas"
echo "============================================="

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

# Configuración del CPR Bot
CPR_BOT_TOKEN="8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg"
CPR_BOT_USERNAME="@cpr_itv_bot"
SERVER_URL="https://token.drtapiavargas.com"
WEBHOOK_URL="$SERVER_URL/wp-json/cpr-bot/v1/webhook"

echo ""
show_info "1. Verificando CPR Bot..."
echo "---------------------------"

# Verificar bot
response=$(curl -s "https://api.telegram.org/bot$CPR_BOT_TOKEN/getMe")
if echo "$response" | grep -q '"ok":true'; then
    username=$(echo "$response" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
    bot_id=$(echo "$response" | grep -o '"id":[0-9]*' | cut -d':' -f2)
    bot_name=$(echo "$response" | grep -o '"first_name":"[^"]*"' | cut -d'"' -f4)
    show_message "CPR Bot ACTIVO: @$username (ID: $bot_id, Nombre: $bot_name)"
else
    show_error "CPR Bot NO DISPONIBLE: $response"
    exit 1
fi

echo ""
show_info "2. Configurando Comandos del CPR Bot..."
echo "------------------------------------------"

# Configurar comandos específicos para CPR
commands='[
    {"command": "start", "description": "Iniciar bot de emergencias"},
    {"command": "help", "description": "Ayuda de emergencias médicas"},
    {"command": "cpr_adulto", "description": "Instrucciones CPR para adultos"},
    {"command": "cpr_nino", "description": "Instrucciones CPR para niños"},
    {"command": "cpr_bebe", "description": "Instrucciones CPR para bebés"},
    {"command": "emergencia", "description": "Protocolo de emergencia médica"},
    {"command": "primeros_auxilios", "description": "Primeros auxilios básicos"},
    {"command": "contacto_emergencia", "description": "Contactos de emergencia"},
    {"command": "clinic_info", "description": "Información de Clínica Vaser"},
    {"command": "dr_ignacio", "description": "Dr. Ignacio Tapia Vargas"}
]'

commands_response=$(curl -s -X POST "https://api.telegram.org/bot$CPR_BOT_TOKEN/setMyCommands" \
    -H "Content-Type: application/json" \
    -d "{\"commands\": $commands}")

if echo "$commands_response" | grep -q '"ok":true'; then
    show_message "Comandos de emergencia configurados correctamente"
else
    show_warning "Error al configurar comandos: $commands_response"
fi

echo ""
show_info "3. Configurando Webhook del CPR Bot..."
echo "----------------------------------------"

# Configurar webhook
webhook_response=$(curl -s -X POST "https://api.telegram.org/bot$CPR_BOT_TOKEN/setWebhook" \
    -d "url=$WEBHOOK_URL")

if echo "$webhook_response" | grep -q '"ok":true'; then
    show_message "Webhook configurado: $WEBHOOK_URL"
else
    show_warning "Error al configurar webhook: $webhook_response"
fi

echo ""
show_info "4. Creando script de prueba para CPR Bot..."
echo "---------------------------------------------"

# Crear script de prueba específico para CPR
cat > probar-cpr-bot.js << 'EOF'
const https = require('https');

const cprBotToken = '8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg';

function testCPRBot() {
    console.log('🫀 Probando CPR Bot...');
    
    const options = {
        hostname: 'api.telegram.org',
        port: 443,
        path: `/bot${cprBotToken}/getMe`,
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
                    console.log('✅ CPR Bot ACTIVO');
                    console.log(`   Username: @${response.result.username}`);
                    console.log(`   ID: ${response.result.id}`);
                    console.log(`   Nombre: ${response.result.first_name}`);
                    console.log('');
                    console.log('🫀 Comandos de Emergencia:');
                    console.log('   /cpr_adulto - CPR para adultos');
                    console.log('   /cpr_nino - CPR para niños');
                    console.log('   /cpr_bebe - CPR para bebés');
                    console.log('   /emergencia - Protocolo de emergencia');
                    console.log('   /primeros_auxilios - Primeros auxilios');
                    console.log('');
                    console.log('🔗 Enlaces para probar:');
                    console.log(`   • Bot: https://t.me/${response.result.username}`);
                    console.log('   • Comandos: /start, /cpr_adulto, /emergencia');
                } else {
                    console.log('❌ CPR Bot no disponible:', data);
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

testCPRBot();
EOF

show_message "Script de prueba creado: probar-cpr-bot.js"

echo ""
show_info "5. Ejecutando prueba del CPR Bot..."
echo "-------------------------------------"

# Ejecutar prueba
node probar-cpr-bot.js

echo ""
echo "========================================"
show_info "🫀 CPR BOT CONFIGURADO EXITOSAMENTE"
echo "========================================"
echo ""
show_info "📱 Para probar el CPR Bot:"
echo "   1. Abre: https://t.me/cpr_itv_bot"
echo "   2. Envía: /start"
echo "   3. Prueba: /cpr_adulto"
echo "   4. Prueba: /emergencia"
echo ""
show_info "🫀 Comandos de Emergencia:"
echo "   /cpr_adulto - Instrucciones CPR para adultos"
echo "   /cpr_nino - Instrucciones CPR para niños"
echo "   /cpr_bebe - Instrucciones CPR para bebés"
echo "   /emergencia - Protocolo de emergencia médica"
echo "   /primeros_auxilios - Primeros auxilios básicos"
echo "   /contacto_emergencia - Contactos de emergencia"
echo ""
show_info "🏥 Integración Médica:"
echo "   /clinic_info - Información de Clínica Vaser"
echo "   /dr_ignacio - Dr. Ignacio Tapia Vargas"
echo ""
show_info "📞 Emergencias: +591 69674560"
echo ""
show_message "¡CPR Bot listo para emergencias médicas! 🫀🚨"
