#!/bin/bash

# =====================================================
# 🚀 DEPLOY APP SCRIPT - VPS PANAS
# =====================================================
# 
# Script para desplegar aplicaciones PANAS en el VPS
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

PANAS_ROOT="/opt/panas"
APPS_DIR="$PANAS_ROOT/apps"
NGINX_CONFIG="/etc/nginx/sites-available"
NGINX_ENABLED="/etc/nginx/sites-enabled"

# Colores para diferentes tipos de aplicación
declare -A APP_COLORS=(
    ["panas-landing"]="\033[0;32m"      # Verde
    ["panas-orchestrator"]="\033[0;34m" # Azul
    ["medical-app"]="\033[0;36m"        # Cyan
    ["real-estate"]="\033[0;35m"        # Magenta
    ["exchange"]="\033[0;33m"           # Amarillo
)

# =====================================================
# 🔍 VERIFICACIONES INICIALES
# =====================================================

check_prerequisites() {
    log "Verificando prerequisitos..."
    
    # Verificar Docker
    if ! command -v docker &> /dev/null; then
        error "Docker no está instalado"
        exit 1
    fi
    
    # Verificar Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        error "Docker Compose no está instalado"
        exit 1
    fi
    
    # Verificar Nginx
    if ! command -v nginx &> /dev/null; then
        error "Nginx no está instalado"
        exit 1
    fi
    
    # Verificar que Docker esté ejecutándose
    if ! systemctl is-active --quiet docker; then
        error "Docker no está ejecutándose"
        exit 1
    fi
    
    log "Prerequisitos verificados correctamente"
}

# =====================================================
# 📁 PREPARACIÓN DE APLICACIÓN
# =====================================================

prepare_application() {
    local app_name=$1
    local app_port=$2
    local app_repo=$3
    
    log "Preparando aplicación: $app_name"
    
    # Crear directorio de aplicación
    local app_dir="$APPS_DIR/$app_name"
    mkdir -p "$app_dir"
    
    # Si es un repositorio Git, clonarlo
    if [ ! -z "$app_repo" ]; then
        if [ -d "$app_dir/.git" ]; then
            log "Actualizando repositorio existente..."
            cd "$app_dir"
            git pull origin main
        else
            log "Clonando repositorio: $app_repo"
            git clone "$app_repo" "$app_dir"
        fi
    fi
    
    # Crear Dockerfile si no existe
    if [ ! -f "$app_dir/Dockerfile" ]; then
        create_dockerfile "$app_dir" "$app_name" "$app_port"
    fi
    
    # Crear docker-compose.yml si no existe
    if [ ! -f "$app_dir/docker-compose.yml" ]; then
        create_docker_compose "$app_dir" "$app_name" "$app_port"
    fi
    
    # Crear archivo de configuración Nginx
    create_nginx_config "$app_name" "$app_port"
    
    log "Aplicación $app_name preparada"
}

# =====================================================
# 🐳 CREACIÓN DE DOCKERFILE
# =====================================================

create_dockerfile() {
    local app_dir=$1
    local app_name=$2
    local app_port=$3
    
    log "Creando Dockerfile para $app_name"
    
    cat > "$app_dir/Dockerfile" << EOF
# PANAS $app_name Dockerfile
FROM node:18-alpine

WORKDIR /app

# Instalar dependencias del sistema
RUN apk add --no-cache \\
    curl \\
    bash \\
    python3 \\
    make \\
    g++

# Copiar archivos de dependencias
COPY package*.json ./

# Instalar dependencias
RUN npm ci --only=production

# Copiar código fuente
COPY . .

# Crear usuario no-root
RUN addgroup -g 1001 -S nodejs
RUN adduser -S panas -u 1001

# Cambiar ownership
RUN chown -R panas:nodejs /app
USER panas

# Exponer puerto
EXPOSE $app_port

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \\
  CMD curl -f http://localhost:$app_port/health || exit 1

# Comando de inicio
CMD ["npm", "start"]
EOF
    
    log "Dockerfile creado para $app_name"
}

# =====================================================
# 📝 CREACIÓN DE DOCKER COMPOSE
# =====================================================

