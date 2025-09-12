#!/bin/bash

# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - Install Script
# ===========================================
# Script de instalación completa para el ecosistema Panacea Icono S.A.

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para logging
log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"
}

warn() {
    echo -e "${YELLOW}[$(date +'%Y-%m-%d %H:%M:%S')] WARNING: $1${NC}"
}

error() {
    echo -e "${RED}[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: $1${NC}"
    exit 1
}

# Función para verificar si un comando existe
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Función para instalar dependencias del sistema
install_system_dependencies() {
    log "Instalando dependencias del sistema..."
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command_exists brew; then
            brew update
            brew install python@3.11 node@18 git docker docker-compose postgresql redis mongodb/brew/mongodb-community
        else
            error "Homebrew no está instalado. Instala Homebrew primero: https://brew.sh/"
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        if command_exists apt-get; then
            sudo apt-get update
            sudo apt-get install -y python3.11 python3.11-pip python3.11-venv nodejs npm git docker.io docker-compose postgresql redis-server mongodb
        elif command_exists yum; then
            sudo yum update -y
            sudo yum install -y python3.11 python3.11-pip python3.11-venv nodejs npm git docker docker-compose postgresql-server redis mongodb
        else
            error "Sistema operativo no soportado"
        fi
    else
        error "Sistema operativo no soportado"
    fi
}

# Función para configurar Python
setup_python() {
    log "Configurando Python..."
    
    # Crear entorno virtual
    python3.11 -m venv venv
    source venv/bin/activate
    
    # Actualizar pip
    pip install --upgrade pip
    
    # Instalar dependencias
    pip install -r requirements.txt
    
    # Instalar Poetry si no está instalado
    if ! command_exists poetry; then
        curl -sSL https://install.python-poetry.org | python3 -
        export PATH="$HOME/.local/bin:$PATH"
    fi
    
    # Instalar dependencias con Poetry
    poetry install
    
    log "Python configurado correctamente"
}

# Función para configurar Node.js
setup_nodejs() {
    log "Configurando Node.js..."
    
    # Instalar dependencias globales
    npm install -g typescript ts-node nodemon eslint prettier
    
    # Instalar dependencias del proyecto
    npm install
    
    # Instalar dependencias del frontend
    cd frontend
    npm install
    cd ..
    
    log "Node.js configurado correctamente"
}

# Función para configurar bases de datos
setup_databases() {
    log "Configurando bases de datos..."
    
    # PostgreSQL
    if command_exists psql; then
        sudo -u postgres createuser -s kuchiuyas || true
        sudo -u postgres createdb kuchiuyas || true
        sudo -u postgres psql -c "ALTER USER kuchiuyas PASSWORD 'kuchiuyas123';" || true
    fi
    
    # Redis
    if command_exists redis-server; then
        sudo systemctl start redis || true
        sudo systemctl enable redis || true
    fi
    
    # MongoDB
    if command_exists mongod; then
        sudo systemctl start mongod || true
        sudo systemctl enable mongod || true
    fi
    
    log "Bases de datos configuradas correctamente"
}

# Función para configurar Docker
setup_docker() {
    log "Configurando Docker..."
    
    # Iniciar Docker
    if command_exists docker; then
        sudo systemctl start docker || true
        sudo systemctl enable docker || true
        
        # Agregar usuario al grupo docker
        sudo usermod -aG docker $USER || true
        
        # Construir imágenes
        docker-compose build
    fi
    
    log "Docker configurado correctamente"
}

# Función para configurar Git
setup_git() {
    log "Configurando Git..."
    
    # Configurar submodules
    git submodule update --init --recursive
    
    # Configurar hooks
    if [ -d ".git/hooks" ]; then
        cp scripts/pre-commit .git/hooks/
        chmod +x .git/hooks/pre-commit
    fi
    
    log "Git configurado correctamente"
}

# Función para configurar variables de entorno
setup_environment() {
    log "Configurando variables de entorno..."
    
    # Copiar archivo de ejemplo
    if [ ! -f ".env" ]; then
        cp env.example .env
        warn "Archivo .env creado. Configura las variables de entorno necesarias."
    fi
    
    log "Variables de entorno configuradas"
}

# Función para ejecutar tests
run_tests() {
    log "Ejecutando tests..."
    
    # Tests de Python
    source venv/bin/activate
    python -m pytest tests/ -v || warn "Algunos tests de Python fallaron"
    
    # Tests de Node.js
    npm test || warn "Algunos tests de Node.js fallaron"
    
    log "Tests completados"
}

# Función principal
main() {
    log "Iniciando instalación del ecosistema Kuchiuyas NFT..."
    
    # Verificar requisitos
    if ! command_exists python3.11; then
        error "Python 3.11 no está instalado"
    fi
    
    if ! command_exists node; then
        error "Node.js no está instalado"
    fi
    
    if ! command_exists git; then
        error "Git no está instalado"
    fi
    
    # Instalar dependencias
    install_system_dependencies
    setup_python
    setup_nodejs
    setup_databases
    setup_docker
    setup_git
    setup_environment
    
    # Ejecutar tests
    run_tests
    
    log "Instalación completada exitosamente!"
    log "Para iniciar el proyecto:"
    log "  - Desarrollo: docker-compose up -d"
    log "  - Python: source venv/bin/activate && python main.py"
    log "  - Frontend: cd frontend && npm run dev"
    log "  - Tests: npm run test"
}

# Ejecutar función principal
main "$@"
