#!/bin/bash

# =====================================================
# 🌐 PANAS ECOSYSTEM INTEGRATION ORCHESTRATOR
# =====================================================
# 
# Integración completa: Docker VPS + Hostinger VPS + Heroku + GitHub + DB + Datasets + Repos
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
NC='\033[0m'

# =====================================================
# 📋 CONFIGURACIÓN DEL ECOSISTEMA
# =====================================================

# VPS Configuration
VPS_IP="31.97.166.138"
VPS_HOSTNAME="srv867213.hstgr.cloud"
VPS_USER="root"

# Hostinger VPS API
HOSTINGER_API_TOKEN="c1XasAAISOgySVVSwnEhzQbxkbYQ7MdRDoSA7tKA8ce21068"
HOSTINGER_API_URL="https://developers.hostinger.com/api/vps/v1"

# Heroku Configuration
HEROKU_APPS=(
    "panacea-icono"
    "kuchiuyas-bot-backend"
    "panas-medical-api"
    "panas-realestate-api"
    "panas-exchange-api"
)

# GitHub Configuration
GITHUB_ORG="panacea-icono"
GITHUB_REPOS=(
    "panacea-icono"
    "panas-landing"
    "panas-medical-app"
    "panas-real-estate-tokenization"
    "panas-exchange"
    "kuchiuyas_nft"
)

# Database Configuration
DATABASES=(
    "panas_ecosystem:postgresql"
    "panas_medical:mysql"
    "panas_realestate:postgresql"
    "panas_exchange:postgresql"
    "kuchiuyas_nft:mongodb"
)

# =====================================================
# 🔧 FUNCIONES DE UTILIDAD
# =====================================================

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
# 🐳 DOCKER VPS INTEGRATION
# =====================================================

