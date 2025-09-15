#!/bin/bash

# =====================================================
# 🐳 DOCKER & DOCKER COMPOSE SETUP
# =====================================================
# 
# Script para configurar Docker y Docker Compose
# para el ecosistema PANAS en VPS srv867213.hstgr.cloud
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
DOCKER_DIR="/opt/panas/docker"
COMPOSE_DIR="/opt/panas/docker/compose"
DATA_DIR="/opt/panas/data"
LOGS_DIR="/var/log/panas/docker"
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
# 🐳 INSTALACIÓN DE DOCKER
# =====================================================

install_docker() {
    log "Instalando Docker..."
    
    # Actualizar sistema
    apt update
    
    # Instalar dependencias
    apt install -y \
        apt-transport-https \
        ca-certificates \
        curl \
        gnupg \
        lsb-release
    
    # Agregar clave GPG de Docker
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # Agregar repositorio de Docker
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Actualizar repositorios
    apt update
    
    # Instalar Docker
    apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    
    # Iniciar y habilitar Docker
    systemctl start docker
    systemctl enable docker
    
    # Agregar usuario al grupo docker
    usermod -aG docker $VPS_USER
    
    # Verificar instalación
    docker --version
    docker compose version
    
    log "Docker instalado correctamente"
}

# =====================================================
# 📁 CREACIÓN DE ESTRUCTURA DE DIRECTORIOS
# =====================================================

create_docker_structure() {
    log "Creando estructura de directorios Docker..."
    
    # Crear directorios principales
    mkdir -p $DOCKER_DIR
    mkdir -p $COMPOSE_DIR
    mkdir -p $DATA_DIR
    mkdir -p $LOGS_DIR
    mkdir -p $CONFIG_DIR/docker
    
    # Crear directorios para cada servicio
    mkdir -p $DATA_DIR/postgresql
    mkdir -p $DATA_DIR/redis
    mkdir -p $DATA_DIR/mongodb
    mkdir -p $DATA_DIR/nginx
    mkdir -p $DATA_DIR/n8n
    mkdir -p $DATA_DIR/panas-landing
    mkdir -p $DATA_DIR/panas-orchestrator
    mkdir -p $DATA_DIR/medical-app
    mkdir -p $DATA_DIR/real-estate
    mkdir -p $DATA_DIR/exchange
    
    # Configurar permisos
    chown -R $VPS_USER:$VPS_USER $DOCKER_DIR
    chown -R $VPS_USER:$VPS_USER $DATA_DIR
    chmod -R 755 $DOCKER_DIR
    chmod -R 755 $DATA_DIR
    
    log "Estructura de directorios creada"
}

# =====================================================
# 🌐 CONFIGURACIÓN DE REDES DOCKER
# =====================================================

configure_docker_networks() {
    log "Configurando redes Docker..."
    
    # Crear red principal del ecosistema PANAS
    docker network create panas-network --driver bridge --subnet=172.20.0.0/16
    
    # Crear red para servicios de base de datos
    docker network create panas-db-network --driver bridge --subnet=172.21.0.0/16
    
    # Crear red para servicios web
    docker network create panas-web-network --driver bridge --subnet=172.22.0.0/16
    
    # Crear red para servicios de automatización
    docker network create panas-automation-network --driver bridge --subnet=172.23.0.0/16
    
    # Verificar redes
    docker network ls
    
    log "Redes Docker configuradas"
}

# =====================================================
# 📝 CREACIÓN DE DOCKER COMPOSE FILES
# =====================================================

