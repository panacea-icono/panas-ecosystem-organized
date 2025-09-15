#!/bin/bash

# =====================================================
# ⚡ QUICK SETUP SCRIPT - VPS PANAS
# =====================================================
# 
# Script para configuración rápida del VPS PANAS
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
# 📋 VARIABLES DE CONFIGURACIÓN
# =====================================================

VPS_IP="31.97.166.138"
VPS_HOSTNAME="srv867213.hstgr.cloud"
PANAS_ROOT="/opt/panas"

# =====================================================
# 🔧 CONFIGURACIÓN RÁPIDA DEL SISTEMA
# =====================================================

quick_system_setup() {
    log "Iniciando configuración rápida del sistema..."
    
    # Actualizar sistema
    log "Actualizando sistema..."
    apt update -y
    apt upgrade -y
    
    # Instalar paquetes esenciales
    log "Instalando paquetes esenciales..."
    apt install -y \
        curl \
        wget \
        git \
        vim \
        nano \
        htop \
        tree \
        unzip \
        zip \
        jq \
        software-properties-common \
        apt-transport-https \
        ca-certificates \
        gnupg \
        lsb-release
    
    log "Paquetes esenciales instalados"
}

# =====================================================
# 🐳 INSTALACIÓN RÁPIDA DE DOCKER
# =====================================================

install_docker_quick() {
    log "Instalando Docker..."
    
    # Instalar Docker
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh
    
    # Agregar usuario al grupo docker
    usermod -aG docker $USER
    
    # Instalar Docker Compose
    curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    
    # Iniciar Docker
    systemctl start docker
    systemctl enable docker
    
    log "Docker instalado y configurado"
}

# =====================================================
# 🔒 CONFIGURACIÓN BÁSICA DE SEGURIDAD
# =====================================================

basic_security_setup() {
    log "Configurando seguridad básica..."
    
    # Configurar UFW
    ufw --force reset
    ufw default deny incoming
    ufw default allow outgoing
    ufw allow ssh
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw --force enable
    
    # Configurar SSH básico
    sed -i 's/#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
    
    # Instalar Fail2Ban
    apt install -y fail2ban
    
    systemctl restart sshd
    systemctl start fail2ban
    systemctl enable fail2ban
    
    log "Seguridad básica configurada"
}

# =====================================================
# 📁 CREACIÓN DE ESTRUCTURA PANAS
# =====================================================

create_panas_structure() {
    log "Creando estructura PANAS..."
    
    # Crear directorios principales
    mkdir -p $PANAS_ROOT/{scripts,config,backups,logs,data,apps}
    mkdir -p $PANAS_ROOT/scripts/.codesight/vps
    
    # Crear archivo de información
    cat > $PANAS_ROOT/README.md << 'EOF'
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
- `systemctl status nginx postgresql redis-server docker`
- `docker ps`
- `ufw status`
- `htop`
EOF
    
    log "Estructura PANAS creada"
}

# =====================================================
# 🌐 CONFIGURACIÓN BÁSICA DE NGINX
# =====================================================

