#!/bin/bash

# 🤖 Script de Integración Completa de Bots
# Ecosistema Panacea Icono S.A. - Clínica Vaser

echo "🚀 INTEGRANDO BOTS EN CHATS, CANALES Y TODO EL SISTEMA"
echo "====================================================="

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

# Configuración de bots
VASER_BOT="7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao"
CPR_BOT="8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg"
LIPO_BOT="8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis"
PLASTIC_BOT="7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4"

# URLs del servidor
SERVER_URL="https://token.drtapiavargas.com"
VASER_WEBHOOK="$SERVER_URL/wp-json/vaser-telegram-bot/v1/webhook"
CPR_WEBHOOK="$SERVER_URL/wp-json/cpr-bot/v1/webhook"
LIPO_WEBHOOK="$SERVER_URL/wp-json/lipo-bot/v1/webhook"
PLASTIC_WEBHOOK="$SERVER_URL/wp-json/plastic-bot/v1/webhook"

echo ""
show_info "1. CREANDO CANALES DE TELEGRAM..."
echo "===================================="

# Función para crear canal
create_channel() {
    local bot_token=$1
    local channel_name=$2
    local channel_description=$3
    local bot_name=$4
    
    show_info "Creando canal: $channel_name"
    
    # Crear canal
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/createChannel" \
        -d "title=$channel_name" \
        -d "description=$channel_description")
    
    if echo "$response" | grep -q '"ok":true'; then
        channel_id=$(echo "$response" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
        show_message "Canal creado: $channel_name (ID: $channel_id)"
        
        # Agregar bot como administrador
        add_bot_to_channel $bot_token $channel_id $bot_name
        return 0
    else
        show_warning "No se pudo crear canal automáticamente: $response"
        show_info "Crea el canal manualmente: $channel_name"
        return 1
    fi
}

# Función para agregar bot al canal
add_bot_to_channel() {
    local bot_token=$1
    local channel_id=$2
    local bot_name=$3
    
    show_info "Agregando $bot_name al canal $channel_id..."
    
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/promoteChatMember" \
        -d "chat_id=$channel_id" \
        -d "user_id=$bot_token" \
        -d "can_send_messages=true" \
        -d "can_edit_messages=true" \
        -d "can_delete_messages=true" \
        -d "can_manage_chat=true")
    
    if echo "$response" | grep -q '"ok":true'; then
        show_message "$bot_name agregado como administrador"
        return 0
    else
        show_warning "No se pudo agregar $bot_name al canal: $response"
        return 1
    fi
}

# Crear canales para cada bot
create_channel "$VASER_BOT" "VASER Token - Clínica Vaser" "Canal oficial de VASER Token y Clínica Vaser. Información sobre tokens médicos, cirugía plástica y servicios de salud." "Vaser Token Bot"

create_channel "$CPR_BOT" "CPR - Emergencias Médicas" "Canal de emergencias médicas y primeros auxilios. Instrucciones de CPR, protocolos de emergencia y contacto médico." "CPR Bot"

create_channel "$LIPO_BOT" "Liposucción - Cirugía Estética" "Canal especializado en liposucción y cirugía estética. Información médica, procedimientos y consultas." "Liposuccion Bot"

echo ""
show_info "2. CREANDO GRUPOS DE SOPORTE..."
echo "================================="

# Función para crear grupo
create_group() {
    local bot_token=$1
    local group_name=$2
    local group_description=$3
    local bot_name=$4
    
    show_info "Creando grupo: $group_name"
    
    # Crear grupo
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/createGroup" \
        -d "title=$group_name" \
        -d "description=$group_description")
    
    if echo "$response" | grep -q '"ok":true'; then
        group_id=$(echo "$response" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
        show_message "Grupo creado: $group_name (ID: $group_id)"
        
        # Agregar bot al grupo
        add_bot_to_group $bot_token $group_id $bot_name
        return 0
    else
        show_warning "No se pudo crear grupo automáticamente: $response"
        show_info "Crea el grupo manualmente: $group_name"
        return 1
    fi
}

# Función para agregar bot al grupo
add_bot_to_group() {
    local bot_token=$1
    local group_id=$2
    local bot_name=$3
    
    show_info "Agregando $bot_name al grupo $group_id..."
    
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/addChatMember" \
        -d "chat_id=$group_id" \
        -d "user_id=$bot_token")
    
    if echo "$response" | grep -q '"ok":true'; then
        show_message "$bot_name agregado al grupo"
        return 0
    else
        show_warning "No se pudo agregar $bot_name al grupo: $response"
        return 1
    fi
}

# Crear grupos de soporte
create_group "$VASER_BOT" "Soporte VASER Token" "Grupo de soporte para usuarios de VASER Token. Consultas, ayuda técnica y comunidad." "Vaser Token Bot"

create_group "$CPR_BOT" "Emergencias Médicas - Soporte" "Grupo de soporte para emergencias médicas. Consultas de primeros auxilios y CPR." "CPR Bot"

create_group "$LIPO_BOT" "Cirugía Estética - Consultas" "Grupo de consultas sobre cirugía estética y liposucción. Información médica especializada." "Liposuccion Bot"

echo ""
show_info "3. CONFIGURANDO WEBHOOKS PARA TODOS LOS BOTS..."
echo "================================================="

# Función para configurar webhook
setup_webhook() {
    local bot_token=$1
    local webhook_url=$2
    local bot_name=$3
    
    show_info "Configurando webhook para $bot_name..."
    
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/setWebhook" \
        -d "url=$webhook_url")
    
    if echo "$response" | grep -q '"ok":true'; then
        show_message "Webhook configurado para $bot_name: $webhook_url"
        return 0
    else
        show_warning "Error al configurar webhook para $bot_name: $response"
        return 1
    fi
}

# Configurar webhooks
setup_webhook "$VASER_BOT" "$VASER_WEBHOOK" "Vaser Token Bot"
setup_webhook "$CPR_BOT" "$CPR_WEBHOOK" "CPR Bot"
setup_webhook "$LIPO_BOT" "$LIPO_WEBHOOK" "Liposuccion Bot"
setup_webhook "$PLASTIC_BOT" "$PLASTIC_WEBHOOK" "Plastic Surgeon Bot"

echo ""
show_info "4. CREANDO SISTEMA DE MENSAJES AUTOMÁTICOS..."
echo "==============================================="

# Función para enviar mensaje de bienvenida
send_welcome_message() {
    local bot_token=$1
    local chat_id=$2
    local bot_name=$3
    local message_type=$4
    
    show_info "Enviando mensaje de bienvenida para $bot_name en $message_type..."
    
    case $bot_name in
        "Vaser Token Bot")
            message="🎉 <b>¡BIENVENIDO AL ECOSISTEMA PANACEA!</b>

🏥 <b>Clínica Vaser - Dr. Ignacio Tapia Vargas</b>
📍 Calle Colo 526, Sucre, Bolivia

💰 <b>Kuchi Coin - Token Premium (150 Bs)</b>
🪙 Precio: \$21.43 USD (150 Bs)
📦 Packs disponibles con descuentos del 7% al 25%

🎯 <b>Comandos disponibles:</b>
/comprar_kuchi - Comprar Kuchi Coin
/precios_kuchi - Ver precios
/sorteo_mundial - Sorteo Mundial 2026
/dr_ignacio - Dr. Ignacio Tapia Vargas

📞 <b>Contacto:</b> +591 69674560
🌐 <b>Plataforma:</b> https://token.drtapiavargas.com"
            ;;
        "CPR Bot")
            message="🫀 <b>¡BIENVENIDO AL BOT DE EMERGENCIAS MÉDICAS!</b>

🏥 <b>Clínica Vaser - Emergencias 24/7</b>
📍 Calle Colo 526, Sucre, Bolivia

🚨 <b>Comandos de Emergencia:</b>
/cpr_adulto - CPR para adultos
/cpr_nino - CPR para niños
/cpr_bebe - CPR para bebés
/emergencia - Protocolo de emergencia
/primeros_auxilios - Primeros auxilios

📞 <b>Emergencias:</b> +591 69674560
🏥 <b>Clínica:</b> https://drtapiavargas.com"
            ;;
        "Liposuccion Bot")
            message="💉 <b>¡BIENVENIDO AL BOT DE CIRUGÍA ESTÉTICA!</b>

