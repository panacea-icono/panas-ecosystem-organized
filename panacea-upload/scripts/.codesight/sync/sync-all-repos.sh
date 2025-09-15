#!/bin/bash
# PANAS Ecosystem - Sync All Repositories
# =======================================

set -e

echo "🚀 Iniciando sincronización completa del ecosistema PANAS..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para logging
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Directorio base
BASE_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED"
REPOS_DIR="$BASE_DIR/repos"

# Verificar que existe el directorio base
if [ ! -d "$BASE_DIR" ]; then
    error "Directorio base no encontrado: $BASE_DIR"
    exit 1
fi

# Lista de repositorios principales
REPOS=(
    "panas-token-estable"
    "panas-pay-interface"
    "panas-exchange"
    "panas-medical-app"
    "panas-medical-tokens"
    "panas-real-estate-tokenization"
    "panas-ecosystem-orchestrator"
    "panas-landing"
    "kuchiuyas_nft"
    "medical"
)

log "Sincronizando dependencias en ${#REPOS[@]} repositorios..."

# Contador de éxito
success_count=0
error_count=0

for repo in "${REPOS[@]}"; do
    REPO_PATH="$REPOS_DIR/$repo"
    
    if [ -d "$REPO_PATH" ]; then
        log "Procesando repositorio: $repo"
        cd "$REPO_PATH"
        
        # Actualizar package.json si existe
        if [ -f "package.json" ]; then
            log "Actualizando dependencias NPM en $repo..."
            if npm install --silent; then
                success "Dependencias NPM actualizadas en $repo"
                ((success_count++))
            else
                error "Error actualizando dependencias NPM en $repo"
                ((error_count++))
            fi
        fi
        
        # Actualizar requirements.txt si existe
        if [ -f "requirements.txt" ]; then
            log "Actualizando dependencias Python en $repo..."
            if pip install -r requirements.txt --quiet; then
                success "Dependencias Python actualizadas en $repo"
                ((success_count++))
            else
                error "Error actualizando dependencias Python en $repo"
                ((error_count++))
            fi
        fi
        
        # Sincronizar configuración Docker si existe
        if [ -f "docker-compose.yml" ]; then
            log "Sincronizando configuración Docker en $repo..."
            if docker-compose pull --quiet; then
                success "Configuración Docker sincronizada en $repo"
                ((success_count++))
            else
                warning "No se pudo sincronizar Docker en $repo (puede requerir Docker Desktop)"
                ((error_count++))
            fi
        fi
        
        # Verificar si hay submodulos Git
        if [ -f ".gitmodules" ]; then
            log "Actualizando submodulos Git en $repo..."
            if git submodule update --init --recursive --quiet; then
                success "Submodulos Git actualizados en $repo"
                ((success_count++))
            else
                warning "Error actualizando submodulos en $repo"
                ((error_count++))
            fi
        fi
        
    else
        warning "Repositorio no encontrado: $repo"
        ((error_count++))
    fi
done

# Resumen final
echo ""
echo "=================================="
echo "📊 RESUMEN DE SINCRONIZACIÓN"
echo "=================================="
echo -e "${GREEN}✅ Operaciones exitosas: $success_count${NC}"
echo -e "${RED}❌ Errores: $error_count${NC}"
echo "=================================="

if [ $error_count -eq 0 ]; then
    success "Sincronización completada exitosamente!"
    echo ""
    echo "🎯 Próximos pasos:"
    echo "1. Ejecutar: ./scripts/verification/verify-all-platforms.sh"
    echo "2. Ejecutar: ./scripts/monitoring/monitor-bots.sh"
    echo "3. Ejecutar: ./scripts/development/start-development.sh"
else
    warning "Sincronización completada con algunos errores"
    echo ""
    echo "🔧 Verificar:"
    echo "1. Docker Desktop está ejecutándose"
    echo "2. Conexión a internet estable"
    echo "3. Permisos de escritura en repositorios"
fi

exit 0
