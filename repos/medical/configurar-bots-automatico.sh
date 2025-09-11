#!/bin/bash

# 🤖 Script de Configuración Automática de Bots de Telegram
# Ecosistema Panacea Icono S.A. - Clínica Vaser

echo "🤖 Configurando Bots de Telegram Panacea Automáticamente"
echo "========================================================"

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

# Configuración de bots
declare -A BOTS
BOTS[vaser]="7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao"
BOTS[plastic]="7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4"
BOTS[lipo]="8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis"
BOTS[kuchiuyas]="7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4"

# URL del servidor (cambiar por tu dominio real)
SERVER_URL="https://token.drtapiavargas.com"
WEBHOOK_URL="$SERVER_URL/wp-json/vaser-telegram-bot/v1/webhook"

# Función para verificar bot
verify_bot() {
    local bot_token=$1
    local bot_name=$2
    
    show_info "Verificando $bot_name..."
    
    response=$(curl -s "https://api.telegram.org/bot$bot_token/getMe")
    
    if echo "$response" | grep -q '"ok":true'; then
        bot_username=$(echo "$response" | grep -o '"username":"[^"]*"' | cut -d'"' -f4)
        bot_id=$(echo "$response" | grep -o '"id":[0-9]*' | cut -d':' -f2)
        show_message "$bot_name está activo: @$bot_username (ID: $bot_id)"
        return 0
    else
        show_error "$bot_name no está disponible: $response"
        return 1
    fi
}

# Función para configurar webhook
setup_webhook() {
    local bot_token=$1
    local bot_name=$2
    
    show_info "Configurando webhook para $bot_name..."
    
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/setWebhook" \
        -d "url=$WEBHOOK_URL")
    
    if echo "$response" | grep -q '"ok":true'; then
        show_message "Webhook configurado para $bot_name"
        return 0
    else
        show_error "Error al configurar webhook para $bot_name: $response"
        return 1
    fi
}

# Función para crear canal y agregar bot
create_channel_and_add_bot() {
    local bot_token=$1
    local bot_name=$2
    local channel_name=$3
    
    show_info "Creando canal $channel_name para $bot_name..."
    
    # Crear canal
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/createChannel" \
        -d "title=$channel_name" \
        -d "description=Canal oficial de $bot_name - Ecosistema Panacea")
    
    if echo "$response" | grep -q '"ok":true'; then
        channel_id=$(echo "$response" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
        show_message "Canal creado: $channel_name (ID: $channel_id)"
        
        # Agregar bot como administrador
        add_bot_to_channel $bot_token $channel_id $bot_name
        return 0
    else
        show_warning "No se pudo crear canal automáticamente: $response"
        show_info "Crea el canal manualmente y agrega el bot como administrador"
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
        -d "can_delete_messages=true")
    
    if echo "$response" | grep -q '"ok":true'; then
        show_message "$bot_name agregado como administrador al canal"
        return 0
    else
        show_warning "No se pudo agregar $bot_name al canal: $response"
        show_info "Agrega manualmente @$(echo $bot_token | cut -d':' -f1) al canal"
        return 1
    fi
}

# Función para enviar mensaje de prueba
send_test_message() {
    local bot_token=$1
    local channel_id=$2
    local bot_name=$3
    
    show_info "Enviando mensaje de prueba con $bot_name..."
    
    message="🧪 <b>PRUEBA AUTOMÁTICA - $bot_name</b>

✅ Bot configurado correctamente
🌐 Servidor: $SERVER_URL
🏥 Clínica Vaser - Dr. Ignacio Tapia Vargas
📍 Calle Colo 526, Sucre, Bolivia

💰 <b>Kuchi Coin - Token Premium</b>
🪙 Precio: \$21.43 USD (150 Bs)
📦 Packs disponibles con descuentos

🎯 <b>Comandos disponibles:</b>
/comprar_kuchi - Comprar Kuchi Coin
/precios_kuchi - Ver precios
/sorteo_mundial - Sorteo Mundial 2026
/dr_ignacio - Dr. Ignacio Tapia Vargas

📞 Contacto: +591 69674560"

    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/sendMessage" \
        -d "chat_id=$channel_id" \
        -d "text=$message" \
        -d "parse_mode=HTML")
    
    if echo "$response" | grep -q '"ok":true'; then
        show_message "Mensaje de prueba enviado con $bot_name"
        return 0
    else
        show_warning "No se pudo enviar mensaje de prueba: $response"
        return 1
    fi
}