create_docker_compose_files() {
    log "Creando archivos Docker Compose..."
    
    # Docker Compose principal del ecosistema
    cat > $COMPOSE_DIR/docker-compose.yml << 'EOF'
version: '3.8'

services:
  # =====================================================
  # 🗄️ SERVICIOS DE BASE DE DATOS
  # =====================================================
  
  postgresql:
    image: postgres:16-alpine
    container_name: panas-postgresql
    restart: unless-stopped
    environment:
      POSTGRES_DB: panas_ecosystem
      POSTGRES_USER: panas_user
      POSTGRES_PASSWORD: panas_secure_password_2024
      POSTGRES_INITDB_ARGS: "--encoding=UTF-8 --lc-collate=C --lc-ctype=C"
    volumes:
      - /opt/panas/data/postgresql:/var/lib/postgresql/data
      - /opt/panas/config/docker/postgresql:/etc/postgresql
    ports:
      - "5432:5432"
    networks:
      - panas-db-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U panas_user -d panas_ecosystem"]
      interval: 30s
      timeout: 10s
      retries: 3

  redis:
    image: redis:7-alpine
    container_name: panas-redis
    restart: unless-stopped
    command: redis-server --requirepass panas_redis_password_2024 --appendonly yes
    volumes:
      - /opt/panas/data/redis:/data
      - /opt/panas/config/docker/redis:/usr/local/etc/redis
    ports:
      - "6379:6379"
    networks:
      - panas-db-network
    healthcheck:
      test: ["CMD", "redis-cli", "--raw", "incr", "ping"]
      interval: 30s
      timeout: 10s
      retries: 3

  mongodb:
    image: mongo:7
    container_name: panas-mongodb
    restart: unless-stopped
    environment:
      MONGO_INITDB_ROOT_USERNAME: panas_admin
      MONGO_INITDB_ROOT_PASSWORD: panas_mongo_password_2024
      MONGO_INITDB_DATABASE: panas_ecosystem
    volumes:
      - /opt/panas/data/mongodb:/data/db
      - /opt/panas/config/docker/mongodb:/etc/mongo
    ports:
      - "27017:27017"
    networks:
      - panas-db-network
    healthcheck:
      test: ["CMD", "mongosh", "--eval", "db.adminCommand('ping')"]
      interval: 30s
      timeout: 10s
      retries: 3

  # =====================================================
  # 🌐 SERVICIOS WEB Y PROXY
  # =====================================================
  
  nginx:
    image: nginx:alpine
    container_name: panas-nginx
    restart: unless-stopped
    volumes:
      - /opt/panas/config/docker/nginx:/etc/nginx/conf.d
      - /opt/panas/config/docker/nginx/ssl:/etc/nginx/ssl
      - /var/log/panas/docker/nginx:/var/log/nginx
    ports:
      - "80:80"
      - "443:443"
    networks:
      - panas-web-network
    depends_on:
      - panas-landing
      - panas-orchestrator
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  # =====================================================
  # 🎯 APLICACIONES DEL ECOSISTEMA PANAS
  # =====================================================
  
  panas-landing:
    build:
      context: /opt/panas/apps/panas-landing
      dockerfile: Dockerfile
    container_name: panas-landing
    restart: unless-stopped
    environment:
      NODE_ENV: production
      PORT: 3000
      DATABASE_URL: postgresql://panas_user:panas_secure_password_2024@postgresql:5432/panas_ecosystem
      REDIS_URL: redis://:panas_redis_password_2024@redis:6379
    volumes:
      - /opt/panas/data/panas-landing:/app/data
      - /var/log/panas/docker/panas-landing:/app/logs
    ports:
      - "3000:3000"
    networks:
      - panas-web-network
    depends_on:
      postgresql:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  panas-orchestrator:
    build:
      context: /opt/panas/apps/panas-orchestrator
      dockerfile: Dockerfile
    container_name: panas-orchestrator
    restart: unless-stopped
    environment:
      NODE_ENV: production
      PORT: 3001
      DATABASE_URL: postgresql://panas_user:panas_secure_password_2024@postgresql:5432/panas_ecosystem
      REDIS_URL: redis://:panas_redis_password_2024@redis:6379
    volumes:
      - /opt/panas/data/panas-orchestrator:/app/data
      - /var/log/panas/docker/panas-orchestrator:/app/logs
    ports:
      - "3001:3001"
    networks:
      - panas-web-network
    depends_on:
      postgresql:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3001/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  medical-app:
    build:
      context: /opt/panas/apps/medical-app
      dockerfile: Dockerfile
    container_name: panas-medical
    restart: unless-stopped
    environment:
      NODE_ENV: production
      PORT: 3002
      DATABASE_URL: postgresql://panas_user:panas_secure_password_2024@postgresql:5432/panas_ecosystem
      REDIS_URL: redis://:panas_redis_password_2024@redis:6379
    volumes:
      - /opt/panas/data/medical-app:/app/data
      - /var/log/panas/docker/medical-app:/app/logs
    ports:
      - "3002:3002"
    networks:
      - panas-web-network
    depends_on:
      postgresql:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3002/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  real-estate:
    build:
      context: /opt/panas/apps/real-estate
      dockerfile: Dockerfile
    container_name: panas-real-estate
    restart: unless-stopped
    environment:
      NODE_ENV: production
      PORT: 3003
      DATABASE_URL: postgresql://panas_user:panas_secure_password_2024@postgresql:5432/panas_ecosystem
      REDIS_URL: redis://:panas_redis_password_2024@redis:6379
    volumes:
      - /opt/panas/data/real-estate:/app/data
      - /var/log/panas/docker/real-estate:/app/logs
    ports:
      - "3003:3003"
    networks:
      - panas-web-network
    depends_on:
      postgresql:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3003/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  exchange:
    build:
      context: /opt/panas/apps/exchange
      dockerfile: Dockerfile
    container_name: panas-exchange
    restart: unless-stopped
    environment:
      NODE_ENV: production
      PORT: 3004
      DATABASE_URL: postgresql://panas_user:panas_secure_password_2024@postgresql:5432/panas_ecosystem
      REDIS_URL: redis://:panas_redis_password_2024@redis:6379
    volumes:
      - /opt/panas/data/exchange:/app/data
      - /var/log/panas/docker/exchange:/app/logs
    ports:
      - "3004:3004"
    networks:
      - panas-web-network
    depends_on:
      postgresql:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3004/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  # =====================================================
  # 🤖 SERVICIOS DE AUTOMATIZACIÓN
  # =====================================================
  
  n8n:
    image: n8nio/n8n:latest
    container_name: panas-n8n
    restart: unless-stopped
    environment:
      N8N_HOST: srv867213.hstgr.cloud
      N8N_PORT: 5678
      N8N_PROTOCOL: https
      WEBHOOK_URL: https://srv867213.hstgr.cloud:5678/webhook
      N8N_ENCRYPTION_KEY: panas_n8n_encryption_2024
      DB_TYPE: postgresql
      DB_POSTGRESDB_HOST: postgresql
      DB_POSTGRESDB_PORT: 5432
      DB_POSTGRESDB_DATABASE: panas_ecosystem
      DB_POSTGRESDB_USER: panas_user
      DB_POSTGRESDB_PASSWORD: panas_secure_password_2024
      N8N_USER_MANAGEMENT_DISABLED: false
      N8N_BASIC_AUTH_ACTIVE: true
      N8N_BASIC_AUTH_USER: admin
      N8N_BASIC_AUTH_PASSWORD: panas_admin_2024
    volumes:
      - /opt/panas/data/n8n:/home/node/.n8n
      - /var/log/panas/docker/n8n:/home/node/logs
    ports:
      - "5678:5678"
    networks:
      - panas-automation-network
    depends_on:
      postgresql:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:5678/healthz"]
      interval: 30s
      timeout: 10s
      retries: 3

  # =====================================================
  # 📊 SERVICIOS DE MONITOREO
  # =====================================================
  
  prometheus:
    image: prom/prometheus:latest
    container_name: panas-prometheus
    restart: unless-stopped
    volumes:
      - /opt/panas/config/docker/prometheus:/etc/prometheus
      - /opt/panas/data/prometheus:/prometheus
    ports:
      - "9090:9090"
    networks:
      - panas-automation-network
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'
      - '--web.console.libraries=/etc/prometheus/console_libraries'
      - '--web.console.templates=/etc/prometheus/consoles'
      - '--storage.tsdb.retention.time=200h'
      - '--web.enable-lifecycle'

  grafana:
    image: grafana/grafana:latest
    container_name: panas-grafana
    restart: unless-stopped
    environment:
      GF_SECURITY_ADMIN_PASSWORD: panas_grafana_password_2024
      GF_USERS_ALLOW_SIGN_UP: false
    volumes:
      - /opt/panas/data/grafana:/var/lib/grafana
      - /opt/panas/config/docker/grafana:/etc/grafana/provisioning
    ports:
      - "3005:3000"
    networks:
      - panas-automation-network
    depends_on:
      - prometheus

# =====================================================
# 🌐 REDES DOCKER
# =====================================================

networks:
  panas-network:
    external: true
  panas-db-network:
    external: true
  panas-web-network:
    external: true
  panas-automation-network:
    external: true

# =====================================================
# 📊 VOLÚMENES DOCKER
# =====================================================

volumes:
  panas-postgresql-data:
    driver: local
  panas-redis-data:
    driver: local
  panas-mongodb-data:
    driver: local
  panas-n8n-data:
    driver: local
  panas-prometheus-data:
    driver: local
  panas-grafana-data:
    driver: local
EOF

    # Docker Compose para desarrollo
    cat > $COMPOSE_DIR/docker-compose.dev.yml << 'EOF'
version: '3.8'

services:
  # Servicios de desarrollo (hot reload, debug, etc.)
  panas-landing-dev:
    build:
      context: /opt/panas/apps/panas-landing
      dockerfile: Dockerfile.dev
    container_name: panas-landing-dev
    restart: unless-stopped
    environment:
      NODE_ENV: development
      PORT: 3000
      DEBUG: panas:*
    volumes:
      - /opt/panas/apps/panas-landing:/app
      - /app/node_modules
    ports:
      - "3000:3000"
    networks:
      - panas-web-network
    depends_on:
      - postgresql
      - redis

  panas-orchestrator-dev:
    build:
      context: /opt/panas/apps/panas-orchestrator
      dockerfile: Dockerfile.dev
    container_name: panas-orchestrator-dev
    restart: unless-stopped
    environment:
      NODE_ENV: development
      PORT: 3001
      DEBUG: panas:*
    volumes:
      - /opt/panas/apps/panas-orchestrator:/app
      - /app/node_modules
    ports:
      - "3001:3001"
    networks:
      - panas-web-network
    depends_on:
      - postgresql
      - redis

  # Base de datos para desarrollo
  postgresql-dev:
    image: postgres:16-alpine
    container_name: panas-postgresql-dev
    restart: unless-stopped
    environment:
      POSTGRES_DB: panas_ecosystem_dev
      POSTGRES_USER: panas_user
      POSTGRES_PASSWORD: panas_secure_password_2024
    volumes:
      - /opt/panas/data/postgresql-dev:/var/lib/postgresql/data
    ports:
      - "5433:5432"
    networks:
      - panas-web-network

  redis-dev:
    image: redis:7-alpine
    container_name: panas-redis-dev
    restart: unless-stopped
    command: redis-server --requirepass panas_redis_password_2024
    volumes:
      - /opt/panas/data/redis-dev:/data
    ports:
      - "6380:6379"
    networks:
      - panas-web-network

networks:
  panas-web-network:
    external: true
EOF

    # Docker Compose para testing
    cat > $COMPOSE_DIR/docker-compose.test.yml << 'EOF'
version: '3.8'

services:
  # Servicios para testing
  test-postgresql:
    image: postgres:16-alpine
    container_name: panas-test-postgresql
    environment:
      POSTGRES_DB: panas_ecosystem_test
      POSTGRES_USER: panas_user
      POSTGRES_PASSWORD: panas_secure_password_2024
    ports:
      - "5434:5432"
    networks:
      - panas-web-network

  test-redis:
    image: redis:7-alpine
    container_name: panas-test-redis
    command: redis-server --requirepass panas_redis_password_2024
    ports:
      - "6381:6379"
    networks:
      - panas-web-network

  # Ejecutor de tests
  test-runner:
    build:
      context: /opt/panas/apps/panas-landing
      dockerfile: Dockerfile.test
    container_name: panas-test-runner
    environment:
      NODE_ENV: test
      DATABASE_URL: postgresql://panas_user:panas_secure_password_2024@test-postgresql:5432/panas_ecosystem_test
      REDIS_URL: redis://:panas_redis_password_2024@test-redis:6379
    volumes:
      - /opt/panas/apps/panas-landing:/app
    networks:
      - panas-web-network
    depends_on:
      - test-postgresql
      - test-redis

networks:
  panas-web-network:
    external: true
EOF

    log "Archivos Docker Compose creados"
}

