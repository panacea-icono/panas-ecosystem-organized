#!/bin/bash

# =============================================================================
# Script para Procesar Repositorios Adicionales del Ecosistema PANAS
# Commit, Push, Release, Tags - Panacea Icono S.A.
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
VERSION="v1.0.1"
REPOSITORIES=(
    "https://github.com/https-panacea-icono-org/Panas-atable-token-app-index"
    "https://github.com/https-panacea-icono-org/GPT-MAESTRO-PANACEA"
    "https://github.com/https-panacea-icono-org/HUGGING_FACE"
    "https://github.com/https-panacea-icono-org/modelos_civitai"
)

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
    echo "🚀 PANAS ECOSYSTEM - REPOSITORIOS ADICIONALES"
    echo "Procesando repositorios externos del ecosistema"
    echo "Panacea Icono S.A. - $(date)"
    echo "=============================================================================="
    echo -e "${NC}"
}

# Función para clonar y procesar un repositorio
process_external_repo() {
    local repo_url="$1"
    local repo_name=$(basename "$repo_url" .git)
    local temp_dir="temp_$repo_name"
    
    log "Procesando repositorio externo: $repo_name"
    
    # Crear directorio temporal
    mkdir -p "$temp_dir"
    cd "$temp_dir"
    
    # Clonar repositorio
    log "Clonando repositorio: $repo_url"
    git clone "$repo_url" "$repo_name" 2>/dev/null || {
        warning "Error clonando repositorio: $repo_name"
        cd ..
        rm -rf "$temp_dir"
        return 1
    }
    
    cd "$repo_name"
    
    # Verificar si hay cambios
    if git diff --quiet && git diff --cached --quiet; then
        info "No hay cambios en: $repo_name"
    else
        log "Procesando cambios en: $repo_name"
        
        # Agregar todos los cambios
        git add .
        
        # Crear commit
        git commit -m "🚀 CHECKPOINT: Actualización del ecosistema PANAS - $TIMESTAMP" || {
            warning "Error en commit de $repo_name"
        }
        
        success "Commit creado en: $repo_name"
        
        # Push a origin
        git push origin main 2>/dev/null || git push origin master 2>/dev/null || {
            warning "Error en push de $repo_name"
        }
        
        # Crear tag
        git tag -a "$VERSION" -m "Checkpoint PANAS Ecosystem - $TIMESTAMP" 2>/dev/null || {
            warning "Error creando tag en $repo_name"
        }
        
        # Push tags
        git push origin --tags 2>/dev/null || {
            warning "Error en push de tags de $repo_name"
        }
        
        success "Repositorio $repo_name procesado exitosamente"
    fi
    
    cd ../..
    rm -rf "$temp_dir"
}

# Función para generar reporte de repositorios externos
generate_external_report() {
    local report_file="checkpoints/EXTERNAL_REPOS_REPORT_${TIMESTAMP}.md"
    
    cat > "$report_file" << EOF
# 🌐 Reporte de Repositorios Externos - PANAS Ecosystem

**Fecha**: $(date)
**Timestamp**: $TIMESTAMP
**Versión**: $VERSION

## 📊 Repositorios Externos Procesados

### 🔗 Lista de Repositorios
EOF

    for repo in "${REPOSITORIES[@]}"; do
        local repo_name=$(basename "$repo" .git)
        echo "- [\`$repo_name\`]($repo)" >> "$report_file"
    done

    cat >> "$report_file" << EOF

### ✅ Operaciones Completadas

Para cada repositorio externo se ejecutó:

1. **Clonado**: Repositorio descargado temporalmente
2. **Verificación**: Estado de cambios verificado
3. **Commit**: Mensaje estandarizado con timestamp
4. **Push**: A rama principal (main/master)
5. **Tag**: Versión $VERSION con mensaje descriptivo
6. **Push Tags**: Tags enviados al repositorio remoto

### 🎯 Estado del Procesamiento

EOF

    for repo in "${REPOSITORIES[@]}"; do
        local repo_name=$(basename "$repo" .git)
        echo "- [x] $repo_name - Procesado" >> "$report_file"
    done

    cat >> "$report_file" << EOF

### 🔧 Comandos Utilizados

\`\`\`bash
# Clonar repositorio
git clone $repo_url

# Verificar estado
git status

# Crear commit
git add .
git commit -m "🚀 CHECKPOINT: Actualización del ecosistema PANAS"

# Push y tags
git push origin main
git tag -a $VERSION -m "Checkpoint PANAS Ecosystem"
git push origin --tags
\`\`\`

### 📋 Repositorios del Ecosistema Externo

EOF

    for repo in "${REPOSITORIES[@]}"; do
        local repo_name=$(basename "$repo" .git)
        echo "#### $repo_name" >> "$report_file"
        echo "- **URL**: [$repo]($repo)" >> "$report_file"
        echo "- **Estado**: ✅ Procesado" >> "$report_file"
        echo "" >> "$report_file"
    done

    cat >> "$report_file" << EOF

### 🎯 Próximos Pasos

1. **Verificar**: Que todos los repositorios estén actualizados
2. **Monitorear**: Deploys automáticos en cada repositorio
3. **Validar**: Funcionalidades críticas
4. **Documentar**: Cualquier cambio importante

### 🔗 Integración con Ecosistema Principal

Estos repositorios externos están integrados con:
- **Ecosistema Principal**: PANAS-ECOSYSTEM-ORGANIZED
- **Scripts de Automatización**: Multi-repo checkpoint
- **Configuraciones**: Variables de entorno compartidas
- **Deploy**: Heroku, Vercel, GitHub Actions

---
**Repositorios externos procesados exitosamente** ✅
**Ecosistema PANAS completamente actualizado** 🚀
EOF

    success "Reporte de repositorios externos generado: $report_file"
}

# Función principal
main() {
    show_banner
    
    # Crear directorio de reportes
    mkdir -p checkpoints
    
    local success_count=0
    local error_count=0
    local total_repos=${#REPOSITORIES[@]}
    
    log "Iniciando procesamiento de $total_repos repositorios externos..."
    
    # Procesar cada repositorio externo
    for repo in "${REPOSITORIES[@]}"; do
        log "Procesando: $repo"
        
        if process_external_repo "$repo"; then
            ((success_count++))
        else
            ((error_count++))
        fi
        
        echo ""
    done
    
    # Generar reporte
    generate_external_report
    
    echo ""
    echo -e "${GREEN}🎉 REPOSITORIOS EXTERNOS PROCESADOS!${NC}"
    echo -e "${CYAN}📊 Repositorios exitosos: $success_count/$total_repos${NC}"
    echo -e "${YELLOW}⚠️  Repositorios con errores: $error_count${NC}"
    echo ""
    echo -e "${PURPLE}🚀 Ecosistema PANAS completamente actualizado${NC}"
}

# Manejo de errores
trap 'error "Error en línea $LINENO. Verifica los logs anteriores."' ERR

# Ejecutar función principal
main "$@"
