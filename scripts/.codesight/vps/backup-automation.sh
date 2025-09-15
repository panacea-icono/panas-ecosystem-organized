#!/bin/bash

# =====================================================
# 💾 BACKUP & SNAPSHOT AUTOMATION
# =====================================================
# 
# Script para implementar backups y snapshots automáticos
# del ecosistema PANAS en VPS srv867213.hstgr.cloud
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
VPS_USER="panas"

# Directorios
BACKUP_ROOT="/opt/panas/backups"
BACKUP_DAILY="$BACKUP_ROOT/daily"
BACKUP_WEEKLY="$BACKUP_ROOT/weekly"
BACKUP_MONTHLY="$BACKUP_ROOT/monthly"
BACKUP_YEARLY="$BACKUP_ROOT/yearly"
BACKUP_LOGS="$BACKUP_ROOT/logs"
BACKUP_SCRIPTS="$BACKUP_ROOT/scripts"

# Configuración de retención
DAILY_RETENTION=7    # 7 días
WEEKLY_RETENTION=4   # 4 semanas
MONTHLY_RETENTION=12 # 12 meses
YEARLY_RETENTION=5   # 5 años

# Configuración de compresión
COMPRESSION_LEVEL=6
COMPRESSION_FORMAT="tar.gz"

# Configuración de notificaciones
NOTIFICATION_EMAIL="repositorios.panacea@gmail.com"
SLACK_WEBHOOK_URL=""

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

check_disk_space() {
    local required_space_gb=$1
    local available_space_gb=$(df /opt | tail -1 | awk '{print int($4/1024/1024)}')
    
    if [ $available_space_gb -lt $required_space_gb ]; then
        error "Espacio insuficiente. Requerido: ${required_space_gb}GB, Disponible: ${available_space_gb}GB"
        return 1
    fi
    
    log "Espacio en disco: ${available_space_gb}GB disponible"
    return 0
}

# =====================================================
# 📁 CREACIÓN DE ESTRUCTURA DE BACKUPS
# =====================================================

create_backup_structure() {
    log "Creando estructura de directorios de backup..."
    
    # Crear directorios principales
    mkdir -p $BACKUP_DAILY
    mkdir -p $BACKUP_WEEKLY
    mkdir -p $BACKUP_MONTHLY
    mkdir -p $BACKUP_YEARLY
    mkdir -p $BACKUP_LOGS
    mkdir -p $BACKUP_SCRIPTS
    
    # Crear subdirectorios por tipo de backup
    mkdir -p $BACKUP_DAILY/{database,files,docker,config,system}
    mkdir -p $BACKUP_WEEKLY/{database,files,docker,config,system}
    mkdir -p $BACKUP_MONTHLY/{database,files,docker,config,system}
    mkdir -p $BACKUP_YEARLY/{database,files,docker,config,system}
    
    # Configurar permisos
    chown -R $VPS_USER:$VPS_USER $BACKUP_ROOT
    chmod -R 755 $BACKUP_ROOT
    
    log "Estructura de backup creada"
}

# =====================================================
# 🗄️ BACKUP DE BASE DE DATOS
# =====================================================

backup_database() {
    local backup_type=$1
    local backup_dir=$2
    local timestamp=$(date +%Y%m%d_%H%M%S)
    
    log "Iniciando backup de base de datos ($backup_type)..."
    
    # Backup de PostgreSQL
    if systemctl is-active --quiet postgresql; then
        local pg_backup_file="$backup_dir/database/postgresql_panas_ecosystem_$timestamp.sql"
        
        pg_dump -h localhost -U panas_user -d panas_ecosystem > $pg_backup_file
        gzip -$COMPRESSION_LEVEL $pg_backup_file
        
        log "PostgreSQL backup: ${pg_backup_file}.gz"
    else
        warn "PostgreSQL no está ejecutándose, saltando backup"
    fi
    
    # Backup de Redis
    if systemctl is-active --quiet redis-server; then
        local redis_backup_file="$backup_dir/database/redis_panas_$timestamp.rdb"
        
        redis-cli --rdb $redis_backup_file
        gzip -$COMPRESSION_LEVEL $redis_backup_file
        
        log "Redis backup: ${redis_backup_file}.gz"
    else
        warn "Redis no está ejecutándose, saltando backup"
    fi
    
    # Backup de MongoDB (si está instalado)
    if command -v mongodump &> /dev/null; then
        local mongo_backup_dir="$backup_dir/database/mongodb_panas_$timestamp"
        
        mongodump --host localhost --port 27017 --db panas_ecosystem --out $mongo_backup_dir
        tar -czf "${mongo_backup_dir}.tar.gz" -C $backup_dir/database $(basename $mongo_backup_dir)
        rm -rf $mongo_backup_dir
        
        log "MongoDB backup: ${mongo_backup_dir}.tar.gz"
    fi
    
    log "Backup de base de datos completado"
}

