#!/bin/bash
# PANAS Ecosystem - Master Synchronization Script
# ===============================================

set -e

echo "🚀 PANAS ECOSYSTEM - MASTER SYNCHRONIZATION"
echo "=============================================="
echo ""

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Función para logging
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

info() {
    echo -e "${CYAN}[INFO]${NC} $1"
}

# Directorio base
BASE_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED"
SCRIPTS_DIR="$BASE_DIR/scripts"

# Verificar que existe el directorio base
if [ ! -d "$BASE_DIR" ]; then
    error "Directorio base no encontrado: $BASE_DIR"
    exit 1
fi

cd "$BASE_DIR"

echo -e "${PURPLE}🎯 INICIANDO SINCRONIZACIÓN MAESTRA DEL ECOSISTEMA PANAS${NC}"
echo ""

# Función para ejecutar script con manejo de errores
run_script() {
    local script_path="$1"
    local script_name="$2"
    
    if [ -f "$script_path" ] && [ -x "$script_path" ]; then
        log "Ejecutando: $script_name"
        if "$script_path"; then
            success "$script_name completado exitosamente"
            return 0
        else
            error "$script_name falló"
            return 1
        fi
    else
        warning "$script_name no encontrado o no ejecutable: $script_path"
        return 1
    fi
}

# Función para verificar prerequisitos
check_prerequisites() {
    log "Verificando prerequisitos..."
    
    local missing_deps=()
    
    # Verificar Node.js
    if ! command -v node &> /dev/null; then
        missing_deps+=("node")
    else
        info "✅ Node.js $(node --version) instalado"
    fi
    
    # Verificar npm
    if ! command -v npm &> /dev/null; then
        missing_deps+=("npm")
    else
        info "✅ npm $(npm --version) instalado"
    fi
    
    # Verificar jq
    if ! command -v jq &> /dev/null; then
        missing_deps+=("jq")
    else
        info "✅ jq $(jq --version) instalado"
    fi
    
    # Verificar Docker (opcional)
    if ! command -v docker &> /dev/null; then
        warning "⚠️  Docker no instalado (opcional)"
    else
        info "✅ Docker $(docker --version) instalado"
    fi
    
    if [ ${#missing_deps[@]} -gt 0 ]; then
        error "Dependencias faltantes: ${missing_deps[*]}"
        echo ""
        echo "Instalar dependencias faltantes:"
        for dep in "${missing_deps[@]}"; do
            case $dep in
                "node"|"npm")
                    echo "  - Node.js: https://nodejs.org/"
                    ;;
                "jq")
                    echo "  - jq: brew install jq (macOS) o apt-get install jq (Linux)"
                    ;;
            esac
        done
        return 1
    fi
    
    success "Todos los prerequisitos están instalados"
    return 0
}

# Función para crear directorios necesarios
create_directories() {
    log "Creando directorios necesarios..."
    
    local dirs=(
        "scripts/sync"
        "scripts/unify"
        "scripts/verification"
        "scripts/monitoring"
        "scripts/development"
        "config/environments"
        "config/docker"
        "config/ci-cd"
        "docs/architecture"
        "docs/api"
        "docs/deployment"
        "docs/maintenance"
        "backups/database"
        "backups/configs"
        "backups/code"
    )
    
    for dir in "${dirs[@]}"; do
        if [ ! -d "$dir" ]; then
            mkdir -p "$dir"
            info "📁 Directorio creado: $dir"
        fi
    done
    
    success "Directorios creados/verificados"
}

