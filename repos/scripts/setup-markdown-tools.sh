#!/bin/bash

# =============================================================================
# Script de Configuración para Herramientas de Markdown
# PANAS Ecosystem - Panacea Icono S.A.
# =============================================================================

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🔧 Configurando Herramientas de Markdown para PANAS Ecosystem${NC}"
echo ""

# Verificar si Node.js está instalado
check_node() {
    if ! command -v node &> /dev/null; then
        error "Node.js no está instalado"
        echo "Instalar Node.js desde: https://nodejs.org/"
        exit 1
    fi
    echo -e "${GREEN}✅ Node.js encontrado: $(node --version)${NC}"
}

# Verificar si npm está instalado
check_npm() {
    if ! command -v npm &> /dev/null; then
        error "npm no está instalado"
        exit 1
    fi
    echo -e "${GREEN}✅ npm encontrado: $(npm --version)${NC}"
}

# Instalar markdownlint globalmente
install_markdownlint() {
    echo -e "${BLUE}📦 Instalando markdownlint-cli...${NC}"
    
    if command -v markdownlint &> /dev/null; then
        echo -e "${YELLOW}⚠️  markdownlint ya está instalado${NC}"
        return 0
    fi
    
    npm install -g markdownlint-cli
    echo -e "${GREEN}✅ markdownlint-cli instalado${NC}"
}

# Instalar cSpell globalmente
install_cspell() {
    echo -e "${BLUE}📦 Instalando cspell...${NC}"
    
    if command -v cspell &> /dev/null; then
        echo -e "${YELLOW}⚠️  cSpell ya está instalado${NC}"
        return 0
    fi
    
    npm install -g cspell
    echo -e "${GREEN}✅ cSpell instalado${NC}"
}

# Crear archivo de configuración de markdownlint
create_markdownlint_config() {
    echo -e "${BLUE}📝 Creando configuración de markdownlint...${NC}"
    
    cat > .markdownlint.json << 'EOF'
{
  "default": true,
  "MD013": false,
  "MD033": false,
  "MD041": false,
  "MD024": {
    "siblings_only": true
  },
  "MD029": {
    "style": "ordered"
  }
}
EOF
    
    echo -e "${GREEN}✅ Configuración de markdownlint creada${NC}"
}

# Crear script de integración con VS Code
create_vscode_config() {
    echo -e "${BLUE}📝 Creando configuración para VS Code...${NC}"
    
    mkdir -p .vscode
    
    cat > .vscode/settings.json << 'EOF'
{
  "markdownlint.config": {
    "default": true,
    "MD013": false,
    "MD033": false,
    "MD041": false,
    "MD024": {
      "siblings_only": true
    },
    "MD029": {
      "style": "ordered"
    }
  },
  "cSpell.enabled": true,
  "cSpell.language": "es,en",
  "cSpell.words": [
    "PANAS",
    "panas",
    "Configuración",
    "configuración",
    "Tokenización",
    "tokenización",
    "Algorand",
    "ALGORAND",
    "Solana",
    "SOLANA",
    "VASER",
    "Kuchiuyas",
    "kuchiuyas",
    "WALLETPAY",
    "ANÁLISIS",
    "análisis",
    "SEGURIDAD",
    "seguridad",
    "MONITOREO",
    "monitoreo",
    "ORÁCULOS",
    "oráculos",
    "PRECIOS",
    "precios"
  ],
  "editor.formatOnSave": true,
  "markdownlint.ignore": [
    "**/node_modules/**",
    "**/dist/**",
    "**/build/**"
  ]
}
EOF
    
    echo -e "${GREEN}✅ Configuración de VS Code creada${NC}"
}

