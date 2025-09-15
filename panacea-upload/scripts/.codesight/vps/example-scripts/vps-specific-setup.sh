#!/bin/bash

# =====================================================
# 🖥️ VPS SPECIFIC SETUP - PANAS ECOSYSTEM
# =====================================================
# 
# Script específico para tu VPS: srv867213.hstgr.cloud
# Ubicación: Brazil - São Paulo
# IP: 31.97.166.138
# OS: Ubuntu 24.04 with n8n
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
# 📋 VARIABLES ESPECÍFICAS DEL VPS
# =====================================================

VPS_IP="31.97.166.138"
VPS_HOSTNAME="srv867213.hstgr.cloud"
VPS_LOCATION="Brazil - São Paulo"
VPS_OS="Ubuntu 24.04 with n8n"
VPS_PROVIDER="Hostinger"
VPS_USER="root"
VPS_UPTIME="18 días 1 hora"

PANAS_ROOT="/opt/panas"
N8N_PORT="5678"
DOCKER_PORT="2376"

# =====================================================
# 🔍 VERIFICACIÓN INICIAL DEL VPS
# =====================================================

verify_vps_info() {
    log "Verificando información del VPS..."
    
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🖥️  VPS INFORMATION VERIFICATION  🖥️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    
    # Verificar hostname
    local current_hostname=$(hostname)
    if [ "$current_hostname" = "$VPS_HOSTNAME" ]; then
        log "✅ Hostname correcto: $current_hostname"
    else
        warn "⚠️  Hostname diferente: $current_hostname (esperado: $VPS_HOSTNAME)"
    fi
    
    # Verificar IP
    local current_ip=$(curl -s ifconfig.me 2>/dev/null || echo "N/A")
    if [ "$current_ip" = "$VPS_IP" ]; then
        log "✅ IP pública correcta: $current_ip"
    else
        warn "⚠️  IP diferente: $current_ip (esperado: $VPS_IP)"
    fi
    
    # Verificar OS
    local current_os=$(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)
    if [[ "$current_os" == *"Ubuntu 24.04"* ]]; then
        log "✅ OS correcto: $current_os"
    else
        warn "⚠️  OS diferente: $current_os"
    fi
    
    # Verificar N8N
    if command -v n8n &> /dev/null; then
        log "✅ N8N está instalado"
    else
        warn "⚠️  N8N no encontrado"
    fi
    
    # Verificar uptime
    local uptime_info=$(uptime | awk '{print $3,$4}' | sed 's/,//')
    log "📊 Uptime actual: $uptime_info"
    
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  ✅ VPS VERIFICATION COMPLETED  ✅${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo
}

# =====================================================
# 🔧 CONFIGURACIÓN ESPECÍFICA DEL VPS
# =====================================================

configure_vps_specific() {
    log "Configurando VPS específico para PANAS..."
    
    # Configurar hostname
    hostnamectl set-hostname "$VPS_HOSTNAME"
    log "Hostname configurado: $VPS_HOSTNAME"
    
    # Configurar zona horaria (São Paulo)
    timedatectl set-timezone America/Sao_Paulo
    log "Zona horaria configurada: America/Sao_Paulo"
    
    # Configurar locale
    locale-gen pt_BR.UTF-8
    update-locale LANG=pt_BR.UTF-8
    log "Locale configurado: pt_BR.UTF-8"
    
    # Configurar NTP
    apt install -y ntp
    systemctl enable ntp
    systemctl start ntp
    log "NTP configurado para sincronización de tiempo"
    
    # Configurar swap (si es necesario)
    if [ $(free -m | awk 'NR==2{printf "%.0f", $3/$2*100}') -gt 80 ]; then
        log "Configurando swap para optimizar memoria..."
        fallocate -l 2G /swapfile
        chmod 600 /swapfile
        mkswap /swapfile
        swapon /swapfile
        echo '/swapfile none swap sw 0 0' >> /etc/fstab
        log "Swap de 2GB configurado"
    fi
}

# =====================================================
# 🐳 CONFIGURACIÓN DOCKER ESPECÍFICA
# =====================================================

configure_docker_specific() {
    log "Configurando Docker específico para el VPS..."
    
    # Instalar Docker si no está instalado
    if ! command -v docker &> /dev/null; then
        log "Instalando Docker..."
        curl -fsSL https://get.docker.com -o get-docker.sh
        sh get-docker.sh
        rm get-docker.sh
    fi
    
    # Configurar Docker para el VPS
    systemctl enable docker
    systemctl start docker
    
    # Configurar Docker daemon
    cat > /etc/docker/daemon.json << EOF
{
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "10m",
        "max-file": "3"
    },
    "storage-driver": "overlay2",
    "live-restore": true,
    "userland-proxy": false,
    "experimental": false,
    "metrics-addr": "0.0.0.0:9323",
    "default-address-pools": [
        {
            "base": "172.17.0.0/12",
            "size": 24
        }
    ]
}
EOF
    
    # Reiniciar Docker
    systemctl restart docker
    
    # Crear red PANAS
    docker network create panas-network --driver bridge --subnet=172.20.0.0/16
    
    log "Docker configurado específicamente para el VPS"
}

