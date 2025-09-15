#!/bin/bash
# PANAS Ecosystem - Master Scripts Orchestrator
# =============================================

set -e

echo "🎼 PANAS ECOSYSTEM - MASTER SCRIPTS ORCHESTRATOR"
echo "================================================="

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
SCRIPT_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/scripts/.codesight"
BASE_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED"

# Función para mostrar menú
show_menu() {
    echo ""
    echo -e "${PURPLE}🎯 SCRIPTS DISPONIBLES:${NC}"
    echo "=================================="
    echo ""
    echo -e "${CYAN}📋 SETUP & CONFIGURATION:${NC}"
    echo "  1. configure-all-repos-complete.sh - Configurar todos los repositorios"
    echo "  2. init-repos.sh - Inicializar repositorios"
    echo ""
    echo -e "${CYAN}🔄 SYNC & UNIFICATION:${NC}"
    echo "  3. sync-all-repos.sh - Sincronizar todos los repositorios"
    echo "  4. unify-dependencies.sh - Unificar dependencias"
    echo ""
    echo -e "${CYAN}🔍 VERIFICATION:${NC}"
    echo "  5. verify-all-platforms.sh - Verificar todas las plataformas"
    echo "  6. verify-heroku-apps.sh - Verificar aplicaciones Heroku"
    echo ""
    echo -e "${CYAN}🎼 ORCHESTRATION:${NC}"
    echo "  7. ECOSYSTEM_MASTER_SYNC.sh - Sincronización maestra completa"
    echo ""
    echo -e "${CYAN}🚀 QUICK ACTIONS:${NC}"
    echo "  8. Full Setup (1+2+3+4+7) - Configuración completa"
    echo "  9. Quick Sync (3+4) - Sincronización rápida"
    echo " 10. Verification Only (5+6) - Solo verificación"
    echo ""
    echo -e "${CYAN}📊 UTILITIES:${NC}"
    echo " 11. List all scripts - Listar todos los scripts"
    echo " 12. Check script status - Verificar estado de scripts"
    echo "  0. Exit - Salir"
    echo ""
}

# Función para ejecutar script
run_script() {
    local script_path="$1"
    local script_name="$2"
    
    if [ -f "$script_path" ]; then
        log "Ejecutando: $script_name"
        cd "$BASE_DIR"
        chmod +x "$script_path"
        if "$script_path"; then
            success "✅ $script_name completado exitosamente"
        else
            error "❌ Error ejecutando $script_name"
            return 1
        fi
    else
        error "❌ Script no encontrado: $script_path"
        return 1
    fi
}

# Función para listar todos los scripts
list_all_scripts() {
    echo -e "${PURPLE}📋 TODOS LOS SCRIPTS DISPONIBLES:${NC}"
    echo "======================================="
    echo ""
    
    for dir in setup sync unify verification automation development monitoring deployment; do
        if [ -d "$SCRIPT_DIR/$dir" ]; then
            echo -e "${CYAN}📁 $dir/:${NC}"
            if [ "$(ls -A "$SCRIPT_DIR/$dir" 2>/dev/null)" ]; then
                for script in "$SCRIPT_DIR/$dir"/*.sh; do
                    if [ -f "$script" ]; then
                        echo "  📄 $(basename "$script")"
                    fi
                done
            else
                echo "  (vacío)"
            fi
            echo ""
        fi
    done
    
    # Scripts en directorio raíz
    echo -e "${CYAN}📁 Root scripts:${NC}"
    for script in "$SCRIPT_DIR"/*.sh; do
        if [ -f "$script" ]; then
            echo "  📄 $(basename "$script")"
        fi
    done
}

# Función para verificar estado de scripts
check_script_status() {
    echo -e "${PURPLE}🔍 ESTADO DE SCRIPTS:${NC}"
    echo "========================"
    echo ""
    
    local total_scripts=0
    local executable_scripts=0
    
    for script in "$SCRIPT_DIR"/*.sh "$SCRIPT_DIR"/*/*.sh; do
        if [ -f "$script" ]; then
            total_scripts=$((total_scripts + 1))
            if [ -x "$script" ]; then
                executable_scripts=$((executable_scripts + 1))
                echo -e "  ✅ $(basename "$script") - Ejecutable"
            else
                echo -e "  ⚠️  $(basename "$script") - No ejecutable"
            fi
        fi
    done
    
    echo ""
    echo -e "${CYAN}Resumen:${NC}"
    echo "  Total scripts: $total_scripts"
    echo "  Ejecutables: $executable_scripts"
    echo "  No ejecutables: $((total_scripts - executable_scripts))"
}

