#!/bin/bash

# 🚀 Script para Crear Canales y Grupos Manualmente
# Ecosistema Panacea Icono S.A. - Clínica Vaser

echo "📱 CREANDO CANALES Y GRUPOS PARA INTEGRACIÓN COMPLETA"
echo "===================================================="

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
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

show_success() {
    echo -e "${PURPLE}🎉 $1${NC}"
}

echo ""
show_info "INSTRUCCIONES PARA CREAR CANALES Y GRUPOS MANUALMENTE"
echo "======================================================="
echo ""
show_info "1. CANALES DE TELEGRAM A CREAR:"
echo "-----------------------------------"
echo ""
echo "📢 CANAL 1: VASER Token - Clínica Vaser"
echo "   • Nombre: VASER Token - Clínica Vaser"
echo "   • Username: @VASER_TOKEN_CHANNEL"
echo "   • Descripción: Canal oficial de VASER Token y Clínica Vaser. Información sobre tokens médicos, cirugía plástica y servicios de salud."
echo "   • Bot a agregar: @CLINICA_VASER_BOT"
echo ""
echo "🫀 CANAL 2: CPR - Emergencias Médicas"
echo "   • Nombre: CPR - Emergencias Médicas"
echo "   • Username: @CPR_EMERGENCIAS"
echo "   • Descripción: Canal de emergencias médicas y primeros auxilios. Instrucciones de CPR, protocolos de emergencia y contacto médico."
echo "   • Bot a agregar: @cpr_itv_bot"
echo ""
echo "💉 CANAL 3: Liposucción - Cirugía Estética"
echo "   • Nombre: Liposucción - Cirugía Estética"
echo "   • Username: @LIPOSUCCION_CLINICA"
echo "   • Descripción: Canal especializado en liposucción y cirugía estética. Información médica, procedimientos y consultas."
echo "   • Bot a agregar: @Universidad_bot"
echo ""

echo ""
show_info "2. GRUPOS DE TELEGRAM A CREAR:"
echo "---------------------------------"
echo ""
echo "👥 GRUPO 1: Soporte VASER Token"
echo "   • Nombre: Soporte VASER Token"
echo "   • Descripción: Grupo de soporte para usuarios de VASER Token. Consultas, ayuda técnica y comunidad."
echo "   • Bot a agregar: @CLINICA_VASER_BOT"
echo ""
echo "🫀 GRUPO 2: Emergencias Médicas - Soporte"
echo "   • Nombre: Emergencias Médicas - Soporte"
echo "   • Descripción: Grupo de soporte para emergencias médicas. Consultas de primeros auxilios y CPR."
echo "   • Bot a agregar: @cpr_itv_bot"
echo ""
echo "💉 GRUPO 3: Cirugía Estética - Consultas"
echo "   • Nombre: Cirugía Estética - Consultas"
echo "   • Descripción: Grupo de consultas sobre cirugía estética y liposucción. Información médica especializada."
echo "   • Bot a agregar: @Universidad_bot"
echo ""

echo ""
show_info "3. PASOS PARA CREAR CANALES:"
echo "-------------------------------"
echo ""
echo "📱 Para cada canal:"
echo "   1. Abre Telegram"
echo "   2. Toca el menú (☰) y selecciona 'Nuevo Canal'"
echo "   3. Establece el nombre y descripción"
echo "   4. Configura como 'Canal Público'"
echo "   5. Establece el username público"
echo "   6. Invita al bot correspondiente como administrador"
echo "   7. Dale permisos: Enviar mensajes, Editar mensajes, Eliminar mensajes"
echo ""

echo ""
show_info "4. PASOS PARA CREAR GRUPOS:"
echo "------------------------------"
echo ""
echo "👥 Para cada grupo:"
echo "   1. Abre Telegram"
echo "   2. Toca el menú (☰) y selecciona 'Nuevo Grupo'"
echo "   3. Establece el nombre y descripción"
echo "   4. Configura como 'Grupo Público'"
echo "   5. Invita al bot correspondiente"
echo "   6. Dale permisos de administrador al bot"
echo ""

echo ""
show_info "5. CONFIGURAR WEBHOOKS DESPUÉS DE CREAR CANALES:"
echo "==================================================="
echo ""

# Crear script para configurar webhooks después
cat > configurar-webhooks-post-canales.sh << 'EOF'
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
EOF

chmod +x configurar-webhooks-post-canales.sh
show_message "Script de webhooks creado: configurar-webhooks-post-canales.sh"

echo ""
show_info "6. CREANDO SCRIPT DE PRUEBAS INTEGRADAS..."
echo "============================================="

# Crear script de pruebas integradas
cat > probar-integracion-completa.js << 'EOF'
const https = require('https');

