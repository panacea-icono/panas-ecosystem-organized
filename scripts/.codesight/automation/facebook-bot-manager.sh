#!/bin/bash

# =====================================================
# 🤖 FACEBOOK MESSENGER BOT MANAGER - PANAS ECOSYSTEM
# =====================================================
# 
# Gestor completo del bot de Facebook Messenger de Panacea Icono S.A.
# Integra con el ecosistema de automatización PANAS
# 
# 📅 Última actualización: 2024-12-19
# 🔄 Versión: 1.0.0

set -e

# =====================================================
# 🎨 CONFIGURACIÓN Y COLORES
# =====================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# =====================================================
# 📋 CONFIGURACIÓN DEL BOT
# =====================================================

# Bot Configuration
BOT_URL="https://kuchiuyas-bot-backend-35e411c29823.herokuapp.com"
BOT_NAME="KuchiUyas Bot - Panacea Icono S.A."
BOT_VERSION="1.0.0"

# Facebook Configuration
FACEBOOK_APP_ID="${FACEBOOK_APP_ID}"
FACEBOOK_APP_SECRET="${FACEBOOK_APP_SECRET}"
FACEBOOK_PAGE_ACCESS_TOKEN="${FACEBOOK_PAGE_ACCESS_TOKEN}"
FACEBOOK_VERIFY_TOKEN="${FACEBOOK_VERIFY_TOKEN}"

# Heroku Configuration
HEROKU_APP_NAME="kuchiuyas-bot-backend"
HEROKU_API_KEY="${HEROKU_API_KEY}"

# =====================================================
# 🔧 FUNCIONES DE UTILIDAD
# =====================================================

log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"
}

warn() {
    echo -e "${YELLOW}[$(date +'%Y-%m-%d %H:%M:%S')] WARNING: $1${NC}"
}

error() {
    echo -e "${RED}[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: $1${NC}"
}

info() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')] INFO: $1${NC}"
}

# =====================================================
# 🔍 VERIFICACIÓN DEL BOT
# =====================================================

check_bot_status() {
    log "Verificando estado del bot de Facebook Messenger..."
    
    # Verificar health endpoint
    local health_response=$(curl -s "$BOT_URL/health")
    
    if [ $? -eq 0 ]; then
        log "✅ Bot está funcionando correctamente"
        echo "📊 Estado del bot:"
        echo "$health_response" | jq .
        
        # Verificar webhook
        local webhook_response=$(curl -s "$BOT_URL/webhook" -X GET)
        if [ $? -eq 0 ]; then
            log "✅ Webhook accesible"
        else
            warn "⚠️ Webhook no accesible"
        fi
    else
        error "❌ Bot no está respondiendo"
        return 1
    fi
}

# =====================================================
# 📊 MÉTRICAS DEL BOT
# =====================================================

get_bot_metrics() {
    log "Obteniendo métricas del bot..."
    
    # Métricas de Heroku
    info "📈 Métricas de Heroku:"
    heroku ps --app "$HEROKU_APP_NAME"
    
    # Métricas de logs
    info "📋 Últimos logs del bot:"
    heroku logs --tail --app "$HEROKU_APP_NAME" --num 50
    
    # Verificar endpoints
    info "🔍 Verificación de endpoints:"
    curl -s "$BOT_URL/health" | jq .
}

# =====================================================
# 🔄 GESTIÓN DEL BOT
# =====================================================

restart_bot() {
    log "Reiniciando bot de Facebook Messenger..."
    
    heroku restart --app "$HEROKU_APP_NAME"
    
    if [ $? -eq 0 ]; then
        log "✅ Bot reiniciado exitosamente"
        sleep 10
        check_bot_status
    else
        error "❌ Error al reiniciar el bot"
    fi
}

deploy_bot() {
    log "Desplegando bot de Facebook Messenger..."
    
    # Verificar que estamos en el directorio correcto
    if [ ! -f "package.json" ]; then
        error "No se encontró package.json. Asegúrate de estar en el directorio del bot."
        return 1
    fi
    
    # Deploy a Heroku
    git add .
    git commit -m "Deploy bot update - $(date)"
    git push heroku main
    
    if [ $? -eq 0 ]; then
        log "✅ Bot desplegado exitosamente"
        check_bot_status
    else
        error "❌ Error en el despliegue del bot"
    fi
}

# =====================================================
# 🤖 INTEGRACIÓN CON IA
# =====================================================

