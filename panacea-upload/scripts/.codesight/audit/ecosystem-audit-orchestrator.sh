#!/bin/bash

# =====================================================
# 🔍 PANAS ECOSYSTEM AUDIT ORCHESTRATOR
# =====================================================
# 
# Auditoría completa de callbacks, endpoints, hooks y dependencias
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

# Repositories to audit
REPOS=(
    "panas-landing"
    "panas-medical-app"
    "panas-real-estate-tokenization"
    "panas-exchange"
    "kuchiuyas_nft"
)

# Output directories
AUDIT_OUTPUT_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/audit-results"
CALLBACKS_OUTPUT="$AUDIT_OUTPUT_DIR/callbacks"
ENDPOINTS_OUTPUT="$AUDIT_OUTPUT_DIR/endpoints"
HOOKS_OUTPUT="$AUDIT_OUTPUT_DIR/hooks"
DEPENDENCIES_OUTPUT="$AUDIT_OUTPUT_DIR/dependencies"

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
# 🔍 CALLBACK AUDIT
# =====================================================

audit_callbacks() {
    log "Iniciando auditoría de callbacks..."
    
    mkdir -p "$CALLBACKS_OUTPUT"
    
    for repo in "${REPOS[@]}"; do
        info "Auditando callbacks en $repo..."
        
        local repo_dir="repos/$repo"
        if [ -d "$repo_dir" ]; then
            # Buscar callbacks en JavaScript/TypeScript
            find "$repo_dir" -name "*.js" -o -name "*.ts" -o -name "*.jsx" -o -name "*.tsx" | \
                xargs grep -l "callback\|\.then\|\.catch\|async\|await" 2>/dev/null | \
                while read file; do
                    echo "=== $file ===" >> "$CALLBACKS_OUTPUT/${repo}_callbacks.txt"
                    grep -n "callback\|\.then\|\.catch\|async\|await" "$file" >> "$CALLBACKS_OUTPUT/${repo}_callbacks.txt"
                    echo "" >> "$CALLBACKS_OUTPUT/${repo}_callbacks.txt"
                done
            
            # Buscar callbacks en Python
            find "$repo_dir" -name "*.py" | \
                xargs grep -l "def.*callback\|@.*callback\|callback.*=" 2>/dev/null | \
                while read file; do
                    echo "=== $file ===" >> "$CALLBACKS_OUTPUT/${repo}_python_callbacks.txt"
                    grep -n "def.*callback\|@.*callback\|callback.*=" "$file" >> "$CALLBACKS_OUTPUT/${repo}_python_callbacks.txt"
                    echo "" >> "$CALLBACKS_OUTPUT/${repo}_python_callbacks.txt"
                done
        fi
    done
    
    log "✅ Auditoría de callbacks completada"
}

# =====================================================
# 🌐 ENDPOINTS AUDIT
# =====================================================

audit_endpoints() {
    log "Iniciando auditoría de endpoints..."
    
    mkdir -p "$ENDPOINTS_OUTPUT"
    
    for repo in "${REPOS[@]}"; do
        info "Auditando endpoints en $repo..."
        
        local repo_dir="repos/$repo"
        if [ -d "$repo_dir" ]; then
            # Buscar endpoints en Express.js
            find "$repo_dir" -name "*.js" -o -name "*.ts" | \
                xargs grep -l "app\.get\|app\.post\|app\.put\|app\.delete\|router\.get\|router\.post" 2>/dev/null | \
                while read file; do
                    echo "=== $file ===" >> "$ENDPOINTS_OUTPUT/${repo}_express_endpoints.txt"
                    grep -n "app\.get\|app\.post\|app\.put\|app\.delete\|router\.get\|router\.post" "$file" >> "$ENDPOINTS_OUTPUT/${repo}_express_endpoints.txt"
                    echo "" >> "$ENDPOINTS_OUTPUT/${repo}_express_endpoints.txt"
                done
            
            # Buscar endpoints en Flask/Django
            find "$repo_dir" -name "*.py" | \
                xargs grep -l "@app\.route\|@.*route\|def.*get\|def.*post" 2>/dev/null | \
                while read file; do
                    echo "=== $file ===" >> "$ENDPOINTS_OUTPUT/${repo}_python_endpoints.txt"
                    grep -n "@app\.route\|@.*route\|def.*get\|def.*post" "$file" >> "$ENDPOINTS_OUTPUT/${repo}_python_endpoints.txt"
                    echo "" >> "$ENDPOINTS_OUTPUT/${repo}_python_endpoints.txt"
                done
            
            # Buscar webhooks
            find "$repo_dir" -name "*.js" -o -name "*.ts" -o -name "*.py" | \
                xargs grep -l "webhook\|hook" 2>/dev/null | \
                while read file; do
                    echo "=== $file ===" >> "$ENDPOINTS_OUTPUT/${repo}_webhooks.txt"
                    grep -n "webhook\|hook" "$file" >> "$ENDPOINTS_OUTPUT/${repo}_webhooks.txt"
                    echo "" >> "$ENDPOINTS_OUTPUT/${repo}_webhooks.txt"
                done
        fi
    done
    
    log "✅ Auditoría de endpoints completada"
}

