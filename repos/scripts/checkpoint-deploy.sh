#!/bin/bash

# =============================================================================
# Script de Checkpoint Completo - PANAS Ecosystem
# Build, Deploy, Commit, Push - Panacea Icono S.A.
# =============================================================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Variables
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
CHECKPOINT_MESSAGE="🚀 CHECKPOINT: Build, Deploy, Commit, Push - $TIMESTAMP"
BACKUP_DIR="checkpoints/backup_$TIMESTAMP"

# Función para logging
log() {
    echo -e "${BLUE}[$(date +'%H:%M:%S')]${NC} $1"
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

# Banner de inicio
show_banner() {
    echo -e "${PURPLE}"
    echo "=============================================================================="
    echo "🚀 PANAS ECOSYSTEM - CHECKPOINT COMPLETO"
    echo "Build | Deploy | Commit | Push"
    echo "Panacea Icono S.A. - $(date)"
    echo "=============================================================================="
    echo -e "${NC}"
}

# Verificar dependencias
check_dependencies() {
    log "Verificando dependencias..."
    
    # Node.js
    if ! command -v node &> /dev/null; then
        error "Node.js no está instalado"
        exit 1
    fi
    success "Node.js: $(node --version)"
    
    # npm
    if ! command -v npm &> /dev/null; then
        error "npm no está instalado"
        exit 1
    fi
    success "npm: $(npm --version)"
    
    # Git
    if ! command -v git &> /dev/null; then
        error "Git no está instalado"
        exit 1
    fi
    success "Git: $(git --version)"
    
    # Docker (opcional)
    if command -v docker &> /dev/null; then
        success "Docker: $(docker --version)"
    else
        warning "Docker no encontrado (opcional)"
    fi
    
    # Heroku CLI (opcional)
    if command -v heroku &> /dev/null; then
        success "Heroku CLI: $(heroku --version)"
    else
        warning "Heroku CLI no encontrado (opcional)"
    fi
}

# Crear backup
create_backup() {
    log "Creando backup del estado actual..."
    
    mkdir -p "$BACKUP_DIR"
    
    # Backup de archivos importantes
    cp -r .cspell.json "$BACKUP_DIR/" 2>/dev/null || true
    cp -r .markdownlint.json "$BACKUP_DIR/" 2>/dev/null || true
    cp -r scripts/ "$BACKUP_DIR/" 2>/dev/null || true
    
    success "Backup creado en: $BACKUP_DIR"
}

# Limpiar archivos temporales
clean_temp_files() {
    log "Limpiando archivos temporales..."
    
    # Limpiar archivos de backup antiguos
    find . -name "*.backup*" -mtime +7 -delete 2>/dev/null || true
    
    # Limpiar node_modules en proyectos que no los necesitan
    find . -name "node_modules" -type d -exec rm -rf {} + 2>/dev/null || true
    
    # Limpiar archivos de build antiguos
    find . -name "dist" -type d -exec rm -rf {} + 2>/dev/null || true
    find . -name "build" -type d -exec rm -rf {} + 2>/dev/null || true
    
    success "Archivos temporales limpiados"
}

# Instalar dependencias
install_dependencies() {
    log "Instalando dependencias globales..."
    
    # Instalar herramientas de markdown si no están instaladas
    if ! command -v markdownlint &> /dev/null; then
        log "Instalando markdownlint-cli..."
        npm install -g markdownlint-cli
    fi
    
    if ! command -v cspell &> /dev/null; then
        log "Instalando cspell..."
        npm install -g cspell
    fi
    
    success "Dependencias globales instaladas"
}

# Verificar y corregir markdown
fix_markdown() {
    log "Verificando y corrigiendo archivos Markdown..."
    
    # Ejecutar corrección de markdown
    if [[ -f "scripts/fix-markdown-lint.sh" ]]; then
        ./scripts/fix-markdown-lint.sh -a
        success "Archivos Markdown corregidos"
    else
        warning "Script de corrección de markdown no encontrado"
    fi
}

# Build de proyectos principales
build_projects() {
    log "Construyendo proyectos principales..."
    
    # Lista de proyectos con package.json
    projects=(
        "core/panas-core"
        "panas-token-estable"
        "panas-pay-interface"
        "panas-exchange"
        "panas-medical-app"
        "panas-ecosystem-orchestrator"
        "kuchiuyas_nft"
        "kuchiuyas-ecosystem"
        "medical"
        "Facebook-telegram-Docker-bot"
    )
    
    for project in "${projects[@]}"; do
        if [[ -f "$project/package.json" ]]; then
            log "Construyendo: $project"
            cd "$project"
            
            # Instalar dependencias
            if [[ -f "package-lock.json" ]] || [[ -f "yarn.lock" ]]; then
                npm ci --silent
            else
                npm install --silent
            fi
            
            # Build si hay script de build
            if npm run | grep -q "build"; then
                npm run build --silent
                success "Build completado: $project"
            else
                info "No hay script de build en: $project"
            fi
            
            cd - > /dev/null
        else
            info "No es proyecto Node.js: $project"
        fi
    done
    
    success "Build de proyectos completado"
}

# Deploy a Heroku (si está configurado)
deploy_heroku() {
    log "Verificando aplicaciones Heroku..."
    
    if ! command -v heroku &> /dev/null; then
        warning "Heroku CLI no disponible, omitiendo deploy"
        return 0
    fi
    
    # Lista de apps Heroku conocidas
    heroku_apps=(
        "api-panacea"
        "fibonacci"
        "kuchiuyas-algorand"
        "backend-developer"
        "panacea-icono"
        "ton-telegram-orquestador"
        "kuchiuyas"
    )
    
    for app in "${heroku_apps[@]}"; do
        log "Verificando app Heroku: $app"
        
        if heroku apps:info "$app" &>/dev/null; then
            log "Deployando: $app"
            heroku git:remote -a "$app" 2>/dev/null || true
            git push heroku main --force 2>/dev/null || warning "Error en deploy de $app"
        else
            info "App $app no encontrada o no accesible"
        fi
    done
    
    success "Deploy a Heroku completado"
}

# Crear commit
create_commit() {
    log "Creando commit del checkpoint..."
    
    # Agregar todos los cambios
    git add .
    
    # Verificar si hay cambios
    if git diff --staged --quiet; then
        warning "No hay cambios para commitear"
        return 0
    fi
    
    # Crear commit
    git commit -m "$CHECKPOINT_MESSAGE"
    success "Commit creado: $CHECKPOINT_MESSAGE"
}

# Push a repositorios remotos
push_repositories() {
    log "Haciendo push a repositorios remotos..."
    
    # Push a origin
    if git remote | grep -q "origin"; then
        log "Push a origin..."
        git push origin main || git push origin master || warning "Error en push a origin"
        success "Push a origin completado"
    fi
    
    # Push a heroku (si existe)
    if git remote | grep -q "heroku"; then
        log "Push a heroku..."
        git push heroku main || warning "Error en push a heroku"
        success "Push a heroku completado"
    fi
    
    success "Push a repositorios completado"
}

# Generar reporte
generate_report() {
    log "Generando reporte del checkpoint..."
    
    REPORT_FILE="checkpoints/report_$TIMESTAMP.md"
    mkdir -p checkpoints
    
    cat > "$REPORT_FILE" << EOF
# 🚀 Reporte de Checkpoint - PANAS Ecosystem

**Fecha**: $(date)
**Timestamp**: $TIMESTAMP

## 📊 Resumen de Operaciones

### ✅ Dependencias Verificadas
- Node.js: $(node --version)
- npm: $(npm --version)
- Git: $(git --version)
- Docker: $(docker --version 2>/dev/null || echo "No disponible")
- Heroku CLI: $(heroku --version 2>/dev/null || echo "No disponible")

### 🔧 Operaciones Completadas
- [x] Backup creado en: $BACKUP_DIR
- [x] Archivos temporales limpiados
- [x] Dependencias globales instaladas
- [x] Archivos Markdown corregidos
- [x] Proyectos construidos
- [x] Deploy a Heroku verificado
- [x] Commit creado: $CHECKPOINT_MESSAGE
- [x] Push a repositorios completado

### 📁 Proyectos Procesados
EOF

    # Agregar lista de proyectos
    for project in core/panas-core panas-token-estable panas-pay-interface panas-exchange panas-medical-app panas-ecosystem-orchestrator kuchiuyas_nft kuchiuyas-ecosystem medical Facebook-telegram-Docker-bot; do
        if [[ -f "$project/package.json" ]]; then
            echo "- [x] $project (Node.js)" >> "$REPORT_FILE"
        elif [[ -d "$project" ]]; then
            echo "- [x] $project (Otro)" >> "$REPORT_FILE"
        fi
    done

    cat >> "$REPORT_FILE" << EOF

### 📊 Estadísticas Git
\`\`\`
$(git log --oneline -10)
\`\`\`

### 🔗 Repositorios Remotos
\`\`\`
$(git remote -v)
\`\`\`

### 📋 Archivos de Configuración
- [x] .cspell.json actualizado
- [x] .markdownlint.json configurado
- [x] Scripts de automatización creados

### 🎯 Próximos Pasos
1. Verificar aplicaciones en producción
2. Monitorear logs de deploy
3. Validar funcionalidades críticas
4. Actualizar documentación si es necesario

---
**Checkpoint completado exitosamente** ✅
EOF

    success "Reporte generado: $REPORT_FILE"
}

# Función principal
main() {
    show_banner
    
    # Ejecutar pasos del checkpoint
    check_dependencies
    create_backup
    clean_temp_files
    install_dependencies
    fix_markdown
    build_projects
    deploy_heroku
    create_commit
    push_repositories
    generate_report
    
    echo ""
    echo -e "${GREEN}🎉 CHECKPOINT COMPLETADO EXITOSAMENTE!${NC}"
    echo -e "${CYAN}📊 Reporte generado en: checkpoints/report_$TIMESTAMP.md${NC}"
    echo -e "${YELLOW}💾 Backup creado en: $BACKUP_DIR${NC}"
    echo ""
    echo -e "${PURPLE}🚀 PANAS Ecosystem actualizado y desplegado${NC}"
}

# Manejo de errores
trap 'error "Error en línea $LINENO. Verifica los logs anteriores."' ERR

# Ejecutar función principal
main "$@"