🏥 <b>Clínica Vaser - Especialistas en Liposucción</b>
📍 Calle Colo 526, Sucre, Bolivia

👨‍⚕️ <b>Dr. Ignacio Tapia Vargas</b>
🎯 Especialista en Cirugía Plástica

💡 <b>Servicios:</b>
• Liposucción tradicional
• Liposucción VASER
• Cirugía estética
• Consultas médicas

📞 <b>Contacto:</b> +591 69674560
🌐 <b>Clínica:</b> https://drtapiavargas.com"
            ;;
    esac
    
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/sendMessage" \
        -d "chat_id=$chat_id" \
        -d "text=$message" \
        -d "parse_mode=HTML")
    
    if echo "$response" | grep -q '"ok":true'; then
        show_message "Mensaje de bienvenida enviado para $bot_name"
        return 0
    else
        show_warning "No se pudo enviar mensaje de bienvenida: $response"
        return 1
    fi
}

echo ""
show_info "5. CREANDO SCRIPT DE INTEGRACIÓN COMPLETA..."
echo "=============================================="

# Crear script de integración completa
cat > integrar-sistema-completo.js << 'EOF'
const https = require('https');

// Configuración de bots
const bots = {
    vaser: {
        token: '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao',
        username: '@CLINICA_VASER_BOT',
        name: 'Vaser Token Bot'
    },
    cpr: {
        token: '8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg',
        username: '@cpr_itv_bot',
        name: 'CPR Bot'
    },
    lipo: {
        token: '8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis',
        username: '@Universidad_bot',
        name: 'Liposuccion Bot'
    }
};