# =====================================================
# 🔗 HOOKS AUDIT
# =====================================================

audit_hooks() {
    log "Iniciando auditoría de hooks..."
    
    mkdir -p "$HOOKS_OUTPUT"
    
    for repo in "${REPOS[@]}"; do
        info "Auditando hooks en $repo..."
        
        local repo_dir="repos/$repo"
        if [ -d "$repo_dir" ]; then
            # Buscar React hooks
            find "$repo_dir" -name "*.js" -o -name "*.jsx" -o -name "*.ts" -o -name "*.tsx" | \
                xargs grep -l "useState\|useEffect\|useCallback\|useMemo\|useContext" 2>/dev/null | \
                while read file; do
                    echo "=== $file ===" >> "$HOOKS_OUTPUT/${repo}_react_hooks.txt"
                    grep -n "useState\|useEffect\|useCallback\|useMemo\|useContext" "$file" >> "$HOOKS_OUTPUT/${repo}_react_hooks.txt"
                    echo "" >> "$HOOKS_OUTPUT/${repo}_react_hooks.txt"
                done
            
            # Buscar Git hooks
            if [ -d "$repo_dir/.git/hooks" ]; then
                ls -la "$repo_dir/.git/hooks/" > "$HOOKS_OUTPUT/${repo}_git_hooks.txt"
            fi
            
            # Buscar npm scripts hooks
            if [ -f "$repo_dir/package.json" ]; then
                echo "=== NPM Scripts ===" >> "$HOOKS_OUTPUT/${repo}_npm_hooks.txt"
                grep -A 20 '"scripts"' "$repo_dir/package.json" >> "$HOOKS_OUTPUT/${repo}_npm_hooks.txt"
            fi
        fi
    done
    
    log "✅ Auditoría de hooks completada"
}

# =====================================================
# 📦 DEPENDENCIES AUDIT
# =====================================================

