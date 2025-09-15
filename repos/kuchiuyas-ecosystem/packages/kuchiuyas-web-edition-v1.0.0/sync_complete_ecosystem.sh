#!/bin/bash

# Script completo para sincronizar ecosistema Kuchiuyas
# Incluye: Hostinger, Hugging Face, Docker, Heroku
set -e

echo "🚀 Iniciando sincronización completa del ecosistema Kuchiuyas..."

# Configuración
HOSTINGER_HOST="u485132360@145.223.89.50"
HOSTINGER_PORT="65002"
HOSTINGER_PATH="~/kuchiuyas-ecosystem"
LOCAL_PATH="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos/kuchiuyas-ecosystem"

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para logging
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

# 1. Sincronización con Hostinger
sync_hostinger() {
    log "Sincronizando con Hostinger..."
    
    # Función para sincronizar un directorio
    sync_repo() {
        local repo_name=$1
        local local_repo_path="$LOCAL_PATH/$repo_name"
        local remote_repo_path="$HOSTINGER_PATH/$repo_name"
        
        log "📁 Sincronizando $repo_name con Hostinger..."
        
        # Crear directorio en Hostinger si no existe
        ssh -p $HOSTINGER_PORT $HOSTINGER_HOST "mkdir -p $remote_repo_path"
        
        # Sincronizar archivos (excluyendo .git)
        rsync -avz --delete \
            --exclude='.git' \
            --exclude='node_modules' \
            --exclude='.env' \
            --exclude='*.log' \
            --exclude='.DS_Store' \
            -e "ssh -p $HOSTINGER_PORT" \
            "$local_repo_path/" \
            "$HOSTINGER_HOST:$remote_repo_path/"
        
        success "$repo_name sincronizado con Hostinger"
    }
    
    # Sincronizar repositorios
    for repo in kuchiuyasM REDES kuchiuyas; do
        if [ -d "$repo" ]; then
            sync_repo "$repo"
        else
            warning "$repo no encontrado localmente"
        fi
    done
    
    # Sincronizar Facebook-telegram-Docker-bot
    if [ -d "../Facebook-telegram-Docker-bot" ]; then
        log "📁 Sincronizando Facebook-telegram-Docker-bot con Hostinger..."
        ssh -p $HOSTINGER_PORT $HOSTINGER_HOST "mkdir -p $HOSTINGER_PATH/Facebook-telegram-Docker-bot"
        
        rsync -avz --delete \
            --exclude='.git' \
            --exclude='node_modules' \
            --exclude='.env' \
            --exclude='*.log' \
            --exclude='.DS_Store' \
            -e "ssh -p $HOSTINGER_PORT" \
            "../Facebook-telegram-Docker-bot/" \
            "$HOSTINGER_HOST:$HOSTINGER_PATH/Facebook-telegram-Docker-bot/"
        
        success "Facebook-telegram-Docker-bot sincronizado con Hostinger"
    fi
}

# 2. Configuración de Hugging Face
setup_huggingface() {
    log "Configurando Hugging Face..."
    
    # Crear archivo de configuración para Hugging Face
    cat > huggingface_config.json << EOF
{
    "api_key": "hf_your_api_key_here",
    "username": "panacea-icono",
    "spaces": [
        {
            "name": "kuchiuyas-ai",
            "description": "AI models for Kuchiuyas ecosystem",
            "sdk": "docker",
            "hardware": "cpu-basic"
        },
        {
            "name": "kuchiuyas-text",
            "description": "Text processing for Kuchiuyas",
            "sdk": "docker",
            "hardware": "cpu-basic"
        },
        {
            "name": "kuchiuyas-image",
            "description": "Image generation for Kuchiuyas",
            "sdk": "docker",
            "hardware": "cpu-basic"
        }
    ]
}
EOF
    
    # Crear Dockerfile para Hugging Face Spaces
    cat > Dockerfile.huggingface << 'EOF'
FROM python:3.9-slim

WORKDIR /code

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Instalar dependencias de Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiar código
COPY . .

# Exponer puerto
EXPOSE 7860

# Comando por defecto
CMD ["python", "app.py"]
EOF
    
    # Crear requirements.txt para Hugging Face
    cat > requirements_huggingface.txt << 'EOF'
gradio==3.50.2
transformers==4.35.0
torch==2.1.0
torchvision==0.16.0
pillow==10.0.0
numpy==1.24.3
requests==2.31.0
flask==2.3.3
python-dotenv==1.0.0
EOF
    
    success "Configuración de Hugging Face creada"
}

