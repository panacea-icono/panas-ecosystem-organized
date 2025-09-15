#!/bin/bash

# =====================================================
# 🖥️ VPS SETUP SCRIPT - UBUNTU 24.04 LTS
# =====================================================
# 
# Script de post-instalación para VPS srv867213.hstgr.cloud
# Configuración completa del ecosistema PANAS
# 
# ⚠️  IMPORTANTE: Ejecutar como root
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

VPS_HOSTNAME="srv867213.hstgr.cloud"
VPS_IP="145.223.89.50"
VPS_USER="root"
VPS_EMAIL="repositorios.panacea@gmail.com"
VPS_DOMAIN="panacea-icono.com"

# Directorios
PANAS_ROOT="/opt/panas"
SCRIPTS_DIR="/opt/panas/scripts"
BACKUPS_DIR="/opt/panas/backups"
LOGS_DIR="/var/log/panas"
CONFIG_DIR="/opt/panas/config"

# =====================================================
# 🔍 VERIFICACIONES INICIALES
# =====================================================

check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "Este script debe ejecutarse como root"
        exit 1
    fi
    log "Verificación de root: OK"
}

check_ubuntu_version() {
    if ! grep -q "Ubuntu 24.04" /etc/os-release; then
        warn "Este script está optimizado para Ubuntu 24.04"
        read -p "¿Continuar de todos modos? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    log "Verificación de Ubuntu: OK"
}

# =====================================================
# 📦 ACTUALIZACIÓN DEL SISTEMA
# =====================================================

update_system() {
    log "Actualizando sistema base..."
    
    apt update -y
    apt upgrade -y
    apt autoremove -y
    apt autoclean -y
    
    log "Sistema actualizado correctamente"
}

# =====================================================
# 🔧 INSTALACIÓN DE PAQUETES ESENCIALES
# =====================================================

install_essential_packages() {
    log "Instalando paquetes esenciales..."
    
    # Paquetes básicos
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
        lsb-release \
        build-essential \
        python3 \
        python3-pip \
        python3-venv \
        nodejs \
        npm \
        postgresql \
        postgresql-contrib \
        redis-server \
        nginx \
        certbot \
        python3-certbot-nginx \
        fail2ban \
        ufw \
        docker.io \
        docker-compose \
        pm2 \
        supervisor
    
    log "Paquetes esenciales instalados"
}

# =====================================================
# 🐳 CONFIGURACIÓN DE DOCKER
# =====================================================

setup_docker() {
    log "Configurando Docker..."
    
    # Iniciar y habilitar Docker
    systemctl start docker
    systemctl enable docker
    
    # Agregar usuario al grupo docker
    usermod -aG docker $VPS_USER
    
    # Configurar Docker Compose
    curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    
    # Crear red personalizada
    docker network create panas-network --driver bridge
    
    log "Docker configurado correctamente"
}

# =====================================================
# 🔒 CONFIGURACIÓN DE FIREWALL
# =====================================================

setup_firewall() {
    log "Configurando firewall UFW..."
    
    # Resetear firewall
    ufw --force reset
    
    # Configurar políticas por defecto
    ufw default deny incoming
    ufw default allow outgoing
    
    # Permitir SSH
    ufw allow 22/tcp
    
    # Permitir HTTP y HTTPS
    ufw allow 80/tcp
    ufw allow 443/tcp
    
    # Permitir n8n
    ufw allow 5678/tcp
    
    # Permitir PostgreSQL
    ufw allow 5432/tcp
    
    # Permitir Redis
    ufw allow 6379/tcp
    
    # Permitir monitoreo
    ufw allow 9090/tcp
    
    # Habilitar firewall
    ufw --force enable
    
    log "Firewall configurado correctamente"
}

# =====================================================
# 🛡️ CONFIGURACIÓN DE SEGURIDAD
# =====================================================

setup_security() {
    log "Configurando seguridad..."
    
    # Configurar Fail2Ban
    cat > /etc/fail2ban/jail.local << 'EOF'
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

[nginx-limit-req]
enabled = true
filter = nginx-limit-req
logpath = /var/log/nginx/error.log
maxretry = 10
EOF
    
    # Iniciar Fail2Ban
    systemctl start fail2ban
    systemctl enable fail2ban
    
    # Configurar SSH
    sed -i 's/#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
    sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config
    
    systemctl restart sshd
    
    log "Seguridad configurada correctamente"
}

# =====================================================
# 🗄️ CONFIGURACIÓN DE BASE DE DATOS
# =====================================================