audit_dependencies() {
    log "Iniciando auditoría de dependencias..."
    
    mkdir -p "$DEPENDENCIES_OUTPUT"
    
    for repo in "${REPOS[@]}"; do
        info "Auditando dependencias en $repo..."
        
        local repo_dir="repos/$repo"
        if [ -d "$repo_dir" ]; then
            # NPM dependencies
            if [ -f "$repo_dir/package.json" ]; then
                echo "=== Package.json Dependencies ===" > "$DEPENDENCIES_OUTPUT/${repo}_npm_dependencies.txt"
                grep -A 50 '"dependencies"' "$repo_dir/package.json" >> "$DEPENDENCIES_OUTPUT/${repo}_npm_dependencies.txt"
                echo "" >> "$DEPENDENCIES_OUTPUT/${repo}_npm_dependencies.txt"
                echo "=== Dev Dependencies ===" >> "$DEPENDENCIES_OUTPUT/${repo}_npm_dependencies.txt"
                grep -A 50 '"devDependencies"' "$repo_dir/package.json" >> "$DEPENDENCIES_OUTPUT/${repo}_npm_dependencies.txt"
                
                # Security audit
                if command -v npm >/dev/null 2>&1; then
                    cd "$repo_dir"
                    npm audit --json > "$DEPENDENCIES_OUTPUT/${repo}_npm_audit.json" 2>/dev/null || echo "NPM audit failed" > "$DEPENDENCIES_OUTPUT/${repo}_npm_audit.txt"
                    cd - > /dev/null
                fi
            fi
            
            # Python dependencies
            if [ -f "$repo_dir/requirements.txt" ]; then
                echo "=== Requirements.txt ===" > "$DEPENDENCIES_OUTPUT/${repo}_python_dependencies.txt"
                cat "$repo_dir/requirements.txt" >> "$DEPENDENCIES_OUTPUT/${repo}_python_dependencies.txt"
                
                # Security audit
                if command -v safety >/dev/null 2>&1; then
                    safety check --json --output "$DEPENDENCIES_OUTPUT/${repo}_python_safety.json" 2>/dev/null || echo "Safety check failed" > "$DEPENDENCIES_OUTPUT/${repo}_python_safety.txt"
                fi
            fi
            
            # Docker dependencies
            if [ -f "$repo_dir/Dockerfile" ]; then
                echo "=== Dockerfile ===" > "$DEPENDENCIES_OUTPUT/${repo}_docker_dependencies.txt"
                cat "$repo_dir/Dockerfile" >> "$DEPENDENCIES_OUTPUT/${repo}_docker_dependencies.txt"
            fi
            
            # Docker Compose dependencies
            if [ -f "$repo_dir/docker-compose.yml" ]; then
                echo "=== Docker Compose ===" > "$DEPENDENCIES_OUTPUT/${repo}_docker_compose.txt"
                cat "$repo_dir/docker-compose.yml" >> "$DEPENDENCIES_OUTPUT/${repo}_docker_compose.txt"
            fi
        fi
    done
    
    log "✅ Auditoría de dependencias completada"
}

# =====================================================
# 📊 GENERATE AUDIT REPORT
# =====================================================