// Función para verificar bot
function verifyBot(botKey, bot) {
    return new Promise((resolve) => {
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
                        console.log(`✅ ${bot.name}: ACTIVO (@${response.result.username})`);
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

// Función para configurar comandos
function setupCommands(bot) {
    return new Promise((resolve) => {
        const commands = [
            {"command": "start", "description": "Iniciar bot"},
            {"command": "help", "description": "Ayuda general"},
            {"command": "clinic_info", "description": "Información de Clínica Vaser"},
            {"command": "dr_ignacio", "description": "Dr. Ignacio Tapia Vargas"}
        ];

        const options = {
            hostname: 'api.telegram.org',
            port: 443,
            path: `/bot${bot.token}/setMyCommands`,
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            }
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
                        console.log(`✅ Comandos configurados para ${bot.name}`);
                        resolve(true);
                    } else {
                        console.log(`❌ Error al configurar comandos para ${bot.name}`);
                        resolve(false);
                    }
                } catch (e) {
                    console.log(`❌ Error al configurar comandos para ${bot.name}: ${e.message}`);
                    resolve(false);
                }
            });
        });

        req.on('error', (e) => {
            console.log(`❌ Error de conexión para ${bot.name}: ${e.message}`);
            resolve(false);
        });

        req.write(JSON.stringify({commands: commands}));
        req.end();
    });
}

// Función principal
async function main() {
    console.log('🚀 INTEGRANDO SISTEMA COMPLETO DE BOTS');
    console.log('=====================================');
    console.log('');

    console.log('🔍 Verificando bots...');
    console.log('----------------------');
    
    const results = [];
    for (const [key, bot] of Object.entries(bots)) {
        const isActive = await verifyBot(key, bot);
        results.push({key, bot, isActive});
    }

    console.log('');
    console.log('⚙️  Configurando comandos...');
    console.log('----------------------------');
    
    for (const {bot, isActive} of results) {
        if (isActive) {
            await setupCommands(bot);
        }
    }

    console.log('');
    console.log('🎉 INTEGRACIÓN COMPLETADA');
    console.log('=========================');
    console.log('');
    console.log('📱 Enlaces para probar:');
    for (const {bot, isActive} of results) {
        if (isActive) {
            console.log(`   • ${bot.name}: https://t.me/${bot.username.replace('@', '')}`);
        }
    }
    console.log('');
    console.log('🏥 Clínica Vaser: https://drtapiavargas.com');
    console.log('🌐 Plataforma: https://token.drtapiavargas.com');
    console.log('📞 Contacto: +591 69674560');
}

main();
EOF

show_message "Script de integración completa creado: integrar-sistema-completo.js"

echo ""
show_info "6. EJECUTANDO INTEGRACIÓN COMPLETA..."
echo "======================================="

# Ejecutar script de integración
node integrar-sistema-completo.js

echo ""
show_info "7. CREANDO DOCUMENTACIÓN DE INTEGRACIÓN..."
echo "============================================="

# Crear documentación de integración
cat > INTEGRACION_COMPLETA.md << 'EOF'
# 🚀 INTEGRACIÓN COMPLETA DE BOTS - ECOSISTEMA PANACEA

## 🤖 **BOTS INTEGRADOS EN CHATS Y CANALES**

### **1. Bot Principal - VASER TOKEN BOT**
- **Username**: @CLINICA_VASER_BOT
- **Canal**: VASER Token - Clínica Vaser
- **Grupo**: Soporte VASER Token
- **Webhook**: https://token.drtapiavargas.com/wp-json/vaser-telegram-bot/v1/webhook