setup_docker_vps_integration() {
    log "Configurando integración Docker en VPS..."
    
    # Crear script de integración Docker
    cat > docker/vps-integration/docker-compose.ecosystem.yml << 'EOF'
version: '3.8'

services:
  # PANAS Landing
  panas-landing:
    build:
      context: ../../repos/panas-landing
      dockerfile: Dockerfile
    container_name: panas-landing
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - DATABASE_URL=postgresql://panas_user:panas_secure_password_2024@postgres:5432/panas_ecosystem
      - HEROKU_APP_URL=https://panacea-icono.herokuapp.com
      - GITHUB_REPO=https://github.com/panacea-icono/panas-landing
    depends_on:
      - postgres
      - redis
    networks:
      - panas-network
    restart: unless-stopped

  # PANAS Medical
  panas-medical:
    build:
      context: ../../repos/panas-medical-app
      dockerfile: Dockerfile
    container_name: panas-medical
    ports:
      - "3001:3001"
    environment:
      - NODE_ENV=production
      - DATABASE_URL=mysql://panas_medical_user:panas_medical_2024@mysql:3306/panas_medical
      - HEROKU_APP_URL=https://panas-medical-api.herokuapp.com
      - GITHUB_REPO=https://github.com/panacea-icono/panas-medical-app
    depends_on:
      - mysql
      - redis
    networks:
      - panas-network
    restart: unless-stopped

  # Facebook Bot
  facebook-bot:
    build:
      context: ../../repos/kuchiuyas_nft/workspace/services/messenger-bot
      dockerfile: Dockerfile
    container_name: facebook-bot
    ports:
      - "3004:3000"
    environment:
      - NODE_ENV=production
      - HEROKU_APP_URL=https://kuchiuyas-bot-backend-35e411c29823.herokuapp.com
      - GITHUB_REPO=https://github.com/panacea-icono/kuchiuyas_nft
    networks:
      - panas-network
    restart: unless-stopped

  # Base de datos PostgreSQL
  postgres:
    image: postgres:15
    container_name: panas-postgres
    environment:
      - POSTGRES_USER=panas_user
      - POSTGRES_PASSWORD=panas_secure_password_2024
      - POSTGRES_DB=panas_ecosystem
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./datasets:/datasets
    ports:
      - "5432:5432"
    networks:
      - panas-network
    restart: unless-stopped

  # Base de datos MySQL
  mysql:
    image: mysql:8.0
    container_name: panas-mysql
    environment:
      - MYSQL_ROOT_PASSWORD=panas_mysql_root_2024
      - MYSQL_DATABASE=panas_medical
      - MYSQL_USER=panas_medical_user
      - MYSQL_PASSWORD=panas_medical_2024
    volumes:
      - mysql_data:/var/lib/mysql
      - ./datasets:/datasets
    ports:
      - "3306:3306"
    networks:
      - panas-network
    restart: unless-stopped

  # Redis Cache
  redis:
    image: redis:7-alpine
    container_name: panas-redis
    command: redis-server --requirepass panas_redis_password_2024
    volumes:
      - redis_data:/data
    ports:
      - "6379:6379"
    networks:
      - panas-network
    restart: unless-stopped

  # MongoDB para NFTs
  mongodb:
    image: mongo:6
    container_name: panas-mongodb
    environment:
      - MONGO_INITDB_ROOT_USERNAME=panas_mongo_user
      - MONGO_INITDB_ROOT_PASSWORD=panas_mongo_2024
    volumes:
      - mongodb_data:/data/db
      - ./datasets:/datasets
    ports:
      - "27017:27017"
    networks:
      - panas-network
    restart: unless-stopped

  # N8N Automation
  n8n:
    image: n8nio/n8n
    container_name: panas-n8n
    ports:
      - "5678:5678"
    environment:
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=panas_admin
      - N8N_BASIC_AUTH_PASSWORD=panas_secure_2024
      - WEBHOOK_URL=https://31.97.166.138:5678
    volumes:
      - n8n_data:/home/node/.n8n
      - ./datasets:/datasets
    networks:
      - panas-network
    restart: unless-stopped

  # Monitoring Stack
  prometheus:
    image: prom/prometheus
    container_name: panas-prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./monitoring/prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus_data:/prometheus
    networks:
      - panas-network
    restart: unless-stopped

  grafana:
    image: grafana/grafana
    container_name: panas-grafana
    ports:
      - "3001:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=panas_grafana_2024
    volumes:
      - grafana_data:/var/lib/grafana
      - ./datasets:/datasets
    networks:
      - panas-network
    restart: unless-stopped

volumes:
  postgres_data:
  mysql_data:
  redis_data:
  mongodb_data:
  n8n_data:
  prometheus_data:
  grafana_data:

networks:
  panas-network:
    driver: bridge
EOF

    log "✅ Integración Docker VPS configurada"
}

# =====================================================
# 🖥️ HOSTINGER VPS INTEGRATION
# =====================================================

setup_hostinger_vps_integration() {
    log "Configurando integración con Hostinger VPS..."
    
    # Script de gestión Hostinger VPS
    cat > scripts/.codesight/automation/hostinger-vps-manager.sh << 'EOF'
#!/bin/bash

# Hostinger VPS Management Script
HOSTINGER_API_TOKEN="c1XasAAISOgySVVSwnEhzQbxkbYQ7MdRDoSA7tKA8ce21068"
VPS_HOSTNAME="srv867213.hstgr.cloud"

# Get VPS status
get_vps_status() {
    curl -s -X GET "https://developers.hostinger.com/api/vps/v1/virtual-machines" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json" | jq .
}

# Start VPS
start_vps() {
    curl -s -X POST "https://developers.hostinger.com/api/vps/v1/virtual-machines/$VPS_HOSTNAME/start" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json"
}

# Stop VPS
stop_vps() {
    curl -s -X POST "https://developers.hostinger.com/api/vps/v1/virtual-machines/$VPS_HOSTNAME/shutdown" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json"
}

# Restart VPS
restart_vps() {
    curl -s -X POST "https://developers.hostinger.com/api/vps/v1/virtual-machines/$VPS_HOSTNAME/restart" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json"
}

# Create backup
create_backup() {
    curl -s -X POST "https://developers.hostinger.com/api/vps/v1/virtual-machines/$VPS_HOSTNAME/backup" \
        -H "Authorization: Bearer $HOSTINGER_API_TOKEN" \
        -H "Content-Type: application/json"
}

case "$1" in
    "status") get_vps_status ;;
    "start") start_vps ;;
    "stop") stop_vps ;;
    "restart") restart_vps ;;
    "backup") create_backup ;;
    *) echo "Usage: $0 [status|start|stop|restart|backup]" ;;