generate_audit_report() {
    log "Generando reporte de auditoría..."
    
    local report_file="$AUDIT_OUTPUT_DIR/ECOSYSTEM_AUDIT_REPORT.md"
    
    cat > "$report_file" << 'EOF'
# 🔍 PANAS ECOSYSTEM AUDIT REPORT

## 📅 Fecha: $(date)

---

## 🎯 RESUMEN EJECUTIVO

Auditoría completa del ecosistema PANAS incluyendo:
- Callbacks y funciones asíncronas
- Endpoints y APIs
- Hooks y eventos
- Dependencias y vulnerabilidades

---

## 📊 ESTADÍSTICAS GENERALES

EOF

    echo "### Repositorios Auditados" >> "$report_file"
    for repo in "${REPOS[@]}"; do
        echo "- $repo" >> "$report_file"
    done
    
    echo "" >> "$report_file"
    echo "### Archivos de Auditoría Generados" >> "$report_file"
    echo "- Callbacks: $(find "$CALLBACKS_OUTPUT" -name "*.txt" | wc -l) archivos" >> "$report_file"
    echo "- Endpoints: $(find "$ENDPOINTS_OUTPUT" -name "*.txt" | wc -l) archivos" >> "$report_file"
    echo "- Hooks: $(find "$HOOKS_OUTPUT" -name "*.txt" | wc -l) archivos" >> "$report_file"
    echo "- Dependencias: $(find "$DEPENDENCIES_OUTPUT" -name "*.txt" -o -name "*.json" | wc -l) archivos" >> "$report_file"
    
    cat >> "$report_file" << 'EOF'

---

## 🔍 CALLBACKS AUDIT

### JavaScript/TypeScript Callbacks
Archivos que contienen funciones callback, promises, async/await:

EOF

    for repo in "${REPOS[@]}"; do
        if [ -f "$CALLBACKS_OUTPUT/${repo}_callbacks.txt" ]; then
            echo "#### $repo" >> "$report_file"
            echo "\`\`\`" >> "$report_file"
            head -20 "$CALLBACKS_OUTPUT/${repo}_callbacks.txt" >> "$report_file"
            echo "\`\`\`" >> "$report_file"
            echo "" >> "$report_file"
        fi
    done
    
    cat >> "$report_file" << 'EOF'

---

## 🌐 ENDPOINTS AUDIT

### Express.js Endpoints
Rutas y endpoints definidos en aplicaciones Node.js:

EOF

    for repo in "${REPOS[@]}"; do
        if [ -f "$ENDPOINTS_OUTPUT/${repo}_express_endpoints.txt" ]; then
            echo "#### $repo" >> "$report_file"
            echo "\`\`\`" >> "$report_file"
            head -20 "$ENDPOINTS_OUTPUT/${repo}_express_endpoints.txt" >> "$report_file"
            echo "\`\`\`" >> "$report_file"
            echo "" >> "$report_file"
        fi
    done
    
    cat >> "$report_file" << 'EOF'

---

## 🔗 HOOKS AUDIT

### React Hooks
Componentes que utilizan hooks de React:

EOF

    for repo in "${REPOS[@]}"; do
        if [ -f "$HOOKS_OUTPUT/${repo}_react_hooks.txt" ]; then
            echo "#### $repo" >> "$report_file"
            echo "\`\`\`" >> "$report_file"
            head -20 "$HOOKS_OUTPUT/${repo}_react_hooks.txt" >> "$report_file"
            echo "\`\`\`" >> "$report_file"
            echo "" >> "$report_file"
        fi
    done
    
    cat >> "$report_file" << 'EOF'

---

## 📦 DEPENDENCIES AUDIT

### NPM Dependencies
Dependencias de Node.js y posibles vulnerabilidades:

EOF

    for repo in "${REPOS[@]}"; do
        if [ -f "$DEPENDENCIES_OUTPUT/${repo}_npm_dependencies.txt" ]; then
            echo "#### $repo" >> "$report_file"
            echo "\`\`\`" >> "$report_file"
            head -30 "$DEPENDENCIES_OUTPUT/${repo}_npm_dependencies.txt" >> "$report_file"
            echo "\`\`\`" >> "$report_file"
            echo "" >> "$report_file"
        fi
    done
    
    cat >> "$report_file" << 'EOF'

---

## 🚨 VULNERABILIDADES DETECTADAS

### NPM Security Audit
Resultados de npm audit:

EOF

    for repo in "${REPOS[@]}"; do
        if [ -f "$DEPENDENCIES_OUTPUT/${repo}_npm_audit.json" ]; then
            echo "#### $repo" >> "$report_file"
            echo "Vulnerabilidades encontradas en npm audit" >> "$report_file"
            echo "" >> "$report_file"
        fi
    done
    
    cat >> "$report_file" << 'EOF'

---

## 📋 RECOMENDACIONES

### Callbacks
- Revisar manejo de errores en funciones async
- Implementar timeout para callbacks
- Usar async/await en lugar de callbacks anidados

### Endpoints
- Implementar validación de entrada
- Agregar rate limiting
- Documentar todas las APIs
- Implementar autenticación y autorización

### Hooks
- Optimizar re-renders con useMemo y useCallback
- Limpiar efectos secundarios en useEffect
- Evitar dependencias circulares

### Dependencias
- Actualizar dependencias desactualizadas
- Resolver vulnerabilidades de seguridad
- Implementar dependabot para actualizaciones automáticas
- Revisar dependencias no utilizadas

---

## 🔄 PRÓXIMOS PASOS

1. Revisar vulnerabilidades de seguridad
2. Actualizar dependencias desactualizadas
3. Implementar mejores prácticas de código
4. Configurar monitoreo continuo
5. Documentar APIs y endpoints

---

**Reporte generado por**: PANAS Ecosystem Audit Orchestrator  
**Fecha**: $(date)  
**Versión**: 1.0.0
EOF

    log "✅ Reporte de auditoría generado: $report_file"
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local command=${1:-"all"}
    
    case $command in
        "callbacks")
            audit_callbacks
            ;;
        "endpoints")
            audit_endpoints
            ;;
        "hooks")
            audit_hooks
            ;;
        "dependencies")
            audit_dependencies
            ;;
        "report")
            generate_audit_report
            ;;
        "all")
            mkdir -p "$AUDIT_OUTPUT_DIR"
            audit_callbacks
            audit_endpoints
            audit_hooks
            audit_dependencies
            generate_audit_report
            log "✅ Auditoría completa del ecosistema finalizada"
            ;;
        *)
            echo "Uso: $0 [callbacks|endpoints|hooks|dependencies|report|all]"
            ;;
    esac
}

# Ejecutar función principal
main "$@"
