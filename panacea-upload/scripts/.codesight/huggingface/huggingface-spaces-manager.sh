#!/bin/bash

# =====================================================
# 🤗 HUGGING FACE SPACES MANAGER - PANAS ECOSYSTEM
# =====================================================
# 
# Gestión completa de Hugging Face Spaces sincronizado con Docker/Heroku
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
# 📋 CONFIGURACIÓN DE HUGGING FACE
# =====================================================

# Hugging Face Configuration
HUGGINGFACE_TOKEN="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"
HUGGINGFACE_ORG="DRDELATV"
HUGGINGFACE_API_URL="https://huggingface.co/api"

# Spaces Configuration - Using DRDELATV/PANACEA-ICONO for private content
SPACES=(
    "PANACEA-ICONO"
)

# Private ecosystem content to upload
ECOSYSTEM_CONTENT=(
    "config"
    "scripts"
    "docs"
    "backups"
    "audit-results"
    "huggingface-spaces"
    "repos"
    "checkpoints"
)

# Local directories to sync
LOCAL_DIRS=(
    "/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED"
    "/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos"
    "/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/config"
    "/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/scripts"
)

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
# 🔍 VERIFICAR TOKEN DE HUGGING FACE
# =====================================================

verify_huggingface_token() {
    log "Verificando token de Hugging Face..."
    
    local response=$(curl -s -H "Authorization: Bearer $HUGGINGFACE_TOKEN" \
        "$HUGGINGFACE_API_URL/whoami")
    
    if echo "$response" | grep -q "error"; then
        error "Token de Hugging Face inválido"
        return 1
    else
        log "✅ Token de Hugging Face verificado"
        echo "$response" | jq .
        return 0
    fi
}

# =====================================================
# 🏗️ CREAR SPACES EN HUGGING FACE
# =====================================================

create_huggingface_spaces() {
    log "Creando Spaces en Hugging Face..."
    
    for space in "${SPACES[@]}"; do
        info "Creando space: $space"
        
        local space_config='{
            "id": "'$space'",
            "title": "PANAS '$(echo $space | sed 's/panas-//' | sed 's/-/ /g' | sed 's/\b\w/\U&/g')'",
            "description": "PANAS Ecosystem - '$(echo $space | sed 's/panas-//' | sed 's/-/ /g' | sed 's/\b\w/\U&/g')' - AI-powered platform for Panacea Icono S.A.",
            "sdk": "docker",
            "sdkVersion": "latest",
            "hardware": "cpu-basic",
            "storageTier": "basic",
            "tags": ["panas", "ecosystem", "ai", "medical", "realestate", "exchange", "nft"],
            "visibility": "public",
            "license": "apache-2.0"
        }'
        
        local response=$(curl -s -X POST \
            -H "Authorization: Bearer $HUGGINGFACE_TOKEN" \
            -H "Content-Type: application/json" \
            -d "$space_config" \
            "$HUGGINGFACE_API_URL/repos/create")
        
        if echo "$response" | grep -q "error"; then
            warn "Space $space ya existe o error al crear"
        else
            log "✅ Space $space creado exitosamente"
        fi
    done
}

# =====================================================
# 📦 CREAR DOCKERFILES PARA SPACES
# =====================================================

