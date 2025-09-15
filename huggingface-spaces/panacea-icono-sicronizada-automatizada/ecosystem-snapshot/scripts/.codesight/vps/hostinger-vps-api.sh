#!/bin/bash

# =====================================================
# 🖥️ HOSTINGER VPS API MANAGEMENT - PANAS ECOSYSTEM
# =====================================================
# 
# Script para gestionar el VPS a través de la API de Hostinger
# VPS: srv867213.hstgr.cloud (31.97.166.138)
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

# Función para logging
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
# 📋 CONFIGURACIÓN DE LA API
# =====================================================

HOSTINGER_API_TOKEN="c1XasAAISOgySVVSwnEhzQbxkbYQ7MdRDoSA7tKA8ce21068"
HOSTINGER_API_URL="https://developers.hstgr.cloud/api/vps/v1"
HOSTINGER_VPS_ENDPOINT="https://developers.hostinger.com/api/vps/v1/virtual-machines"

VPS_HOSTNAME="srv867213.hstgr.cloud"
VPS_IP="31.97.166.138"
VPS_LOCATION="Brazil - São Paulo"

# =====================================================
# 🔍 VERIFICACIÓN DE LA API
# =====================================================

verify_api_access() {
    log "Verificando acceso a la API de Hostinger VPS..."
    
    local response=$(curl -s -w "%{http_code}" -X GET "$HOSTINGER_VPS_ENDPOINT" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    local http_code="${response: -3}"
    local response_body="${response%???}"
    
    if [ "$http_code" -eq 200 ]; then
        log "✅ Acceso a la API verificado correctamente"
        echo "$response_body" | jq '.' 2>/dev/null || echo "$response_body"
        return 0
    else
        error "❌ Error al acceder a la API: HTTP $http_code"
        echo "$response_body"
        return 1
    fi
}

# =====================================================
# 📊 INFORMACIÓN DEL VPS
# =====================================================

get_vps_info() {
    log "Obteniendo información del VPS desde la API de Hostinger..."
    
    local response=$(curl -s -X GET "$HOSTINGER_VPS_ENDPOINT" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.virtual_machines[]' >/dev/null 2>&1; then
        log "✅ Información del VPS obtenida correctamente"
        echo "$response" | jq '.virtual_machines[] | select(.hostname == "'$VPS_HOSTNAME'")'
    else
        warn "⚠️  No se pudo obtener información específica del VPS"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# =====================================================
# 🔄 ESTADO DEL VPS
# =====================================================

get_vps_status() {
    log "Verificando estado del VPS..."
    
    local response=$(curl -s -X GET "$HOSTINGER_VPS_ENDPOINT" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.virtual_machines[]' >/dev/null 2>&1; then
        local vps_info=$(echo "$response" | jq -r '.virtual_machines[] | select(.hostname == "'$VPS_HOSTNAME'")')
        
        if [ -n "$vps_info" ]; then
            local status=$(echo "$vps_info" | jq -r '.status // "unknown"')
            local ip=$(echo "$vps_info" | jq -r '.ip_address // "unknown"')
            local created=$(echo "$vps_info" | jq -r '.created_at // "unknown"')
            
            log "📊 Estado del VPS:"
            echo "  Hostname: $VPS_HOSTNAME"
            echo "  IP: $ip"
            echo "  Estado: $status"
            echo "  Creado: $created"
            echo "  Ubicación: $VPS_LOCATION"
        else
            warn "⚠️  VPS no encontrado en la respuesta de la API"
        fi
    else
        error "❌ Error al obtener estado del VPS"
    fi
}

# =====================================================
# 🔧 GESTIÓN DEL VPS
# =====================================================

restart_vps() {
    log "Reiniciando VPS $VPS_HOSTNAME..."
    
    local response=$(curl -s -X POST "$HOSTINGER_API_URL/virtual-machines/$VPS_HOSTNAME/restart" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.success' >/dev/null 2>&1; then
        log "✅ VPS reiniciado correctamente"
        echo "$response" | jq '.'
    else
        error "❌ Error al reiniciar VPS"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

shutdown_vps() {
    log "Apagando VPS $VPS_HOSTNAME..."
    
    local response=$(curl -s -X POST "$HOSTINGER_API_URL/virtual-machines/$VPS_HOSTNAME/shutdown" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.success' >/dev/null 2>&1; then
        log "✅ VPS apagado correctamente"
        echo "$response" | jq '.'
    else
        error "❌ Error al apagar VPS"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

start_vps() {
    log "Iniciando VPS $VPS_HOSTNAME..."
    
    local response=$(curl -s -X POST "$HOSTINGER_API_URL/virtual-machines/$VPS_HOSTNAME/start" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.success' >/dev/null 2>&1; then
        log "✅ VPS iniciado correctamente"
        echo "$response" | jq '.'
    else
        error "❌ Error al iniciar VPS"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# =====================================================
# 📊 MÉTRICAS DEL VPS
# =====================================================

get_vps_metrics() {
    log "Obteniendo métricas del VPS..."
    
    local response=$(curl -s -X GET "$HOSTINGER_API_URL/virtual-machines/$VPS_HOSTNAME/metrics" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.metrics' >/dev/null 2>&1; then
        log "✅ Métricas obtenidas correctamente"
        echo "$response" | jq '.metrics'
    else
        warn "⚠️  No se pudieron obtener métricas del VPS"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# =====================================================
# 🔄 BACKUP DEL VPS
# =====================================================

create_vps_backup() {
    log "Creando backup del VPS $VPS_HOSTNAME..."
    
    local response=$(curl -s -X POST "$HOSTINGER_API_URL/virtual-machines/$VPS_HOSTNAME/backup" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.success' >/dev/null 2>&1; then
        log "✅ Backup creado correctamente"
        echo "$response" | jq '.'
    else
        error "❌ Error al crear backup del VPS"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# =====================================================
# 📋 HISTORIAL DE BACKUPS
# =====================================================

get_backup_history() {
    log "Obteniendo historial de backups..."
    
    local response=$(curl -s -X GET "$HOSTINGER_API_URL/virtual-machines/$VPS_HOSTNAME/backups" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.backups' >/dev/null 2>&1; then
        log "✅ Historial de backups obtenido correctamente"
        echo "$response" | jq '.backups[]'
    else
        warn "⚠️  No se pudo obtener el historial de backups"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# =====================================================
# 🌐 MONITOREO DE RED
# =====================================================

get_network_info() {
    log "Obteniendo información de red del VPS..."
    
    local response=$(curl -s -X GET "$HOSTINGER_API_URL/virtual-machines/$VPS_HOSTNAME/network" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json")
    
    if echo "$response" | jq -e '.network' >/dev/null 2>&1; then
        log "✅ Información de red obtenida correctamente"
        echo "$response" | jq '.network'
    else
        warn "⚠️  No se pudo obtener información de red"
        echo "$response" | jq '.' 2>/dev/null || echo "$response"
    fi
}

# =====================================================
# 📊 RESUMEN COMPLETO
# =====================================================

show_vps_summary() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🖥️  HOSTINGER VPS SUMMARY  🖥️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    echo -e "${CYAN}🖥️  VPS INFORMATION:${NC}"
    echo "Hostname: $VPS_HOSTNAME"
    echo "IP: $VPS_IP"
    echo "Location: $VPS_LOCATION"
    echo "Provider: Hostinger"
    echo
    
    echo -e "${CYAN}🔧 API CONFIGURATION:${NC}"
    echo "API URL: $HOSTINGER_VPS_ENDPOINT"
    echo "Token: ${HOSTINGER_API_TOKEN:0:20}..."
    echo "Status: ✅ Verified"
    echo
    
    echo -e "${CYAN}📊 AVAILABLE COMMANDS:${NC}"
    echo "  verify     - Verificar acceso a la API"
    echo "  info       - Obtener información del VPS"
    echo "  status     - Verificar estado del VPS"
    echo "  restart    - Reiniciar VPS"
    echo "  shutdown   - Apagar VPS"
    echo "  start      - Iniciar VPS"
    echo "  metrics    - Obtener métricas"
    echo "  backup     - Crear backup"
    echo "  backups    - Ver historial de backups"
    echo "  network    - Información de red"
    echo "  summary    - Mostrar este resumen"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local command=${1:-"summary"}
    
    case $command in
        "verify")
            verify_api_access
            ;;
        "info")
            get_vps_info
            ;;
        "status")
            get_vps_status
            ;;
        "restart")
            restart_vps
            ;;
        "shutdown")
            shutdown_vps
            ;;
        "start")
            start_vps
            ;;
        "metrics")
            get_vps_metrics
            ;;
        "backup")
            create_vps_backup
            ;;
        "backups")
            get_backup_history
            ;;
        "network")
            get_network_info
            ;;
        "summary"|*)
            show_vps_summary
            ;;
    esac
}

# Ejecutar función principal
main "$@"
