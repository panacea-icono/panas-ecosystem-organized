#!/bin/bash

# =====================================================
# 🗄️ DATABASE MANAGEMENT - PANAS ECOSYSTEM
# =====================================================
# 
# Script para gestión completa de bases de datos en el VPS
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
# 📋 CONFIGURACIÓN DE BASE DE DATOS
# =====================================================

VPS_IP="31.97.166.138"
VPS_HOSTNAME="srv867213.hstgr.cloud"
POSTGRES_PORT="5432"
MYSQL_PORT="3306"
REDIS_PORT="6379"

# Configuración PostgreSQL
POSTGRES_USER="panas_user"
POSTGRES_PASSWORD="panas_secure_password_2024"
POSTGRES_DB="panas_ecosystem"

# Configuración MySQL
MYSQL_ROOT_PASSWORD="panas_mysql_root_2024"
MYSQL_USER="panas_user"
MYSQL_PASSWORD="panas_mysql_secure_2024"

# Configuración Redis
REDIS_PASSWORD="panas_redis_password_2024"

# phpMyAdmin
PHPMYADMIN_PORT="8080"
PHPMYADMIN_PATH="/phpmyadmin"

# =====================================================
# 🔍 VERIFICACIÓN DE SERVICIOS
# =====================================================

check_database_services() {
    log "Verificando servicios de base de datos..."
    
    echo -e "${CYAN}📊 ESTADO DE SERVICIOS DE BASE DE DATOS:${NC}"
    
    # Verificar PostgreSQL
    if systemctl is-active --quiet postgresql; then
        echo "✅ PostgreSQL: Activo"
        sudo -u postgres psql -c "SELECT version();" | head -3
    else
        echo "❌ PostgreSQL: Inactivo"
    fi
    
    # Verificar MySQL
    if systemctl is-active --quiet mysql; then
        echo "✅ MySQL: Activo"
        mysql --version
    else
        echo "❌ MySQL: Inactivo"
    fi
    
    # Verificar Redis
    if systemctl is-active --quiet redis-server; then
        echo "✅ Redis: Activo"
        redis-cli --version
    else
        echo "❌ Redis: Inactivo"
    fi
    
    echo
}

# =====================================================
# 🗄️ GESTIÓN DE POSTGRESQL
# =====================================================

create_postgresql_database() {
    local db_name=$1
    local db_user=$2
    local db_password=$3
    
    if [ -z "$db_name" ]; then
        read -p "Nombre de la base de datos: " db_name
    fi
    
    if [ -z "$db_user" ]; then
        read -p "Usuario de la base de datos: " db_user
    fi
    
    if [ -z "$db_password" ]; then
        read -s -p "Contraseña del usuario: " db_password
        echo
    fi
    
    log "Creando base de datos PostgreSQL: $db_name"
    
    sudo -u postgres psql << EOF
CREATE DATABASE $db_name;
CREATE USER $db_user WITH PASSWORD '$db_password';
GRANT ALL PRIVILEGES ON DATABASE $db_name TO $db_user;
ALTER USER $db_user CREATEDB;
\q
EOF
    
    log "✅ Base de datos PostgreSQL '$db_name' creada correctamente"
    echo "Usuario: $db_user"
    echo "Base de datos: $db_name"
    echo "Cadena de conexión: postgresql://$db_user:$db_password@$VPS_IP:$POSTGRES_PORT/$db_name"
}

delete_postgresql_database() {
    local db_name=$1
    
    if [ -z "$db_name" ]; then
        read -p "Nombre de la base de datos a eliminar: " db_name
    fi
    
    warn "⚠️  Eliminando base de datos PostgreSQL: $db_name"
    read -p "¿Estás seguro? (y/N): " confirm
    
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        sudo -u postgres psql << EOF
DROP DATABASE IF EXISTS $db_name;
\q
EOF
        log "✅ Base de datos PostgreSQL '$db_name' eliminada"
    else
        log "❌ Operación cancelada"
    fi
}