# =====================================================
# 🤖 CONFIGURACIÓN N8N ESPECÍFICA
# =====================================================

configure_n8n_specific() {
    log "Configurando N8N específico para el VPS..."
    
    # Verificar si N8N está instalado
    if ! command -v n8n &> /dev/null; then
        log "Instalando N8N..."
        npm install -g n8n
    fi
    
    # Crear directorio de configuración N8N
    mkdir -p /opt/panas/n8n/{data,config,workflows}
    
    # Configurar N8N
    cat > /opt/panas/n8n/config/n8n.conf << EOF
# N8N Configuration for PANAS VPS
N8N_HOST=0.0.0.0
N8N_PORT=$N8N_PORT
N8N_PROTOCOL=http
N8N_EDITOR_BASE_URL=http://$VPS_IP:$N8N_PORT
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=panas_admin
N8N_BASIC_AUTH_PASSWORD=panas_secure_2024
N8N_USER_FOLDER=/opt/panas/n8n/data
N8N_CUSTOM_EXTENSIONS=/opt/panas/n8n/workflows
N8N_LOG_LEVEL=info
N8N_LOG_OUTPUT=file
N8N_LOG_FILE=/opt/panas/logs/n8n.log
EOF
    
    # Crear usuario para N8N
    useradd -r -s /bin/false n8n
    chown -R n8n:n8n /opt/panas/n8n/
    
    # Configurar N8N como servicio
    cat > /etc/systemd/system/n8n.service << EOF
[Unit]
Description=N8N Workflow Automation
After=network.target

[Service]
Type=simple
User=n8n
WorkingDirectory=/opt/panas/n8n
Environment=NODE_ENV=production
ExecStart=/usr/bin/n8n start
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF
    
    # Habilitar y iniciar N8N
    systemctl daemon-reload
    systemctl enable n8n
    systemctl start n8n
    
    log "N8N configurado específicamente para el VPS"
}

# =====================================================
# 🌐 CONFIGURACIÓN NGINX ESPECÍFICA
# =====================================================