setup_ai_integration() {
    log "Configurando integración de IA para el bot..."
    
    # Configurar variables de entorno para IA
    heroku config:set OPENAI_API_KEY="$OPENAI_API_KEY" --app "$HEROKU_APP_NAME"
    heroku config:set HUGGINGFACE_TOKEN="$HUGGINGFACE_TOKEN" --app "$HEROKU_APP_NAME"
    
    # Configurar webhook para IA
    cat > bot-ai-config.json << EOF
{
  "ai_services": {
    "openai": {
      "enabled": true,
      "model": "gpt-3.5-turbo",
      "max_tokens": 1000
    },
    "huggingface": {
      "enabled": true,
      "models": [
        "microsoft/DialoGPT-medium",
        "nlptown/bert-base-multilingual-uncased-sentiment"
      ]
    }
  },
  "bot_features": {
    "medical_assistant": true,
    "real_estate_assistant": true,
    "general_chat": true,
    "appointment_scheduling": true
  }
}
EOF
    
    log "✅ Integración de IA configurada"
}

# =====================================================
# 📱 GESTIÓN DE WEBHOOKS
# =====================================================

setup_webhook() {
    log "Configurando webhook de Facebook Messenger..."
    
    # Verificar webhook actual
    local webhook_url="https://graph.facebook.com/v18.0/me/subscribed_apps"
    local verify_token="$FACEBOOK_VERIFY_TOKEN"
    
    info "🔗 URL del webhook: $BOT_URL/webhook"
    info "🔑 Token de verificación: $verify_token"
    
    # Configurar webhook en Facebook
    curl -X POST "$webhook_url" \
        -H "Content-Type: application/json" \
        -d "{
            \"object\": \"page\",
            \"callback_url\": \"$BOT_URL/webhook\",
            \"verify_token\": \"$verify_token\",
            \"fields\": \"messages,messaging_postbacks,messaging_optins\"
        }"
    
    log "✅ Webhook configurado"
}

# =====================================================
# 🔔 NOTIFICACIONES Y ALERTAS
# =====================================================

setup_notifications() {
    log "Configurando notificaciones del bot..."
    
    # Configurar alertas de Heroku
    heroku addons:create newrelic:wayne --app "$HEROKU_APP_NAME"
    
    # Configurar webhooks de notificación
    cat > notification-webhooks.json << EOF
{
  "notifications": {
    "bot_errors": {
      "enabled": true,
      "webhook": "https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK"
    },
    "high_usage": {
      "enabled": true,
      "threshold": 1000,
      "webhook": "https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK"
    },
    "deployment_status": {
      "enabled": true,
      "webhook": "https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK"
    }
  }
}
EOF
    
    log "✅ Notificaciones configuradas"
}

# =====================================================
# 📊 DASHBOARD DEL BOT
# =====================================================

show_bot_dashboard() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🤖 FACEBOOK MESSENGER BOT DASHBOARD  🤖${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    echo -e "${CYAN}📱 INFORMACIÓN DEL BOT:${NC}"
    echo "• Nombre: $BOT_NAME"
    echo "• URL: $BOT_URL"
    echo "• Versión: $BOT_VERSION"
    echo "• Heroku App: $HEROKU_APP_NAME"
    echo
    
    echo -e "${CYAN}🔗 ENDPOINTS DISPONIBLES:${NC}"
    echo "• Health: $BOT_URL/health"
    echo "• Webhook: $BOT_URL/webhook"
    echo
    
    echo -e "${CYAN}🚀 COMANDOS DISPONIBLES:${NC}"
    echo "  status       - Verificar estado del bot"
    echo "  metrics      - Obtener métricas del bot"
    echo "  restart      - Reiniciar el bot"
    echo "  deploy       - Desplegar actualizaciones"
    echo "  ai-setup     - Configurar integración de IA"
    echo "  webhook      - Configurar webhook"
    echo "  notifications - Configurar notificaciones"
    echo "  dashboard    - Mostrar este dashboard"
    echo
    
    echo -e "${CYAN}🤖 FUNCIONALIDADES DEL BOT:${NC}"
    echo "• Asistente médico virtual"
    echo "• Asistente inmobiliario"
    echo "• Chat general inteligente"
    echo "• Programación de citas"
    echo "• Integración con IA (OpenAI + Hugging Face)"
    echo
    
    echo -e "${YELLOW}⚠️  PRÓXIMOS PASOS:${NC}"
    echo "1. Verificar estado del bot"
    echo "2. Configurar integración de IA"
    echo "3. Probar funcionalidades"
    echo "4. Configurar notificaciones"
    echo "5. Monitorear métricas"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local command=${1:-"dashboard"}
    
    case $command in
        "status")
            check_bot_status
            ;;
        "metrics")
            get_bot_metrics
            ;;
        "restart")
            restart_bot
            ;;
        "deploy")
            deploy_bot
            ;;
        "ai-setup")
            setup_ai_integration
            ;;
        "webhook")
            setup_webhook
            ;;
        "notifications")
            setup_notifications
            ;;
        "dashboard"|*)
            show_bot_dashboard
            ;;
    esac
}

# Ejecutar función principal
main "$@"
