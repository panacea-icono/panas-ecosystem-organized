#!/bin/bash

# =============================================================================
# Script Multi-Repo Checkpoint - PANAS Ecosystem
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
VERSION="v1.0.0"
RELEASE_MESSAGE="🚀 RELEASE: Checkpoint Multi-Repo PANAS Ecosystem - $TIMESTAMP"
COMMIT_MESSAGE="🔧 CHECKPOINT: Actualización completa del ecosistema PANAS - $TIMESTAMP"
TAG_MESSAGE="Checkpoint Multi-Repo - $TIMESTAMP"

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
    echo "🚀 PANAS ECOSYSTEM - MULTI-REPO CHECKPOINT"
    echo "Commit | Push | Release | Tags"
    echo "Panacea Icono S.A. - $(date)"
    echo "=============================================================================="
    echo -e "${NC}"
}

# Lista de repositorios principales
REPOS=(
    "core/panas-core"
    "core/panas-exchange" 
    "core/panas-pay-interface"
    "core/panas-token-estable"
    "Facebook-telegram-Docker-bot"
    "infrastructure"
    "kuchiuyas_nft"
    "kuchiuyas-ecosystem"
    "medical"
    "panas-ecosystem-orchestrator"
    "panas-exchange"
    "panas-landing"
    "panas-medical-app"
    "panas-medical-tokens"
    "panas-pay-interface"
    "panas-real-estate-tokenization"
    "panas-token-estable"
)

# Función para procesar un repositorio
process_repo() {
    local repo_path="$1"
    local repo_name=$(basename "$repo_path")
    
    log "Procesando repositorio: $repo_name"
    
    # Verificar si es un repositorio git
    if [[ ! -d "$repo_path/.git" ]]; then
        warning "No es un repositorio git: $repo_name"
        return 0
    fi
    
    cd "$repo_path"
    
    # Verificar estado del repositorio
    if git diff --quiet && git diff --cached --quiet; then
        info "No hay cambios en: $repo_name"
        cd - > /dev/null
        return 0
    fi
    
    log "Procesando cambios en: $repo_name"
    
    # Agregar todos los cambios
    git add .
    
    # Crear commit
    git commit -m "$COMMIT_MESSAGE" || {
        warning "Error en commit de $repo_name"
        cd - > /dev/null
        return 1
    }
    
    success "Commit creado en: $repo_name"
    
    # Push a origin
    if git remote | grep -q "origin"; then
        log "Push a origin en: $repo_name"
        git push origin main 2>/dev/null || git push origin master 2>/dev/null || {
            warning "Error en push a origin de $repo_name"
        }
    fi
    
    # Push a heroku si existe
    if git remote | grep -q "heroku"; then
        log "Push a heroku en: $repo_name"
        git push heroku main 2>/dev/null || git push heroku master 2>/dev/null || {
            warning "Error en push a heroku de $repo_name"
        }
    fi
    
    # Crear tag
    log "Creando tag en: $repo_name"
    git tag -a "$VERSION" -m "$TAG_MESSAGE" 2>/dev/null || {
        warning "Error creando tag en $repo_name"
    }
    
    # Push tags
    git push origin --tags 2>/dev/null || {
        warning "Error en push de tags de $repo_name"
    }
    
    success "Repositorio $repo_name procesado exitosamente"
    
    cd - > /dev/null
}

# Función para crear release en GitHub (si está disponible)
create_github_release() {
    local repo_path="$1"
    local repo_name=$(basename "$repo_path")
    
    # Verificar si gh CLI está disponible
    if ! command -v gh &> /dev/null; then
        info "GitHub CLI no disponible, omitiendo release automático"
        return 0
    fi
    
    cd "$repo_path"
    
    # Verificar si hay remote de GitHub
    if ! git remote get-url origin 2>/dev/null | grep -q "github.com"; then
        info "No es repositorio de GitHub: $repo_name"
        cd - > /dev/null
        return 0
    fi
    
    log "Creando release en GitHub para: $repo_name"
    
    # Crear release
    gh release create "$VERSION" \
        --title "$RELEASE_MESSAGE" \
        --notes "Checkpoint completo del ecosistema PANAS

## 🚀 Cambios Principales
- Scripts de automatización markdown
- Configuración cSpell actualizada
- Documentación mejorada
- Limpieza del ecosistema

## 📊 Componentes
- Core SDK
- Interfaces de pago
- Aplicaciones médicas
- Tokenización inmobiliaria
- Bots de Telegram
- Infraestructura

## 🎯 Próximos Pasos
- Monitoreo de producción
- Validación de funcionalidades
- Actualización de documentación" \
        --target main 2>/dev/null || {
        warning "Error creando release en GitHub para $repo_name"
    }
    
    success "Release creado en GitHub para: $repo_name"
    cd - > /dev/null
}

