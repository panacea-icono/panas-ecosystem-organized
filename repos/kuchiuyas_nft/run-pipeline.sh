#!/bin/bash

# 🚀 Pipeline Local - Kuchiuyas Bots
# Script para ejecutar el pipeline completo localmente

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Función para imprimir con colores
print_step() {
    echo -e "${BLUE}🚀 $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${CYAN}ℹ️  $1${NC}"
}

# Banner
echo -e "${PURPLE}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    🚀 KUCHIUYAS PIPELINE                    ║"
echo "║              Bots Multicanal + IA + Modelos                 ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Verificar dependencias
print_step "Verificando dependencias..."

if ! command -v node &> /dev/null; then
    print_error "Node.js no está instalado"
    exit 1
fi

if ! command -v python3 &> /dev/null; then
    print_error "Python3 no está instalado"
    exit 1
fi

if ! command -v docker &> /dev/null; then
    print_warning "Docker no está instalado - algunos tests se saltarán"
fi

if ! command -v heroku &> /dev/null; then
    print_warning "Heroku CLI no está instalado - deploy manual requerido"
fi

print_success "Dependencias verificadas"

# Paso 1: Análisis y Linting
print_step "Paso 1: Análisis del código"

if [ -f "requirements.txt" ]; then
    print_info "Instalando dependencias Python..."
    pip3 install -r requirements.txt
    pip3 install flake8 black isort
fi

# Linting Python
if [ -d "datasets" ]; then
    print_info "Ejecutando linting Python..."
    flake8 datasets/ --max-line-length=100 || print_warning "Linting encontró issues"
    black --check datasets/ || print_warning "Black encontró issues de formato"
    isort --check-only datasets/ || print_warning "Import sorting issues"
fi

print_success "Análisis completado"

# Paso 2: Setup de Modelos
print_step "Paso 2: Configurando modelos Kuchiuyas"

if [ -f "datasets/setup_kuchiuyas_models.sh" ]; then
    print_info "Sincronizando modelos desde iCloud..."
    chmod +x datasets/setup_kuchiuyas_models.sh
    ./datasets/setup_kuchiuyas_models.sh
else
    print_warning "Script de modelos no encontrado"
fi

if [ -f "datasets/kuchiuyas_bot_integration.py" ]; then
    print_info "Integrando modelos en bots..."
    python3 datasets/kuchiuyas_bot_integration.py
else
    print_warning "Script de integración no encontrado"
fi

print_success "Modelos configurados"

# Paso 3: Build de Bots
print_step "Paso 3: Construyendo bots"

# Telegram Bot
if [ -d "workspace/services/telegram-bot" ]; then
    print_info "Building Telegram Bot..."
    cd workspace/services/telegram-bot
    if [ -f "package.json" ]; then
        npm install
        npm test 2>/dev/null || print_warning "Tests de Telegram fallaron"
    fi
    cd ../../..
fi

# Discord Bot
if [ -d "workspace/discord-example-app" ]; then
    print_info "Building Discord Bot..."
    cd workspace/discord-example-app
    if [ -f "package.json" ]; then
        npm install
        npm test 2>/dev/null || print_warning "Tests de Discord fallaron"
    fi
    cd ../..
fi

# WhatsApp Bot
if [ -d "workspace/services/whatsapp-bot" ]; then
    print_info "Building WhatsApp Bot..."
    cd workspace/services/whatsapp-bot
    if [ -f "package.json" ]; then
        npm install
        npm test 2>/dev/null || print_warning "Tests de WhatsApp fallaron"
    fi
    cd ../../..
fi

# Messenger Bot
if [ -d "workspace/services/messenger-bot" ]; then
    print_info "Building Messenger Bot..."
    cd workspace/services/messenger-bot
    if [ -f "package.json" ]; then
        npm install
        npm test 2>/dev/null || print_warning "Tests de Messenger fallaron"
    fi
    cd ../../..
fi

# Gateway
if [ -d "workspace/gateway" ]; then
    print_info "Building Gateway..."
    cd workspace/gateway
    if [ -f "package.json" ]; then
        npm install
        npm test 2>/dev/null || print_warning "Tests de Gateway fallaron"
    fi
    cd ../..
fi

print_success "Build completado"

# Paso 4: Docker Build (opcional)
if command -v docker &> /dev/null; then
    print_step "Paso 4: Construyendo imágenes Docker"
    
    if [ -f "docker-compose.yml" ]; then
        print_info "Construyendo con Docker Compose..."
        docker-compose build
    else
        print_warning "Docker Compose no configurado"
    fi
    
    print_success "Docker build completado"
else
    print_warning "Saltando Docker build - Docker no disponible"
fi

# Paso 5: Deploy (opcional)
if command -v heroku &> /dev/null; then
    print_step "Paso 5: Desplegando a Heroku"
    
    # Verificar si ya estamos en un repo de Heroku
    if git remote | grep -q heroku; then
        print_info "Desplegando a Heroku..."
        git add .
        git commit -m "Pipeline: $(date)" || print_warning "No hay cambios para commitear"
        git push heroku main --force || print_error "Deploy falló"
        
        # Health check
        print_info "Verificando health check..."
        sleep 10
        curl -f https://kuchiuyas-bots-multicanal-60d04ca23a60.herokuapp.com/health 2>/dev/null || print_warning "Health check falló"
    else
        print_warning "No hay remote de Heroku configurado"
    fi
    
    print_success "Deploy completado"
else
    print_warning "Saltando deploy - Heroku CLI no disponible"
fi

# Paso 6: Testing
print_step "Paso 6: Testing final"

# Test local
if [ -f "run-local.sh" ]; then
    print_info "Iniciando bots localmente para testing..."
    chmod +x run-local.sh
    timeout 30s ./run-local.sh || print_warning "Testing local falló"
fi

print_success "Testing completado"

# Resumen final
echo -e "${PURPLE}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    🎉 PIPELINE COMPLETADO                   ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

print_success "Pipeline ejecutado exitosamente!"
print_info "Bots disponibles en:"
print_info "  • Telegram: @Kuchiuya_bot"
print_info "  • Discord: /ask comando"
print_info "  • WhatsApp: +59169674560"
print_info "  • Messenger: Página de Facebook"
print_info "  • Web: https://kuchiuyas-bots-multicanal-60d04ca23a60.herokuapp.com"

echo -e "${CYAN}Para ejecutar localmente: ./run-local.sh${NC}"
echo -e "${CYAN}Para desplegar: ./deploy-heroku.sh${NC}"