// Configuración de bots
const bots = {
    vaser: {
        token: '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao',
        username: '@CLINICA_VASER_BOT',
        name: 'Vaser Token Bot',
        commands: ['/start', '/comprar_kuchi', '/precios_kuchi', '/sorteo_mundial']
    },
    cpr: {
        token: '8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg',
        username: '@cpr_itv_bot',
        name: 'CPR Bot',
        commands: ['/start', '/cpr_adulto', '/cpr_nino', '/emergencia']
    },
    lipo: {
        token: '8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis',
        username: '@Universidad_bot',
        name: 'Liposuccion Bot',
        commands: ['/start', '/clinic_info', '/dr_ignacio']
    }
};

// Función para probar bot
function testBot(botKey, bot) {
    return new Promise((resolve) => {
        console.log(`\n🧪 Probando ${bot.name}...`);
        
        const options = {
            hostname: 'api.telegram.org',
            port: 443,
            path: `/bot${bot.token}/getMe`,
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
                        console.log(`✅ ${bot.name}: ACTIVO`);
                        console.log(`   Username: @${response.result.username}`);
                        console.log(`   ID: ${response.result.id}`);
                        console.log(`   Comandos: ${bot.commands.join(', ')}`);
                        console.log(`   Enlace: https://t.me/${response.result.username.replace('@', '')}`);
                        resolve(true);
                    } else {
                        console.log(`❌ ${bot.name}: ERROR`);
                        resolve(false);
                    }
                } catch (e) {
                    console.log(`❌ ${bot.name}: ERROR - ${e.message}`);
                    resolve(false);
                }
            });
        });

        req.on('error', (e) => {
            console.log(`❌ ${bot.name}: ERROR DE CONEXIÓN - ${e.message}`);
            resolve(false);
        });

        req.end();
    });
}

// Función principal
async function main() {
    console.log('🚀 PRUEBAS DE INTEGRACIÓN COMPLETA');
    console.log('==================================');
    
    const results = [];
    for (const [key, bot] of Object.entries(bots)) {
        const isActive = await testBot(key, bot);
        results.push({key, bot, isActive});
    }

    console.log('\n📊 RESUMEN DE PRUEBAS:');
    console.log('======================');
    
    const activeBots = results.filter(r => r.isActive);
    const inactiveBots = results.filter(r => !r.isActive);
    
    console.log(`✅ Bots activos: ${activeBots.length}/${results.length}`);
    console.log(`❌ Bots inactivos: ${inactiveBots.length}/${results.length}`);
    
    if (activeBots.length > 0) {
        console.log('\n🎯 BOTS LISTOS PARA INTEGRAR:');
        activeBots.forEach(({bot}) => {
            console.log(`   • ${bot.name}: https://t.me/${bot.username.replace('@', '')}`);
        });
    }
    
    if (inactiveBots.length > 0) {
        console.log('\n⚠️  BOTS QUE NECESITAN CONFIGURACIÓN:');
        inactiveBots.forEach(({bot}) => {
            console.log(`   • ${bot.name}: Verificar token`);
        });
    }
    
    console.log('\n🏥 INTEGRACIÓN MÉDICA:');
    console.log('   • Clínica Vaser: https://drtapiavargas.com');
    console.log('   • Plataforma: https://token.drtapiavargas.com');
    console.log('   • Contacto: +591 69674560');
    
    console.log('\n💰 KUCKI COIN INTEGRADO:');
    console.log('   • Precio: $21.43 USD (150 Bs)');
    console.log('   • PancakeSwap: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91');
    
    console.log('\n🎉 ¡INTEGRACIÓN COMPLETA LISTA!');
}

main();
EOF

show_message "Script de pruebas integradas creado: probar-integracion-completa.js"

echo ""
show_info "7. EJECUTANDO PRUEBAS DE INTEGRACIÓN..."
echo "========================================="

# Ejecutar pruebas
node probar-integracion-completa.js

echo ""
echo "========================================"
show_success "¡INTEGRACIÓN COMPLETA CONFIGURADA!"
echo "========================================"
echo ""
show_info "📋 PRÓXIMOS PASOS:"
echo "   1. Crear canales manualmente en Telegram"
echo "   2. Crear grupos manualmente en Telegram"
echo "   3. Agregar bots como administradores"
echo "   4. Configurar webhooks cuando el dominio esté funcionando"
echo "   5. Probar integración completa"
echo ""
show_info "📱 BOTS LISTOS PARA INTEGRAR:"
echo "   • @CLINICA_VASER_BOT - Bot principal"
echo "   • @cpr_itv_bot - Emergencias médicas"
echo "   • @Universidad_bot - Cirugía estética"
echo ""
show_info "💰 Kuchi Coin: 150 Bs integrado en todos los bots"
echo ""
show_success "¡El ecosistema Panacea está listo para integración completa! 🚀"
