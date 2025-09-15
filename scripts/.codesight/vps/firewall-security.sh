#!/bin/bash

# =====================================================
# 🛡️ FIREWALL & SECURITY CONFIGURATION
# =====================================================
# 
# Script para configurar firewall y seguridad del VPS
# srv867213.hstgr.cloud - Ubuntu 24.04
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
VPS_EMAIL="repositorios.panacea@gmail.com"

# Directorios
SECURITY_DIR="/opt/panas/security"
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

# =====================================================
# 🔥 CONFIGURACIÓN DE FIREWALL UFW
# =====================================================

configure_ufw() {
    log "Configurando firewall UFW..."
    
    # Resetear configuración
    ufw --force reset
    
    # Configurar políticas por defecto
    ufw default deny incoming
    ufw default allow outgoing
    
    # Permitir loopback
    ufw allow in on lo
    ufw allow out on lo
    
    # Permitir SSH (cambiar puerto por seguridad)
    ufw allow 22/tcp comment 'SSH'
    ufw allow 2222/tcp comment 'SSH Alternative'
    
    # Permitir HTTP y HTTPS
    ufw allow 80/tcp comment 'HTTP'
    ufw allow 443/tcp comment 'HTTPS'
    
    # Permitir servicios del ecosistema PANAS
    ufw allow 3000/tcp comment 'PANAS Landing'
    ufw allow 5678/tcp comment 'n8n Automation'
    ufw allow 5432/tcp comment 'PostgreSQL'
    ufw allow 6379/tcp comment 'Redis'
    ufw allow 9090/tcp comment 'Monitoring'
    ufw allow 8080/tcp comment 'Docker Apps'
    ufw allow 8443/tcp comment 'Docker Apps HTTPS'
    
    # Permitir ICMP para ping
    ufw allow in on any to any port 22 proto tcp
    ufw allow in on any to any port 80 proto tcp
    ufw allow in on any to any port 443 proto tcp
    
    # Configurar logging
    ufw logging on
    
    # Habilitar firewall
    ufw --force enable
    
    log "Firewall UFW configurado correctamente"
}

# =====================================================
# 🛡️ CONFIGURACIÓN DE FAIL2BAN
# =====================================================