create_docker_compose() {
    local app_dir=$1
    local app_name=$2
    local app_port=$3
    
    log "Creando docker-compose.yml para $app_name"
    
    cat > "$app_dir/docker-compose.yml" << EOF
version: '3.8'

services:
  $app_name:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: panas-$app_name
    restart: unless-stopped
    environment:
      NODE_ENV: production
      PORT: $app_port
      DATABASE_URL: postgresql://panas_user:panas_secure_password_2024@postgresql:5432/panas_ecosystem
      REDIS_URL: redis://:panas_redis_password_2024@redis:6379
    volumes:
      - /opt/panas/data/$app_name:/app/data
      - /var/log/panas/$app_name:/app/logs
    ports:
      - "$app_port:$app_port"
    networks:
      - panas-web-network
    depends_on:
      - postgresql
      - redis
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:$app_port/health"]
      interval: 30s
      timeout: 10s
      retries: 3

networks:
  panas-web-network:
    external: true
EOF
    
    log "docker-compose.yml creado para $app_name"
}

# =====================================================
# 🌐 CREACIÓN DE CONFIGURACIÓN NGINX
# =====================================================

create_nginx_config() {
    local app_name=$1
    local app_port=$2
    
    log "Creando configuración Nginx para $app_name"
    
    # Obtener color para la aplicación
    local color="${APP_COLORS[$app_name]:-\033[0;37m}"
    
    cat > "$NGINX_CONFIG/$app_name" << EOF
server {
    listen 80;
    server_name $app_name.panacea-icono.com;
    
    # Logs
    access_log /var/log/nginx/$app_name.access.log;
    error_log /var/log/nginx/$app_name.error.log;
    
    # Proxy a la aplicación
    location / {
        proxy_pass http://localhost:$app_port;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }
    
    # Health check
    location /health {
        proxy_pass http://localhost:$app_port/health;
        access_log off;
    }
    
    # Static files
    location /static/ {
        proxy_pass http://localhost:$app_port/static/;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
EOF
    
    # Habilitar sitio
    ln -sf "$NGINX_CONFIG/$app_name" "$NGINX_ENABLED/"
    
    log "Configuración Nginx creada para $app_name"
}

# =====================================================
# 🚀 DESPLIEGUE DE APLICACIÓN
# =====================================================

deploy_application() {
    local app_name=$1
    
    log "Desplegando aplicación: $app_name"
    
    local app_dir="$APPS_DIR/$app_name"
    
    if [ ! -d "$app_dir" ]; then
        error "Directorio de aplicación no encontrado: $app_dir"
        exit 1
    fi
    
    # Detener aplicación existente si está ejecutándose
    cd "$app_dir"
    if [ -f "docker-compose.yml" ]; then
        log "Deteniendo aplicación existente..."
        docker-compose down || true
    fi
    
    # Construir y ejecutar aplicación
    log "Construyendo aplicación..."
    docker-compose build --no-cache
    
    log "Ejecutando aplicación..."
    docker-compose up -d
    
    # Verificar que la aplicación esté ejecutándose
    sleep 10
    if docker-compose ps | grep -q "Up"; then
        log "Aplicación $app_name desplegada exitosamente"
    else
        error "Error al desplegar aplicación $app_name"
        docker-compose logs
        exit 1
    fi
    
    # Recargar Nginx
    nginx -t && systemctl reload nginx
    
    log "Aplicación $app_name desplegada y configurada"
}

# =====================================================
# 🔍 VERIFICACIÓN DE DESPLIEGUE
# =====================================================

verify_deployment() {
    local app_name=$1
    local app_port=$2
    
    log "Verificando despliegue de $app_name..."
    
    # Verificar contenedor
    if docker ps | grep -q "panas-$app_name"; then
        log "✅ Contenedor ejecutándose"
    else
        error "❌ Contenedor no ejecutándose"
        return 1
    fi
    
    # Verificar puerto
    if ss -tlnp | grep -q ":$app_port "; then
        log "✅ Puerto $app_port abierto"
    else
        error "❌ Puerto $app_port no abierto"
        return 1
    fi
    
    # Verificar health check
    if curl -f "http://localhost:$app_port/health" &>/dev/null; then
        log "✅ Health check exitoso"
    else
        warn "⚠️  Health check fallido"
    fi
    
    # Verificar Nginx
    if nginx -t &>/dev/null; then
        log "✅ Configuración Nginx válida"
    else
        error "❌ Configuración Nginx inválida"
        return 1
    fi
    
    log "Verificación completada para $app_name"
}

# =====================================================
# 📊 ESTADO DE APLICACIONES
# =====================================================

show_applications_status() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  📊 PANAS APPLICATIONS STATUS  📊${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    # Verificar aplicaciones PANAS
    local apps=("panas-landing" "panas-orchestrator" "medical-app" "real-estate" "exchange")
    local ports=(3000 3001 3002 3003 3004)
    
    for i in "${!apps[@]}"; do
        local app="${apps[$i]}"
        local port="${ports[$i]}"
        local color="${APP_COLORS[$app]:-\033[0;37m}"
        
        echo -e "${color}🎯 $app (Puerto: $port)${NC}"
        
        # Verificar contenedor
        if docker ps | grep -q "panas-$app"; then
            echo -e "  ✅ Contenedor: ${GREEN}Ejecutándose${NC}"
        else
            echo -e "  ❌ Contenedor: ${RED}No ejecutándose${NC}"
        fi
        
        # Verificar puerto
        if ss -tlnp | grep -q ":$port "; then
            echo -e "  ✅ Puerto: ${GREEN}Abierto${NC}"
        else
            echo -e "  ❌ Puerto: ${RED}Cerrado${NC}"
        fi
        
        # Verificar health check
        if curl -f "http://localhost:$port/health" &>/dev/null; then
            echo -e "  ✅ Health: ${GREEN}OK${NC}"
        else
            echo -e "  ⚠️  Health: ${YELLOW}Fallido${NC}"
        fi
        
        echo
    done
    
    # Mostrar contenedores Docker
    echo -e "${CYAN}🐳 DOCKER CONTAINERS:${NC}"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep panas || echo "No PANAS containers running"
    echo
    
    # Mostrar configuración Nginx
    echo -e "${CYAN}🌐 NGINX CONFIGURATION:${NC}"
    ls -la "$NGINX_ENABLED/" | grep panas || echo "No PANAS Nginx configurations"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local app_name=$1
    local app_port=$2
    local app_repo=$3
    
    if [ -z "$app_name" ]; then
        echo -e "${PURPLE}============================================${NC}"
        echo -e "${PURPLE}  🚀 PANAS APP DEPLOYMENT SCRIPT  🚀${NC}"
        echo -e "${PURPLE}============================================${NC}"
        echo
        echo -e "${CYAN}Uso: $0 <app_name> <port> [repository_url]${NC}"
        echo
        echo -e "${YELLOW}Ejemplos:${NC}"
        echo "  $0 panas-landing 3000 https://github.com/panacea-icono/panas-landing.git"
        echo "  $0 medical-app 3002"
        echo "  $0 real-estate 3003"
        echo
        echo -e "${CYAN}Aplicaciones disponibles:${NC}"
        echo "  • panas-landing (Puerto: 3000)"
        echo "  • panas-orchestrator (Puerto: 3001)"
        echo "  • medical-app (Puerto: 3002)"
        echo "  • real-estate (Puerto: 3003)"
        echo "  • exchange (Puerto: 3004)"
        echo
        show_applications_status
        exit 1
    fi
    
    if [ -z "$app_port" ]; then
        error "Puerto requerido"
        exit 1
    fi
    
    check_prerequisites
    prepare_application "$app_name" "$app_port" "$app_repo"
    deploy_application "$app_name"
    verify_deployment "$app_name" "$app_port"
    
    echo
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  ✅ DEPLOYMENT COMPLETED  ✅${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo
    echo -e "${CYAN}🎯 Aplicación desplegada: $app_name${NC}"
    echo -e "${CYAN}🌐 URL: http://$app_name.panacea-icono.com${NC}"
    echo -e "${CYAN}🔧 Puerto: $app_port${NC}"
    echo -e "${CYAN}🐳 Contenedor: panas-$app_name${NC}"
    echo
    echo -e "${YELLOW}Comandos útiles:${NC}"
    echo "  Ver logs: docker logs panas-$app_name"
    echo "  Reiniciar: docker restart panas-$app_name"
    echo "  Detener: docker stop panas-$app_name"
    echo "  Nginx: systemctl reload nginx"
    echo
}

# Ejecutar función principal
main "$@"