# =====================================================
# 📝 CREACIÓN DE DOCKERFILES
# =====================================================

create_dockerfiles() {
    log "Creando Dockerfiles para aplicaciones..."
    
    # Dockerfile para panas-landing
    cat > $CONFIG_DIR/docker/Dockerfile.panas-landing << 'EOF'
# PANAS Landing - Production Dockerfile
FROM node:18-alpine

WORKDIR /app

# Instalar dependencias del sistema
RUN apk add --no-cache \
    curl \
    bash \
    python3 \
    make \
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
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:3000/health || exit 1

# Comando de inicio
CMD ["npm", "start"]
EOF

    # Dockerfile para desarrollo
    cat > $CONFIG_DIR/docker/Dockerfile.dev << 'EOF'
# PANAS Applications - Development Dockerfile
FROM node:18-alpine

WORKDIR /app

# Instalar dependencias del sistema
RUN apk add --no-cache \
    curl \
    bash \
    python3 \
    make \
    g++ \
    git

# Instalar nodemon globalmente
RUN npm install -g nodemon

# Copiar archivos de dependencias
COPY package*.json ./

# Instalar todas las dependencias (incluyendo dev)
RUN npm install

# Crear usuario no-root
RUN addgroup -g 1001 -S nodejs
RUN adduser -S panas -u 1001

# Cambiar ownership
RUN chown -R panas:nodejs /app
USER panas

# Exponer puerto
EXPOSE 3000

# Comando de inicio con hot reload
CMD ["npm", "run", "dev"]
EOF

    # Dockerfile para testing
    cat > $CONFIG_DIR/docker/Dockerfile.test << 'EOF'
# PANAS Applications - Testing Dockerfile
FROM node:18-alpine

WORKDIR /app

# Instalar dependencias del sistema
RUN apk add --no-cache \
    curl \
    bash \
    python3 \
    make \
    g++ \
    git

# Copiar archivos de dependencias
COPY package*.json ./

# Instalar dependencias incluyendo testing
RUN npm install

# Copiar código fuente
COPY . .

# Crear usuario no-root
RUN addgroup -g 1001 -S nodejs
RUN adduser -S panas -u 1001

# Cambiar ownership
RUN chown -R panas:nodejs /app
USER panas

# Comando de testing
CMD ["npm", "test"]
EOF

    log "Dockerfiles creados"
}