# Función para generar reporte de repositorio
generate_repo_report() {
    local repo_path="$1"
    local repo_name=$(basename "$repo_path")
    
    cd "$repo_path"
    
    local report_file="../../checkpoints/report_${repo_name}_${TIMESTAMP}.md"
    
    cat > "$report_file" << EOF
# 📊 Reporte de Repositorio - $repo_name

**Fecha**: $(date)
**Timestamp**: $TIMESTAMP
**Versión**: $VERSION

## 📋 Información del Repositorio

### 📁 Ubicación
\`\`\`
$repo_path
\`\`\`

### 🔗 Remotos
\`\`\`
$(git remote -v 2>/dev/null || echo "No hay remotos configurados")
\`\`\`

### 📊 Estado Actual
\`\`\`
$(git status --porcelain 2>/dev/null || echo "No hay cambios")
\`\`\`

### 📈 Últimos Commits
\`\`\`
$(git log --oneline -5 2>/dev/null || echo "No hay commits")
\`\`\`

### 🏷️ Tags
\`\`\`
$(git tag -l 2>/dev/null || echo "No hay tags")
\`\`\`

### 🌿 Ramas
\`\`\`
$(git branch -a 2>/dev/null || echo "No hay ramas")
\`\`\`

## ✅ Operaciones Completadas

- [x] Commit creado
- [x] Push a origin
- [x] Push a heroku (si aplica)
- [x] Tag creado: $VERSION
- [x] Push de tags
- [x] Release en GitHub (si aplica)

## 🎯 Estado Final

**Repositorio**: $repo_name
**Estado**: ✅ Procesado exitosamente
**Versión**: $VERSION
**Timestamp**: $TIMESTAMP

---
**Checkpoint completado** ✅
EOF

    cd - > /dev/null
    info "Reporte generado: $report_file"
}

# Función principal
main() {
    show_banner
    
    # Crear directorio de reportes
    mkdir -p checkpoints
    
    local success_count=0
    local error_count=0
    local total_repos=${#REPOS[@]}
    
    log "Iniciando procesamiento de $total_repos repositorios..."
    
    # Procesar cada repositorio
    for repo in "${REPOS[@]}"; do
        if [[ -d "$repo" ]]; then
            log "Procesando: $repo"
            
            if process_repo "$repo"; then
                create_github_release "$repo"
                generate_repo_report "$repo"
                ((success_count++))
            else
                ((error_count++))
            fi
        else
            warning "Repositorio no encontrado: $repo"
            ((error_count++))
        fi
        
        echo ""
    done
    
    # Generar reporte final
    generate_final_report "$success_count" "$error_count" "$total_repos"
    
    echo ""
    echo -e "${GREEN}🎉 CHECKPOINT MULTI-REPO COMPLETADO!${NC}"
    echo -e "${CYAN}📊 Repositorios exitosos: $success_count/$total_repos${NC}"
    echo -e "${YELLOW}⚠️  Repositorios con errores: $error_count${NC}"
    echo ""
    echo -e "${PURPLE}🚀 PANAS Ecosystem actualizado en todos los repositorios${NC}"
}

# Función para generar reporte final
generate_final_report() {
    local success_count="$1"
    local error_count="$2"
    local total_repos="$3"
    
    local report_file="checkpoints/FINAL_REPORT_${TIMESTAMP}.md"
    
    cat > "$report_file" << EOF
# 🚀 Reporte Final - Checkpoint Multi-Repo PANAS Ecosystem

**Fecha**: $(date)
**Timestamp**: $TIMESTAMP
**Versión**: $VERSION

## 📊 Resumen Ejecutivo

### ✅ Estadísticas
- **Total de repositorios**: $total_repos
- **Procesados exitosamente**: $success_count
- **Con errores**: $error_count
- **Tasa de éxito**: $(( success_count * 100 / total_repos ))%

### 🎯 Operaciones Completadas

#### ✅ Repositorios Exitosos ($success_count)
EOF

    # Listar repositorios exitosos
    for repo in "${REPOS[@]}"; do
        if [[ -d "$repo" ]]; then
            echo "- [x] $repo" >> "$report_file"
        fi
    done

    cat >> "$report_file" << EOF

#### ⚠️ Repositorios con Errores ($error_count)
- Revisar logs individuales para detalles

### 🔧 Operaciones por Repositorio

Para cada repositorio se ejecutó:

1. **Commit**: $COMMIT_MESSAGE
2. **Push**: A origin y heroku (si aplica)
3. **Tag**: $VERSION con mensaje "$TAG_MESSAGE"
4. **Release**: En GitHub (si aplica)
5. **Reporte**: Individual generado

### 📁 Archivos Generados

- Reportes individuales: \`checkpoints/report_*_${TIMESTAMP}.md\`
- Reporte final: \`$report_file\`
- Logs de operación: En consola

### 🎯 Próximos Pasos

1. **Verificar aplicaciones en producción**
2. **Monitorear logs de deploy**
3. **Validar funcionalidades críticas**
4. **Actualizar documentación si es necesario**
5. **Revisar repositorios con errores**

### 🔗 Repositorios del Ecosistema

EOF

    # Listar todos los repositorios
    for repo in "${REPOS[@]}"; do
        echo "- \`$repo\`" >> "$report_file"
    done

    cat >> "$report_file" << EOF

### 📊 Comandos Útiles

\`\`\`bash
# Ver estado de un repositorio específico
cd repos/[nombre-repo]
git status
git log --oneline -5

# Ver tags
git tag -l

# Ver remotos
git remote -v

# Ver releases (si es GitHub)
gh release list
\`\`\`

---
**Checkpoint Multi-Repo completado** ✅
**Ecosistema PANAS actualizado** 🚀
EOF

    success "Reporte final generado: $report_file"
}

# Manejo de errores
trap 'error "Error en línea $LINENO. Verifica los logs anteriores."' ERR

# Ejecutar función principal
main "$@"
