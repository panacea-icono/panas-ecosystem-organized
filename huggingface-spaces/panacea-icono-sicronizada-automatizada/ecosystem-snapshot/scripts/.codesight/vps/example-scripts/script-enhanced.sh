#!/bin/bash

# =====================================================
# 🚀 ENHANCED VPS SETUP SCRIPT - PANAS ECOSYSTEM
# =====================================================
# 
# Script mejorado para configuración básica del VPS
# Basado en el script original del usuario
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
# 🔧 CONFIGURACIÓN BÁSICA DEL SISTEMA
# =====================================================

basic_system_setup() {
    log "Iniciando configuración básica del sistema..."
    
    # Actualizar sistema
    log "Actualizando sistema..."
    apt update && apt upgrade -y
    
    # Instalar paquetes esenciales
    log "Instalando paquetes esenciales..."
    apt install -y \
        git \
        curl \
        nano \
        vim \
        htop \
        tree \
        unzip \
        zip \
        wget \
        software-properties-common \
        apt-transport-https \
        ca-certificates \
        gnupg \
        lsb-release
    
    log "Paquetes esenciales instalados correctamente"
}

# =====================================================
# 🐳 INSTALACIÓN DE DOCKER
# =====================================================

install_docker() {
    log "Instalando Docker y Docker Compose..."
    
    # Instalar Docker
    apt install -y docker.io docker-compose
    
    # Habilita e inicia Docker
    systemctl enable docker
    systemctl start docker
    
    # Verificar instalación
    if systemctl is-active --quiet docker; then
        log "Docker instalado y ejecutándose correctamente"
        docker --version
        docker-compose --version
    else
        error "Error al instalar o iniciar Docker"
        exit 1
    fi
    
    # Agregar usuario actual al grupo docker
    usermod -aG docker $USER
    log "Usuario agregado al grupo docker"
}

# =====================================================
# 🔒 CONFIGURACIÓN BÁSICA DE SEGURIDAD
# =====================================================

basic_security() {
    log "Configurando seguridad básica..."
    
    # Configurar UFW básico
    if command -v ufw &> /dev/null; then
        ufw --force reset
        ufw default deny incoming
        ufw default allow outgoing
        ufw allow ssh
        ufw allow 80/tcp
        ufw allow 443/tcp
        ufw --force enable
        log "Firewall UFW configurado"
    else
        warn "UFW no está disponible"
    fi
    
    # Instalar Fail2Ban
    apt install -y fail2ban
    systemctl start fail2ban
    systemctl enable fail2ban
    log "Fail2Ban instalado y configurado"
}

# =====================================================
# 📁 CREACIÓN DE ESTRUCTURA PANAS
# =====================================================

create_panas_structure() {
    log "Creando estructura básica PANAS..."
    
    # Crear directorios principales
    mkdir -p /opt/panas/{scripts,config,backups,logs,data,apps}
    
    # Crear archivo README
    cat > /opt/panas/README.md << 'EOF'
# PANAS Ecosystem VPS

Este VPS está configurado para el ecosistema PANAS.

## Directorios:
- `/opt/panas/scripts/` - Scripts de automatización
- `/opt/panas/config/` - Archivos de configuración
- `/opt/panas/backups/` - Backups del sistema
- `/opt/panas/logs/` - Logs del ecosistema
- `/opt/panas/data/` - Datos de aplicaciones
- `/opt/panas/apps/` - Aplicaciones PANAS

## Comandos útiles:
- `systemctl status docker`
- `docker ps`
- `ufw status`
- `htop`
EOF
    
    log "Estructura PANAS creada en /opt/panas/"
}

# =====================================================
# 🌐 CONFIGURACIÓN BÁSICA DE NGINX
# =====================================================

setup_nginx() {
    log "Configurando Nginx básico..."
    
    # Instalar Nginx
    apt install -y nginx
    
    # Configuración básica
    cat > /etc/nginx/sites-available/panas << 'EOF'
server {
    listen 80 default_server;
    server_name _;
    
    location / {
        return 200 'PANAS VPS is running!';
        add_header Content-Type text/plain;
    }
    
    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }
}
EOF
    
    # Habilitar sitio
    ln -sf /etc/nginx/sites-available/panas /etc/nginx/sites-enabled/
    rm -f /etc/nginx/sites-enabled/default
    
    # Iniciar Nginx
    systemctl start nginx
    systemctl enable nginx
    
    log "Nginx configurado y ejecutándose"
}

# =====================================================
# 📊 VERIFICACIÓN FINAL
# =====================================================