# =====================================================
# 📊 CONFIGURACIÓN DE MONITOREO
# =====================================================

configure_monitoring() {
    log "Configurando monitoreo Docker..."
    
    # Configuración de Prometheus
    mkdir -p $CONFIG_DIR/docker/prometheus
    
    cat > $CONFIG_DIR/docker/prometheus/prometheus.yml << 'EOF'
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  - "panas_rules.yml"

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']

  - job_name: 'panas-landing'
    static_configs:
      - targets: ['panas-landing:3000']
    metrics_path: '/metrics'
    scrape_interval: 30s

  - job_name: 'panas-orchestrator'
    static_configs:
      - targets: ['panas-orchestrator:3001']
    metrics_path: '/metrics'
    scrape_interval: 30s

  - job_name: 'postgresql'
    static_configs:
      - targets: ['postgresql:5432']
    scrape_interval: 30s

  - job_name: 'redis'
    static_configs:
      - targets: ['redis:6379']
    scrape_interval: 30s

  - job_name: 'n8n'
    static_configs:
      - targets: ['n8n:5678']
    metrics_path: '/metrics'
    scrape_interval: 30s

  - job_name: 'docker'
    static_configs:
      - targets: ['host.docker.internal:9323']
    scrape_interval: 30s
EOF

    # Reglas de Prometheus
    cat > $CONFIG_DIR/docker/prometheus/panas_rules.yml << 'EOF'
groups:
  - name: panas_ecosystem
    rules:
      - alert: HighCPUUsage
        expr: 100 - (avg by(instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High CPU usage detected"
          description: "CPU usage is above 80% for more than 5 minutes"

      - alert: HighMemoryUsage
        expr: (node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes * 100 > 80
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High memory usage detected"
          description: "Memory usage is above 80% for more than 5 minutes"

      - alert: DiskSpaceLow
        expr: (node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"}) * 100 < 10
        for: 5m
        labels:
          severity: critical
        annotations:
          summary: "Low disk space"
          description: "Disk space is below 10%"

      - alert: ServiceDown
        expr: up == 0
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "Service is down"
          description: "Service {{ $labels.instance }} is down"
EOF

    # Configuración de Grafana
    mkdir -p $CONFIG_DIR/docker/grafana/provisioning/datasources
    mkdir -p $CONFIG_DIR/docker/grafana/provisioning/dashboards
    
    cat > $CONFIG_DIR/docker/grafana/provisioning/datasources/prometheus.yml << 'EOF'
apiVersion: 1

datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: http://prometheus:9090
    isDefault: true
    editable: true
EOF

    log "Monitoreo configurado"
}

# =====================================================
# 🔄 SCRIPTS DE GESTIÓN DOCKER
# =====================================================

create_management_scripts() {
    log "Creando scripts de gestión Docker..."
    
    # Script para iniciar todos los servicios
    cat > $DOCKER_DIR/start-all.sh << 'EOF'
#!/bin/bash

echo "🚀 Iniciando todos los servicios del ecosistema PANAS..."

cd /opt/panas/docker/compose

# Crear redes si no existen
docker network create panas-network --driver bridge --subnet=172.20.0.0/16 2>/dev/null || true
docker network create panas-db-network --driver bridge --subnet=172.21.0.0/16 2>/dev/null || true
docker network create panas-web-network --driver bridge --subnet=172.22.0.0/16 2>/dev/null || true
docker network create panas-automation-network --driver bridge --subnet=172.23.0.0/16 2>/dev/null || true

# Iniciar servicios de base de datos primero
echo "🗄️ Iniciando servicios de base de datos..."
docker compose up -d postgresql redis mongodb

# Esperar a que las bases de datos estén listas
echo "⏳ Esperando a que las bases de datos estén listas..."
sleep 30

# Iniciar servicios web
echo "🌐 Iniciando servicios web..."
docker compose up -d panas-landing panas-orchestrator medical-app real-estate exchange

# Iniciar servicios de automatización
echo "🤖 Iniciando servicios de automatización..."
docker compose up -d n8n

# Iniciar servicios de monitoreo
echo "📊 Iniciando servicios de monitoreo..."
docker compose up -d prometheus grafana

# Iniciar proxy
echo "🔄 Iniciando proxy..."
docker compose up -d nginx

echo "✅ Todos los servicios iniciados correctamente!"
echo "🌐 Accede a:"
echo "   - PANAS Landing: http://srv867213.hstgr.cloud:3000"
echo "   - PANAS Orchestrator: http://srv867213.hstgr.cloud:3001"
echo "   - n8n: http://srv867213.hstgr.cloud:5678"
echo "   - Grafana: http://srv867213.hstgr.cloud:3005"
echo "   - Prometheus: http://srv867213.hstgr.cloud:9090"
EOF

    # Script para detener todos los servicios
    cat > $DOCKER_DIR/stop-all.sh << 'EOF'
#!/bin/bash

echo "🛑 Deteniendo todos los servicios del ecosistema PANAS..."

cd /opt/panas/docker/compose

# Detener todos los servicios
docker compose down

echo "✅ Todos los servicios detenidos correctamente!"
EOF

    # Script para reiniciar servicios
    cat > $DOCKER_DIR/restart-all.sh << 'EOF'
#!/bin/bash

echo "🔄 Reiniciando todos los servicios del ecosistema PANAS..."

cd /opt/panas/docker/compose

# Reiniciar todos los servicios
docker compose restart

echo "✅ Todos los servicios reiniciados correctamente!"
EOF

    # Script para logs
    cat > $DOCKER_DIR/logs.sh << 'EOF'
#!/bin/bash

SERVICE=$1

if [ -z "$SERVICE" ]; then
    echo "📋 Mostrando logs de todos los servicios..."
    cd /opt/panas/docker/compose
    docker compose logs -f
else
    echo "📋 Mostrando logs del servicio: $SERVICE"
    cd /opt/panas/docker/compose
    docker compose logs -f $SERVICE
fi
EOF

    # Script para backup
    cat > $DOCKER_DIR/backup.sh << 'EOF'
#!/bin/bash

BACKUP_DIR="/opt/panas/backups/docker"
DATE=$(date +%Y%m%d_%H%M%S)

echo "💾 Iniciando backup de contenedores Docker..."

mkdir -p $BACKUP_DIR

# Backup de volúmenes
echo "📦 Haciendo backup de volúmenes..."
docker run --rm -v panas-postgresql-data:/data -v $BACKUP_DIR:/backup alpine tar czf /backup/postgresql-data-$DATE.tar.gz -C /data .
docker run --rm -v panas-redis-data:/data -v $BACKUP_DIR:/backup alpine tar czf /backup/redis-data-$DATE.tar.gz -C /data .
docker run --rm -v panas-n8n-data:/data -v $BACKUP_DIR:/backup alpine tar czf /backup/n8n-data-$DATE.tar.gz -C /data .

# Backup de configuraciones
echo "⚙️ Haciendo backup de configuraciones..."
tar czf $BACKUP_DIR/docker-config-$DATE.tar.gz -C /opt/panas config/docker

# Limpiar backups antiguos (más de 7 días)
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "✅ Backup completado: $BACKUP_DIR"
EOF

    # Hacer ejecutables los scripts
    chmod +x $DOCKER_DIR/*.sh
    
    log "Scripts de gestión creados"
}

# =====================================================
# 📊 RESUMEN DE CONFIGURACIÓN
# =====================================================

show_docker_summary() {
    echo
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  🐳 DOCKER SETUP COMPLETED SUCCESSFULLY  🐳${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo
    echo -e "${CYAN}🐳 DOCKER VERSION:${NC}"
    docker --version
    docker compose version
    echo
    echo -e "${CYAN}🌐 DOCKER NETWORKS:${NC}"
    docker network ls | grep panas
    echo
    echo -e "${CYAN}📁 DOCKER DIRECTORIES:${NC}"
    echo -e "   Docker Root: $DOCKER_DIR"
    echo -e "   Compose Files: $COMPOSE_DIR"
    echo -e "   Data Directory: $DATA_DIR"
    echo -e "   Logs Directory: $LOGS_DIR"
    echo -e "   Config Directory: $CONFIG_DIR"
    echo
    echo -e "${CYAN}🚀 MANAGEMENT SCRIPTS:${NC}"
    echo -e "   Start All: $DOCKER_DIR/start-all.sh"
    echo -e "   Stop All: $DOCKER_DIR/stop-all.sh"
    echo -e "   Restart All: $DOCKER_DIR/restart-all.sh"
    echo -e "   Logs: $DOCKER_DIR/logs.sh"
    echo -e "   Backup: $DOCKER_DIR/backup.sh"
    echo
    echo -e "${CYAN}📊 SERVICES AVAILABLE:${NC}"
    echo -e "   🗄️ PostgreSQL: localhost:5432"
    echo -e "   🔴 Redis: localhost:6379"
    echo -e "   🍃 MongoDB: localhost:27017"
    echo -e "   🌐 Nginx: localhost:80/443"
    echo -e "   🎯 PANAS Landing: localhost:3000"
    echo -e "   🎯 PANAS Orchestrator: localhost:3001"
    echo -e "   🏥 Medical App: localhost:3002"
    echo -e "   🏠 Real Estate: localhost:3003"
    echo -e "   💱 Exchange: localhost:3004"
    echo -e "   🤖 n8n: localhost:5678"
    echo -e "   📊 Prometheus: localhost:9090"
    echo -e "   📈 Grafana: localhost:3005"
    echo
    echo -e "${YELLOW}⚠️  NEXT STEPS:${NC}"
    echo -e "   1. Ejecutar: $DOCKER_DIR/start-all.sh"
    echo -e "   2. Verificar servicios: docker ps"
    echo -e "   3. Configurar aplicaciones en /opt/panas/apps/"
    echo -e "   4. Configurar SSL para producción"
    echo -e "   5. Configurar monitoreo y alertas"
    echo
    echo -e "${GREEN}✅ Docker setup completado el $(date)${NC}"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🐳 PANAS DOCKER SETUP - UBUNTU 24.04  🐳${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    check_root
    
    install_docker
    create_docker_structure
    configure_docker_networks
    create_docker_compose_files
    create_dockerfiles
    configure_monitoring
    create_management_scripts
    
    show_docker_summary
}

# Ejecutar función principal
main "$@"