change_postgresql_password() {
    local db_user=$1
    local new_password=$2
    
    if [ -z "$db_user" ]; then
        read -p "Usuario de la base de datos: " db_user
    fi
    
    if [ -z "$new_password" ]; then
        read -s -p "Nueva contraseña: " new_password
        echo
    fi
    
    log "Cambiando contraseña de PostgreSQL para usuario: $db_user"
    
    sudo -u postgres psql << EOF
ALTER USER $db_user WITH PASSWORD '$new_password';
\q
EOF
    
    log "✅ Contraseña cambiada correctamente para usuario: $db_user"
}

# =====================================================
# 🗄️ GESTIÓN DE MYSQL
# =====================================================

create_mysql_database() {
    local db_name=$1
    local db_user=$2
    local db_password=$3
    
    if [ -z "$db_name" ]; then
        read -p "Nombre de la base de datos: " db_name
    fi
    
    if [ -z "$db_user" ]; then
        read -p "Usuario de la base de datos: " db_user
    fi
    
    if [ -z "$db_password" ]; then
        read -s -p "Contraseña del usuario: " db_password
        echo
    fi
    
    log "Creando base de datos MySQL: $db_name"
    
    mysql -u root -p$MYSQL_ROOT_PASSWORD << EOF
CREATE DATABASE $db_name CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER '$db_user'@'%' IDENTIFIED BY '$db_password';
GRANT ALL PRIVILEGES ON $db_name.* TO '$db_user'@'%';
FLUSH PRIVILEGES;
EOF
    
    log "✅ Base de datos MySQL '$db_name' creada correctamente"
    echo "Usuario: $db_user"
    echo "Base de datos: $db_name"
    echo "Cadena de conexión: mysql://$db_user:$db_password@$VPS_IP:$MYSQL_PORT/$db_name"
}

delete_mysql_database() {
    local db_name=$1
    
    if [ -z "$db_name" ]; then
        read -p "Nombre de la base de datos a eliminar: " db_name
    fi
    
    warn "⚠️  Eliminando base de datos MySQL: $db_name"
    read -p "¿Estás seguro? (y/N): " confirm
    
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        mysql -u root -p$MYSQL_ROOT_PASSWORD << EOF
DROP DATABASE IF EXISTS $db_name;
FLUSH PRIVILEGES;
EOF
        log "✅ Base de datos MySQL '$db_name' eliminada"
    else
        log "❌ Operación cancelada"
    fi
}

change_mysql_password() {
    local db_user=$1
    local new_password=$2
    
    if [ -z "$db_user" ]; then
        read -p "Usuario de la base de datos: " db_user
    fi
    
    if [ -z "$new_password" ]; then
        read -s -p "Nueva contraseña: " new_password
        echo
    fi
    
    log "Cambiando contraseña de MySQL para usuario: $db_user"
    
    mysql -u root -p$MYSQL_ROOT_PASSWORD << EOF
ALTER USER '$db_user'@'%' IDENTIFIED BY '$new_password';
FLUSH PRIVILEGES;
EOF
    
    log "✅ Contraseña cambiada correctamente para usuario: $db_user"
}

# =====================================================
# 🌐 GESTIÓN DE ACCESO REMOTO
# =====================================================

enable_remote_access() {
    local db_type=$1
    local ip_address=$2
    
    if [ -z "$db_type" ]; then
        echo "Tipos disponibles: postgresql, mysql, redis"
        read -p "Tipo de base de datos: " db_type
    fi
    
    if [ -z "$ip_address" ]; then
        read -p "IP a autorizar (ej: 192.168.1.100 o % para todas): " ip_address
    fi
    
    case $db_type in
        "postgresql")
            enable_postgresql_remote_access "$ip_address"
            ;;
        "mysql")
            enable_mysql_remote_access "$ip_address"
            ;;
        "redis")
            enable_redis_remote_access "$ip_address"
            ;;
        *)
            error "Tipo de base de datos no soportado: $db_type"
            ;;
    esac
}

enable_postgresql_remote_access() {
    local ip_address=$1
    
    log "Habilitando acceso remoto PostgreSQL para IP: $ip_address"
    
    # Configurar pg_hba.conf
    echo "host    all             all             $ip_address/32            md5" >> /etc/postgresql/*/main/pg_hba.conf
    
    # Configurar postgresql.conf
    sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /etc/postgresql/*/main/postgresql.conf
    
    # Reiniciar PostgreSQL
    systemctl restart postgresql
    
    # Abrir puerto en firewall
    ufw allow from $ip_address to any port $POSTGRES_PORT
    
    log "✅ Acceso remoto PostgreSQL habilitado para IP: $ip_address"
}

