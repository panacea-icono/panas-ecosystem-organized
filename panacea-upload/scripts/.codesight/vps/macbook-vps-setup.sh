#!/bin/bash

# =====================================================
# 🖥️ MACBOOK VPS SETUP - ECOSISTEMA PANAS
# =====================================================
# 
# Script para automatizar la configuración del VPS
# desde MacBook al VPS 31.97.166.138
# 
# ⚠️  IMPORTANTE: Ejecutar desde MacBook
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
# 📋 VARIABLES DE CONFIGURACIÓN
# =====================================================

# VPS Configuration
VPS_IP="31.97.166.138"
VPS_USER="root"
VPS_HOSTNAME="srv867213.hstgr.cloud"

# Local Configuration
LOCAL_SCRIPTS_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/scripts/.codesight/vps"
LOCAL_CONFIG_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/config"
LOCAL_ENV_FILE="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/.env.general"

# VPS Remote Paths
VPS_ROOT="/opt/panas"
VPS_SCRIPTS="$VPS_ROOT/scripts"
VPS_CONFIG="$VPS_ROOT/config"
VPS_BACKUPS="$VPS_ROOT/backups"

# SSH Configuration
SSH_KEY_PATH="$HOME/.ssh/id_rsa"
SSH_CONFIG_FILE="$HOME/.ssh/config"

# =====================================================
# 🔍 VERIFICACIONES INICIALES
# =====================================================

check_prerequisites() {
    log "Verificando prerequisitos..."
    
    # Verificar SSH
    if ! command -v ssh &> /dev/null; then
        error "SSH no está instalado"
        exit 1
    fi
    
    # Verificar SCP
    if ! command -v scp &> /dev/null; then
        error "SCP no está instalado"
        exit 1
    fi
    
    # Verificar conexión a internet
    if ! ping -c 1 8.8.8.8 &> /dev/null; then
        error "No hay conexión a internet"
        exit 1
    fi
    
    log "Prerequisitos verificados correctamente"
}

check_ssh_key() {
    log "Verificando clave SSH..."
    
    if [ ! -f "$SSH_KEY_PATH" ]; then
        warn "Clave SSH no encontrada, generando nueva..."
        ssh-keygen -t rsa -b 4096 -f "$SSH_KEY_PATH" -N "" -C "panas-vps-setup"
        log "Clave SSH generada: $SSH_KEY_PATH"
    else
        log "Clave SSH encontrada: $SSH_KEY_PATH"
    fi
    
    # Mostrar clave pública para copiar al VPS
    echo -e "${CYAN}🔑 Clave SSH pública:${NC}"
    cat "$SSH_KEY_PATH.pub"
    echo
    warn "IMPORTANTE: Copia esta clave pública al VPS si es necesario"
}

test_vps_connection() {
    log "Probando conexión al VPS..."
    
    if ssh -o ConnectTimeout=10 -o BatchMode=yes "$VPS_USER@$VPS_IP" exit 2>/dev/null; then
        log "Conexión SSH exitosa al VPS"
        return 0
    else
        warn "No se pudo conectar al VPS por SSH"
        warn "Asegúrate de que:"
        warn "1. El VPS esté ejecutándose"
        warn "2. SSH esté habilitado en el puerto 22"
        warn "3. La clave SSH esté configurada correctamente"
        warn "4. El firewall permita conexiones SSH"
        
        read -p "¿Quieres continuar de todos modos? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
        return 1
    fi
}

# =====================================================
# 🔧 CONFIGURACIÓN DE SSH
# =====================================================

setup_ssh_config() {
    log "Configurando SSH config..."
    
    # Crear directorio .ssh si no existe
    mkdir -p "$HOME/.ssh"
    chmod 700 "$HOME/.ssh"
    
    # Crear o actualizar configuración SSH
    if [ ! -f "$SSH_CONFIG_FILE" ]; then
        touch "$SSH_CONFIG_FILE"
        chmod 600 "$SSH_CONFIG_FILE"
    fi
    
    # Agregar configuración para el VPS PANAS si no existe
    if ! grep -q "Host panas-vps" "$SSH_CONFIG_FILE"; then
        cat >> "$SSH_CONFIG_FILE" << EOF

# PANAS VPS Configuration
Host panas-vps
    HostName $VPS_IP
    User $VPS_USER
    Port 22
    IdentityFile $SSH_KEY_PATH
    IdentitiesOnly yes
    ServerAliveInterval 60
    ServerAliveCountMax 3
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
EOF
        log "Configuración SSH agregada para panas-vps"
    else
        log "Configuración SSH ya existe para panas-vps"
    fi
    
    # Probar conexión con alias
    if ssh -o ConnectTimeout=5 panas-vps exit 2>/dev/null; then
        log "Conexión SSH con alias exitosa"
    else
        warn "No se pudo conectar con alias SSH"
    fi
}