setup_nginx_basic() {
    log "Configurando Nginx básico..."
    
    # Instalar Nginx
    apt install -y nginx
    
    # Configuración básica
    cat > /etc/nginx/sites-available/panas << 'EOF'
server {
    listen 80;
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
# 🗄️ INSTALACIÓN DE POSTGRESQL
# =====================================================

install_postgresql() {
    log "Instalando PostgreSQL..."
    
    # Instalar PostgreSQL
    apt install -y postgresql postgresql-contrib
    
    # Configurar PostgreSQL
    sudo -u postgres psql << 'EOF'
CREATE USER panas_user WITH PASSWORD 'panas_secure_password_2024';
CREATE DATABASE panas_ecosystem OWNER panas_user;
GRANT ALL PRIVILEGES ON DATABASE panas_ecosystem TO panas_user;
\q
EOF
    
    # Iniciar PostgreSQL
    systemctl start postgresql
    systemctl enable postgresql
    
    log "PostgreSQL instalado y configurado"
}

# =====================================================
# 🔴 INSTALACIÓN DE REDIS
# =====================================================

install_redis() {
    log "Instalando Redis..."
    
    # Instalar Redis
    apt install -y redis-server
    
    # Configurar Redis
    sed -i 's/# requirepass foobared/requirepass panas_redis_password_2024/' /etc/redis/redis.conf
    
    # Iniciar Redis
    systemctl start redis-server
    systemctl enable redis-server
    
    log "Redis instalado y configurado"
}

# =====================================================
# 📊 INSTALACIÓN DE MONITOREO BÁSICO
# =====================================================

install_monitoring() {
    log "Instalando herramientas de monitoreo..."
    
    # Instalar herramientas de monitoreo
    apt install -y htop iotop nethogs ncdu
    
    # Crear script de monitoreo
    cat > $PANAS_ROOT/scripts/monitor.sh << 'EOF'
#!/bin/bash

echo "=== PANAS VPS MONITOR ==="
echo "Date: $(date)"
echo "Uptime: $(uptime)"
echo "CPU: $(top -bn1 | grep 'Cpu(s)' | awk '{print $2}' | cut -d'%' -f1)%"
echo "Memory: $(free | grep Mem | awk '{printf \"%.1f%%\", $3/$2 * 100.0}')"
echo "Disk: $(df / | tail -1 | awk '{print $5}')"
echo "Services:"
systemctl is-active nginx postgresql redis-server docker 2>/dev/null || echo "Some services not installed"
echo "Docker:"
docker ps --format "table {{.Names}}\t{{.Status}}" 2>/dev/null || echo "No containers running"
EOF
    
    chmod +x $PANAS_ROOT/scripts/monitor.sh
    
    log "Herramientas de monitoreo instaladas"
}

# =====================================================
# 📝 CONFIGURACIÓN DE LOGS
# =====================================================

setup_logging() {
    log "Configurando sistema de logs..."
    
    # Crear directorio de logs PANAS
    mkdir -p /var/log/panas
    
    # Configurar logrotate para PANAS
    cat > /etc/logrotate.d/panas << 'EOF'
/var/log/panas/*.log {
    daily
    missingok
    rotate 30
    compress
    delaycompress
    notifempty
    create 644 root root
}
EOF
    
    log "Sistema de logs configurado"
}

# =====================================================
# 📊 RESUMEN DE CONFIGURACIÓN
# =====================================================

show_setup_summary() {
    echo
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  ⚡ QUICK SETUP COMPLETED  ⚡${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo
    echo -e "${CYAN}🖥️  VPS INFORMATION:${NC}"
    echo "Hostname: $(hostname)"
    echo "IP: $(curl -s ifconfig.me 2>/dev/null || echo 'N/A')"
    echo "OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
    echo
    echo -e "${CYAN}🔧 SERVICES INSTALLED:${NC}"
    echo "✅ Docker: $(docker --version 2>/dev/null || echo 'Not installed')"
    echo "✅ Nginx: $(systemctl is-active nginx 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo "✅ PostgreSQL: $(systemctl is-active postgresql 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo "✅ Redis: $(systemctl is-active redis-server 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo "✅ Firewall: $(ufw status | head -1)"
    echo
    echo -e "${CYAN}📁 PANAS STRUCTURE:${NC}"
    echo "Root: $PANAS_ROOT"
    echo "Scripts: $PANAS_ROOT/scripts/"
    echo "Config: $PANAS_ROOT/config/"
    echo "Backups: $PANAS_ROOT/backups/"
    echo "Logs: $PANAS_ROOT/logs/"
    echo
    echo -e "${CYAN}🌐 ACCESS POINTS:${NC}"
    echo "HTTP: http://$(curl -s ifconfig.me 2>/dev/null || echo 'VPS_IP')"
    echo "Health: http://$(curl -s ifconfig.me 2>/dev/null || echo 'VPS_IP')/health"
    echo "SSH: ssh root@$(curl -s ifconfig.me 2>/dev/null || echo 'VPS_IP')"
    echo
    echo -e "${CYAN}🔧 USEFUL COMMANDS:${NC}"
    echo "Monitor: $PANAS_ROOT/scripts/monitor.sh"
    echo "Services: systemctl status nginx postgresql redis-server docker"
    echo "Docker: docker ps"
    echo "Firewall: ufw status"
    echo "Logs: tail -f /var/log/panas/*.log"
    echo
    echo -e "${YELLOW}⚠️  NEXT STEPS:${NC}"
    echo "1. Configure SSL certificates"
    echo "2. Deploy PANAS applications"
    echo "3. Setup N8N automation"
    echo "4. Configure backups"
    echo "5. Setup monitoring alerts"
    echo
    echo -e "${GREEN}✅ Quick setup completed successfully!${NC}"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  ⚡ PANAS VPS QUICK SETUP  ⚡${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    quick_system_setup
    install_docker_quick
    basic_security_setup
    create_panas_structure
    setup_nginx_basic
    install_postgresql
    install_redis
    install_monitoring
    setup_logging
    
    show_setup_summary
}

# Ejecutar función principal
main "$@"