configure_fail2ban() {
    log "Configurando Fail2Ban..."
    
    # Crear configuración personalizada
    cat > /etc/fail2ban/jail.local << 'EOF'
[DEFAULT]
# Configuración global
bantime = 3600
findtime = 600
maxretry = 3
ignoreip = 127.0.0.1/8 ::1
backend = systemd

[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600

[nginx-http-auth]
enabled = true
filter = nginx-http-auth
logpath = /var/log/nginx/error.log
maxretry = 3

[nginx-limit-req]
enabled = true
filter = nginx-limit-req
logpath = /var/log/nginx/error.log
maxretry = 10

[nginx-badbots]
enabled = true
filter = nginx-badbots
logpath = /var/log/nginx/access.log
maxretry = 2

[postgresql]
enabled = true
port = 5432
filter = postgresql
logpath = /var/log/postgresql/postgresql-16-main.log
maxretry = 3

[redis]
enabled = true
port = 6379
filter = redis
logpath = /var/log/redis/redis-server.log
maxretry = 3

[panas-custom]
enabled = true
port = 3000,5678,8080,8443
filter = panas-custom
logpath = /var/log/panas/access.log
maxretry = 5
bantime = 7200
EOF
    
    # Crear filtro personalizado para PANAS
    cat > /etc/fail2ban/filter.d/panas-custom.conf << 'EOF'
[Definition]
failregex = ^<HOST> -.*"(GET|POST).*" (4\d\d|5\d\d)
ignoreregex =
EOF
    
    # Iniciar y habilitar Fail2Ban
    systemctl start fail2ban
    systemctl enable fail2ban
    
    # Verificar estado
    fail2ban-client status
    
    log "Fail2Ban configurado correctamente"
}

# =====================================================
# 🔐 CONFIGURACIÓN DE SSH
# =====================================================

configure_ssh() {
    log "Configurando SSH..."
    
    # Backup de configuración original
    cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup
    
    # Configurar SSH
    cat > /etc/ssh/sshd_config << 'EOF'
# PANAS Ecosystem SSH Configuration
Port 22
Port 2222

# Autenticación
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys

# Configuración de seguridad
Protocol 2
MaxAuthTries 3
MaxSessions 10
ClientAliveInterval 300
ClientAliveCountMax 2

# Configuración de logging
SyslogFacility AUTH
LogLevel INFO

# Configuración de red
AllowUsers panas
AllowGroups sudo

# Configuración de X11
X11Forwarding no

# Configuración de tunneling
PermitTunnel no
AllowAgentForwarding no
AllowTcpForwarding yes

# Configuración de banner
Banner /etc/ssh/banner

# Configuración de ciphers
Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com,aes256-ctr,aes192-ctr,aes128-ctr
MACs hmac-sha2-256-etm@openssh.com,hmac-sha2-512-etm@openssh.com,hmac-sha2-256,hmac-sha2-512
KexAlgorithms curve25519-sha256@libssh.org,ecdh-sha2-nistp521,ecdh-sha2-nistp384,ecdh-sha2-nistp256

# Configuración de compresión
Compression no

# Configuración de timeouts
LoginGraceTime 60
TCPKeepAlive yes
EOF
    
    # Crear banner de SSH
    cat > /etc/ssh/banner << 'EOF'
========================================
  PANAS ECOSYSTEM - AUTHORIZED ACCESS ONLY
========================================
This system is for the use of authorized users only.
Individuals using this computer system without authority,
or in excess of their authority, are subject to having
all of their activities on this system monitored and
recorded by system personnel.

In the course of monitoring individuals improperly using
this system, or in the course of system maintenance,
the activities of authorized users may also be monitored.

Anyone using this system expressly consents to such
monitoring and is advised that if such monitoring
reveals possible evidence of criminal activity, system
personnel may provide the evidence of such monitoring
to law enforcement officials.

Unauthorized access is strictly prohibited and will be
prosecuted to the full extent of the law.

Contact: repositorios.panacea@gmail.com
========================================
EOF
    
    # Crear usuario panas si no existe
    if ! id "panas" &>/dev/null; then
        useradd -m -s /bin/bash panas
        usermod -aG sudo panas
        mkdir -p /home/panas/.ssh
        chmod 700 /home/panas/.ssh
        chown panas:panas /home/panas/.ssh
        
        # Generar clave SSH para el usuario panas
        sudo -u panas ssh-keygen -t ed25519 -f /home/panas/.ssh/id_ed25519 -N ""
        
        # Configurar clave pública
        cp /home/panas/.ssh/id_ed25519.pub /home/panas/.ssh/authorized_keys
        chmod 600 /home/panas/.ssh/authorized_keys
        chown panas:panas /home/panas/.ssh/authorized_keys
    fi
    
    # Reiniciar SSH
    systemctl restart sshd
    
    log "SSH configurado correctamente"
}

# =====================================================
# 🔒 CONFIGURACIÓN DE SSL/TLS
# =====================================================

configure_ssl() {
    log "Configurando SSL/TLS..."
    
    # Instalar Certbot si no está instalado
    if ! command -v certbot &> /dev/null; then
        apt update
        apt install -y certbot python3-certbot-nginx
    fi
    
    # Configurar SSL para todos los dominios
    domains=(
        "srv867213.hstgr.cloud"
        "panacea-icono.com"
        "www.panacea-icono.com"
        "panas-landing.com"
        "www.panas-landing.com"
        "medical.panacea-icono.com"
        "vaser.panacea-icono.com"
        "realestate.panacea-icono.com"
        "exchange.panacea-icono.com"
        "kuchiuyas.com"
    )
    
    for domain in "${domains[@]}"; do
        if [[ $domain == "srv867213.hstgr.cloud" ]]; then
            continue  # Saltar el dominio del VPS
        fi
        
        log "Configurando SSL para $domain..."
        certbot --nginx -d $domain --non-interactive --agree-tos --email $VPS_EMAIL || warn "No se pudo configurar SSL para $domain"
    done
    
    # Configurar renovación automática
    echo "0 12 * * * /usr/bin/certbot renew --quiet --post-hook 'systemctl reload nginx'" | crontab -
    
    log "SSL/TLS configurado correctamente"
}

# =====================================================
# 📊 CONFIGURACIÓN DE MONITOREO DE SEGURIDAD
# =====================================================

configure_security_monitoring() {
    log "Configurando monitoreo de seguridad..."
    
    # Crear directorio de logs de seguridad
    mkdir -p $LOGS_DIR/security
    
    # Script de monitoreo de seguridad
    cat > $SECURITY_DIR/security-monitor.sh << 'EOF'
#!/bin/bash

LOG_FILE="/var/log/panas/security/security-monitor.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Verificar intentos de login fallidos
FAILED_LOGINS=$(grep "Failed password" /var/log/auth.log | grep "$(date +%b\ %d)" | wc -l)
if [ $FAILED_LOGINS -gt 10 ]; then
    echo "$DATE - WARNING: $FAILED_LOGINS intentos de login fallidos hoy" >> $LOG_FILE
fi

# Verificar conexiones SSH sospechosas
SSH_CONNECTIONS=$(ss -tuln | grep :22 | wc -l)
if [ $SSH_CONNECTIONS -gt 5 ]; then
    echo "$DATE - WARNING: $SSH_CONNECTIONS conexiones SSH activas" >> $LOG_FILE
fi

# Verificar procesos sospechosos
SUSPICIOUS_PROCESSES=$(ps aux | grep -E "(nc|netcat|nmap|masscan)" | grep -v grep | wc -l)
if [ $SUSPICIOUS_PROCESSES -gt 0 ]; then
    echo "$DATE - WARNING: $SUSPICIOUS_PROCESSES procesos sospechosos detectados" >> $LOG_FILE
fi

# Verificar archivos modificados recientemente
RECENT_FILES=$(find /etc /opt/panas -type f -mtime -1 | wc -l)
if [ $RECENT_FILES -gt 50 ]; then
    echo "$DATE - INFO: $RECENT_FILES archivos modificados en las últimas 24 horas" >> $LOG_FILE
fi

# Verificar uso de CPU por procesos
HIGH_CPU_PROCESSES=$(ps aux --sort=-%cpu | head -10 | awk 'NR>1 && $3>50 {print $2, $3, $11}')
if [ ! -z "$HIGH_CPU_PROCESSES" ]; then
    echo "$DATE - WARNING: Procesos con alto uso de CPU:" >> $LOG_FILE
    echo "$HIGH_CPU_PROCESSES" >> $LOG_FILE
fi

# Verificar conexiones de red
NETWORK_CONNECTIONS=$(ss -tuln | wc -l)
if [ $NETWORK_CONNECTIONS -gt 100 ]; then
    echo "$DATE - INFO: $NETWORK_CONNECTIONS conexiones de red activas" >> $LOG_FILE
fi

# Verificar espacio en disco
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | cut -d'%' -f1)
if [ $DISK_USAGE -gt 80 ]; then
    echo "$DATE - WARNING: Uso de disco: $DISK_USAGE%" >> $LOG_FILE
fi

# Verificar memoria
MEMORY_USAGE=$(free | grep Mem | awk '{printf("%.0f"), $3/$2 * 100.0}')
if [ $MEMORY_USAGE -gt 80 ]; then
    echo "$DATE - WARNING: Uso de memoria: $MEMORY_USAGE%" >> $LOG_FILE
fi
EOF
    
    chmod +x $SECURITY_DIR/security-monitor.sh
    
    # Agregar a cron para ejecutar cada 5 minutos
    echo "*/5 * * * * root $SECURITY_DIR/security-monitor.sh" >> /etc/cron.d/panas-security
    
    log "Monitoreo de seguridad configurado"
}