setup_database() {
    log "Configurando PostgreSQL..."
    
    # Iniciar PostgreSQL
    systemctl start postgresql
    systemctl enable postgresql
    
    # Crear usuario y base de datos
    sudo -u postgres psql << 'EOF'
CREATE USER panas_user WITH PASSWORD 'panas_secure_password_2024';
CREATE DATABASE panas_ecosystem OWNER panas_user;
GRANT ALL PRIVILEGES ON DATABASE panas_ecosystem TO panas_user;
\q
EOF
    
    # Configurar PostgreSQL
    sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /etc/postgresql/16/main/postgresql.conf
    echo "host    panas_ecosystem    panas_user    0.0.0.0/0    md5" >> /etc/postgresql/16/main/pg_hba.conf
    
    systemctl restart postgresql
    
    log "PostgreSQL configurado correctamente"
}

# =====================================================
# 🔴 CONFIGURACIÓN DE REDIS
# =====================================================

setup_redis() {
    log "Configurando Redis..."
    
    # Configurar Redis
    sed -i 's/# requirepass foobared/requirepass panas_redis_password_2024/' /etc/redis/redis.conf
    sed -i 's/bind 127.0.0.1 ::1/bind 0.0.0.0/' /etc/redis/redis.conf
    
    systemctl start redis-server
    systemctl enable redis-server
    
    log "Redis configurado correctamente"
}

# =====================================================
# 🌐 CONFIGURACIÓN DE NGINX
# =====================================================