esac
EOF

    chmod +x scripts/.codesight/automation/hostinger-vps-manager.sh
    
    log "✅ Integración Hostinger VPS configurada"
}

# =====================================================
# ☁️ HEROKU INTEGRATION
# =====================================================

setup_heroku_integration() {
    log "Configurando integración con Heroku..."
    
    # Script de gestión Heroku
    cat > scripts/.codesight/automation/heroku-manager.sh << 'EOF'
#!/bin/bash

# Heroku Apps Management Script
HEROKU_APPS=(
    "panacea-icono"
    "kuchiuyas-bot-backend"
    "panas-medical-api"
    "panas-realestate-api"
    "panas-exchange-api"
)

# Check all apps status
check_apps_status() {
    echo "🔍 Checking Heroku apps status..."
    for app in "${HEROKU_APPS[@]}"; do
        echo "📱 App: $app"
        heroku ps --app "$app"
        echo "---"
    done
}

# Deploy all apps
deploy_all_apps() {
    echo "🚀 Deploying all Heroku apps..."
    for app in "${HEROKU_APPS[@]}"; do
        echo "📱 Deploying: $app"
        heroku git:remote --app "$app"
        git push heroku main
        echo "---"
    done
}

# Configure environment variables
configure_env_vars() {
    echo "⚙️ Configuring environment variables..."
    for app in "${HEROKU_APPS[@]}"; do
        echo "📱 Configuring: $app"
        heroku config:set DATABASE_URL="$DATABASE_URL" --app "$app"
        heroku config:set OPENAI_API_KEY="$OPENAI_API_KEY" --app "$app"
        heroku config:set HUGGINGFACE_TOKEN="$HUGGINGFACE_TOKEN" --app "$app"
        echo "---"
    done
}

# Get logs from all apps
get_logs() {
    echo "📋 Getting logs from all apps..."
    for app in "${HEROKU_APPS[@]}"; do
        echo "📱 Logs from: $app"
        heroku logs --tail --app "$app" --num 50
        echo "---"
    done
}

case "$1" in
    "status") check_apps_status ;;
    "deploy") deploy_all_apps ;;
    "config") configure_env_vars ;;
    "logs") get_logs ;;
    *) echo "Usage: $0 [status|deploy|config|logs]" ;;
esac
EOF

    chmod +x scripts/.codesight/automation/heroku-manager.sh
    
    log "✅ Integración Heroku configurada"
}

# =====================================================
# 📊 DATABASE INTEGRATION
# =====================================================

