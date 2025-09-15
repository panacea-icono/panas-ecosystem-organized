#!/bin/bash
# PANAS Ecosystem - Verify Heroku Apps
# =====================================

set -e

echo "🌐 Verificando aplicaciones Heroku del ecosistema PANAS..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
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

# Directorio base
BASE_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED"

# Lista de aplicaciones Heroku
HEROKU_APPS=(
    "fibonacci-b33f2f33a8ad"
    "kuchiuyas-algorand-d0bd2e62d823"
    "backend-developer-d160b40c29bc"
    "api-panacea-638dc550fab6"
    "ton-telegram-orquestador-185e533131f8"
    "kuchiuyas-72a39bde11fc"
    "panacea-icono"
)

# URLs de las aplicaciones
declare -A APP_URLS=(
    ["fibonacci-b33f2f33a8ad"]="https://fibonacci-b33f2f33a8ad.herokuapp.com"
    ["kuchiuyas-algorand-d0bd2e62d823"]="https://kuchiuyas-algorand-d0bd2e62d823.herokuapp.com"
    ["backend-developer-d160b40c29bc"]="https://backend-developer-d160b40c29bc.herokuapp.com"
    ["api-panacea-638dc550fab6"]="https://api-panacea-638dc550fab6.herokuapp.com"
    ["ton-telegram-orquestador-185e533131f8"]="https://ton-telegram-orquestador-185e533131f8.herokuapp.com"
    ["kuchiuyas-72a39bde11fc"]="https://kuchiuyas-72a39bde11fc.herokuapp.com"
    ["panacea-icono"]="https://dashboard.heroku.com/apps/panacea-icono"
)

# Función para verificar si Heroku CLI está instalado
check_heroku_cli() {
    if ! command -v heroku &> /dev/null; then
        error "Heroku CLI no está instalado"
        echo ""
        echo "Instalar Heroku CLI:"
        echo "  macOS: brew tap heroku/brew && brew install heroku"
        echo "  Linux: curl https://cli-assets.heroku.com/install.sh | sh"
        echo "  Windows: https://devcenter.heroku.com/articles/heroku-cli"
        return 1
    fi
    
    success "Heroku CLI está instalado: $(heroku --version)"
    return 0
}

# Función para verificar autenticación
check_heroku_auth() {
    if ! heroku auth:whoami &> /dev/null; then
        error "No estás autenticado en Heroku"
        echo ""
        echo "Autenticarse:"
        echo "  heroku login"
        return 1
    fi
    
    local user=$(heroku auth:whoami)
    success "Autenticado como: $user"
    return 0
}

# Función para verificar aplicación individual
verify_app() {
    local app_name="$1"
    local app_url="${APP_URLS[$app_name]}"
    
    log "Verificando aplicación: $app_name"
    
    # Verificar si la aplicación existe
    if heroku apps:info "$app_name" &> /dev/null; then
        success "✅ Aplicación $app_name existe"
        
        # Obtener información de la aplicación
        local app_info=$(heroku apps:info "$app_name" --json 2>/dev/null || echo "{}")
        
        # Verificar estado de la aplicación
        if echo "$app_info" | jq -r '.name' &> /dev/null; then
            local app_status=$(echo "$app_info" | jq -r '.stack // "unknown"')
            local app_region=$(echo "$app_info" | jq -r '.region.name // "unknown"')
            local app_created=$(echo "$app_info" | jq -r '.created_at // "unknown"')
            
            info "  📊 Stack: $app_status"
            info "  🌍 Región: $app_region"
            info "  📅 Creado: $app_created"
        fi
        
        # Verificar dynos
        local dynos=$(heroku ps -a "$app_name" 2>/dev/null || echo "No dynos found")
        if [ "$dynos" != "No dynos found" ]; then
            success "  🚀 Dynos activos encontrados"
            echo "$dynos" | while read -r line; do
                info "    $line"
            done
        else
            warning "  ⚠️  No hay dynos activos"
        fi
        
        # Verificar variables de entorno
        local config_vars=$(heroku config -a "$app_name" 2>/dev/null || echo "")
        if [ -n "$config_vars" ]; then
            local var_count=$(echo "$config_vars" | wc -l | tr -d ' ')
            success "  🔧 $var_count variables de entorno configuradas"
        else
            warning "  ⚠️  No hay variables de entorno configuradas"
        fi
        
        # Verificar logs recientes
        local recent_logs=$(heroku logs --tail --num=10 -a "$app_name" 2>/dev/null || echo "No logs available")
        if [ "$recent_logs" != "No logs available" ]; then
            success "  📋 Logs recientes disponibles"
        else
            warning "  ⚠️  No hay logs disponibles"
        fi
        
    else
        error "❌ Aplicación $app_name no encontrada o sin acceso"
        return 1
    fi
    
    # Verificar conectividad HTTP
    if [ "$app_name" != "panacea-icono" ]; then
        log "  🌐 Verificando conectividad HTTP..."
        if curl -s --head "$app_url" | head -n 1 | grep -q "200 OK"; then
            success "  ✅ Aplicación responde correctamente"
        else
            warning "  ⚠️  Aplicación no responde o está inactiva"
        fi
    fi
    
    echo ""
    return 0
}