setup_nginx() {
    log "Configurando Nginx..."
    
    # Configuración básica de Nginx
    cat > /etc/nginx/sites-available/panacea-icono << 'EOF'
server {
    listen 80;
    server_name srv867213.hstgr.cloud panacea-icono.com www.panacea-icono.com;
    
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
    
    location /n8n/ {
        proxy_pass http://localhost:5678/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
EOF
    
    # Habilitar sitio
    ln -sf /etc/nginx/sites-available/panacea-icono /etc/nginx/sites-enabled/
    rm -f /etc/nginx/sites-enabled/default
    
    # Configurar SSL con Let's Encrypt
    certbot --nginx -d srv867213.hstgr.cloud -d panacea-icono.com -d www.panacea-icono.com --non-interactive --agree-tos --email $VPS_EMAIL
    
    # Configurar renovación automática
    echo "0 12 * * * /usr/bin/certbot renew --quiet" | crontab -
    
    systemctl start nginx
    systemctl enable nginx
    
    log "Nginx configurado correctamente"
}

# =====================================================
# 📁 CREACIÓN DE DIRECTORIOS
# =====================================================

create_directories() {
    log "Creando estructura de directorios..."
    
    mkdir -p $PANAS_ROOT
    mkdir -p $SCRIPTS_DIR
    mkdir -p $BACKUPS_DIR
    mkdir -p $LOGS_DIR
    mkdir -p $CONFIG_DIR
    mkdir -p /opt/panas/apps
    mkdir -p /opt/panas/data
    mkdir -p /opt/panas/certs
    
    # Configurar permisos
    chown -R $VPS_USER:$VPS_USER $PANAS_ROOT
    chmod -R 755 $PANAS_ROOT
    
    log "Directorios creados correctamente"
}

# =====================================================
# 🔄 CONFIGURACIÓN DE CRON
# =====================================================

setup_cron() {
    log "Configurando tareas cron..."
    
    # Crear archivo de cron personalizado
    cat > /etc/cron.d/panas << 'EOF'
# PANAS Ecosystem Cron Jobs
# Actualización del sistema (diario a las 2 AM)
0 2 * * * root apt update && apt upgrade -y

# Backup de base de datos (diario a las 3 AM)
0 3 * * * root /opt/panas/scripts/backup-database.sh

# Limpieza de logs (semanal los domingos a las 4 AM)
0 4 * * 0 root find /var/log -name "*.log" -mtime +30 -delete

# Monitoreo del sistema (cada 5 minutos)
*/5 * * * * root /opt/panas/scripts/monitor-system.sh

# Backup de archivos (diario a las 5 AM)
0 5 * * * root /opt/panas/scripts/backup-files.sh
EOF
    
    log "Cron configurado correctamente"
}

# =====================================================
# 📊 CONFIGURACIÓN DE MONITOREO
# =====================================================

setup_monitoring() {
    log "Configurando monitoreo..."
    
    # Instalar Prometheus Node Exporter
    wget https://github.com/prometheus/node_exporter/releases/latest/download/node_exporter-1.6.1.linux-amd64.tar.gz
    tar xzf node_exporter-1.6.1.linux-amd64.tar.gz
    cp node_exporter-1.6.1.linux-amd64/node_exporter /usr/local/bin/
    chmod +x /usr/local/bin/node_exporter
    
    # Crear servicio systemd
    cat > /etc/systemd/system/node_exporter.service << 'EOF'
[Unit]
Description=Node Exporter
Wants=network-online.target
After=network-online.target

[Service]
User=root
ExecStart=/usr/local/bin/node_exporter
Restart=always

[Install]
WantedBy=multi-user.target
EOF
    
    systemctl daemon-reload
    systemctl start node_exporter
    systemctl enable node_exporter
    
    log "Monitoreo configurado correctamente"
}

# =====================================================
# 🤖 CONFIGURACIÓN DE N8N
# =====================================================

setup_n8n() {
    log "Configurando n8n..."
    
    # Crear usuario para n8n
    useradd -r -s /bin/false n8n
    
    # Crear directorio de datos
    mkdir -p /opt/n8n
    chown n8n:n8n /opt/n8n
    
    # Configurar n8n con PM2
    cat > /opt/panas/config/n8n.json << 'EOF'
{
  "apps": [
    {
      "name": "n8n",
      "script": "n8n",
      "args": "start",
      "env": {
        "N8N_HOST": "srv867213.hstgr.cloud",
        "N8N_PORT": "5678",
        "N8N_PROTOCOL": "https",
        "WEBHOOK_URL": "https://srv867213.hstgr.cloud:5678/webhook",
        "N8N_ENCRYPTION_KEY": "panas_n8n_encryption_2024",
        "DB_TYPE": "postgresql",
        "DB_POSTGRESDB_HOST": "localhost",
        "DB_POSTGRESDB_PORT": "5432",
        "DB_POSTGRESDB_DATABASE": "panas_ecosystem",
        "DB_POSTGRESDB_USER": "panas_user",
        "DB_POSTGRESDB_PASSWORD": "panas_secure_password_2024",
        "N8N_USER_MANAGEMENT_DISABLED": "false",
        "N8N_BASIC_AUTH_ACTIVE": "true",
        "N8N_BASIC_AUTH_USER": "admin",
        "N8N_BASIC_AUTH_PASSWORD": "panas_admin_2024"
      }
    }
  ]
}
EOF
    
    # Instalar n8n
    npm install -g n8n
    
    # Iniciar n8n con PM2
    pm2 start /opt/panas/config/n8n.json
    pm2 save
    pm2 startup
    
    log "n8n configurado correctamente"
}

# =====================================================
# 📝 CREACIÓN DE SCRIPTS DE UTILIDAD
# =====================================================

create_utility_scripts() {
    log "Creando scripts de utilidad..."
    
    # Script de backup de base de datos
    cat > $SCRIPTS_DIR/backup-database.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/opt/panas/backups/database"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/panas_ecosystem_$DATE.sql"

mkdir -p $BACKUP_DIR
pg_dump -h localhost -U panas_user panas_ecosystem > $BACKUP_FILE
gzip $BACKUP_FILE

# Eliminar backups antiguos (más de 30 días)
find $BACKUP_DIR -name "*.sql.gz" -mtime +30 -delete

echo "Backup de base de datos completado: $BACKUP_FILE.gz"
EOF
    
    # Script de monitoreo del sistema
    cat > $SCRIPTS_DIR/monitor-system.sh << 'EOF'
#!/bin/bash
LOG_FILE="/var/log/panas/system-monitor.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Verificar uso de CPU
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
if (( $(echo "$CPU_USAGE > 80" | bc -l) )); then
    echo "$DATE - WARNING: Alto uso de CPU: $CPU_USAGE%" >> $LOG_FILE
fi

# Verificar uso de memoria
MEMORY_USAGE=$(free | grep Mem | awk '{printf("%.2f"), $3/$2 * 100.0}')
if (( $(echo "$MEMORY_USAGE > 80" | bc -l) )); then
    echo "$DATE - WARNING: Alto uso de memoria: $MEMORY_USAGE%" >> $LOG_FILE
fi

# Verificar espacio en disco
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | cut -d'%' -f1)
if [ $DISK_USAGE -gt 80 ]; then
    echo "$DATE - WARNING: Alto uso de disco: $DISK_USAGE%" >> $LOG_FILE
fi

# Verificar servicios críticos
services=("nginx" "postgresql" "redis-server" "docker" "n8n")
for service in "${services[@]}"; do
    if ! systemctl is-active --quiet $service; then
        echo "$DATE - ERROR: Servicio $service no está ejecutándose" >> $LOG_FILE
        systemctl restart $service
    fi
done
EOF
    
    # Script de backup de archivos
    cat > $SCRIPTS_DIR/backup-files.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/opt/panas/backups/files"
SOURCE_DIR="/opt/panas"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/panas_files_$DATE.tar.gz"

mkdir -p $BACKUP_DIR
tar -czf $BACKUP_FILE -C /opt panas

# Eliminar backups antiguos (más de 7 días)
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Backup de archivos completado: $BACKUP_FILE"
EOF
    
    # Hacer ejecutables los scripts
    chmod +x $SCRIPTS_DIR/*.sh
    
    log "Scripts de utilidad creados"
}

# =====================================================
# 🔄 CONFIGURACIÓN FINAL
# =====================================================

final_setup() {
    log "Configuración final..."
    
    # Configurar variables de entorno
    cat > /etc/environment << 'EOF'
PANAS_ROOT=/opt/panas
PANAS_SCRIPTS=/opt/panas/scripts
PANAS_BACKUPS=/opt/panas/backups
PANAS_LOGS=/var/log/panas
PANAS_CONFIG=/opt/panas/config
VPS_HOSTNAME=srv867213.hstgr.cloud
VPS_IP=145.223.89.50
EOF
    
    # Crear archivo de información del sistema
    cat > /opt/panas/system-info.txt << 'EOF'
PANAS ECOSYSTEM VPS - SYSTEM INFORMATION
========================================

VPS Hostname: srv867213.hstgr.cloud
VPS IP: 145.223.89.50
OS: Ubuntu 24.04 LTS
Setup Date: $(date)

SERVICES:
- Nginx: http://srv867213.hstgr.cloud:80
- n8n: https://srv867213.hstgr.cloud:5678
- PostgreSQL: localhost:5432
- Redis: localhost:6379
- Node Exporter: http://srv867213.hstgr.cloud:9090

DIRECTORIES:
- PANAS Root: /opt/panas
- Scripts: /opt/panas/scripts
- Backups: /opt/panas/backups
- Logs: /var/log/panas
- Config: /opt/panas/config

CREDENTIALS:
- n8n Admin: admin / panas_admin_2024
- PostgreSQL: panas_user / panas_secure_password_2024
- Redis: panas_redis_password_2024

FIREWALL PORTS:
- 22 (SSH)
- 80 (HTTP)
- 443 (HTTPS)
- 5678 (n8n)
- 5432 (PostgreSQL)
- 6379 (Redis)
- 9090 (Monitoring)
EOF
    
    # Reiniciar servicios
    systemctl restart nginx
    systemctl restart postgresql
    systemctl restart redis-server
    systemctl restart docker
    
    log "Configuración final completada"
}

# =====================================================
# 📊 RESUMEN FINAL
# =====================================================

show_summary() {
    echo
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  🎉 VPS SETUP COMPLETADO EXITOSAMENTE 🎉${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo
    echo -e "${CYAN}📋 INFORMACIÓN DEL SISTEMA:${NC}"
    echo -e "   Hostname: $VPS_HOSTNAME"
    echo -e "   IP: $VPS_IP"
    echo -e "   OS: Ubuntu 24.04 LTS"
    echo
    echo -e "${CYAN}🌐 SERVICIOS DISPONIBLES:${NC}"
    echo -e "   Nginx: http://$VPS_HOSTNAME"
    echo -e "   n8n: https://$VPS_HOSTNAME:5678"
    echo -e "   PostgreSQL: localhost:5432"
    echo -e "   Redis: localhost:6379"
    echo -e "   Monitoring: http://$VPS_HOSTNAME:9090"
    echo
    echo -e "${CYAN}🔐 CREDENCIALES:${NC}"
    echo -e "   n8n Admin: admin / panas_admin_2024"
    echo -e "   PostgreSQL: panas_user / panas_secure_password_2024"
    echo -e "   Redis: panas_redis_password_2024"
    echo
    echo -e "${CYAN}📁 DIRECTORIOS:${NC}"
    echo -e "   PANAS Root: /opt/panas"
    echo -e "   Scripts: /opt/panas/scripts"
    echo -e "   Backups: /opt/panas/backups"
    echo -e "   Logs: /var/log/panas"
    echo
    echo -e "${YELLOW}⚠️  IMPORTANTE:${NC}"
    echo -e "   1. Cambiar todas las contraseñas por defecto"
    echo -e "   2. Configurar SSL para todos los dominios"
    echo -e "   3. Configurar backups automáticos"
    echo -e "   4. Monitorear logs regularmente"
    echo
    echo -e "${GREEN}✅ Setup completado el $(date)${NC}"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🖥️  PANAS VPS SETUP - UBUNTU 24.04  🖥️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    check_root
    check_ubuntu_version
    
    update_system
    install_essential_packages
    setup_docker
    setup_firewall
    setup_security
    setup_database
    setup_redis
    setup_nginx
    create_directories
    setup_cron
    setup_monitoring
    setup_n8n
    create_utility_scripts
    final_setup
    
    show_summary
}

# Ejecutar función principal
main "$@"