# Función para configuración completa
full_setup() {
    log "🚀 Iniciando configuración completa del ecosistema PANAS"
    echo ""
    
    # 1. Configurar repositorios
    run_script "$SCRIPT_DIR/setup/configure-all-repos-complete.sh" "Configurar Repositorios"
    
    # 2. Inicializar repositorios
    run_script "$SCRIPT_DIR/setup/init-repos.sh" "Inicializar Repositorios"
    
    # 3. Sincronizar repositorios
    run_script "$SCRIPT_DIR/sync/sync-all-repos.sh" "Sincronizar Repositorios"
    
    # 4. Unificar dependencias
    run_script "$SCRIPT_DIR/unify/unify-dependencies.sh" "Unificar Dependencias"
    
    # 5. Sincronización maestra
    run_script "$SCRIPT_DIR/ECOSYSTEM_MASTER_SYNC.sh" "Sincronización Maestra"
    
    success "🎉 Configuración completa finalizada"
}

# Función para sincronización rápida
quick_sync() {
    log "🔄 Iniciando sincronización rápida"
    echo ""
    
    # 1. Sincronizar repositorios
    run_script "$SCRIPT_DIR/sync/sync-all-repos.sh" "Sincronizar Repositorios"
    
    # 2. Unificar dependencias
    run_script "$SCRIPT_DIR/unify/unify-dependencies.sh" "Unificar Dependencias"
    
    success "🎉 Sincronización rápida finalizada"
}

# Función para verificación
verification_only() {
    log "🔍 Iniciando verificación completa"
    echo ""
    
    # 1. Verificar plataformas
    run_script "$SCRIPT_DIR/verification/verify-all-platforms.sh" "Verificar Plataformas"
    
    # 2. Verificar Heroku apps
    run_script "$SCRIPT_DIR/verification/verify-heroku-apps.sh" "Verificar Apps Heroku"
    
    success "🎉 Verificación completa finalizada"
}

# Función principal
main() {
    echo -e "${GREEN}🎼 Bienvenido al Master Scripts Orchestrator del Ecosistema PANAS${NC}"
    echo ""
    
    while true; do
        show_menu
        echo -n -e "${YELLOW}Selecciona una opción [0-12]: ${NC}"
        read -r choice
        
        case $choice in
            1)
                run_script "$SCRIPT_DIR/setup/configure-all-repos-complete.sh" "Configurar Repositorios"
                ;;
            2)
                run_script "$SCRIPT_DIR/setup/init-repos.sh" "Inicializar Repositorios"
                ;;
            3)
                run_script "$SCRIPT_DIR/sync/sync-all-repos.sh" "Sincronizar Repositorios"
                ;;
            4)
                run_script "$SCRIPT_DIR/unify/unify-dependencies.sh" "Unificar Dependencias"
                ;;
            5)
                run_script "$SCRIPT_DIR/verification/verify-all-platforms.sh" "Verificar Plataformas"
                ;;
            6)
                run_script "$SCRIPT_DIR/verification/verify-heroku-apps.sh" "Verificar Apps Heroku"
                ;;
            7)
                run_script "$SCRIPT_DIR/ECOSYSTEM_MASTER_SYNC.sh" "Sincronización Maestra"
                ;;
            8)
                full_setup
                ;;
            9)
                quick_sync
                ;;
            10)
                verification_only
                ;;
            11)
                list_all_scripts
                ;;
            12)
                check_script_status
                ;;
            0)
                echo ""
                echo -e "${GREEN}👋 ¡Hasta luego!${NC}"
                exit 0
                ;;
            *)
                error "❌ Opción inválida. Por favor, selecciona un número del 0 al 12."
                ;;
        esac
        
        echo ""
        echo -e "${CYAN}Presiona Enter para continuar...${NC}"
        read -r
    done
}

# Verificar que estamos en el directorio correcto
if [ ! -d "$SCRIPT_DIR" ]; then
    error "❌ Directorio de scripts no encontrado: $SCRIPT_DIR"
    exit 1
fi

# Ejecutar función principal
main "$@"