verify_installation() {
    log "Verificando instalación..."
    
    echo -e "\n${CYAN}============================================${NC}"
    echo -e "${CYAN}  📊 VERIFICACIÓN DE INSTALACIÓN  📊${NC}"
    echo -e "${CYAN}============================================${NC}"
    
    # Verificar servicios
    echo -e "\n${YELLOW}🔧 SERVICIOS:${NC}"
    echo "Docker: $(systemctl is-active docker 2>/dev/null && echo '✅ Activo' || echo '❌ Inactivo')"
    echo "Nginx: $(systemctl is-active nginx 2>/dev/null && echo '✅ Activo' || echo '❌ Inactivo')"
    echo "Fail2Ban: $(systemctl is-active fail2ban 2>/dev/null && echo '✅ Activo' || echo '❌ Inactivo')"
    echo "UFW: $(ufw status | head -1 2>/dev/null || echo '❌ No configurado')"
    
    # Verificar Docker
    if command -v docker &> /dev/null; then
        echo -e "\n${YELLOW}🐳 DOCKER:${NC}"
        echo "Versión: $(docker --version)"
        echo "Estado: $(systemctl is-active docker 2>/dev/null && echo '✅ Ejecutándose' || echo '❌ Detenido')"
    fi
    
    # Verificar Nginx
    if command -v nginx &> /dev/null; then
        echo -e "\n${YELLOW}🌐 NGINX:${NC}"
        echo "Versión: $(nginx -v 2>&1)"
        echo "Estado: $(systemctl is-active nginx 2>/dev/null && echo '✅ Ejecutándose' || echo '❌ Detenido')"
    fi
    
    # Verificar estructura PANAS
    echo -e "\n${YELLOW}📁 ESTRUCTURA PANAS:${NC}"
    if [ -d "/opt/panas" ]; then
        echo "✅ Directorio PANAS creado"
        echo "📂 Contenido: $(ls /opt/panas/ | tr '\n' ' ')"
    else
        echo "❌ Directorio PANAS no encontrado"
    fi
    
    # Información del sistema
    echo -e "\n${YELLOW}🖥️  SISTEMA:${NC}"
    echo "Hostname: $(hostname)"
    echo "IP: $(curl -s ifconfig.me 2>/dev/null || echo 'N/A')"
    echo "OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
    echo "Uptime: $(uptime | awk '{print $3,$4}' | sed 's/,//')"
    
    echo -e "\n${GREEN}============================================${NC}"
    echo -e "${GREEN}  ✅ VERIFICACIÓN COMPLETADA  ✅${NC}"
    echo -e "${GREEN}============================================${NC}"
}

# =====================================================
# 📋 RESUMEN FINAL
# =====================================================

show_summary() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🚀 AUTOMATIZACIÓN COMPLETADA  🚀${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    echo -e "${GREEN}✅ Sistema actualizado${NC}"
    echo -e "${GREEN}✅ Docker instalado y ejecutándose${NC}"
    echo -e "${GREEN}✅ Docker Compose instalado${NC}"
    echo -e "${GREEN}✅ Utilidades instaladas${NC}"
    echo -e "${GREEN}✅ Seguridad básica configurada${NC}"
    echo -e "${GREEN}✅ Estructura PANAS creada${NC}"
    echo -e "${GREEN}✅ Nginx configurado${NC}"
    echo
    echo -e "${CYAN}🌐 ACCESO:${NC}"
    echo "HTTP: http://$(curl -s ifconfig.me 2>/dev/null || echo 'VPS_IP')"
    echo "Health: http://$(curl -s ifconfig.me 2>/dev/null || echo 'VPS_IP')/health"
    echo
    echo -e "${CYAN}🔧 COMANDOS ÚTILES:${NC}"
    echo "Ver servicios: systemctl status docker nginx fail2ban"
    echo "Ver Docker: docker ps"
    echo "Ver firewall: ufw status"
    echo "Ver logs: journalctl -f"
    echo "Monitoreo: htop"
    echo
    echo -e "${YELLOW}⚠️  PRÓXIMOS PASOS:${NC}"
    echo "1. Configurar SSL/TLS"
    echo "2. Desplegar aplicaciones PANAS"
    echo "3. Configurar backups automáticos"
    echo "4. Implementar monitoreo avanzado"
    echo
    echo -e "${GREEN}🎉 ¡Automatización completada con éxito!${NC}"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🚀 ENHANCED VPS SETUP - PANAS  🚀${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    basic_system_setup
    install_docker
    basic_security
    create_panas_structure
    setup_nginx
    verify_installation
    show_summary
}

# Ejecutar función principal
main "$@"