setup_database_integration() {
    log "Configurando integración de bases de datos..."
    
    # Script de sincronización de bases de datos
    cat > scripts/.codesight/automation/database-sync.sh << 'EOF'
#!/bin/bash

# Database Synchronization Script
VPS_IP="31.97.166.138"
HEROKU_APPS=(
    "panacea-icono"
    "panas-medical-api"
    "panas-realestate-api"
    "panas-exchange-api"
)

# Sync VPS databases to Heroku
sync_vps_to_heroku() {
    echo "🔄 Syncing VPS databases to Heroku..."
    
    # PostgreSQL sync
    pg_dump -h "$VPS_IP" -U panas_user panas_ecosystem | \
        heroku pg:psql --app panas-realestate-api
    
    # MySQL sync
    mysqldump -h "$VPS_IP" -u panas_medical_user -p panas_medical | \
        heroku pg:psql --app panas-medical-api
    
    echo "✅ Database sync completed"
}

# Backup all databases
backup_all_databases() {
    echo "💾 Backing up all databases..."
    
    # VPS databases
    pg_dump -h "$VPS_IP" -U panas_user panas_ecosystem > backups/postgres_ecosystem_$(date +%Y%m%d).sql
    mysqldump -h "$VPS_IP" -u panas_medical_user -p panas_medical > backups/mysql_medical_$(date +%Y%m%d).sql
    
    # Heroku databases
    for app in "${HEROKU_APPS[@]}"; do
        heroku pg:backups:capture --app "$app"
    done
    
    echo "✅ All databases backed up"
}

# Restore database from backup
restore_database() {
    local db_type=$1
    local backup_file=$2
    
    case "$db_type" in
        "postgres")
            psql -h "$VPS_IP" -U panas_user panas_ecosystem < "$backup_file"
            ;;
        "mysql")
            mysql -h "$VPS_IP" -u panas_medical_user -p panas_medical < "$backup_file"
            ;;
        *)
            echo "Unknown database type: $db_type"
            ;;
    esac
}

case "$1" in
    "sync") sync_vps_to_heroku ;;
    "backup") backup_all_databases ;;
    "restore") restore_database "$2" "$3" ;;
    *) echo "Usage: $0 [sync|backup|restore]" ;;
esac
EOF

    chmod +x scripts/.codesight/automation/database-sync.sh
    
    log "✅ Integración de bases de datos configurada"
}

# =====================================================
# 📁 DATASET INTEGRATION
# =====================================================

setup_dataset_integration() {
    log "Configurando integración de datasets..."
    
    # Crear estructura de datasets
    mkdir -p datasets/{medical,realestate,exchange,nft,general}
    
    # Script de gestión de datasets
    cat > scripts/.codesight/automation/dataset-manager.sh << 'EOF'
#!/bin/bash

# Dataset Management Script
DATASET_DIR="/opt/panas/datasets"
VPS_IP="31.97.166.138"

# Sync datasets to VPS
sync_datasets_to_vps() {
    echo "🔄 Syncing datasets to VPS..."
    
    rsync -avz datasets/ root@$VPS_IP:/opt/panas/datasets/
    
    echo "✅ Datasets synced to VPS"
}

# Backup datasets
backup_datasets() {
    echo "💾 Backing up datasets..."
    
    tar -czf backups/datasets_$(date +%Y%m%d).tar.gz datasets/
    
    # Upload to cloud storage (optional)
    # aws s3 cp backups/datasets_$(date +%Y%m%d).tar.gz s3://panas-backups/
    
    echo "✅ Datasets backed up"
}

# Load dataset to database
load_dataset() {
    local dataset_type=$1
    local dataset_file=$2
    
    case "$dataset_type" in
        "medical")
            mysql -h "$VPS_IP" -u panas_medical_user -p panas_medical < "$dataset_file"
            ;;
        "realestate")
            psql -h "$VPS_IP" -U panas_user panas_ecosystem < "$dataset_file"
            ;;
        "nft")
            mongoimport --host "$VPS_IP:27017" --db panas_nft --collection nfts --file "$dataset_file"
            ;;
        *)
            echo "Unknown dataset type: $dataset_type"
            ;;
    esac
}

# Generate dataset reports
generate_dataset_reports() {
    echo "📊 Generating dataset reports..."
    
    # Medical dataset report
    mysql -h "$VPS_IP" -u panas_medical_user -p panas_medical -e "
        SELECT COUNT(*) as total_patients FROM patients;
        SELECT COUNT(*) as total_appointments FROM appointments;
    " > reports/medical_dataset_report.txt
    
    # Real estate dataset report
    psql -h "$VPS_IP" -U panas_user panas_ecosystem -c "
        SELECT COUNT(*) as total_properties FROM properties;
        SELECT COUNT(*) as total_transactions FROM transactions;
    " > reports/realestate_dataset_report.txt
    
    echo "✅ Dataset reports generated"
}