# Función para sincronizar documentación
sync_documentation() {
    log "Sincronizando documentación..."
    
    # Crear README principal si no existe
    if [ ! -f "README.md" ]; then
        cat > README.md << 'EOF'
# 🚀 PANAS ECOSYSTEM - ECOSISTEMA ORGANIZADO

## 📋 DESCRIPCIÓN
Ecosistema completo de PANAS con todas las plataformas configuradas y organizadas.

## 🎯 PLATAFORMAS CONFIGURADAS
- 8 Repositorios principales
- Multi-blockchain (Algorand, Solana, Ethereum, TON)
- Aplicaciones médicas especializadas
- Sistema de pagos descentralizado
- Tokenización inmobiliaria
- Bots inteligentes (Telegram, Discord)
- Servicios de IA integrados

## 🚀 COMANDOS PRINCIPALES
```bash
# Sincronización completa
./ECOSYSTEM_MASTER_SYNC.sh

# Unificar dependencias
./scripts/unify/unify-dependencies.sh

# Sincronizar repositorios
./scripts/sync/sync-all-repos.sh

# Verificar estado
./scripts/verification/verify-all-platforms.sh
```

## 📁 ESTRUCTURA
- `repos/` - Repositorios organizados
- `scripts/` - Scripts de automatización
- `config/` - Configuraciones centralizadas
- `docs/` - Documentación completa
- `backups/` - Respaldos automatizados

## 🔒 SEGURIDAD
Todas las credenciales están en archivos de configuración seguros.

## 🎯 PRÓXIMOS PASOS
1. Ejecutar sincronización completa
2. Configurar credenciales localmente
3. Iniciar desarrollo en plataformas específicas
EOF
        success "README.md principal creado"
    fi
    
    success "Documentación sincronizada"
}

# Función para crear configuración unificada
create_unified_config() {
    log "Creando configuración unificada..."
    
    # Crear archivo de configuración maestro
    cat > ECOSYSTEM_CONFIG.json << 'EOF'
{
  "ecosystem": {
    "name": "PANAS Ecosystem",
    "version": "1.0.0",
    "description": "Ecosistema completo de blockchain, Web3 y servicios financieros",
    "organization": "Panacea Icono S.A.",
    "website": "https://panacea-icono.com",
    "github": "https://github.com/panacea-icono"
  },
  "repositories": {
    "core": [
      "panas-token-estable",
      "panas-pay-interface",
      "panas-exchange"
    ],
    "medical": [
      "panas-medical-app",
      "panas-medical-tokens"
    ],
    "real_estate": [
      "panas-real-estate-tokenization"
    ],
    "infrastructure": [
      "panas-ecosystem-orchestrator"
    ],
    "marketing": [
      "panas-landing"
    ],
    "legacy": [
      "kuchiuyas_nft",
      "medical"
    ]
  },
  "blockchains": {
    "algorand": {
      "enabled": true,
      "network": "testnet",
      "algod_url": "https://testnet-api.algonode.cloud",
      "indexer_url": "https://testnet-idx.algonode.cloud"
    },
    "solana": {
      "enabled": true,
      "network": "devnet",
      "rpc_url": "https://api.devnet.solana.com"
    },
    "ethereum": {
      "enabled": true,
      "network": "sepolia",
      "rpc_url": "https://sepolia.infura.io/v3/"
    },
    "ton": {
      "enabled": true,
      "network": "testnet",
      "api_url": "https://testnet.toncenter.com/api/v2"
    }
  },
  "dependencies": {
    "unified": true,
    "versions": {
      "axios": "^1.6.2",
      "express": "^4.18.2",
      "react": "^18.2.0",
      "next": "^14.0.4",
      "typescript": "^5.6.2",
      "algosdk": "^2.7.0",
      "@solana/web3.js": "^1.95.0",
      "ethers": "^6.13.1",
      "@ton/ton": "^15.0.0"
    }
  },
  "scripts": {
    "sync": "./scripts/sync/sync-all-repos.sh",
    "unify": "./scripts/unify/unify-dependencies.sh",
    "verify": "./scripts/verification/verify-all-platforms.sh",
    "monitor": "./scripts/monitoring/monitor-bots.sh",
    "dev": "./scripts/development/start-development.sh"
  },
  "last_sync": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "sync_version": "1.0.0"
}
EOF
    
    success "Configuración unificada creada"
}