# =====================================================
# 📁 BACKUP DE ARCHIVOS
# =====================================================

backup_files() {
    local backup_type=$1
    local backup_dir=$2
    local timestamp=$(date +%Y%m%d_%H%M%S)
    
    log "Iniciando backup de archivos ($backup_type)..."
    
    # Backup de directorio PANAS
    local panas_backup_file="$backup_dir/files/panas_ecosystem_$timestamp.tar.gz"
    tar -czf $panas_backup_file -C /opt panas
    
    log "PANAS ecosystem backup: $panas_backup_file"
    
    # Backup de configuraciones del sistema
    local config_backup_file="$backup_dir/config/system_config_$timestamp.tar.gz"
    tar -czf $config_backup_file \
        /etc/nginx \
        /etc/postgresql \
        /etc/redis \
        /etc/ssh \
        /etc/fail2ban \
        /etc/ufw \
        /opt/panas/config \
        /var/log/panas
    
    log "System config backup: $config_backup_file"
    
    # Backup de logs
    local logs_backup_file="$backup_dir/system/logs_$timestamp.tar.gz"
    tar -czf $logs_backup_file -C /var/log panas
    
    log "Logs backup: $logs_backup_file"
    
    log "Backup de archivos completado"
}

# =====================================================
# 🐳 BACKUP DE DOCKER
# =====================================================

backup_docker() {
    local backup_type=$1
    local backup_dir=$2
    local timestamp=$(date +%Y%m%d_%H%M%S)
    
    log "Iniciando backup de Docker ($backup_type)..."
    
    # Backup de volúmenes Docker
    local docker_volumes_backup="$backup_dir/docker/docker_volumes_$timestamp.tar.gz"
    
    # Obtener lista de volúmenes PANAS
    local panas_volumes=$(docker volume ls -q | grep panas || true)
    
    if [ ! -z "$panas_volumes" ]; then
        for volume in $panas_volumes; do
            log "Backing up Docker volume: $volume"
            docker run --rm -v $volume:/data -v $backup_dir/docker:/backup alpine \
                tar czf /backup/${volume}_$timestamp.tar.gz -C /data .
        done
    else
        warn "No se encontraron volúmenes Docker de PANAS"
    fi
    
    # Backup de imágenes Docker
    local docker_images_backup="$backup_dir/docker/docker_images_$timestamp.tar"
    
    # Obtener imágenes PANAS
    local panas_images=$(docker images --format "table {{.Repository}}:{{.Tag}}" | grep panas || true)
    
    if [ ! -z "$panas_images" ]; then
        for image in $panas_images; do
            log "Saving Docker image: $image"
            docker save $image >> $docker_images_backup
        done
        gzip $docker_images_backup
        log "Docker images backup: ${docker_images_backup}.gz"
    else
        warn "No se encontraron imágenes Docker de PANAS"
    fi
    
    # Backup de configuraciones Docker Compose
    local compose_backup="$backup_dir/docker/docker_compose_$timestamp.tar.gz"
    tar -czf $compose_backup -C /opt/panas/docker .
    
    log "Docker Compose backup: $compose_backup"
    
    log "Backup de Docker completado"
}

# =====================================================
# 💾 BACKUP DEL SISTEMA
# =====================================================