case "$1" in
    "sync") sync_datasets_to_vps ;;
    "backup") backup_datasets ;;
    "load") load_dataset "$2" "$3" ;;
    "reports") generate_dataset_reports ;;
    *) echo "Usage: $0 [sync|backup|load|reports]" ;;
esac
EOF

    chmod +x scripts/.codesight/automation/dataset-manager.sh
    
    log "✅ Integración de datasets configurada"
}

# =====================================================
# 📚 REPOSITORY INTEGRATION
# =====================================================

setup_repository_integration() {
    log "Configurando integración de repositorios..."
    
    # Script de gestión de repositorios
    cat > scripts/.codesight/automation/repository-manager.sh << 'EOF'
#!/bin/bash

# Repository Management Script
GITHUB_ORG="panacea-icono"
GITHUB_REPOS=(
    "panacea-icono"
    "panas-landing"
    "panas-medical-app"
    "panas-real-estate-tokenization"
    "panas-exchange"
    "kuchiuyas_nft"
)

# Sync all repositories
sync_all_repos() {
    echo "🔄 Syncing all repositories..."
    
    for repo in "${GITHUB_REPOS[@]}"; do
        echo "📁 Syncing: $repo"
        
        if [ -d "repos/$repo" ]; then
            cd "repos/$repo"
            git pull origin main
            cd ../..
        else
            git clone "https://github.com/$GITHUB_ORG/$repo.git" "repos/$repo"
        fi
        
        echo "✅ $repo synced"
    done
    
    echo "✅ All repositories synced"
}

# Deploy all repositories to VPS
deploy_all_repos_to_vps() {
    echo "🚀 Deploying all repositories to VPS..."
    
    for repo in "${GITHUB_REPOS[@]}"; do
        echo "📁 Deploying: $repo"
        
        rsync -avz --exclude='.git' "repos/$repo/" root@31.97.166.138:/opt/panas/apps/$repo/
        
        echo "✅ $repo deployed to VPS"
    done
    
    echo "✅ All repositories deployed to VPS"
}

# Update all repositories
update_all_repos() {
    echo "🔄 Updating all repositories..."
    
    for repo in "${GITHUB_REPOS[@]}"; do
        echo "📁 Updating: $repo"
        
        cd "repos/$repo"
        npm install
        npm run build
        cd ../..
        
        echo "✅ $repo updated"
    done
    
    echo "✅ All repositories updated"
}

# Create repository backup
backup_all_repos() {
    echo "💾 Backing up all repositories..."
    
    tar -czf backups/repositories_$(date +%Y%m%d).tar.gz repos/
    
    echo "✅ All repositories backed up"
}

case "$1" in
    "sync") sync_all_repos ;;
    "deploy") deploy_all_repos_to_vps ;;
    "update") update_all_repos ;;
    "backup") backup_all_repos ;;
    *) echo "Usage: $0 [sync|deploy|update|backup]" ;;
esac
EOF

    chmod +x scripts/.codesight/automation/repository-manager.sh
    
    log "✅ Integración de repositorios configurada"
}

# =====================================================
# 🔄 MASTER INTEGRATION ORCHESTRATOR
# =====================================================

