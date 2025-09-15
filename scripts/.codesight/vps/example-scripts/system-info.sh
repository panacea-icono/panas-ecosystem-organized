#!/bin/bash

# =====================================================
# 📊 SYSTEM INFO SCRIPT - VPS PANAS
# =====================================================
# 
# Script para obtener información completa del sistema VPS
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
# 📊 INFORMACIÓN DEL SISTEMA
# =====================================================

show_system_info() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  📊 PANAS VPS SYSTEM INFORMATION  📊${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    # Información básica del sistema
    echo -e "${CYAN}🖥️  BASIC SYSTEM INFO:${NC}"
    echo "Hostname: $(hostname)"
    echo "IP Address: $(curl -s ifconfig.me 2>/dev/null || echo 'N/A')"
    echo "OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
    echo "Kernel: $(uname -r)"
    echo "Architecture: $(uname -m)"
    echo "Uptime: $(uptime | awk '{print $3,$4}' | sed 's/,//')"
    echo
    
    # Información de hardware
    echo -e "${CYAN}💻 HARDWARE INFORMATION:${NC}"
    echo "CPU: $(lscpu | grep 'Model name' | cut -d':' -f2 | xargs)"
    echo "CPU Cores: $(nproc)"
    echo "CPU Usage: $(top -bn1 | grep 'Cpu(s)' | awk '{print $2}' | cut -d'%' -f1)%"
    echo "Memory: $(free -h | grep Mem | awk '{print $3"/"$2" ("$3/$2*100"%)"}')"
    echo "Disk: $(df -h / | tail -1 | awk '{print $3"/"$2" ("$5")"}')"
    echo
    
    # Información de red
    echo -e "${CYAN}🌐 NETWORK INFORMATION:${NC}"
    echo "Public IP: $(curl -s ifconfig.me 2>/dev/null || echo 'N/A')"
    echo "Local IP: $(hostname -I | awk '{print $1}')"
    echo "Network Interfaces:"
    ip addr show | grep -E "inet |UP|DOWN" | grep -v "127.0.0.1" | head -10
    echo
    
    # Servicios del sistema
    echo -e "${CYAN}🔧 SYSTEM SERVICES:${NC}"
    echo "SSH: $(systemctl is-active ssh 2>/dev/null || echo 'Not installed')"
    echo "Nginx: $(systemctl is-active nginx 2>/dev/null || echo 'Not installed')"
    echo "PostgreSQL: $(systemctl is-active postgresql 2>/dev/null || echo 'Not installed')"
    echo "Redis: $(systemctl is-active redis-server 2>/dev/null || echo 'Not installed')"
    echo "Docker: $(systemctl is-active docker 2>/dev/null || echo 'Not installed')"
    echo "N8N: $(pm2 list 2>/dev/null | grep panas-n8n || echo 'Not configured')"
    echo
    
    # Información de Docker
    if command -v docker &> /dev/null; then
        echo -e "${CYAN}🐳 DOCKER INFORMATION:${NC}"
        echo "Docker Version: $(docker --version)"
        echo "Docker Compose Version: $(docker compose version --short 2>/dev/null || echo 'Not installed')"
        echo "Running Containers: $(docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null | head -10 || echo 'No containers running')"
        echo "Docker Networks: $(docker network ls --format '{{.Name}}' | grep panas | wc -l) PANAS networks"
        echo
    fi
    
    # Información de seguridad
    echo -e "${CYAN}🛡️  SECURITY INFORMATION:${NC}"
    echo "Firewall Status: $(ufw status | head -1)"
    echo "Fail2Ban Status: $(systemctl is-active fail2ban 2>/dev/null || echo 'Not installed')"
    echo "SSH Port: $(ss -tlnp | grep ssh | awk '{print $4}' | cut -d':' -f2 | head -1)"
    echo "Last Login: $(last -1 | head -1)"
    echo
    
    # Información de PANAS
    if [ -d "/opt/panas" ]; then
        echo -e "${CYAN}🎯 PANAS ECOSYSTEM:${NC}"
        echo "PANAS Directory: /opt/panas"
        echo "PANAS Scripts: $(ls /opt/panas/scripts/.codesight/vps/ 2>/dev/null | wc -l) scripts"
        echo "PANAS Config: $(ls /opt/panas/config/ 2>/dev/null | wc -l) config files"
        echo "PANAS Backups: $(ls /opt/panas/backups/ 2>/dev/null | wc -l) backup directories"
        echo "PANAS Logs: $(ls /opt/panas/logs/ 2>/dev/null | wc -l) log files"
        echo
    fi
    
    # Información de espacio en disco
    echo -e "${CYAN}💾 DISK USAGE DETAILS:${NC}"
    df -h | head -1
    df -h | grep -E "(/$|/opt|/var|/home)"
    echo
    
    # Procesos que más consumen recursos
    echo -e "${CYAN}⚡ TOP RESOURCE CONSUMING PROCESSES:${NC}"
    echo "CPU:"
    ps aux --sort=-%cpu | head -6
    echo
    echo "Memory:"
    ps aux --sort=-%mem | head -6
    echo
    
    # Información de logs recientes
    echo -e "${CYAN}📋 RECENT SYSTEM LOGS:${NC}"
    echo "Last 10 system log entries:"
    tail -10 /var/log/syslog 2>/dev/null || echo "No system logs available"
    echo
    
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  ✅ SYSTEM INFORMATION COMPLETED  ✅${NC}"
    echo -e "${GREEN}============================================${NC}"
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    show_system_info
}

# Ejecutar función principal
main "$@"