backup_system() {
    local backup_type=$1
    local backup_dir=$2
    local timestamp=$(date +%Y%m%d_%H%M%S)
    
    log "Iniciando backup del sistema ($backup_type)..."
    
    # Backup de usuarios y grupos
    local users_backup="$backup_dir/system/users_groups_$timestamp.tar.gz"
    tar -czf $users_backup \
        /etc/passwd \
        /etc/group \
        /etc/shadow \
        /etc/gshadow \
        /etc/sudoers
    
    log "Users and groups backup: $users_backup"
    
    # Backup de crontabs
    local crontab_backup="$backup_dir/system/crontabs_$timestamp.tar.gz"
    tar -czf $crontab_backup /var/spool/cron/crontabs /etc/cron.d
    
    log "Crontabs backup: $crontab_backup"
    
    # Backup de servicios systemd
    local services_backup="$backup_dir/system/systemd_services_$timestamp.tar.gz"
    tar -czf $services_backup /etc/systemd/system
    
    log "Systemd services backup: $services_backup"
    
    # Backup de información del sistema
    local system_info_backup="$backup_dir/system/system_info_$timestamp.txt"
    {
        echo "=== PANAS ECOSYSTEM SYSTEM INFO ==="
        echo "Date: $(date)"
        echo "Hostname: $(hostname)"
        echo "OS: $(cat /etc/os-release)"
        echo "Kernel: $(uname -r)"
        echo "Uptime: $(uptime)"
        echo "CPU: $(lscpu | grep 'Model name')"
        echo "Memory: $(free -h)"
        echo "Disk: $(df -h)"
        echo "Network: $(ip addr show)"
        echo "Services: $(systemctl list-units --state=running | grep -E '(nginx|postgresql|redis|docker|n8n)')"
        echo "Docker: $(docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}')"
    } > $system_info_backup
    
    log "System info backup: $system_info_backup"
    
    log "Backup del sistema completado"
}

# =====================================================
# 📸 SNAPSHOT DEL SISTEMA
# =====================================================

create_system_snapshot() {
    local snapshot_type=$1
    local timestamp=$(date +%Y%m%d_%H%M%S)
    
    log "Creando snapshot del sistema ($snapshot_type)..."
    
    # Verificar si el sistema soporta snapshots (LVM, ZFS, etc.)
    if command -v lvs &> /dev/null; then
        # LVM snapshots
        local lv_path=$(df / | tail -1 | awk '{print $1}' | sed 's/[0-9]*$//')
        local vg_name=$(lvs --noheadings -o vg_name $lv_path | tr -d ' ')
        local lv_name=$(lvs --noheadings -o lv_name $lv_path | tr -d ' ')
        
        if [ ! -z "$vg_name" ] && [ ! -z "$lv_name" ]; then
            local snapshot_name="panas-${snapshot_type}-${timestamp}"
            local snapshot_size="5G"
            
            lvcreate -L $snapshot_size -s -n $snapshot_name /dev/$vg_name/$lv_name
            
            log "LVM snapshot creado: $snapshot_name"
        fi
    elif command -v zfs &> /dev/null; then
        # ZFS snapshots
        local zfs_pool=$(df / | tail -1 | awk '{print $1}' | cut -d'/' -f1)
        local snapshot_name="panas-${snapshot_type}-${timestamp}"
        
        zfs snapshot $zfs_pool@$snapshot_name
        
        log "ZFS snapshot creado: $snapshot_name"
    else
        warn "Sistema de archivos no soporta snapshots nativos"
        
        # Crear snapshot manual usando rsync
        local snapshot_dir="$BACKUP_ROOT/snapshots/${snapshot_type}_${timestamp}"
        mkdir -p $snapshot_dir
        
        rsync -a --delete /opt/panas/ $snapshot_dir/panas/
        rsync -a --delete /etc/ $snapshot_dir/etc/
        rsync -a --delete /var/log/panas/ $snapshot_dir/logs/
        
        tar -czf "${snapshot_dir}.tar.gz" -C $BACKUP_ROOT/snapshots $(basename $snapshot_dir)
        rm -rf $snapshot_dir
        
        log "Snapshot manual creado: ${snapshot_dir}.tar.gz"
    fi
    
    log "Snapshot del sistema completado"
}

# =====================================================
# 🧹 LIMPIEZA DE BACKUPS ANTIGUOS
# =====================================================