# =====================================================
# 🔐 CONFIGURACIÓN DE AUTENTICACIÓN DE DOS FACTORES
# =====================================================

configure_2fa() {
    log "Configurando autenticación de dos factores..."
    
    # Instalar Google Authenticator PAM
    apt install -y libpam-google-authenticator
    
    # Configurar PAM para SSH
    if ! grep -q "auth required pam_google_authenticator.so" /etc/pam.d/sshd; then
        echo "auth required pam_google_authenticator.so" >> /etc/pam.d/sshd
    fi
    
    # Configurar SSH para usar PAM
    sed -i 's/UsePAM no/UsePAM yes/' /etc/ssh/sshd_config
    
    # Crear script para configurar 2FA para usuarios
    cat > $SECURITY_DIR/setup-2fa.sh << 'EOF'
#!/bin/bash

USER=$1
if [ -z "$USER" ]; then
    echo "Uso: $0 <usuario>"
    exit 1
fi

echo "Configurando 2FA para usuario: $USER"
echo "Ejecuta el siguiente comando como usuario $USER:"
echo "google-authenticator"
echo
echo "Luego guarda el código QR y las claves de respaldo de forma segura."
EOF
    
    chmod +x $SECURITY_DIR/setup-2fa.sh
    
    log "2FA configurado (requiere configuración manual por usuario)"
}

# =====================================================
# 📋 CONFIGURACIÓN DE POLÍTICAS DE CONTRASEÑAS
# =====================================================