setup_master_integration() {
    log "Configurando orquestador maestro de integración..."
    
    # Script maestro de integración
    cat > scripts/.codesight/automation/master-integration.sh << 'EOF'
#!/bin/bash

# Master Integration Orchestrator
echo "🌐 PANAS ECOSYSTEM MASTER INTEGRATION"
echo "====================================="

# Step 1: Sync repositories
echo "📁 Step 1: Syncing repositories..."
./scripts/.codesight/automation/repository-manager.sh sync

# Step 2: Update all repositories
echo "🔄 Step 2: Updating repositories..."
./scripts/.codesight/automation/repository-manager.sh update

# Step 3: Deploy to VPS
echo "🚀 Step 3: Deploying to VPS..."
./scripts/.codesight/automation/repository-manager.sh deploy

# Step 4: Sync datasets
echo "📊 Step 4: Syncing datasets..."
./scripts/.codesight/automation/dataset-manager.sh sync

# Step 5: Sync databases
echo "🗄️ Step 5: Syncing databases..."
./scripts/.codesight/automation/database-sync.sh sync

# Step 6: Deploy to Heroku
echo "☁️ Step 6: Deploying to Heroku..."
./scripts/.codesight/automation/heroku-manager.sh deploy

# Step 7: Configure VPS
echo "🖥️ Step 7: Configuring VPS..."
./scripts/.codesight/automation/hostinger-vps-manager.sh status

# Step 8: Start Docker services
echo "🐳 Step 8: Starting Docker services..."
ssh root@31.97.166.138 "cd /opt/panas && docker-compose -f docker/vps-integration/docker-compose.ecosystem.yml up -d"

echo "✅ Master integration completed!"
EOF

    chmod +x scripts/.codesight/automation/master-integration.sh
    
    log "✅ Orquestador maestro de integración configurado"
}

# =====================================================
# 📊 DASHBOARD DE INTEGRACIÓN
# =====================================================

show_integration_dashboard() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🌐 PANAS ECOSYSTEM INTEGRATION  🌐${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    echo -e "${CYAN}🔗 COMPONENTES INTEGRADOS:${NC}"
    echo "✅ Docker VPS Integration"
    echo "✅ Hostinger VPS Integration"
    echo "✅ Heroku Integration"
    echo "✅ GitHub Integration"
    echo "✅ Database Integration"
    echo "✅ Dataset Integration"
    echo "✅ Repository Integration"
    echo
    
    echo -e "${CYAN}🚀 COMANDOS DISPONIBLES:${NC}"
    echo "  docker-vps      - Configurar Docker VPS"
    echo "  hostinger-vps   - Configurar Hostinger VPS"
    echo "  heroku          - Configurar Heroku"
    echo "  databases       - Configurar bases de datos"
    echo "  datasets        - Configurar datasets"
    echo "  repositories    - Configurar repositorios"
    echo "  master          - Configurar integración completa"
    echo "  dashboard       - Mostrar este dashboard"
    echo
    
    echo -e "${CYAN}🎯 INTEGRACIONES DISPONIBLES:${NC}"
    echo "• VPS ↔ Heroku - Sincronización automática"
    echo "• GitHub ↔ VPS - Deploy automático"
    echo "• Databases ↔ VPS - Sincronización de datos"
    echo "• Datasets ↔ VPS - Gestión de datasets"
    echo "• Docker ↔ VPS - Containerización completa"
    echo "• Monitoring ↔ VPS - Monitoreo integrado"
    echo
    
    echo -e "${YELLOW}⚠️  PRÓXIMOS PASOS:${NC}"
    echo "1. Ejecutar 'master' para integración completa"
    echo "2. Verificar conectividad entre servicios"
    echo "3. Probar sincronización de datos"
    echo "4. Configurar monitoreo automático"
    echo "5. Optimizar performance"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local command=${1:-"dashboard"}
    
    case $command in
        "docker-vps")
            setup_docker_vps_integration
            ;;
        "hostinger-vps")
            setup_hostinger_vps_integration
            ;;
        "heroku")
            setup_heroku_integration
            ;;
        "databases")
            setup_database_integration
            ;;
        "datasets")
            setup_dataset_integration
            ;;
        "repositories")
            setup_repository_integration
            ;;
        "master")
            setup_docker_vps_integration
            setup_hostinger_vps_integration
            setup_heroku_integration
            setup_database_integration
            setup_dataset_integration
            setup_repository_integration
            setup_master_integration
            log "✅ Integración completa configurada"
            ;;
        "dashboard"|*)
            show_integration_dashboard
            ;;
    esac
}

# Ejecutar función principal
main "$@"