# =====================================================
# 📁 PREPARACIÓN DE ARCHIVOS
# =====================================================

prepare_local_files() {
    log "Preparando archivos locales..."
    
    # Verificar que los directorios existen
    if [ ! -d "$LOCAL_SCRIPTS_DIR" ]; then
        error "Directorio de scripts no encontrado: $LOCAL_SCRIPTS_DIR"
        exit 1
    fi
    
    if [ ! -d "$LOCAL_CONFIG_DIR" ]; then
        error "Directorio de configuración no encontrado: $LOCAL_CONFIG_DIR"
        exit 1
    fi
    
    if [ ! -f "$LOCAL_ENV_FILE" ]; then
        error "Archivo .env.general no encontrado: $LOCAL_ENV_FILE"
        exit 1
    fi
    
    # Crear directorio temporal para archivos comprimidos
    TEMP_DIR="/tmp/panas-vps-setup-$(date +%s)"
    mkdir -p "$TEMP_DIR"
    
    log "Archivos locales preparados"
}

# =====================================================
# 📦 TRANSFERENCIA DE ARCHIVOS
# =====================================================

transfer_files() {
    log "Transfiriendo archivos al VPS..."
    
    # Crear directorio temporal en VPS
    ssh panas-vps "mkdir -p /tmp/panas-setup"
    
    # Transferir scripts principales
    log "Transfiriendo scripts de configuración..."
    scp "$LOCAL_SCRIPTS_DIR/setup-vps-ubuntu24.sh" panas-vps:/tmp/panas-setup/
    scp "$LOCAL_SCRIPTS_DIR/firewall-security.sh" panas-vps:/tmp/panas-setup/
    scp "$LOCAL_SCRIPTS_DIR/docker-compose-setup.sh" panas-vps:/tmp/panas-setup/
    scp "$LOCAL_SCRIPTS_DIR/backup-automation.sh" panas-vps:/tmp/panas-setup/
    scp "$LOCAL_SCRIPTS_DIR/n8n-automation-setup.sh" panas-vps:/tmp/panas-setup/
    
    # Transferir archivo de configuración
    log "Transfiriendo configuración..."
    scp "$LOCAL_ENV_FILE" panas-vps:/tmp/panas-setup/.env.general
    
    # Hacer scripts ejecutables
    ssh panas-vps "chmod +x /tmp/panas-setup/*.sh"
    
    log "Archivos transferidos correctamente"
}

# =====================================================
# 🚀 EJECUCIÓN DE CONFIGURACIÓN
# =====================================================