# Crear script de pre-commit hook
create_precommit_hook() {
    echo -e "${BLUE}📝 Creando pre-commit hook...${NC}"
    
    cat > .git/hooks/pre-commit << 'EOF'
#!/bin/bash

# Pre-commit hook para verificar markdown
echo "🔍 Verificando archivos markdown..."

# Verificar archivos markdown modificados
modified_md_files=$(git diff --cached --name-only --diff-filter=ACM | grep '\.md$')

if [ -z "$modified_md_files" ]; then
    echo "✅ No hay archivos markdown modificados"
    exit 0
fi

# Verificar con markdownlint
for file in $modified_md_files; do
    echo "Verificando: $file"
    if ! markdownlint "$file"; then
        echo "❌ Errores de markdownlint encontrados en $file"
        echo "Ejecuta: ./scripts/fix-markdown-quick.sh $file"
        exit 1
    fi
done

echo "✅ Todos los archivos markdown están correctos"
exit 0
EOF
    
    chmod +x .git/hooks/pre-commit
    echo -e "${GREEN}✅ Pre-commit hook creado${NC}"
}

# Crear Makefile para comandos comunes
create_makefile() {
    echo -e "${BLUE}📝 Creando Makefile para comandos comunes...${NC}"
    
    cat > Makefile << 'EOF'
# Makefile para PANAS Ecosystem - Markdown Tools

.PHONY: help markdown-check markdown-fix markdown-fix-all markdown-quick

help: ## Mostrar ayuda
	@echo "Comandos disponibles:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

markdown-check: ## Verificar errores de markdownlint
	@echo "🔍 Verificando archivos markdown..."
	@find . -name "*.md" -not -path "./node_modules/*" -not -path "./.git/*" | xargs markdownlint

markdown-fix: ## Corregir errores de markdownlint (archivo específico)
	@echo "🔧 Corrigiendo archivos markdown..."
	@./scripts/fix-markdown-lint.sh -a

markdown-fix-all: ## Corregir todos los archivos markdown recursivamente
	@echo "🔧 Corrigiendo todos los archivos markdown..."
	@./scripts/fix-markdown-lint.sh -r .

markdown-quick: ## Corrección rápida de archivos markdown
	@echo "⚡ Corrección rápida..."
	@./scripts/fix-markdown-quick.sh

spell-check: ## Verificar ortografía con cSpell
	@echo "🔍 Verificando ortografía..."
	@cspell "**/*.md" "**/*.txt" "**/*.json" "**/*.js" "**/*.ts" "**/*.py"

spell-fix: ## Agregar palabras al diccionario de cSpell
	@echo "📝 Abriendo configuración de cSpell..."
	@code .cspell.json || vim .cspell.json

setup: ## Configurar herramientas de markdown
	@echo "🔧 Configurando herramientas..."
	@./scripts/setup-markdown-tools.sh

clean-backups: ## Limpiar archivos de backup
	@echo "🧹 Limpiando archivos de backup..."
	@find . -name "*.backup*" -delete
	@echo "✅ Archivos de backup eliminados"
EOF
    
    echo -e "${GREEN}✅ Makefile creado${NC}"
}

# Función principal
main() {
    echo -e "${BLUE}🚀 Iniciando configuración...${NC}"
    echo ""
    
    # Verificar dependencias
    check_node
    check_npm
    echo ""
    
    # Instalar herramientas
    install_markdownlint
    install_cspell
    echo ""
    
    # Crear configuraciones
    create_markdownlint_config
    create_vscode_config
    
    # Solo crear pre-commit hook si estamos en un repo git
    if [[ -d ".git" ]]; then
        create_precommit_hook
    else
        echo -e "${YELLOW}⚠️  No se encontró repositorio git, omitiendo pre-commit hook${NC}"
    fi
    
    create_makefile
    echo ""
    
    echo -e "${GREEN}🎉 Configuración completada!${NC}"
    echo ""
    echo -e "${BLUE}📋 Comandos disponibles:${NC}"
    echo "  make markdown-check    - Verificar errores"
    echo "  make markdown-fix      - Corregir errores"
    echo "  make markdown-quick    - Corrección rápida"
    echo "  make spell-check       - Verificar ortografía"
    echo "  make help              - Ver todos los comandos"
    echo ""
    echo -e "${BLUE}📝 Scripts disponibles:${NC}"
    echo "  ./scripts/fix-markdown-lint.sh     - Script completo"
    echo "  ./scripts/fix-markdown-quick.sh    - Script rápido"
    echo ""
    echo -e "${GREEN}✅ ¡Listo para usar!${NC}"
}

# Ejecutar función principal
main "$@"