cleanup_old_backups() {
    local backup_type=$1
    local retention_days=$2
    
    log "Limpiando backups antiguos ($backup_type, retención: $retention_days días)..."
    
    case $backup_type in
        "daily")
            find $BACKUP_DAILY -name "*.tar.gz" -mtime +$retention_days -delete
            find $BACKUP_DAILY -name "*.sql.gz" -mtime +$retention_days -delete
            find $BACKUP_DAILY -name "*.rdb.gz" -mtime +$retention_days -delete
            ;;
        "weekly")
            find $BACKUP_WEEKLY -name "*.tar.gz" -mtime +$((retention_days * 7)) -delete
            find $BACKUP_WEEKLY -name "*.sql.gz" -mtime +$((retention_days * 7)) -delete
            find $BACKUP_WEEKLY -name "*.rdb.gz" -mtime +$((retention_days * 7)) -delete
            ;;
        "monthly")
            find $BACKUP_MONTHLY -name "*.tar.gz" -mtime +$((retention_days * 30)) -delete
            find $BACKUP_MONTHLY -name "*.sql.gz" -mtime +$((retention_days * 30)) -delete
            find $BACKUP_MONTHLY -name "*.rdb.gz" -mtime +$((retention_days * 30)) -delete
            ;;
        "yearly")
            find $BACKUP_YEARLY -name "*.tar.gz" -mtime +$((retention_days * 365)) -delete
            find $BACKUP_YEARLY -name "*.sql.gz" -mtime +$((retention_days * 365)) -delete
            find $BACKUP_YEARLY -name "*.rdb.gz" -mtime +$((retention_days * 365)) -delete
            ;;
    esac
    
    log "Limpieza de backups antiguos completada"
}

# =====================================================
# 📧 NOTIFICACIONES
# =====================================================

send_notification() {
    local subject=$1
    local message=$2
    local status=$3
    
    # Enviar email si está configurado
    if [ ! -z "$NOTIFICATION_EMAIL" ]; then
        echo "$message" | mail -s "$subject" $NOTIFICATION_EMAIL
    fi
    
    # Enviar a Slack si está configurado
    if [ ! -z "$SLACK_WEBHOOK_URL" ]; then
        local color="good"
        if [ "$status" = "error" ]; then
            color="danger"
        elif [ "$status" = "warning" ]; then
            color="warning"
        fi
        
        curl -X POST -H 'Content-type: application/json' \
            --data "{\"attachments\":[{\"color\":\"$color\",\"title\":\"$subject\",\"text\":\"$message\"}]}" \
            $SLACK_WEBHOOK_URL
    fi
    
    log "Notificación enviada: $subject"
}

# =====================================================
# 📊 REPORTE DE BACKUP
# =====================================================

generate_backup_report() {
    local backup_type=$1
    local start_time=$2
    local end_time=$3
    local backup_dir=$4
    
    local duration=$(($end_time - $start_time))
    local report_file="$BACKUP_LOGS/backup_report_${backup_type}_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "=============================================="
        echo "  PANAS ECOSYSTEM BACKUP REPORT"
        echo "=============================================="
        echo "Backup Type: $backup_type"
        echo "Start Time: $(date -d @$start_time)"
        echo "End Time: $(date -d @$end_time)"
        echo "Duration: ${duration} seconds"
        echo "Backup Directory: $backup_dir"
        echo ""
        echo "=== BACKUP SUMMARY ==="
        
        # Contar archivos de backup
        local db_files=$(find $backup_dir/database -name "*.gz" 2>/dev/null | wc -l)
        local file_backups=$(find $backup_dir/files -name "*.tar.gz" 2>/dev/null | wc -l)
        local docker_backups=$(find $backup_dir/docker -name "*.tar.gz" 2>/dev/null | wc -l)
        local config_backups=$(find $backup_dir/config -name "*.tar.gz" 2>/dev/null | wc -l)
        local system_backups=$(find $backup_dir/system -name "*.tar.gz" 2>/dev/null | wc -l)
        
        echo "Database Backups: $db_files files"
        echo "File Backups: $file_backups files"
        echo "Docker Backups: $docker_backups files"
        echo "Config Backups: $config_backups files"
        echo "System Backups: $system_backups files"
        echo ""
        
        # Calcular tamaño total
        local total_size=$(du -sh $backup_dir 2>/dev/null | awk '{print $1}')
        echo "Total Backup Size: $total_size"
        echo ""
        
        echo "=== DISK USAGE ==="
        df -h /opt
        echo ""
        
        echo "=== BACKUP FILES ==="
        find $backup_dir -name "*.gz" -exec ls -lh {} \; | head -20
        echo ""
        
        echo "Report generated on: $(date)"
        echo "=============================================="
    } > $report_file
    
    log "Reporte de backup generado: $report_file"
    
    # Enviar reporte por email
    if [ ! -z "$NOTIFICATION_EMAIL" ]; then
        cat $report_file | mail -s "PANAS Backup Report - $backup_type" $NOTIFICATION_EMAIL
    fi
}