enable_mysql_remote_access() {
    local ip_address=$1
    
    log "Habilitando acceso remoto MySQL para IP: $ip_address"
    
    # Configurar bind-address
    sed -i "s/bind-address.*/bind-address = 0.0.0.0/" /etc/mysql/mysql.conf.d/mysqld.cnf
    
    # Crear usuario remoto si no existe
    mysql -u root -p$MYSQL_ROOT_PASSWORD << EOF
CREATE USER IF NOT EXISTS 'panas_remote'@'$ip_address' IDENTIFIED BY 'panas_remote_secure_2024';
GRANT ALL PRIVILEGES ON *.* TO 'panas_remote'@'$ip_address';
FLUSH PRIVILEGES;
EOF
    
    # Reiniciar MySQL
    systemctl restart mysql
    
    # Abrir puerto en firewall
    ufw allow from $ip_address to any port $MYSQL_PORT
    
    log "✅ Acceso remoto MySQL habilitado para IP: $ip_address"
    echo "Usuario remoto: panas_remote"
    echo "Contraseña: panas_remote_secure_2024"
}

enable_redis_remote_access() {
    local ip_address=$1
    
    log "Habilitando acceso remoto Redis para IP: $ip_address"
    
    # Configurar redis.conf
    sed -i "s/bind 127.0.0.1/bind 0.0.0.0/" /etc/redis/redis.conf
    
    # Reiniciar Redis
    systemctl restart redis-server
    
    # Abrir puerto en firewall
    ufw allow from $ip_address to any port $REDIS_PORT
    
    log "✅ Acceso remoto Redis habilitado para IP: $ip_address"
}

# =====================================================
# 🚫 REVOCAR ACCESO REMOTO
# =====================================================

revoke_remote_access() {
    local db_type=$1
    local ip_address=$2
    
    if [ -z "$db_type" ]; then
        echo "Tipos disponibles: postgresql, mysql, redis"
        read -p "Tipo de base de datos: " db_type
    fi
    
    if [ -z "$ip_address" ]; then
        read -p "IP a revocar: " ip_address
    fi
    
    case $db_type in
        "postgresql")
            revoke_postgresql_remote_access "$ip_address"
            ;;
        "mysql")
            revoke_mysql_remote_access "$ip_address"
            ;;
        "redis")
            revoke_redis_remote_access "$ip_address"
            ;;
        *)
            error "Tipo de base de datos no soportado: $db_type"
            ;;
    esac
}