# Función para generar reporte
generate_report() {
    local report_file="$BASE_DIR/REPORTE_HEROKU_APPS.md"
    
    log "Generando reporte de aplicaciones Heroku..."
    
    cat > "$report_file" << EOF
# 🌐 REPORTE DE APLICACIONES HEROKU - ECOSISTEMA PANAS

## 📅 **Fecha**: $(date +'%Y-%m-%d %H:%M:%S')
## 🎯 **Estado**: **VERIFICACIÓN COMPLETADA** ✅

---

## 📊 RESUMEN EJECUTIVO

### **APLICACIONES VERIFICADAS**
- **Total de aplicaciones**: ${#HEROKU_APPS[@]}
- **Aplicaciones activas**: $(echo "$active_apps" | wc -w | tr -d ' ')
- **Aplicaciones inactivas**: $(echo "$inactive_apps" | wc -w | tr -d ' ')
- **Errores encontrados**: $(echo "$error_apps" | wc -w | tr -d ' ')

---

## 🔍 DETALLE POR APLICACIÓN

EOF

    for app in "${HEROKU_APPS[@]}"; do
        cat >> "$report_file" << EOF
### **$app**
- **URL**: ${APP_URLS[$app]}
- **Estado**: $([ -n "$(heroku apps:info "$app" 2>/dev/null)" ] && echo "✅ Activa" || echo "❌ Inactiva/No encontrada")
- **Información**: $(heroku apps:info "$app" 2>/dev/null | head -n 5 | tr '\n' ' ' || echo "No disponible")

EOF
    done

    cat >> "$report_file" << EOF
---

## 🛠️ COMANDOS ÚTILES

### **Verificar todas las aplicaciones**
\`\`\`bash
./scripts/verification/verify-heroku-apps.sh
\`\`\`

### **Ver logs de una aplicación**
\`\`\`bash
heroku logs --tail -a [nombre-app]
\`\`\`

### **Ver variables de entorno**
\`\`\`bash
heroku config -a [nombre-app]
\`\`\`

### **Ver dynos activos**
\`\`\`bash
heroku ps -a [nombre-app]
\`\`\`

### **Reiniciar aplicación**
\`\`\`bash
heroku restart -a [nombre-app]
\`\`\`

---

## 📋 PRÓXIMOS PASOS

1. **Revisar aplicaciones inactivas** y reactivarlas si es necesario
2. **Configurar variables de entorno** faltantes
3. **Monitorear logs** para detectar errores
4. **Optimizar recursos** según uso
5. **Implementar monitoreo automático**

---

**Reporte generado por**: PANAS Ecosystem Verification Script  
**Fecha**: $(date +'%Y-%m-%d %H:%M:%S')  
**Estado**: ✅ **VERIFICACIÓN COMPLETADA**

EOF

    success "Reporte generado: $report_file"
}

# Función principal
main() {
    echo -e "${PURPLE}🌐 VERIFICACIÓN DE APLICACIONES HEROKU${NC}"
    echo "=============================================="
    echo ""
    
    local start_time=$(date +%s)
    local active_apps=""
    local inactive_apps=""
    local error_apps=""
    
    # Verificar prerequisitos
    if ! check_heroku_cli; then
        exit 1
    fi
    
    if ! check_heroku_auth; then
        exit 1
    fi
    
    echo ""
    log "Iniciando verificación de ${#HEROKU_APPS[@]} aplicaciones..."
    echo ""
    
    # Verificar cada aplicación
    for app in "${HEROKU_APPS[@]}"; do
        if verify_app "$app"; then
            active_apps="$active_apps $app"
        else
            error_apps="$error_apps $app"
        fi
    done
    
    # Calcular tiempo total
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    # Generar reporte
    generate_report
    
    # Resumen final
    echo "=============================================="
    echo -e "${GREEN}🎉 VERIFICACIÓN COMPLETADA${NC}"
    echo "=============================================="
    echo -e "${BLUE}Tiempo total: ${duration}s${NC}"
    echo -e "${GREEN}✅ Aplicaciones activas: $(echo "$active_apps" | wc -w | tr -d ' ')${NC}"
    echo -e "${RED}❌ Aplicaciones con errores: $(echo "$error_apps" | wc -w | tr -d ' ')${NC}"
    echo ""
    
    if [ -n "$error_apps" ]; then
        echo -e "${YELLOW}⚠️  APLICACIONES CON PROBLEMAS:${NC}"
        for app in $error_apps; do
            echo "  - $app"
        done
        echo ""
    fi
    
    echo -e "${CYAN}📋 Reporte generado: REPORTE_HEROKU_APPS.md${NC}"
    echo ""
    echo -e "${GREEN}✅ Verificación completada exitosamente!${NC}"
}

# Ejecutar función principal
main "$@"