# =====================================================
# 🔄 FUNCIONES DE BACKUP POR TIPO
# =====================================================

run_daily_backup() {
    log "=== INICIANDO BACKUP DIARIO ==="
    
    local start_time=$(date +%s)
    local backup_dir=$BACKUP_DAILY
    
    # Verificar espacio en disco
    if ! check_disk_space 10; then
        error "Espacio insuficiente para backup diario"
        return 1
    fi
    
    backup_database "daily" $backup_dir
    backup_files "daily" $backup_dir
    backup_docker "daily" $backup_dir
    backup_system "daily" $backup_dir
    
    # Limpiar backups antiguos
    cleanup_old_backups "daily" $DAILY_RETENTION
    
    local end_time=$(date +%s)
    generate_backup_report "daily" $start_time $end_time $backup_dir
    
    send_notification "PANAS Daily Backup Completed" "Daily backup completed successfully in $((end_time - start_time)) seconds" "success"
    
    log "=== BACKUP DIARIO COMPLETADO ==="
}

run_weekly_backup() {
    log "=== INICIANDO BACKUP SEMANAL ==="
    
    local start_time=$(date +%s)
    local backup_dir=$BACKUP_WEEKLY
    
    # Verificar espacio en disco
    if ! check_disk_space 20; then
        error "Espacio insuficiente para backup semanal"
        return 1
    fi
    
    backup_database "weekly" $backup_dir
    backup_files "weekly" $backup_dir
    backup_docker "weekly" $backup_dir
    backup_system "weekly" $backup_dir
    create_system_snapshot "weekly"
    
    # Limpiar backups antiguos
    cleanup_old_backups "weekly" $WEEKLY_RETENTION
    
    local end_time=$(date +%s)
    generate_backup_report "weekly" $start_time $end_time $backup_dir
    
    send_notification "PANAS Weekly Backup Completed" "Weekly backup completed successfully in $((end_time - start_time)) seconds" "success"
    
    log "=== BACKUP SEMANAL COMPLETADO ==="
}

run_monthly_backup() {
    log "=== INICIANDO BACKUP MENSUAL ==="
    
    local start_time=$(date +%s)
    local backup_dir=$BACKUP_MONTHLY
    
    # Verificar espacio en disco
    if ! check_disk_space 50; then
        error "Espacio insuficiente para backup mensual"
        return 1
    fi
    
    backup_database "monthly" $backup_dir
    backup_files "monthly" $backup_dir
    backup_docker "monthly" $backup_dir
    backup_system "monthly" $backup_dir
    create_system_snapshot "monthly"
    
    # Limpiar backups antiguos
    cleanup_old_backups "monthly" $MONTHLY_RETENTION
    
    local end_time=$(date +%s)
    generate_backup_report "monthly" $start_time $end_time $backup_dir
    
    send_notification "PANAS Monthly Backup Completed" "Monthly backup completed successfully in $((end_time - start_time)) seconds" "success"
    
    log "=== BACKUP MENSUAL COMPLETADO ==="
}

run_yearly_backup() {
    log "=== INICIANDO BACKUP ANUAL ==="
    
    local start_time=$(date +%s)
    local backup_dir=$BACKUP_YEARLY
    
    # Verificar espacio en disco
    if ! check_disk_space 100; then
        error "Espacio insuficiente para backup anual"
        return 1
    fi
    
    backup_database "yearly" $backup_dir
    backup_files "yearly" $backup_dir
    backup_docker "yearly" $backup_dir
    backup_system "yearly" $backup_dir
    create_system_snapshot "yearly"
    
    # Limpiar backups antiguos
    cleanup_old_backups "yearly" $YEARLY_RETENTION
    
    local end_time=$(date +%s)
    generate_backup_report "yearly" $start_time $end_time $backup_dir
    
    send_notification "PANAS Yearly Backup Completed" "Yearly backup completed successfully in $((end_time - start_time)) seconds" "success"
    
    log "=== BACKUP ANUAL COMPLETADO ==="
}

# =====================================================
# 📋 CONFIGURACIÓN DE CRON
# =====================================================