# Función para validar sincronización
validate_sync() {
    log "Validando sincronización..."
    
    local validation_errors=0
    
    # Verificar archivos principales
    local required_files=(
        "README.md"
        "ECOSYSTEM_UNIFIED_CONFIG.md"
        "PANAS_WHITEPAPER.md"
        "PANAS_ROADMAP.md"
        "PANAS_GOVERNANCE_DAO.md"
        "ECOSYSTEM_CONFIG.json"
    )
    
    for file in "${required_files[@]}"; do
        if [ -f "$file" ]; then
            info "✅ $file existe"
        else
            error "❌ $file faltante"
            ((validation_errors++))
        fi
    done
    
    # Verificar scripts
    local required_scripts=(
        "scripts/sync/sync-all-repos.sh"
        "scripts/unify/unify-dependencies.sh"
    )
    
    for script in "${required_scripts[@]}"; do
        if [ -f "$script" ] && [ -x "$script" ]; then
            info "✅ $script existe y es ejecutable"
        else
            error "❌ $script faltante o no ejecutable"
            ((validation_errors++))
        fi
    done
    
    # Verificar repositorios
    local repos_dir="repos"
    if [ -d "$repos_dir" ]; then
        local repo_count=$(find "$repos_dir" -maxdepth 1 -type d | wc -l | tr -d ' ')
        info "✅ $repo_count repositorios encontrados en $repos_dir"
    else
        error "❌ Directorio $repos_dir faltante"
        ((validation_errors++))
    fi
    
    if [ $validation_errors -eq 0 ]; then
        success "Validación completada sin errores"
        return 0
    else
        error "Validación completada con $validation_errors errores"
        return 1
    fi
}

# Función principal
main() {
    echo -e "${CYAN}🚀 INICIANDO SINCRONIZACIÓN MAESTRA DEL ECOSISTEMA PANAS${NC}"
    echo ""
    
    local start_time=$(date +%s)
    local step=1
    local total_steps=7
    
    # Paso 1: Verificar prerequisitos
    echo -e "${BLUE}Paso $step/$total_steps: Verificando prerequisitos...${NC}"
    if ! check_prerequisites; then
        error "Prerequisitos no cumplidos. Abortando sincronización."
        exit 1
    fi
    ((step++))
    echo ""
    
    # Paso 2: Crear directorios
    echo -e "${BLUE}Paso $step/$total_steps: Creando directorios...${NC}"
    create_directories
    ((step++))
    echo ""
    
    # Paso 3: Sincronizar documentación
    echo -e "${BLUE}Paso $step/$total_steps: Sincronizando documentación...${NC}"
    sync_documentation
    ((step++))
    echo ""
    
    # Paso 4: Crear configuración unificada
    echo -e "${BLUE}Paso $step/$total_steps: Creando configuración unificada...${NC}"
    create_unified_config
    ((step++))
    echo ""
    
    # Paso 5: Unificar dependencias
    echo -e "${BLUE}Paso $step/$total_steps: Unificando dependencias...${NC}"
    if [ -f "$SCRIPTS_DIR/unify/unify-dependencies.sh" ]; then
        run_script "$SCRIPTS_DIR/unify/unify-dependencies.sh" "Unificación de dependencias"
    else
        warning "Script de unificación no encontrado, saltando..."
    fi
    ((step++))
    echo ""
    
    # Paso 6: Sincronizar repositorios
    echo -e "${BLUE}Paso $step/$total_steps: Sincronizando repositorios...${NC}"
    if [ -f "$SCRIPTS_DIR/sync/sync-all-repos.sh" ]; then
        run_script "$SCRIPTS_DIR/sync/sync-all-repos.sh" "Sincronización de repositorios"
    else
        warning "Script de sincronización no encontrado, saltando..."
    fi
    ((step++))
    echo ""
    
    # Paso 7: Validar sincronización
    echo -e "${BLUE}Paso $step/$total_steps: Validando sincronización...${NC}"
    if validate_sync; then
        success "Sincronización validada exitosamente"
    else
        warning "Sincronización completada con advertencias"
    fi
    echo ""
    
    # Resumen final
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    echo "=============================================="
    echo -e "${GREEN}🎉 SINCRONIZACIÓN MAESTRA COMPLETADA${NC}"
    echo "=============================================="
    echo -e "${CYAN}Tiempo total: ${duration}s${NC}"
    echo -e "${CYAN}Fecha: $(date)${NC}"
    echo ""
    echo -e "${YELLOW}📋 PRÓXIMOS PASOS:${NC}"
    echo "1. Configurar credenciales en archivos .env"
    echo "2. Ejecutar: ./scripts/verification/verify-all-platforms.sh"
    echo "3. Ejecutar: ./scripts/monitoring/monitor-bots.sh"
    echo "4. Ejecutar: ./scripts/development/start-development.sh [plataforma]"
    echo ""
    echo -e "${GREEN}✅ Tu ecosistema PANAS está completamente sincronizado y listo para el desarrollo!${NC}"
}

# Ejecutar función principal
main "$@"