configure_nginx_specific() {
    log "Configurando Nginx específico para el VPS..."
    
    # Instalar Nginx
    apt install -y nginx
    
    # Configuración específica para el VPS
    cat > /etc/nginx/sites-available/panas-vps << EOF
server {
    listen 80;
    server_name $VPS_HOSTNAME $VPS_IP;
    
    # Logs específicos
    access_log /var/log/nginx/panas-vps.access.log;
    error_log /var/log/nginx/panas-vps.error.log;
    
    # Proxy para N8N
    location /n8n/ {
        proxy_pass http://localhost:$N8N_PORT/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
    }
    
    # Proxy para aplicaciones PANAS
    location /orchestrator/ {
        proxy_pass http://localhost:3001/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
    
    # Health check
    location /health {
        access_log off;
        return 200 "healthy - $VPS_HOSTNAME\n";
        add_header Content-Type text/plain;
    }
    
    # Información del VPS
    location /vps-info {
        access_log off;
        return 200 "VPS: $VPS_HOSTNAME\nIP: $VPS_IP\nLocation: $VPS_LOCATION\nOS: $VPS_OS\nUptime: $VPS_UPTIME\n";
        add_header Content-Type text/plain;
    }
    
    # Página principal
    location / {
        return 200 'PANAS VPS is running!\nHostname: $VPS_HOSTNAME\nIP: $VPS_IP\nLocation: $VPS_LOCATION\n';
        add_header Content-Type text/plain;
    }
}
EOF
    
    # Habilitar sitio
    ln -sf /etc/nginx/sites-available/panas-vps /etc/nginx/sites-enabled/
    rm -f /etc/nginx/sites-enabled/default
    
    # Verificar configuración
    nginx -t
    
    # Iniciar Nginx
    systemctl start nginx
    systemctl enable nginx
    
    log "Nginx configurado específicamente para el VPS"
}

# =====================================================
# 🛡️ CONFIGURACIÓN DE SEGURIDAD ESPECÍFICA
# =====================================================

configure_security_specific() {
    log "Configurando seguridad específica para el VPS..."
    
    # Configurar UFW específico
    ufw --force reset
    ufw default deny incoming
    ufw default allow outgoing
    
    # Permitir servicios específicos
    ufw allow ssh
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw allow $N8N_PORT/tcp  # N8N
    ufw allow $DOCKER_PORT/tcp  # Docker
    
    # Habilitar UFW
    ufw --force enable
    
    # Configurar Fail2Ban específico
    cat > /etc/fail2ban/jail.local << EOF
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 3

[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 3

[nginx-http-auth]
enabled = true
filter = nginx-http-auth
logpath = /var/log/nginx/error.log
maxretry = 3

[nginx-limit-req]
enabled = true
filter = nginx-limit-req
logpath = /var/log/nginx/error.log
maxretry = 3
EOF
    
    # Reiniciar Fail2Ban
    systemctl restart fail2ban
    systemctl enable fail2ban
    
    log "Seguridad configurada específicamente para el VPS"
}

# =====================================================
# 📊 MONITOREO ESPECÍFICO DEL VPS
# =====================================================

configure_monitoring_specific() {
    log "Configurando monitoreo específico para el VPS..."
    
    # Instalar herramientas de monitoreo
    apt install -y htop iotop nethogs ncdu
    
    # Crear script de monitoreo específico
    cat > /opt/panas/scripts/monitor-vps.sh << EOF
#!/bin/bash

echo "=== PANAS VPS MONITOR ==="
echo "Date: \$(date)"
echo "Hostname: $VPS_HOSTNAME"
echo "IP: $VPS_IP"
echo "Location: $VPS_LOCATION"
echo "OS: $VPS_OS"
echo "Uptime: \$(uptime | awk '{print \$3,\$4}' | sed 's/,//')"
echo "CPU: \$(top -bn1 | grep 'Cpu(s)' | awk '{print \$2}' | cut -d'%' -f1)%"
echo "Memory: \$(free | grep Mem | awk '{printf \"%.1f%%\", \$3/\$2 * 100.0}')"
echo "Disk: \$(df / | tail -1 | awk '{print \$5}')"
echo "Services:"
systemctl is-active nginx postgresql redis-server docker n8n 2>/dev/null || echo "Some services not installed"
echo "Docker:"
docker ps --format "table {{.Names}}\t{{.Status}}" 2>/dev/null || echo "No containers running"
echo "N8N:"
systemctl is-active n8n 2>/dev/null && echo "N8N is running" || echo "N8N is not running"
EOF
    
    chmod +x /opt/panas/scripts/monitor-vps.sh
    
    # Crear cron job para monitoreo
    echo "*/5 * * * * /opt/panas/scripts/monitor-vps.sh >> /opt/panas/logs/vps-monitor.log" | crontab -
    
    log "Monitoreo configurado específicamente para el VPS"
}

# =====================================================
# 📋 RESUMEN ESPECÍFICO DEL VPS
# =====================================================

show_vps_summary() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🖥️  VPS SPECIFIC SETUP COMPLETED  🖥️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    echo -e "${CYAN}🖥️  VPS INFORMATION:${NC}"
    echo "Hostname: $VPS_HOSTNAME"
    echo "IP: $VPS_IP"
    echo "Location: $VPS_LOCATION"
    echo "OS: $VPS_OS"
    echo "Provider: $VPS_PROVIDER"
    echo "Uptime: $VPS_UPTIME"
    echo
    echo -e "${CYAN}🔧 SERVICES CONFIGURED:${NC}"
    echo "✅ Docker: $(systemctl is-active docker 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo "✅ Nginx: $(systemctl is-active nginx 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo "✅ N8N: $(systemctl is-active n8n 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo "✅ PostgreSQL: $(systemctl is-active postgresql 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo "✅ Redis: $(systemctl is-active redis-server 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo "✅ Firewall: $(ufw status | head -1)"
    echo "✅ Fail2Ban: $(systemctl is-active fail2ban 2>/dev/null && echo 'Active' || echo 'Inactive')"
    echo
    echo -e "${CYAN}🌐 ACCESS POINTS:${NC}"
    echo "HTTP: http://$VPS_IP"
    echo "N8N: http://$VPS_IP:$N8N_PORT"
    echo "Health: http://$VPS_IP/health"
    echo "VPS Info: http://$VPS_IP/vps-info"
    echo "SSH: ssh $VPS_USER@$VPS_IP"
    echo
    echo -e "${CYAN}🔧 USEFUL COMMANDS:${NC}"
    echo "Monitor: /opt/panas/scripts/monitor-vps.sh"
    echo "Services: systemctl status nginx postgresql redis-server docker n8n"
    echo "Docker: docker ps"
    echo "N8N: systemctl status n8n"
    echo "Firewall: ufw status"
    echo "Logs: journalctl -f"
    echo
    echo -e "${YELLOW}⚠️  NEXT STEPS:${NC}"
    echo "1. Configure SSL certificates"
    echo "2. Deploy PANAS applications"
    echo "3. Setup N8N workflows"
    echo "4. Configure backups"
    echo "5. Setup monitoring alerts"
    echo
    echo -e "${GREEN}✅ VPS specific setup completed successfully!${NC}"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🖥️  VPS SPECIFIC SETUP - PANAS  🖥️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    echo -e "${CYAN}VPS Information:${NC}"
    echo "Hostname: $VPS_HOSTNAME"
    echo "IP: $VPS_IP"
    echo "Location: $VPS_LOCATION"
    echo "OS: $VPS_OS"
    echo "Provider: $VPS_PROVIDER"
    echo
    
    verify_vps_info
    configure_vps_specific
    configure_docker_specific
    configure_n8n_specific
    configure_nginx_specific
    configure_security_specific
    configure_monitoring_specific
    show_vps_summary
}

# Ejecutar función principal
main "$@"