setup_cron_jobs() {
    log "Configurando trabajos cron para backups..."
    
    # Crear archivo de cron para backups
    cat > /etc/cron.d/panas-backups << 'EOF'
# PANAS Ecosystem Backup Cron Jobs
# Backup diario a las 2:00 AM
0 2 * * * root /opt/panas/backups/scripts/backup-automation.sh daily

# Backup semanal los domingos a las 3:00 AM
0 3 * * 0 root /opt/panas/backups/scripts/backup-automation.sh weekly

# Backup mensual el primer día del mes a las 4:00 AM
0 4 1 * * root /opt/panas/backups/scripts/backup-automation.sh monthly

# Backup anual el 1 de enero a las 5:00 AM
0 5 1 1 * root /opt/panas/backups/scripts/backup-automation.sh yearly

# Limpieza de logs antiguos semanalmente
0 6 * * 0 root find /opt/panas/backups/logs -name "*.txt" -mtime +30 -delete
EOF
    
    log "Trabajos cron configurados"
}

# =====================================================
# 📊 RESUMEN DE CONFIGURACIÓN
# =====================================================

show_backup_summary() {
    echo
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  💾 BACKUP AUTOMATION SETUP COMPLETE  💾${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo
    echo -e "${CYAN}📁 BACKUP DIRECTORIES:${NC}"
    echo -e "   Daily: $BACKUP_DAILY"
    echo -e "   Weekly: $BACKUP_WEEKLY"
    echo -e "   Monthly: $BACKUP_MONTHLY"
    echo -e "   Yearly: $BACKUP_YEARLY"
    echo -e "   Logs: $BACKUP_LOGS"
    echo
    echo -e "${CYAN}⏰ BACKUP SCHEDULE:${NC}"
    echo -e "   Daily: 2:00 AM (retention: $DAILY_RETENTION days)"
    echo -e "   Weekly: Sunday 3:00 AM (retention: $WEEKLY_RETENTION weeks)"
    echo -e "   Monthly: 1st day 4:00 AM (retention: $MONTHLY_RETENTION months)"
    echo -e "   Yearly: January 1st 5:00 AM (retention: $YEARLY_RETENTION years)"
    echo
    echo -e "${CYAN}📦 BACKUP TYPES:${NC}"
    echo -e "   🗄️ Database: PostgreSQL, Redis, MongoDB"
    echo -e "   📁 Files: PANAS ecosystem, configs, logs"
    echo -e "   🐳 Docker: Volumes, images, compose files"
    echo -e "   💾 System: Users, services, system info"
    echo -e "   📸 Snapshots: LVM, ZFS, or manual"
    echo
    echo -e "${CYAN}🔔 NOTIFICATIONS:${NC}"
    echo -e "   Email: $NOTIFICATION_EMAIL"
    echo -e "   Slack: ${SLACK_WEBHOOK_URL:-'Not configured'}"
    echo
    echo -e "${CYAN}📊 MONITORING:${NC}"
    echo -e "   Reports: $BACKUP_LOGS/backup_report_*.txt"
    echo -e "   Logs: $BACKUP_LOGS/"
    echo -e "   Cron: /etc/cron.d/panas-backups"
    echo
    echo -e "${YELLOW}⚠️  IMPORTANT:${NC}"
    echo -e "   1. Verificar espacio en disco regularmente"
    echo -e "   2. Probar restauración de backups"
    echo -e "   3. Configurar notificaciones externas"
    echo -e "   4. Monitorear logs de backup"
    echo -e "   5. Rotar claves de acceso periódicamente"
    echo
    echo -e "${GREEN}✅ Backup automation configurado el $(date)${NC}"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local backup_type=${1:-"setup"}
    
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  💾 PANAS BACKUP AUTOMATION SETUP  💾${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    case $backup_type in
        "setup")
            check_root
            create_backup_structure
            setup_cron_jobs
            show_backup_summary
            ;;
        "daily")
            run_daily_backup
            ;;
        "weekly")
            run_weekly_backup
            ;;
        "monthly")
            run_monthly_backup
            ;;
        "yearly")
            run_yearly_backup
            ;;
        *)
            error "Tipo de backup no válido: $backup_type"
            echo "Uso: $0 [setup|daily|weekly|monthly|yearly]"
            exit 1
            ;;
    esac
}

# Ejecutar función principal
main "$@"