# Función para configurar comandos del bot
setup_bot_commands() {
    local bot_token=$1
    local bot_name=$2
    
    show_info "Configurando comandos para $bot_name..."
    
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
    
    response=$(curl -s -X POST "https://api.telegram.org/bot$bot_token/setMyCommands" \
        -H "Content-Type: application/json" \
        -d "{\"commands\": $commands}")
    
    if echo "$response" | grep -q '"ok":true'; then
        show_message "Comandos configurados para $bot_name"
        return 0
    else
        show_warning "No se pudieron configurar comandos: $response"
        return 1
    fi
}

# Función principal
main() {
    echo ""
    show_info "Iniciando configuración automática de bots..."
    echo ""
    
    # Verificar que curl esté disponible
    if ! command -v curl &> /dev/null; then
        show_error "curl no está instalado. Instálalo primero."
        exit 1
    fi
    
    # Verificar que jq esté disponible
    if ! command -v jq &> /dev/null; then
        show_warning "jq no está instalado. Algunas funciones pueden no funcionar correctamente."
    fi
    
    # Contador de bots configurados
    success_count=0
    total_bots=${#BOTS[@]}
    
    # Configurar cada bot
    for bot_key in "${!BOTS[@]}"; do
        bot_token="${BOTS[$bot_key]}"
        bot_name=$(echo "$bot_key" | tr '[:lower:]' '[:upper:]')
        
        echo ""
        show_info "Configurando $bot_name..."
        echo "----------------------------------------"
        
        # Verificar bot
        if verify_bot "$bot_token" "$bot_name"; then
            # Configurar webhook
            if setup_webhook "$bot_token" "$bot_name"; then
                # Configurar comandos
                setup_bot_commands "$bot_token" "$bot_name"
                
                # Crear canal (solo para el bot principal)
                if [ "$bot_key" = "vaser" ]; then
                    create_channel_and_add_bot "$bot_token" "$bot_name" "VASER Token - Clínica Vaser"
                fi
                
                ((success_count++))
            fi
        fi
        
        echo ""
    done
    
    # Resumen final
    echo "========================================"
    echo "📊 RESUMEN DE CONFIGURACIÓN"
    echo "========================================"
    echo ""
    show_info "Bots configurados: $success_count/$total_bots"
    echo ""
    
    if [ $success_count -eq $total_bots ]; then
        show_message "¡Todos los bots configurados exitosamente!"
    elif [ $success_count -gt 0 ]; then
        show_warning "Algunos bots configurados. Revisa los errores arriba."
    else
        show_error "No se pudo configurar ningún bot. Revisa los tokens."
    fi
    
    echo ""
    show_info "🔗 Enlaces para probar:"
    echo "   • Bot Principal: https://t.me/CLINICA_VASER_BOT"
    echo "   • Servidor: $SERVER_URL"
    echo ""
    show_info "🧪 Comandos para probar:"
    echo "   /start - Iniciar bot"
    echo "   /comprar_kuchi - Ver Kuchi Coin a 150 Bs"
    echo "   /precios_kuchi - Ver precios con descuentos"
    echo "   /sorteo_mundial - Sorteo Mundial 2026"
    echo "   /dr_ignacio - Dr. Ignacio Tapia Vargas"
    echo ""
    show_info "📞 Soporte: +591 69674560"
    echo ""
    echo "🎉 ¡Configuración completada!"
}

# Ejecutar función principal
main