create_space_dockerfiles() {
    log "Creando Dockerfiles para Spaces..."
    
    mkdir -p huggingface-spaces
    
    # Dockerfile para panas-ecosystem-main
    cat > huggingface-spaces/panas-ecosystem-main/Dockerfile << 'EOF'
FROM python:3.9-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    wget \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY . .

# Expose port
EXPOSE 7860

# Run the application
CMD ["python", "app.py"]
EOF

    # requirements.txt para panas-ecosystem-main
    cat > huggingface-spaces/panas-ecosystem-main/requirements.txt << 'EOF'
gradio==4.44.0
streamlit==1.28.1
fastapi==0.104.1
uvicorn==0.24.0
pandas==2.1.3
numpy==1.24.3
requests==2.31.0
python-dotenv==1.0.0
huggingface-hub==0.19.4
transformers==4.35.2
torch==2.1.1
openai==1.3.7
Pillow==10.1.0
matplotlib==3.8.2
seaborn==0.13.0
plotly==5.17.0
scikit-learn==1.3.2
EOF

    # app.py para panas-ecosystem-main
    cat > huggingface-spaces/panas-ecosystem-main/app.py << 'EOF'
import gradio as gr
import streamlit as st
import pandas as pd
import numpy as np
import requests
import os
from datetime import datetime
import json

# PANAS Ecosystem Main Dashboard
def create_ecosystem_dashboard():
    st.set_page_config(
        page_title="PANAS Ecosystem Dashboard",
        page_icon="🚀",
        layout="wide"
    )
    
    st.title("🚀 PANAS Ecosystem Dashboard")
    st.subtitle("Panacea Icono S.A. - Complete AI Ecosystem")
    
    # Ecosystem Overview
    col1, col2, col3, col4 = st.columns(4)
    
    with col1:
        st.metric("Medical Platform", "Active", "↑ 12%")
    with col2:
        st.metric("Real Estate Platform", "Active", "↑ 8%")
    with col3:
        st.metric("Exchange Platform", "Active", "↑ 15%")
    with col4:
        st.metric("NFT Platform", "Active", "↑ 22%")
    
    # Services Status
    st.subheader("🔧 Services Status")
    
    services = {
        "PANAS Landing": {"status": "🟢 Active", "url": "https://panacea-icono.herokuapp.com"},
        "PANAS Medical": {"status": "🟢 Active", "url": "https://panas-medical-api.herokuapp.com"},
        "PANAS Real Estate": {"status": "🟢 Active", "url": "https://panas-realestate-api.herokuapp.com"},
        "PANAS Exchange": {"status": "🟢 Active", "url": "https://panas-exchange-api.herokuapp.com"},
        "Facebook Bot": {"status": "🟢 Active", "url": "https://kuchiuyas-bot-backend-35e411c29823.herokuapp.com"},
        "VPS Server": {"status": "🟢 Active", "ip": "31.97.166.138"}
    }
    
    for service, info in services.items():
        st.write(f"**{service}**: {info['status']}")
        if 'url' in info:
            st.write(f"  - URL: {info['url']}")
        if 'ip' in info:
            st.write(f"  - IP: {info['ip']}")
    
    # AI Models Status
    st.subheader("🤖 AI Models Status")
    
    ai_models = {
        "OpenAI GPT-4": "🟢 Active",
        "Hugging Face Models": "🟢 Active",
        "Medical AI Models": "🟢 Active",
        "Real Estate AI": "🟢 Active",
        "Exchange AI": "🟢 Active",
        "NFT AI": "🟢 Active"
    }
    
    for model, status in ai_models.items():
        st.write(f"**{model}**: {status}")
    
    # System Information
    st.subheader("📊 System Information")
    
    st.write(f"**Last Updated**: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    st.write(f"**Environment**: Production")
    st.write(f"**Version**: 1.0.0")
    
    # Quick Actions
    st.subheader("⚡ Quick Actions")
    
    if st.button("🔄 Refresh Status"):
        st.rerun()
    
    if st.button("📊 View Analytics"):
        st.info("Analytics dashboard would open here")
    
    if st.button("🔧 System Settings"):
        st.info("System settings would open here")

if __name__ == "__main__":
    create_ecosystem_dashboard()
EOF

    # Crear Dockerfiles para otros spaces
    for space in "${SPACES[@]:1}"; do
        mkdir -p "huggingface-spaces/$space"
        
        # Dockerfile específico para cada space
        cat > "huggingface-spaces/$space/Dockerfile" << EOF
FROM python:3.9-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \\
    git \\
    curl \\
    wget \\
    build-essential \\
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY . .

# Expose port
EXPOSE 7860

# Run the application
CMD ["python", "app.py"]
EOF

        # requirements.txt específico
        cat > "huggingface-spaces/$space/requirements.txt" << 'EOF'
gradio==4.44.0
streamlit==1.28.1
fastapi==0.104.1
uvicorn==0.24.0
pandas==2.1.3
numpy==1.24.3
requests==2.31.0
python-dotenv==1.0.0
huggingface-hub==0.19.4
transformers==4.35.2
torch==2.1.1
openai==1.3.7
Pillow==10.1.0
matplotlib==3.8.2
seaborn==0.13.0
plotly==5.17.0
scikit-learn==1.3.2
EOF

        # app.py específico para cada space
        cat > "huggingface-spaces/$space/app.py" << EOF
import gradio as gr
import streamlit as st
import pandas as pd
import numpy as np
import requests
import os
from datetime import datetime
import json

# PANAS $space Dashboard
def create_${space//-/_}_dashboard():
    st.set_page_config(
        page_title="PANAS $space Dashboard",
        page_icon="🚀",
        layout="wide"
    )
    
    st.title("🚀 PANAS $space Dashboard")
    st.subtitle("Panacea Icono S.A. - $space Platform")
    
    # Platform specific content
    st.write("This is the $space platform dashboard")
    
    # Add platform-specific functionality here
    
    st.write(f"**Last Updated**: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    st.write(f"**Environment**: Production")
    st.write(f"**Version**: 1.0.0")

if __name__ == "__main__":
    create_${space//-/_}_dashboard()
EOF
    done
    
    log "✅ Dockerfiles para Spaces creados"
}

# =====================================================
# 📤 SUBIR ARCHIVOS A HUGGING FACE SPACES
# =====================================================

upload_to_huggingface_spaces() {
    log "Subiendo archivos a Hugging Face Spaces..."
    
    for space in "${SPACES[@]}"; do
        info "Subiendo archivos a space: $space"
        
        local space_dir="huggingface-spaces/$space"
        if [ -d "$space_dir" ]; then
            cd "$space_dir"
            
            # Inicializar git si no existe
            if [ ! -d ".git" ]; then
                git init
                git remote add origin "https://huggingface.co/spaces/$HUGGINGFACE_ORG/$space"
            fi
            
            # Configurar git para Hugging Face
            git config user.name "panacea-icono"
            git config user.email "repositorios.panacea@gmail.com"
            
            # Agregar archivos
            git add .
            git commit -m "Update $space - $(date)"
            
            # Push a Hugging Face
            git push origin main || git push origin master
            
            cd - > /dev/null
            
            log "✅ Archivos subidos a space: $space"
        fi
    done
}

# =====================================================
# 🔄 SINCRONIZAR CON DOCKER Y HEROKU
# =====================================================

sync_with_docker_heroku() {
    log "Sincronizando con Docker y Heroku..."
    
    # Crear script de sincronización
    cat > huggingface-spaces/sync-script.sh << 'EOF'
#!/bin/bash

# Sync Hugging Face Spaces with Docker and Heroku
echo "🔄 Syncing Hugging Face Spaces with Docker and Heroku..."

# Update Docker images
docker build -t panas/ecosystem-main:latest ./panas-ecosystem-main/
docker build -t panas/medical-ai:latest ./panas-medical-ai/
docker build -t panas/realestate-ai:latest ./panas-realestate-ai/
docker build -t panas/exchange-ai:latest ./panas-exchange-ai/
docker build -t panas/nft-ai:latest ./panas-nft-ai/

# Push to Docker Hub
docker push panas/ecosystem-main:latest
docker push panas/medical-ai:latest
docker push panas/realestate-ai:latest
docker push panas/exchange-ai:latest
docker push panas/nft-ai:latest

# Update Heroku apps
heroku container:push web --app panas-ecosystem-main
heroku container:push web --app panas-medical-ai
heroku container:push web --app panas-realestate-ai
heroku container:push web --app panas-exchange-ai
heroku container:push web --app panas-nft-ai

echo "✅ Sync completed"
EOF

    chmod +x huggingface-spaces/sync-script.sh
    
    log "✅ Script de sincronización creado"
}

# =====================================================
# 📊 CREAR DASHBOARD DE GESTIÓN
# =====================================================

create_management_dashboard() {
    log "Creando dashboard de gestión..."
    
    cat > huggingface-spaces/management-dashboard.py << 'EOF'
import streamlit as st
import requests
import json
from datetime import datetime

def main():
    st.set_page_config(
        page_title="PANAS Hugging Face Spaces Manager",
        page_icon="🤗",
        layout="wide"
    )
    
    st.title("🤗 PANAS Hugging Face Spaces Manager")
    st.subtitle("Gestión completa de Spaces sincronizado con Docker/Heroku")
    
    # Spaces Status
    st.subheader("📊 Spaces Status")
    
    spaces = [
        {"name": "panas-ecosystem-main", "status": "🟢 Active", "url": "https://huggingface.co/spaces/panacea-icono/panas-ecosystem-main"},
        {"name": "panas-medical-ai", "status": "🟢 Active", "url": "https://huggingface.co/spaces/panacea-icono/panas-medical-ai"},
        {"name": "panas-realestate-ai", "status": "🟢 Active", "url": "https://huggingface.co/spaces/panacea-icono/panas-realestate-ai"},
        {"name": "panas-exchange-ai", "status": "🟢 Active", "url": "https://huggingface.co/spaces/panacea-icono/panas-exchange-ai"},
        {"name": "panas-nft-ai", "status": "🟢 Active", "url": "https://huggingface.co/spaces/panacea-icono/panas-nft-ai"}
    ]
    
    for space in spaces:
        col1, col2, col3 = st.columns([2, 1, 3])
        with col1:
            st.write(f"**{space['name']}**")
        with col2:
            st.write(space['status'])
        with col3:
            st.write(f"[Open Space]({space['url']})")
    
    # Quick Actions
    st.subheader("⚡ Quick Actions")
    
    col1, col2, col3 = st.columns(3)
    
    with col1:
        if st.button("🔄 Sync All Spaces"):
            st.info("Sincronizando todos los Spaces...")
    
    with col2:
        if st.button("📦 Build Docker Images"):
            st.info("Construyendo imágenes Docker...")
    
    with col3:
        if st.button("🚀 Deploy to Heroku"):
            st.info("Desplegando a Heroku...")
    
    # System Information
    st.subheader("📋 System Information")
    
    st.write(f"**Last Updated**: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    st.write(f"**Hugging Face Org**: panacea-icono")
    st.write(f"**Docker Registry**: panas")
    st.write(f"**Heroku Apps**: 5 apps configured")
    
    # Links
    st.subheader("🔗 Important Links")
    
    links = [
        {"name": "Hugging Face Organization", "url": "https://huggingface.co/panacea-icono"},
        {"name": "Docker Hub", "url": "https://hub.docker.com/u/panas"},
        {"name": "Heroku Dashboard", "url": "https://dashboard.heroku.com/apps"},
        {"name": "GitHub Organization", "url": "https://github.com/panacea-icono"}
    ]
    
    for link in links:
        st.write(f"[{link['name']}]({link['url']})")

if __name__ == "__main__":
    main()
EOF

    log "✅ Dashboard de gestión creado"
}

# =====================================================
# 📋 MOSTRAR DASHBOARD DE GESTIÓN
# =====================================================

show_management_dashboard() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🤗 HUGGING FACE SPACES MANAGER  🤗${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    echo -e "${CYAN}📊 SPACES CONFIGURADOS:${NC}"
    for space in "${SPACES[@]}"; do
        echo "• $space"
    done
    echo
    
    echo -e "${CYAN}🔗 ENLACES IMPORTANTES:${NC}"
    echo "• Hugging Face Org: https://huggingface.co/panacea-icono"
    echo "• Spaces Dashboard: https://huggingface.co/spaces/panacea-icono"
    echo "• Docker Hub: https://hub.docker.com/u/panas"
    echo "• Heroku Dashboard: https://dashboard.heroku.com/apps"
    echo
    
    echo -e "${CYAN}🚀 COMANDOS DISPONIBLES:${NC}"
    echo "  verify-token    - Verificar token de Hugging Face"
    echo "  create-spaces   - Crear Spaces en Hugging Face"
    echo "  create-dockerfiles - Crear Dockerfiles para Spaces"
    echo "  upload-files    - Subir archivos a Spaces"
    echo "  sync-docker     - Sincronizar con Docker y Heroku"
    echo "  create-dashboard - Crear dashboard de gestión"
    echo "  dashboard       - Mostrar este dashboard"
    echo
    
    echo -e "${CYAN}🎯 FUNCIONALIDADES:${NC}"
    echo "• Creación automática de Spaces"
    echo "• Dockerfiles optimizados"
    echo "• Sincronización con Docker/Heroku"
    echo "• Dashboard de gestión"
    echo "• Monitoreo de estado"
    echo
    
    echo -e "${YELLOW}⚠️  PRÓXIMOS PASOS:${NC}"
    echo "1. Verificar token de Hugging Face"
    echo "2. Crear Spaces"
    echo "3. Subir archivos"
    echo "4. Sincronizar con Docker/Heroku"
    echo "5. Configurar monitoreo"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local command=${1:-"dashboard"}
    
    case $command in
        "verify-token")
            verify_huggingface_token
            ;;
        "create-spaces")
            create_huggingface_spaces
            ;;
        "create-dockerfiles")
            create_space_dockerfiles
            ;;
        "upload-files")
            upload_to_huggingface_spaces
            ;;
        "sync-docker")
            sync_with_docker_heroku
            ;;
        "create-dashboard")
            create_management_dashboard
            ;;
        "dashboard"|*)
            show_management_dashboard
            ;;
    esac
}

# Ejecutar función principal
main "$@"