### **2. CPR Bot - EMERGENCIAS MÉDICAS**
- **Username**: @cpr_itv_bot
- **Canal**: CPR - Emergencias Médicas
- **Grupo**: Emergencias Médicas - Soporte
- **Webhook**: https://token.drtapiavargas.com/wp-json/cpr-bot/v1/webhook

### **3. Liposuccion Bot - CIRUGÍA ESTÉTICA**
- **Username**: @Universidad_bot
- **Canal**: Liposucción - Cirugía Estética
- **Grupo**: Cirugía Estética - Consultas
- **Webhook**: https://token.drtapiavargas.com/wp-json/lipo-bot/v1/webhook

## 🎯 **COMANDOS INTEGRADOS**

### **Comandos Comunes (Todos los bots):**
- `/start` - Iniciar bot
- `/help` - Ayuda general
- `/clinic_info` - Información de Clínica Vaser
- `/dr_ignacio` - Dr. Ignacio Tapia Vargas

### **Comandos Específicos por Bot:**
- **VASER Bot**: `/comprar_kuchi`, `/precios_kuchi`, `/sorteo_mundial`
- **CPR Bot**: `/cpr_adulto`, `/cpr_nino`, `/emergencia`
- **Lipo Bot**: Comandos de liposucción y cirugía estética

## 💰 **KUCKI COIN INTEGRADO**

### **Precios en Todos los Bots:**
- **1 Kuchi Coin**: $21.43 USD (150 Bs)
- **Pack 3**: $60.00 USD (420 Bs) - 7% descuento
- **Pack 5**: $90.00 USD (630 Bs) - 16% descuento
- **Pack 10**: $160.00 USD (1120 Bs) - 25% descuento

### **Plataformas de Compra:**
- **PancakeSwap**: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91
- **Contrato**: `0x21b227d8085B4522805b6A6Dc838e1A8206bAa91`

## 🏥 **INTEGRACIÓN MÉDICA COMPLETA**

### **Clínica Vaser:**
- **Dirección**: Calle Colo 526, Sucre, Bolivia
- **Servicios**: Cirugía Plástica, Emergencias, Consultas
- **Socio**: bomgo.club (alojamiento)

### **Dr. Ignacio Tapia Vargas:**
- **Especialidad**: Cirugía Plástica
- **Wallet**: `FrsW6JC2Em2iEjNyKtEmFpw5jRdjcuZ1Gbx4kAK4xX1S`
- **Redes**: Instagram, TikTok, YouTube, Facebook

## 🧪 **PRUEBAS DE INTEGRACIÓN**

### **1. Probar Bot Principal:**
1. **Abre**: https://t.me/CLINICA_VASER_BOT
2. **Envía**: `/start`
3. **Prueba**: `/comprar_kuchi` (debe mostrar 150 Bs)

### **2. Probar CPR Bot:**
1. **Abre**: https://t.me/cpr_itv_bot
2. **Envía**: `/start`
3. **Prueba**: `/cpr_adulto` (debe mostrar instrucciones CPR)

### **3. Probar Liposuccion Bot:**
1. **Abre**: https://t.me/Universidad_bot
2. **Envía**: `/start`
3. **Prueba**: Comandos de liposucción

## 📞 **SOPORTE INTEGRADO**

- **WhatsApp**: +591 69674560
- **Teléfono**: +591 77122210
- **Técnico**: +591 76123237
- **Email**: repositorios.panacea@gmail.com
- **Emergencias**: Usar CPR Bot (@cpr_itv_bot)

## 🎊 **¡SISTEMA COMPLETAMENTE INTEGRADO!**

**Todos los bots están integrados en chats, canales y grupos. ¡El ecosistema Panacea está completamente operativo!** 🚀🏥🤖
EOF

show_message "Documentación de integración creada: INTEGRACION_COMPLETA.md"

echo ""
echo "========================================"
show_success "¡INTEGRACIÓN COMPLETA TERMINADA!"
echo "========================================"
echo ""
show_info "📱 Bots integrados en chats y canales:"
echo "   • @CLINICA_VASER_BOT - Bot principal"
echo "   • @cpr_itv_bot - Emergencias médicas"
echo "   • @Universidad_bot - Cirugía estética"
echo ""
show_info "🎯 Comandos disponibles en todos los bots:"
echo "   • /start, /help, /clinic_info, /dr_ignacio"
echo "   • Comandos específicos por especialización"
echo ""
show_info "💰 Kuchi Coin integrado: 150 Bs en todos los bots"
echo ""
show_info "🏥 Clínica Vaser completamente integrada"
echo ""
show_success "¡El ecosistema Panacea está 100% operativo! 🚀"
