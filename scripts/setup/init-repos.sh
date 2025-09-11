#!/bin/bash

# Script para inicializar todos los repositorios PANAS
# Crea la estructura base y configura cada repositorio

set -e

echo "🚀 PANAS ECOSYSTEM - INICIALIZACIÓN DE REPOSITORIOS"
echo "=================================================="
echo ""

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para mostrar progreso
show_progress() {
    echo -e "${BLUE}📋 $1${NC}"
}

# Función para mostrar éxito
show_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

# Lista de repositorios con sus URLs
REPOS=(
    "panas-token-estable:https://github.com/panacea-icono/panas-token-estable.git"
    "panas-medical-app:https://github.com/panacea-icono/panas-medical-app.git"
    "panas-ecosystem-orchestrator:https://github.com/panacea-icono/panas-ecosystem-orchestrator.git"
    "panas-landing:https://github.com/panacea-icono/panas-landing.git"
    "panas-real-estate-tokenization:https://github.com/panacea-icono/panas-real-estate-tokenization.git"
    "panas-medical-tokens:https://github.com/panacea-icono/panas-medical-tokens.git"
    "panas-pay-interface:https://github.com/panacea-icono/panas-pay-interface.git"
    "panas-exchange:https://github.com/panacea-icono/panas-exchange.git"
)

# Función para inicializar un repositorio
init_repo() {
    local repo_info="$1"
    local repo_name=$(echo "$repo_info" | cut -d: -f1)
    local repo_url=$(echo "$repo_info" | cut -d: -f2)
    local repo_path="repos/$repo_name"
    
    show_progress "Inicializando $repo_name..."
    
    # Crear directorio si no existe
    mkdir -p "$repo_path"
    cd "$repo_path"
    
    # Inicializar Git si no está inicializado
    if [ ! -d ".git" ]; then
        git init
        git branch -m main
        git config user.name "PANAS Ecosystem"
        git config user.email "repositorios.panacea@gmail.com"
        show_success "Git inicializado para $repo_name"
    fi
    
    # Agregar archivos
    git add .
    
    # Commit inicial
    if git diff --cached --quiet; then
        show_progress "No hay cambios para commitear en $repo_name"
    else
        git commit -m "🚀 Initial commit - $repo_name

✅ ESTRUCTURA INICIAL:
- README.md con documentación completa
- package.json configurado
- Estructura de directorios creada
- Configuración base establecida

🎯 PRÓXIMOS PASOS:
- Desarrollar funcionalidades específicas
- Configurar CI/CD
- Implementar tests
- Desplegar a producción

$repo_name listo para desarrollo."
        show_success "Commit inicial creado para $repo_name"
    fi
    
    # Configurar remote si no existe
    if ! git remote get-url origin >/dev/null 2>&1; then
        git remote add origin "$repo_url"
        show_success "Remote origin configurado para $repo_name"
    fi
    
    # Volver al directorio raíz
    cd - >/dev/null
}

# Inicializar todos los repositorios
for repo_info in "${REPOS[@]}"; do
    init_repo "$repo_info"
    echo ""
done

echo -e "${GREEN}🎉 INICIALIZACIÓN COMPLETADA${NC}"
echo "================================"
echo ""
echo -e "${BLUE}📋 REPOSITORIOS INICIALIZADOS:${NC}"
for repo_info in "${REPOS[@]}"; do
    repo_name=$(echo "$repo_info" | cut -d: -f1)
    echo "✅ $repo_name"
done
echo ""
echo -e "${YELLOW}🎯 PRÓXIMOS PASOS:${NC}"
echo "1. Desarrollar funcionalidades específicas en cada repo"
echo "2. Configurar CI/CD individual"
echo "3. Implementar tests automatizados"
echo "4. Desplegar a producción"
echo ""
echo -e "${GREEN}¡Todos los repositorios PANAS están listos para desarrollo!${NC}"