# 3. Configuración de Docker
setup_docker() {
    log "Configurando Docker..."
    
    # Crear docker-compose.yml para el ecosistema completo
    cat > docker-compose.ecosystem.yml << 'EOF'
version: '3.8'

services:
  kuchiuyas-web:
    build: ./kuchiuyasM/projects/kuchiuyas-frontend
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
    volumes:
      - ./kuchiuyasM/projects/kuchiuyas-frontend:/app
      - /app/node_modules

  kuchiuyas-api:
    build: ./kuchiuyasM/projects/kuchiuyas-contracts
    ports:
      - "8000:8000"
    environment:
      - NODE_ENV=production
    volumes:
      - ./kuchiuyasM/projects/kuchiuyas-contracts:/app
      - /app/node_modules

  facebook-bot:
    build: ../Facebook-telegram-Docker-bot
    ports:
      - "8080:8080"
    environment:
      - FLASK_ENV=production
    volumes:
      - ../Facebook-telegram-Docker-bot:/app

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - ./ssl:/etc/nginx/ssl
    depends_on:
      - kuchiuyas-web
      - kuchiuyas-api
      - facebook-bot

volumes:
  redis_data:
EOF
    
    # Crear nginx.conf
    cat > nginx.conf << 'EOF'
events {
    worker_connections 1024;
}

http {
    upstream kuchiuyas_web {
        server kuchiuyas-web:3000;
    }
    
    upstream kuchiuyas_api {
        server kuchiuyas-api:8000;
    }
    
    upstream facebook_bot {
        server facebook-bot:8080;
    }
    
    server {
        listen 80;
        server_name kuchiuyas.com www.kuchiuyas.com;
        
        location / {
            proxy_pass http://kuchiuyas_web;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }
        
        location /api/ {
            proxy_pass http://kuchiuyas_api;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }
        
        location /webhook/ {
            proxy_pass http://facebook_bot;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }
    }
}
EOF
    
    success "Configuración de Docker creada"
}

# 4. Configuración de Heroku
setup_heroku() {
    log "Configurando Heroku..."
    
    # Crear Procfile para Heroku
    cat > Procfile << 'EOF'
web: gunicorn app:app --bind 0.0.0.0:$PORT
worker: python worker.py
EOF
    
    # Crear app.json para Heroku
    cat > app.json << 'EOF'
{
  "name": "Kuchiuyas Ecosystem",
  "description": "Complete ecosystem for Kuchiuyas project",
  "repository": "https://github.com/panacea-icono/kuchiuyasM",
  "logo": "https://kuchiuyas.com/logo.png",
  "keywords": ["kuchiuyas", "ai", "blockchain", "ecosystem"],
  "stack": "heroku-22",
  "buildpacks": [
    {
      "url": "heroku/python"
    },
    {
      "url": "heroku/nodejs"
    }
  ],
  "formation": {
    "web": {
      "quantity": 1,
      "size": "basic"
    },
    "worker": {
      "quantity": 1,
      "size": "basic"
    }
  },
  "env": {
    "FLASK_ENV": {
      "description": "Flask environment",
      "value": "production"
    },
    "NODE_ENV": {
      "description": "Node environment",
      "value": "production"
    }
  }
}
EOF
    
    success "Configuración de Heroku creada"
}

# 5. Script de despliegue
create_deploy_script() {
    log "Creando script de despliegue..."
    
    cat > deploy_all.sh << 'EOF'
#!/bin/bash

echo "🚀 Desplegando ecosistema completo..."

# 1. Docker
echo "📦 Construyendo contenedores Docker..."
docker-compose -f docker-compose.ecosystem.yml build

echo "🐳 Iniciando contenedores Docker..."
docker-compose -f docker-compose.ecosystem.yml up -d

# 2. Heroku
echo "☁️  Desplegando en Heroku..."
if command -v heroku &> /dev/null; then
    heroku login
    heroku create kuchiuyas-ecosystem
    git add .
    git commit -m "Deploy to Heroku"
    git push heroku main
else
    echo "⚠️  Heroku CLI no instalado"
fi

# 3. Hugging Face
echo "🤗 Desplegando en Hugging Face..."
if command -v huggingface-cli &> /dev/null; then
    huggingface-cli login
    huggingface-cli repo create kuchiuyas-ai --type space
    huggingface-cli upload kuchiuyas-ai ./huggingface_config.json
else
    echo "⚠️  Hugging Face CLI no instalado"
fi

echo "✅ Despliegue completado!"
EOF
    
    chmod +x deploy_all.sh
    success "Script de despliegue creado"
}

# 6. Función principal
main() {
    log "Iniciando configuración del ecosistema completo..."
    
    # Crear directorios necesarios
    mkdir -p {huggingface,docker,heroku,scripts}
    
    # Ejecutar configuraciones
    setup_huggingface
    setup_docker
    setup_heroku
    create_deploy_script
    
    # Sincronizar con Hostinger
    sync_hostinger
    
    # Verificar sincronización
    log "Verificando sincronización en Hostinger..."
    ssh -p $HOSTINGER_PORT $HOSTINGER_HOST "ls -la $HOSTINGER_PATH/"
    
    success "🎉 Ecosistema completo configurado y sincronizado!"
    
    echo ""
    echo "📋 Próximos pasos:"
    echo "1. Configurar variables de entorno en .env"
    echo "2. Ejecutar: ./deploy_all.sh"
    echo "3. Verificar despliegues en:"
    echo "   - Hostinger: https://kuchiuyas.com"
    echo "   - Heroku: https://kuchiuyas-ecosystem.herokuapp.com"
    echo "   - Hugging Face: https://huggingface.co/spaces/panacea-icono/kuchiuyas-ai"
    echo ""
}

# Ejecutar función principal
main "$@"