execute_vps_setup() {
    log "Ejecutando configuración del VPS..."
    
    # Crear script maestro de configuración
    ssh panas-vps 'cat > /tmp/panas-setup/configure-vps.sh << "EOF"
#!/bin/bash

set -e

echo "=============================================="
echo "  🖥️  PANAS VPS CONFIGURATION STARTING  🖥️"
echo "=============================================="

# Variables
VPS_ROOT="/opt/panas"
SETUP_DIR="/tmp/panas-setup"

# Crear estructura de directorios
echo "📁 Creando estructura de directorios..."
mkdir -p $VPS_ROOT/{scripts,config,backups,logs,data}
mkdir -p $VPS_ROOT/scripts/.codesight/vps

# Copiar archivos a ubicaciones finales
echo "📋 Copiando archivos de configuración..."
cp $SETUP_DIR/.env.general $VPS_ROOT/config/
cp $SETUP_DIR/*.sh $VPS_ROOT/scripts/.codesight/vps/

# Hacer scripts ejecutables
chmod +x $VPS_ROOT/scripts/.codesight/vps/*.sh

# Crear enlaces simbólicos para fácil acceso
ln -sf $VPS_ROOT/scripts/.codesight/vps/setup-vps-ubuntu24.sh /usr/local/bin/panas-setup
ln -sf $VPS_ROOT/scripts/.codesight/vps/firewall-security.sh /usr/local/bin/panas-security
ln -sf $VPS_ROOT/scripts/.codesight/vps/docker-compose-setup.sh /usr/local/bin/panas-docker
ln -sf $VPS_ROOT/scripts/.codesight/vps/backup-automation.sh /usr/local/bin/panas-backup
ln -sf $VPS_ROOT/scripts/.codesight/vps/n8n-automation-setup.sh /usr/local/bin/panas-n8n

echo "✅ Archivos copiados y enlaces creados"
echo "🚀 Listo para ejecutar configuración del VPS"
echo "=============================================="
EOF'

    # Hacer ejecutable y ejecutar
    ssh panas-vps "chmod +x /tmp/panas-setup/configure-vps.sh && /tmp/panas-setup/configure-vps.sh"
    
    log "Configuración base del VPS completada"
}

# =====================================================
# 🔄 MENÚ INTERACTIVO DE CONFIGURACIÓN
# =====================================================

show_setup_menu() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🖥️  PANAS VPS SETUP MENU  🖥️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    echo -e "${CYAN}Selecciona una opción:${NC}"
    echo
    echo -e "${YELLOW}1.${NC} 🔧 Setup VPS Ubuntu 24.04 (Completo)"
    echo -e "${YELLOW}2.${NC} 🛡️  Firewall & Security"
    echo -e "${YELLOW}3.${NC} 🐳 Docker & Docker Compose"
    echo -e "${YELLOW}4.${NC} 💾 Backup Automation"
    echo -e "${YELLOW}5.${NC} 🤖 N8N Automation Setup"
    echo -e "${YELLOW}6.${NC} 🔄 Ejecutar todo automáticamente"
    echo -e "${YELLOW}7.${NC} 📊 Verificar estado del VPS"
    echo -e "${YELLOW}8.${NC} 🔍 Ver logs del VPS"
    echo -e "${YELLOW}9.${NC} 🚪 Salir"
    echo
}

execute_setup_option() {
    local option=$1
    
    case $option in
        1)
            log "Ejecutando Setup VPS Ubuntu 24.04..."
            ssh panas-vps "panas-setup"
            ;;
        2)
            log "Ejecutando Firewall & Security..."
            ssh panas-vps "panas-security"
            ;;
        3)
            log "Ejecutando Docker & Docker Compose..."
            ssh panas-vps "panas-docker"
            ;;
        4)
            log "Ejecutando Backup Automation..."
            ssh panas-vps "panas-backup setup"
            ;;
        5)
            log "Ejecutando N8N Automation Setup..."
            ssh panas-vps "panas-n8n"
            ;;
        6)
            log "Ejecutando configuración completa automática..."
            ssh panas-vps "
                echo '🔧 Paso 1/5: Setup VPS Ubuntu 24.04...' && panas-setup &&
                echo '🛡️  Paso 2/5: Firewall & Security...' && panas-security &&
                echo '🐳 Paso 3/5: Docker & Docker Compose...' && panas-docker &&
                echo '💾 Paso 4/5: Backup Automation...' && panas-backup setup &&
                echo '🤖 Paso 5/5: N8N Automation Setup...' && panas-n8n &&
                echo '✅ Configuración completa finalizada!'
            "
            ;;
        7)
            log "Verificando estado del VPS..."
            ssh panas-vps "
                echo '=== VPS STATUS ==='
                echo 'Hostname:' \$(hostname)
                echo 'IP:' \$(curl -s ifconfig.me)
                echo 'OS:' \$(cat /etc/os-release | grep PRETTY_NAME)
                echo 'Uptime:' \$(uptime)
                echo 'Disk:' \$(df -h / | tail -1)
                echo 'Memory:' \$(free -h | grep Mem)
                echo 'Services:' \$(systemctl is-active nginx postgresql redis-server docker 2>/dev/null || echo 'Services not installed yet')
                echo 'Docker:' \$(docker --version 2>/dev/null || echo 'Docker not installed')
                echo 'N8N:' \$(pm2 list 2>/dev/null | grep panas-n8n || echo 'N8N not configured')
            "
            ;;
        8)
            log "Mostrando logs del VPS..."
            ssh panas-vps "
                echo '=== RECENT LOGS ==='
                echo 'System logs (last 20 lines):'
                tail -20 /var/log/syslog
                echo
                echo 'PANAS logs (if exists):'
                ls -la /opt/panas/logs/ 2>/dev/null || echo 'No PANAS logs yet'
                tail -20 /opt/panas/logs/*.log 2>/dev/null || echo 'No log files found'
            "
            ;;
        9)
            log "Saliendo..."
            exit 0
            ;;
        *)
            warn "Opción no válida"
            ;;
    esac
}

# =====================================================
# 📊 MONITOREO Y VERIFICACIÓN
# =====================================================

monitor_vps() {
    log "Iniciando monitoreo del VPS..."
    
    while true; do
        clear
        echo -e "${PURPLE}============================================${NC}"
        echo -e "${PURPLE}  📊 PANAS VPS MONITOR  📊${NC}"
        echo -e "${PURPLE}============================================${NC}"
        echo
        
        # Obtener información del VPS
        ssh panas-vps "
            echo -e '${CYAN}🖥️  VPS INFORMATION:${NC}'
            echo 'Hostname: ' \$(hostname)
            echo 'IP: ' \$(curl -s ifconfig.me 2>/dev/null || echo 'N/A')
            echo 'Uptime: ' \$(uptime | awk '{print \$3,\$4}' | sed 's/,//')
            echo
            
            echo -e '${CYAN}💾 SYSTEM RESOURCES:${NC}'
            echo 'CPU: ' \$(top -bn1 | grep 'Cpu(s)' | awk '{print \$2}' | cut -d'%' -f1)% usage
            echo 'Memory: ' \$(free | grep Mem | awk '{printf \"%.1f%%\", \$3/\$2 * 100.0}')
            echo 'Disk: ' \$(df / | tail -1 | awk '{print \$5}')
            echo
            
            echo -e '${CYAN}🔧 SERVICES STATUS:${NC}'
            systemctl is-active nginx postgresql redis-server docker 2>/dev/null | head -10 || echo 'Services not configured yet'
            echo
            
            echo -e '${CYAN}🐳 DOCKER STATUS:${NC}'
            docker ps --format 'table {{.Names}}\\t{{.Status}}\\t{{.Ports}}' 2>/dev/null | head -10 || echo 'Docker not running'
            echo
            
            echo -e '${CYAN}🤖 N8N STATUS:${NC}'
            pm2 list 2>/dev/null | grep panas-n8n || echo 'N8N not configured'
        "
        
        echo
        echo -e "${YELLOW}Presiona Ctrl+C para salir del monitor${NC}"
        sleep 30
    done
}

# =====================================================
# 🔄 SINCRONIZACIÓN DE ARCHIVOS
# =====================================================

sync_files() {
    log "Sincronizando archivos con el VPS..."
    
    # Sincronizar scripts
    rsync -avz --delete "$LOCAL_SCRIPTS_DIR/" panas-vps:/opt/panas/scripts/.codesight/vps/
    
    # Sincronizar configuración
    rsync -avz --delete "$LOCAL_CONFIG_DIR/" panas-vps:/opt/panas/config/
    
    # Sincronizar archivo de entorno
    scp "$LOCAL_ENV_FILE" panas-vps:/opt/panas/config/.env.general
    
    # Hacer scripts ejecutables
    ssh panas-vps "chmod +x /opt/panas/scripts/.codesight/vps/*.sh"
    
    log "Archivos sincronizados correctamente"
}

# =====================================================
# 📋 BACKUP Y RESTAURACIÓN
# =====================================================

backup_vps() {
    log "Creando backup del VPS..."
    
    BACKUP_DIR="$HOME/Desktop/PANAS-VPS-Backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    
    # Backup de configuraciones
    scp -r panas-vps:/opt/panas/config/ "$BACKUP_DIR/"
    scp -r panas-vps:/opt/panas/scripts/ "$BACKUP_DIR/"
    
    # Backup de logs
    ssh panas-vps "tar -czf /tmp/panas-logs.tar.gz /opt/panas/logs/ /var/log/panas/ 2>/dev/null || true"
    scp panas-vps:/tmp/panas-logs.tar.gz "$BACKUP_DIR/"
    
    # Backup de base de datos (si existe)
    ssh panas-vps "pg_dump -U panas_user panas_ecosystem > /tmp/panas-db.sql 2>/dev/null || true"
    scp panas-vps:/tmp/panas-db.sql "$BACKUP_DIR/" 2>/dev/null || true
    
    # Limpiar archivos temporales
    ssh panas-vps "rm -f /tmp/panas-logs.tar.gz /tmp/panas-db.sql"
    
    log "Backup creado en: $BACKUP_DIR"
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🖥️  MACBOOK VPS SETUP - ECOSISTEMA PANAS  🖥️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    # Verificaciones iniciales
    check_prerequisites
    check_ssh_key
    setup_ssh_config
    
    # Probar conexión
    if test_vps_connection; then
        log "Conexión establecida correctamente"
    else
        warn "Problemas de conexión detectados"
    fi
    
    # Preparar y transferir archivos
    prepare_local_files
    transfer_files
    execute_vps_setup
    
    # Mostrar menú interactivo
    while true; do
        show_setup_menu
        read -p "Selecciona una opción (1-9): " option
        
        if [[ "$option" =~ ^[1-9]$ ]]; then
            execute_setup_option $option
            
            if [ $option -eq 9 ]; then
                break
            fi
            
            echo
            read -p "Presiona Enter para continuar..."
        else
            warn "Opción no válida. Por favor selecciona 1-9."
        fi
    done
}

# =====================================================
# 📋 MENÚ DE OPCIONES AVANZADAS
# =====================================================

show_advanced_menu() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🔧 OPCIONES AVANZADAS  🔧${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    echo -e "${CYAN}Opciones disponibles:${NC}"
    echo
    echo -e "${YELLOW}1.${NC} 🔄 Sincronizar archivos con VPS"
    echo -e "${YELLOW}2.${NC} 💾 Crear backup del VPS"
    echo -e "${YELLOW}3.${NC} 📊 Monitorear VPS en tiempo real"
    echo -e "${YELLOW}4.${NC} 🔍 Ejecutar comando personalizado"
    echo -e "${YELLOW}5.${NC} 🚪 Volver al menú principal"
    echo
}

execute_advanced_option() {
    local option=$1
    
    case $option in
        1)
            sync_files
            ;;
        2)
            backup_vps
            ;;
        3)
            monitor_vps
            ;;
        4)
            read -p "Ingresa el comando a ejecutar en el VPS: " custom_command
            ssh panas-vps "$custom_command"
            ;;
        5)
            return 0
            ;;
        *)
            warn "Opción no válida"
            ;;
    esac
}

# =====================================================
# 🎯 FUNCIÓN DE AYUDA
# =====================================================

show_help() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  📖 AYUDA - MACBOOK VPS SETUP  📖${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    echo -e "${CYAN}DESCRIPCIÓN:${NC}"
    echo "Este script automatiza la configuración del VPS del ecosistema PANAS"
    echo "desde tu MacBook hacia el VPS 31.97.166.138"
    echo
    echo -e "${CYAN}PREREQUISITOS:${NC}"
    echo "• Conexión a internet"
    echo "• SSH instalado en MacBook"
    echo "• Acceso SSH al VPS"
    echo "• VPS con Ubuntu 24.04"
    echo
    echo -e "${CYAN}USO:${NC}"
    echo "./macbook-vps-setup.sh                    # Ejecutar setup completo"
    echo "./macbook-vps-setup.sh --help             # Mostrar esta ayuda"
    echo "./macbook-vps-setup.sh --monitor          # Solo monitoreo"
    echo "./macbook-vps-setup.sh --sync             # Solo sincronización"
    echo "./macbook-vps-setup.sh --backup           # Solo backup"
    echo
    echo -e "${CYAN}CONFIGURACIÓN SSH:${NC}"
    echo "El script configura automáticamente SSH con el alias 'panas-vps'"
    echo "para facilitar la conexión al VPS."
    echo
    echo -e "${CYAN}ARCHIVOS TRANSFERIDOS:${NC}"
    echo "• Scripts de configuración del VPS"
    echo "• Archivo de configuración .env.general"
    echo "• Estructura de directorios PANAS"
    echo
    echo -e "${CYAN}SERVICIOS CONFIGURADOS:${NC}"
    echo "• Ubuntu 24.04 setup completo"
    echo "• Docker y Docker Compose"
    echo "• Nginx, PostgreSQL, Redis"
    echo "• Firewall y seguridad"
    echo "• Backups automáticos"
    echo "• N8N para automatización"
    echo
}

# =====================================================
# 🚀 PUNTO DE ENTRADA PRINCIPAL
# =====================================================

# Verificar argumentos de línea de comandos
case "${1:-}" in
    --help|-h)
        show_help
        exit 0
        ;;
    --monitor)
        setup_ssh_config
        monitor_vps
        exit 0
        ;;
    --sync)
        setup_ssh_config
        sync_files
        exit 0
        ;;
    --backup)
        setup_ssh_config
        backup_vps
        exit 0
        ;;
    --advanced)
        setup_ssh_config
        while true; do
            show_advanced_menu
            read -p "Selecciona una opción (1-5): " option
            if [[ "$option" =~ ^[1-5]$ ]]; then
                if execute_advanced_option $option; then
                    break
                fi
            else
                warn "Opción no válida"
            fi
        done
        exit 0
        ;;
    *)
        main
        ;;
esac