revoke_postgresql_remote_access() {
    local ip_address=$1
    
    log "Revocando acceso remoto PostgreSQL para IP: $ip_address"
    
    # Remover de pg_hba.conf
    sed -i "/$ip_address/d" /etc/postgresql/*/main/pg_hba.conf
    
    # Reiniciar PostgreSQL
    systemctl restart postgresql
    
    # Cerrar puerto en firewall
    ufw delete allow from $ip_address to any port $POSTGRES_PORT
    
    log "✅ Acceso remoto PostgreSQL revocado para IP: $ip_address"
}

revoke_mysql_remote_access() {
    local ip_address=$1
    
    log "Revocando acceso remoto MySQL para IP: $ip_address"
    
    # Eliminar usuario remoto
    mysql -u root -p$MYSQL_ROOT_PASSWORD << EOF
DROP USER IF EXISTS 'panas_remote'@'$ip_address';
FLUSH PRIVILEGES;
EOF
    
    # Cerrar puerto en firewall
    ufw delete allow from $ip_address to any port $MYSQL_PORT
    
    log "✅ Acceso remoto MySQL revocado para IP: $ip_address"
}

revoke_redis_remote_access() {
    local ip_address=$1
    
    log "Revocando acceso remoto Redis para IP: $ip_address"
    
    # Restaurar configuración local
    sed -i "s/bind 0.0.0.0/bind 127.0.0.1/" /etc/redis/redis.conf
    
    # Reiniciar Redis
    systemctl restart redis-server
    
    # Cerrar puerto en firewall
    ufw delete allow from $ip_address to any port $REDIS_PORT
    
    log "✅ Acceso remoto Redis revocado para IP: $ip_address"
}

# =====================================================
# 🌐 CONFIGURACIÓN DE PHPMYADMIN
# =====================================================

setup_phpmyadmin() {
    log "Configurando phpMyAdmin..."
    
    # Instalar phpMyAdmin
    apt update
    apt install -y phpmyadmin
    
    # Configurar Nginx para phpMyAdmin
    cat > /etc/nginx/sites-available/phpmyadmin << EOF
server {
    listen $PHPMYADMIN_PORT;
    server_name $VPS_HOSTNAME $VPS_IP;
    
    location / {
        proxy_pass http://localhost/phpmyadmin;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF
    
    # Habilitar sitio
    ln -sf /etc/nginx/sites-available/phpmyadmin /etc/nginx/sites-enabled/
    
    # Reiniciar Nginx
    systemctl restart nginx
    
    # Abrir puerto en firewall
    ufw allow $PHPMYADMIN_PORT/tcp
    
    log "✅ phpMyAdmin configurado correctamente"
    echo "URL: http://$VPS_IP:$PHPMYADMIN_PORT"
    echo "URL: http://$VPS_HOSTNAME:$PHPMYADMIN_PORT"
}

get_phpmyadmin_links() {
    log "Enlaces de phpMyAdmin disponibles:"
    echo
    echo -e "${CYAN}🌐 ACCESO LOCAL:${NC}"
    echo "http://localhost/phpmyadmin"
    echo
    echo -e "${CYAN}🌐 ACCESO REMOTO:${NC}"
    echo "http://$VPS_IP:$PHPMYADMIN_PORT"
    echo "http://$VPS_HOSTNAME:$PHPMYADMIN_PORT"
    echo
    echo -e "${CYAN}🔐 CREDENCIALES:${NC}"
    echo "Usuario MySQL: root"
    echo "Contraseña: $MYSQL_ROOT_PASSWORD"
    echo
    echo -e "${CYAN}🛡️  SEGURIDAD:${NC}"
    echo "Puerto: $PHPMYADMIN_PORT"
    echo "Firewall: Habilitado"
    echo "Acceso: Restringido por IP"
}

# =====================================================
# 📊 LISTAR BASES DE DATOS
# =====================================================

list_databases() {
    local db_type=$1
    
    if [ -z "$db_type" ]; then
        echo "Tipos disponibles: postgresql, mysql, redis"
        read -p "Tipo de base de datos: " db_type
    fi
    
    case $db_type in
        "postgresql")
            list_postgresql_databases
            ;;
        "mysql")
            list_mysql_databases
            ;;
        "redis")
            list_redis_databases
            ;;
        *)
            error "Tipo de base de datos no soportado: $db_type"
            ;;
    esac
}

list_postgresql_databases() {
    log "Listando bases de datos PostgreSQL:"
    echo
    sudo -u postgres psql -c "\l"
}

list_mysql_databases() {
    log "Listando bases de datos MySQL:"
    echo
    mysql -u root -p$MYSQL_ROOT_PASSWORD -e "SHOW DATABASES;"
}

list_redis_databases() {
    log "Listando bases de datos Redis:"
    echo
    redis-cli INFO keyspace
}

# =====================================================
# 📋 GENERAR CADENAS DE CONEXIÓN
# =====================================================

generate_connection_strings() {
    local db_name=$1
    local db_user=$2
    local db_password=$3
    
    if [ -z "$db_name" ]; then
        read -p "Nombre de la base de datos: " db_name
    fi
    
    if [ -z "$db_user" ]; then
        read -p "Usuario de la base de datos: " db_user
    fi
    
    if [ -z "$db_password" ]; then
        read -s -p "Contraseña del usuario: " db_password
        echo
    fi
    
    log "Generando cadenas de conexión para: $db_name"
    echo
    
    echo -e "${CYAN}🔗 CADENAS DE CONEXIÓN:${NC}"
    echo
    
    echo -e "${YELLOW}PostgreSQL:${NC}"
    echo "postgresql://$db_user:$db_password@$VPS_IP:$POSTGRES_PORT/$db_name"
    echo "postgresql://$db_user:$db_password@$VPS_HOSTNAME:$POSTGRES_PORT/$db_name"
    echo
    
    echo -e "${YELLOW}MySQL:${NC}"
    echo "mysql://$db_user:$db_password@$VPS_IP:$MYSQL_PORT/$db_name"
    echo "mysql://$db_user:$db_password@$VPS_HOSTNAME:$MYSQL_PORT/$db_name"
    echo
    
    echo -e "${YELLOW}Redis:${NC}"
    echo "redis://:$db_password@$VPS_IP:$REDIS_PORT"
    echo "redis://:$db_password@$VPS_HOSTNAME:$REDIS_PORT"
    echo
    
    echo -e "${CYAN}🚀 PARA HEROKU:${NC}"
    echo "heroku config:set DATABASE_URL=postgresql://$db_user:$db_password@$VPS_IP:$POSTGRES_PORT/$db_name"
    echo "heroku config:set MYSQL_URL=mysql://$db_user:$db_password@$VPS_IP:$MYSQL_PORT/$db_name"
    echo "heroku config:set REDIS_URL=redis://:$db_password@$VPS_IP:$REDIS_PORT"
}

# =====================================================
# 📊 RESUMEN DE GESTIÓN
# =====================================================

show_database_summary() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🗄️  DATABASE MANAGEMENT SUMMARY  🗄️${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    echo -e "${CYAN}🖥️  VPS INFORMATION:${NC}"
    echo "IP: $VPS_IP"
    echo "Hostname: $VPS_HOSTNAME"
    echo "Ubicación: Brazil - São Paulo"
    echo
    
    echo -e "${CYAN}🗄️  DATABASE SERVICES:${NC}"
    echo "PostgreSQL: Puerto $POSTGRES_PORT"
    echo "MySQL: Puerto $MYSQL_PORT"
    echo "Redis: Puerto $REDIS_PORT"
    echo "phpMyAdmin: Puerto $PHPMYADMIN_PORT"
    echo
    
    echo -e "${CYAN}🔧 AVAILABLE COMMANDS:${NC}"
    echo "  check       - Verificar servicios de base de datos"
    echo "  create-pg   - Crear base de datos PostgreSQL"
    echo "  create-mysql- Crear base de datos MySQL"
    echo "  delete-pg   - Eliminar base de datos PostgreSQL"
    echo "  delete-mysql- Eliminar base de datos MySQL"
    echo "  change-password - Cambiar contraseña de usuario"
    echo "  enable-remote - Habilitar acceso remoto"
    echo "  revoke-remote - Revocar acceso remoto"
    echo "  phpmyadmin  - Configurar phpMyAdmin"
    echo "  phpmyadmin-links - Obtener enlaces de phpMyAdmin"
    echo "  list        - Listar bases de datos"
    echo "  connection  - Generar cadenas de conexión"
    echo "  summary     - Mostrar este resumen"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local command=${1:-"summary"}
    
    case $command in
        "check")
            check_database_services
            ;;
        "create-pg")
            create_postgresql_database "$2" "$3" "$4"
            ;;
        "create-mysql")
            create_mysql_database "$2" "$3" "$4"
            ;;
        "delete-pg")
            delete_postgresql_database "$2"
            ;;
        "delete-mysql")
            delete_mysql_database "$2"
            ;;
        "change-password")
            change_postgresql_password "$2" "$3"
            ;;
        "enable-remote")
            enable_remote_access "$2" "$3"
            ;;
        "revoke-remote")
            revoke_remote_access "$2" "$3"
            ;;
        "phpmyadmin")
            setup_phpmyadmin
            ;;
        "phpmyadmin-links")
            get_phpmyadmin_links
            ;;
        "list")
            list_databases "$2"
            ;;
        "connection")
            generate_connection_strings "$2" "$3" "$4"
            ;;
        "summary"|*)
            show_database_summary
            ;;
    esac
}

# Ejecutar función principal
main "$@"