configure_password_policies() {
    log "Configurando políticas de contraseñas..."
    
    # Configurar PAM para contraseñas fuertes
    cat > /etc/pam.d/common-password << 'EOF'
# PANAS Ecosystem Password Policy
password        [success=1 default=ignore]      pam_unix.so obscure sha512 minlen=12 maxrepeat=3 maxclassrepeat=2 dcredit=-1 ucredit=-1 lcredit=-1 ocredit=-1 difok=6 remember=5
password        requisite                       pam_deny.so
password        required                        pam_permit.so
password        optional        pam_gnome_keyring.so
EOF
    
    # Configurar expiración de contraseñas
    sed -i 's/PASS_MAX_DAYS\t99999/PASS_MAX_DAYS\t90/' /etc/login.defs
    sed -i 's/PASS_MIN_DAYS\t0/PASS_MIN_DAYS\t7/' /etc/login.defs
    sed -i 's/PASS_WARN_AGE\t7/PASS_WARN_AGE\t14/' /etc/login.defs
    
    log "Políticas de contraseñas configuradas"
}

# =====================================================
# 🔍 CONFIGURACIÓN DE AUDITORÍA
# =====================================================

configure_audit() {
    log "Configurando auditoría del sistema..."
    
    # Instalar auditd
    apt install -y auditd audispd-plugins
    
    # Configurar reglas de auditoría
    cat > /etc/audit/rules.d/panas-security.rules << 'EOF'
# PANAS Ecosystem Audit Rules

# Monitorear cambios en archivos críticos
-w /etc/passwd -p wa -k identity
-w /etc/group -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/sudoers -p wa -k identity

# Monitorear cambios en configuración de red
-w /etc/hosts -p wa -k network
-w /etc/hostname -p wa -k network
-w /etc/network/ -p wa -k network

# Monitorear cambios en servicios
-w /etc/systemd/system/ -p wa -k services
-w /etc/nginx/ -p wa -k web
-w /etc/postgresql/ -p wa -k database
-w /etc/redis/ -p wa -k database

# Monitorear cambios en PANAS
-w /opt/panas/ -p wa -k panas-ecosystem
-w /var/log/panas/ -p wa -k panas-logs

# Monitorear comandos privilegiados
-a always,exit -F arch=b64 -S adjtimex -S settimeofday -k time-change
-a always,exit -F arch=b32 -S adjtimex -S settimeofday -S stime -k time-change
-a always,exit -F arch=b64 -S clock_settime -k time-change
-a always,exit -F arch=b32 -S clock_settime -k time-change

# Monitorear cambios en módulos del kernel
-w /sbin/insmod -p x -k modules
-w /sbin/rmmod -p x -k modules
-w /sbin/modprobe -p x -k modules
-a always,exit -F arch=b64 -S init_module -S delete_module -k modules
EOF
    
    # Reiniciar auditoría
    systemctl restart auditd
    systemctl enable auditd
    
    log "Auditoría configurada correctamente"
}

# =====================================================
# 📊 RESUMEN DE CONFIGURACIÓN
# =====================================================

show_security_summary() {
    echo
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  🛡️  SECURITY CONFIGURATION COMPLETE  🛡️${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo
    echo -e "${CYAN}🔥 FIREWALL STATUS:${NC}"
    ufw status verbose
    echo
    echo -e "${CYAN}🛡️ FAIL2BAN STATUS:${NC}"
    fail2ban-client status
    echo
    echo -e "${CYAN}🔐 SSH STATUS:${NC}"
    systemctl status sshd --no-pager -l
    echo
    echo -e "${CYAN}📊 AUDIT STATUS:${NC}"
    systemctl status auditd --no-pager -l
    echo
    echo -e "${CYAN}🔒 SSL CERTIFICATES:${NC}"
    certbot certificates
    echo
    echo -e "${YELLOW}⚠️  IMPORTANTE:${NC}"
    echo -e "   1. Configurar 2FA para todos los usuarios"
    echo -e "   2. Cambiar todas las contraseñas por defecto"
    echo -e "   3. Revisar logs de seguridad regularmente"
    echo -e "   4. Monitorear intentos de acceso"
    echo -e "   5. Mantener el sistema actualizado"
    echo
    echo -e "${GREEN}✅ Configuración de seguridad completada el $(date)${NC}"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🛡️  PANAS SECURITY CONFIGURATION  🛡️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    check_root
    
    # Crear directorios necesarios
    mkdir -p $SECURITY_DIR
    mkdir -p $LOGS_DIR/security
    
    configure_ufw
    configure_fail2ban
    configure_ssh
    configure_ssl
    configure_security_monitoring
    configure_2fa
    configure_password_policies
    configure_audit
    
    show_security_summary
}

# Ejecutar función principal
main "$@"
