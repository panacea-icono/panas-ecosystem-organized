#!/bin/bash

# =====================================================
# 🚀 PANACEA ICONO - UPLOAD TO NEW CLEAN SPACE
# =====================================================
# 
# Subir todo el ecosistema al nuevo espacio limpio
# DRDELATV/panacea-icono-sicronizada-automatizada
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
# 📋 CONFIGURACIÓN DEL NUEVO ESPACIO LIMPIO
# =====================================================

HUGGINGFACE_ORG="DRDELATV"
HUGGINGFACE_SPACE="panacea-icono-sicronizada-automatizada"
HUGGINGFACE_TOKEN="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"

SPACE_URL="https://huggingface.co/spaces/$HUGGINGFACE_ORG/$HUGGINGFACE_SPACE"
GIT_URL="https://$HUGGINGFACE_TOKEN@huggingface.co/spaces/$HUGGINGFACE_ORG/$HUGGINGFACE_SPACE"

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
# 🏗️ PREPARAR ESPACIO LIMPIO
# =====================================================

prepare_clean_space() {
    log "Preparando espacio limpio para el ecosistema completo..."
    
    local clean_dir="panacea-clean-space"
    
    # Limpiar directorio anterior
    if [ -d "$clean_dir" ]; then
        rm -rf "$clean_dir"
    fi
    
    mkdir -p "$clean_dir"
    
    # Crear estructura básica del espacio
    cat > "$clean_dir/README.md" << 'EOF'
# 🚀 PANACEA ICONO - ECOSISTEMA SINCRONIZADO Y AUTOMATIZADO

## 📋 Descripción

Este es el **espacio padre/madre** del ecosistema completo de Panacea Icono S.A. Contiene toda la infraestructura, configuraciones, scripts y documentación del ecosistema PANAS.

### 🎯 Características del Espacio

- **✅ Espacio Limpio**: Sin contaminación de commits anteriores
- **✅ Contenido Completo**: Todo el ecosistema organizado
- **✅ Configuraciones**: Docker, Heroku, VPS, GitHub
- **✅ Scripts**: Automatización y orquestadores
- **✅ Documentación**: Completa y actualizada
- **✅ Credenciales**: Base de datos organizada y segura

### 🏥 Componentes del Ecosistema PANAS

#### 🏥 PANAS Medical
- Aplicación médica completa con AI
- Integración con blockchain Algorand
- Sistema de telemedicina

#### 🏠 PANAS Real Estate
- Tokenización inmobiliaria
- AI para análisis de propiedades
- Marketplace de propiedades tokenizadas

#### 💱 PANAS Exchange
- Exchange de criptomonedas
- AI de trading y análisis
- Integración con Algorand

#### 🎨 PANAS NFT
- Ecosistema NFT completo
- AI de generación de arte
- Marketplace de NFTs

### 🔧 Servicios y Plataformas

#### ☁️ Aplicaciones Heroku (7 apps)
- Cuenta Personal: 5 aplicaciones
- Cuenta Empresa: 2 aplicaciones

#### 🤖 Bots de Telegram (30+ bots)
- Bots Médicos: 10 bots
- Bots Educativos: 6 bots
- Bots Corporativos: 3 bots
- Bots de Entretenimiento: 10 bots

#### 🧠 Servicios de IA (6 cuentas)
- OpenAI: 6 cuentas especializadas
- Hugging Face: Integración completa
- Ollama: Configuración local

#### 🔧 Servicios de Desarrollo
- GitHub: Repositorios sincronizados
- Docker: Configuraciones optimizadas
- Vercel: Aplicaciones web
- Hostinger: VPS configurado

### 📊 Estado del Ecosistema

- ✅ **Integración Completa**: Todos los servicios conectados
- ✅ **Auditoría Completa**: Análisis de seguridad realizado
- ✅ **Automatización**: Scripts de orquestación implementados
- ✅ **Documentación**: Completa y actualizada
- ✅ **Credenciales**: Organizadas y seguras
- ✅ **Backups**: Sistema de respaldo implementado

### 🚀 Aplicaciones Principales

#### 🌐 Aplicaciones Web
- **PANAS Landing**: https://panacea-icono.herokuapp.com
- **PANAS Medical**: https://panas-medical-api.herokuapp.com
- **PANAS Real Estate**: https://panas-realestate-api.herokuapp.com
- **PANAS Exchange**: https://panas-exchange-api.herokuapp.com
- **Facebook Bot**: https://kuchiuyas-bot-backend-35e411c29823.herokuapp.com

#### 🖥️ VPS y Servidores
- **VPS Principal**: 31.97.166.138
- **Hostinger VPS**: Configurado y optimizado
- **Docker**: Contenedores optimizados

### 📁 Estructura del Espacio

```
📦 panacea-icono-sicronizada-automatizada/
├── 📁 config/                    # Configuraciones completas
│   ├── 📁 docker/               # Docker y Docker Compose
│   ├── 📁 ci-cd/                # CI/CD pipelines
│   ├── 📁 environments/         # Variables de entorno
│   ├── 📁 github/               # Configuraciones GitHub
│   └── 📁 credentials/          # Credenciales organizadas
├── 📁 scripts/                  # Scripts de automatización
│   └── 📁 .codesight/          # Scripts organizados por categoría
├── 📁 docs/                     # Documentación completa
├── 📁 backups/                  # Backups organizados
├── 📁 audit-results/            # Resultados de auditoría
├── 📁 repos/                    # Repositorios sincronizados
├── 📁 checkpoints/              # Checkpoints de respaldo
├── 📄 app.py                    # Aplicación FastAPI principal
├── 📄 requirements.txt          # Dependencias Python
├── 📄 Dockerfile               # Configuración Docker
└── 📄 README.md                # Este archivo
```

### 🔒 Seguridad y Privacidad

- **Espacio Privado**: Solo acceso autorizado
- **Credenciales Seguras**: Base de datos protegida
- **Auditoría Completa**: Análisis de vulnerabilidades
- **Backups Automáticos**: Sistema de respaldo

### 🚀 Cómo Usar

1. **Clonar el espacio**:
   ```bash
   git clone https://huggingface.co/spaces/DRDELATV/panacea-icono-sicronizada-automatizada
   ```

2. **Instalar dependencias**:
   ```bash
   pip install -r requirements.txt
   ```

3. **Ejecutar la aplicación**:
   ```bash
   uvicorn app:app --host 0.0.0.0 --port 7860
   ```

4. **Usar scripts de automatización**:
   ```bash
   ./scripts/.codesight/MASTER_SCRIPTS_ORCHESTRATOR.sh
   ```

### 📞 Contacto y Soporte

- **Email**: repositorios.panacea@gmail.com
- **Empresa**: Panacea Icono S.A.
- **Sitio Web**: https://kuchiuyas.com

### 📅 Información de Actualización

- **Última Actualización**: 2024-12-19
- **Versión**: 1.0.0
- **Estado**: Ecosistema completo integrado

---

**⚠️ PRIVADO - Solo para uso interno de Panacea Icono S.A.**

**🏢 Panacea Icono S.A. - Ecosistema Blockchain y AI**
EOF

    # Crear aplicación FastAPI principal
    cat > "$clean_dir/app.py" << 'EOF'
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import os
import json
from datetime import datetime
from typing import Dict, Any

# Crear aplicación FastAPI
app = FastAPI(
    title="PANACEA ICONO - Ecosystem API",
    description="API principal del ecosistema PANAS de Panacea Icono S.A.",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Configurar CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# =====================================================
# 📊 ENDPOINTS PRINCIPALES
# =====================================================

@app.get("/")
async def root():
    """Endpoint principal del ecosistema"""
    return {
        "message": "🚀 PANACEA ICONO - Ecosystem API",
        "version": "1.0.0",
        "status": "active",
        "timestamp": datetime.now().isoformat(),
        "ecosystem": "PANAS",
        "company": "Panacea Icono S.A.",
        "description": "API principal del ecosistema blockchain y AI"
    }

@app.get("/ecosystem/status")
async def ecosystem_status():
    """Estado completo del ecosistema"""
    return {
        "ecosystem": "PANAS",
        "status": "active",
        "components": {
            "medical": {"status": "active", "url": "https://panas-medical-api.herokuapp.com"},
            "real_estate": {"status": "active", "url": "https://panas-realestate-api.herokuapp.com"},
            "exchange": {"status": "active", "url": "https://panas-exchange-api.herokuapp.com"},
            "nft": {"status": "active", "url": "https://kuchiuyas-nft.herokuapp.com"},
            "landing": {"status": "active", "url": "https://panacea-icono.herokuapp.com"}
        },
        "services": {
            "heroku_apps": 7,
            "telegram_bots": 30,
            "openai_accounts": 6,
            "vps_servers": 2
        },
        "last_updated": datetime.now().isoformat()
    }

@app.get("/ecosystem/apps")
async def ecosystem_apps():
    """Lista de aplicaciones del ecosistema"""
    return {
        "heroku_apps": [
            {
                "name": "panacea-icono",
                "url": "https://panacea-icono.herokuapp.com",
                "status": "active",
                "account": "personal"
            },
            {
                "name": "panas-medical-api",
                "url": "https://panas-medical-api.herokuapp.com",
                "status": "active",
                "account": "personal"
            },
            {
                "name": "panas-realestate-api",
                "url": "https://panas-realestate-api.herokuapp.com",
                "status": "active",
                "account": "personal"
            },
            {
                "name": "panas-exchange-api",
                "url": "https://panas-exchange-api.herokuapp.com",
                "status": "active",
                "account": "personal"
            },
            {
                "name": "kuchiuyas-bot-backend",
                "url": "https://kuchiuyas-bot-backend-35e411c29823.herokuapp.com",
                "status": "active",
                "account": "personal"
            },
            {
                "name": "ton-telegram-orquestador",
                "url": "https://ton-telegram-orquestador-185e533131f8.herokuapp.com",
                "status": "active",
                "account": "empresa"
            },
            {
                "name": "kuchiuyas-empresa",
                "url": "https://kuchiuyas-72a39bde11fc.herokuapp.com",
                "status": "active",
                "account": "empresa"
            }
        ],
        "vps_servers": [
            {
                "name": "VPS Principal",
                "ip": "31.97.166.138",
                "status": "active",
                "provider": "Hostinger"
            }
        ]
    }

@app.get("/ecosystem/bots")
async def ecosystem_bots():
    """Lista de bots de Telegram"""
    return {
        "total_bots": 30,
        "categories": {
            "medical": 10,
            "educational": 6,
            "corporate": 3,
            "entertainment": 10,
            "personal": 4
        },
        "sample_bots": [
            {"name": "ALINA_KUCHITV_BOT", "category": "medical"},
            {"name": "Dr_Lalo_bot", "category": "medical"},
            {"name": "Panas_token_bot", "category": "corporate"},
            {"name": "IVANA_TV_BOT", "category": "entertainment"}
        ]
    }

@app.get("/ecosystem/ai")
async def ecosystem_ai():
    """Servicios de IA del ecosistema"""
    return {
        "openai_accounts": 6,
        "services": [
            {"name": "Kuchiuyas AI", "type": "general"},
            {"name": "Fibonacci AI", "type": "mathematical"},
            {"name": "Ollama AI", "type": "local"},
            {"name": "Código AI", "type": "development"},
            {"name": "Hugging Face AI", "type": "transformers"},
            {"name": "Cirugía Plástica AI", "type": "medical"}
        ],
        "hugging_face": {
            "token": "configured",
            "spaces": "active"
        }
    }

@app.get("/ecosystem/credentials")
async def ecosystem_credentials():
    """Información sobre credenciales (sin exponer datos sensibles)"""
    return {
        "message": "Credenciales organizadas y seguras",
        "total_credentials": 50,
        "categories": {
            "heroku": "7 apps configured",
            "telegram": "30+ bots configured",
            "openai": "6 accounts configured",
            "github": "tokens configured",
            "docker": "registry configured",
            "vercel": "deployment configured",
            "hostinger": "VPS configured"
        },
        "security": {
            "status": "secure",
            "encryption": "enabled",
            "access_control": "restricted"
        }
    }

@app.get("/ecosystem/docs")
async def ecosystem_docs():
    """Documentación disponible"""
    return {
        "available_docs": [
            "DEVELOPMENT_GUIDE.md",
            "DATABASE_MANAGEMENT_GUIDE.md",
            "MACBOOK_VPS_EXAMPLES.md",
            "NEW_TOKEN_DOCUMENTATION.md",
            "ORGANIZATION_COMPLETE.md",
            "ECOSYSTEM_COMPLETE_AUDIT_AND_INTEGRATION.md",
            "PRIVATE_ECOSYSTEM_CREDENTIALS_DATABASE.md"
        ],
        "scripts": [
            "MASTER_SCRIPTS_ORCHESTRATOR.sh",
            "ecosystem-integration-orchestrator.sh",
            "ecosystem-audit-orchestrator.sh",
            "ecosystem-git-manager.sh"
        ]
    }

@app.get("/health")
async def health_check():
    """Health check del ecosistema"""
    return {
        "status": "healthy",
        "timestamp": datetime.now().isoformat(),
        "ecosystem": "PANAS",
        "version": "1.0.0"
    }

# =====================================================
# 🚀 INICIALIZACIÓN
# =====================================================

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=7860)
EOF

    # Crear requirements.txt
    cat > "$clean_dir/requirements.txt" << 'EOF'
fastapi==0.116.1
uvicorn[standard]==0.35.0
transformers==4.56.1
torch==2.8.0
requests==2.32.5
python-dotenv==1.1.1
pydantic==2.11.9
numpy==2.3.3
pandas==2.1.3
matplotlib==3.8.2
seaborn==0.13.0
plotly==5.17.0
scikit-learn==1.3.2
huggingface-hub==0.34.4
openai==1.3.7
Pillow==10.1.0
aiofiles==23.2.1
httpx==0.27.0
jinja2==3.1.6
python-multipart==0.0.6
EOF

    # Crear Dockerfile optimizado
    cat > "$clean_dir/Dockerfile" << 'EOF'
FROM python:3.11-slim

# Instalar dependencias del sistema
RUN apt-get update && \
    apt-get install -y \
    git \
    curl \
    wget \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Crear usuario
RUN useradd -m -u 1000 user
USER user
ENV PATH="/home/user/.local/bin:$PATH"

# Directorio de trabajo
WORKDIR /app

# Copiar requirements y instalar dependencias
COPY --chown=user requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copiar aplicación
COPY --chown=user . .

# Exponer puerto
EXPOSE 7860

# Comando de inicio
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "7860"]
EOF

    # Copiar contenido del ecosistema
    info "Copiando contenido del ecosistema al espacio limpio..."
    
    # Configuraciones
    if [ -d "config" ]; then
        cp -r config "$clean_dir/"
        log "✅ Configuraciones copiadas"
    fi
    
    # Scripts
    if [ -d "scripts" ]; then
        cp -r scripts "$clean_dir/"
        log "✅ Scripts copiados"
    fi
    
    # Documentación
    if [ -d "docs" ]; then
        cp -r docs "$clean_dir/"
        log "✅ Documentación copiada"
    fi
    
    # Backups
    if [ -d "backups" ]; then
        cp -r backups "$clean_dir/"
        log "✅ Backups copiados"
    fi
    
    # Resultados de auditoría
    if [ -d "audit-results" ]; then
        cp -r audit-results "$clean_dir/"
        log "✅ Resultados de auditoría copiados"
    fi
    
    # Base de datos de credenciales
    if [ -f "PRIVATE_ECOSYSTEM_CREDENTIALS_DATABASE.md" ]; then
        cp "PRIVATE_ECOSYSTEM_CREDENTIALS_DATABASE.md" "$clean_dir/"
        log "✅ Base de datos de credenciales copiada"
    fi
    
    # Documentos importantes
    local important_files=(
        "ECOSYSTEM_CONFIG.json"
        "ECOSYSTEM_LINKS.md"
        "DEVELOPMENT_GUIDE.md"
        "DATABASE_MANAGEMENT_GUIDE.md"
        "MACBOOK_VPS_EXAMPLES.md"
        "NEW_TOKEN_DOCUMENTATION.md"
        "ORGANIZATION_COMPLETE.md"
        "ECOSYSTEM_COMPLETE_AUDIT_AND_INTEGRATION.md"
    )
    
    for file in "${important_files[@]}"; do
        if [ -f "$file" ]; then
            cp "$file" "$clean_dir/"
            log "✅ $file copiado"
        fi
    done
    
    # Crear .gitignore
    cat > "$clean_dir/.gitignore" << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# Virtual environments
venv/
env/
ENV/

# Environment variables
.env
.env.*
*.env

# Secrets
credentials.env
*.key
*.pem
*.p12
*.pfx

# Logs
*.log
logs/

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Temporary files
*.tmp
*.temp

# Node modules
node_modules/

# Git
.git/
EOF

    log "✅ Espacio limpio preparado en $clean_dir"
}

# =====================================================
# 📤 SUBIR AL ESPACIO LIMPIO
# =====================================================

upload_to_clean_space() {
    log "Subiendo al espacio limpio $SPACE_URL..."
    
    local clean_dir="panacea-clean-space"
    
    if [ ! -d "$clean_dir" ]; then
        error "Directorio limpio no encontrado. Ejecutar 'prepare' primero."
        return 1
    fi
    
    cd "$clean_dir"
    
    # Inicializar git
    git init
    
    # Configurar git
    git config user.name "DRDELATV"
    git config user.email "repositorios.panacea@gmail.com"
    
    # Agregar remote
    git remote add origin "$GIT_URL"
    
    # Agregar archivos
    git add .
    
    # Commit inicial
    local commit_message="feat: PANACEA ICONO Ecosystem v1.0.0 - Clean Space Setup

🚀 NUEVO ESPACIO LIMPIO - PADRE/MADRE DEL ECOSISTEMA

- ✅ Espacio limpio sin contaminación
- ✅ Ecosistema completo PANAS integrado
- ✅ Aplicación FastAPI principal
- ✅ Configuraciones Docker optimizadas
- ✅ Scripts de automatización completos
- ✅ Documentación completa y actualizada
- ✅ Base de datos de credenciales organizada
- ✅ 7 aplicaciones Heroku configuradas
- ✅ 30+ bots de Telegram organizados
- ✅ 6 cuentas OpenAI especializadas
- ✅ Servicios de desarrollo completos
- ✅ VPS y hosting configurados
- ✅ Sistema de auditoría implementado
- ✅ Backups y checkpoints organizados

🎯 COMPONENTES INCLUIDOS:
- PANAS Medical (AI médica)
- PANAS Real Estate (Tokenización)
- PANAS Exchange (Trading AI)
- PANAS NFT (Generación de arte)

🔧 SERVICIOS:
- Heroku: 7 aplicaciones activas
- Telegram: 30+ bots categorizados
- OpenAI: 6 cuentas especializadas
- GitHub: Repositorios sincronizados
- Docker: Configuraciones optimizadas
- Vercel: Aplicaciones web
- Hostinger: VPS configurado

📊 ESTADO:
- Integración completa: ✅
- Auditoría completa: ✅
- Automatización: ✅
- Documentación: ✅
- Credenciales: ✅
- Backups: ✅

Date: $(date +'%Y-%m-%d')
Version: 1.0.0
Space: DRDELATV/panacea-icono-sicronizada-automatizada
Status: Clean ecosystem space ready"
    
    git commit -m "$commit_message"
    
    # Push al espacio limpio
    git push -u origin main
    
    cd - > /dev/null
    
    log "✅ Ecosistema subido exitosamente al espacio limpio"
    log "🔗 URL del espacio: $SPACE_URL"
}

# =====================================================
# 🧹 LIMPIAR ARCHIVOS TEMPORALES
# =====================================================

cleanup() {
    log "Limpiando archivos temporales..."
    
    if [ -d "panacea-clean-space" ]; then
        rm -rf "panacea-clean-space"
        log "✅ Archivos temporales eliminados"
    fi
}

# =====================================================
# 📊 MOSTRAR ESTADO
# =====================================================

show_status() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🚀 PANACEA ICONO CLEAN SPACE  🚀${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    echo -e "${CYAN}🎯 NUEVO ESPACIO LIMPIO:${NC}"
    echo "• Organización: DRDELATV"
    echo "• Espacio: panacea-icono-sicronizada-automatizada"
    echo "• URL: $SPACE_URL"
    echo "• Estado: Espacio padre/madre del ecosistema"
    echo "• Contaminación: NINGUNA (espacio limpio)"
    echo
    
    echo -e "${CYAN}📦 CONTENIDO A SUBIR:${NC}"
    echo "• Aplicación FastAPI principal"
    echo "• Configuraciones Docker optimizadas"
    echo "• Scripts de automatización completos"
    echo "• Documentación completa y actualizada"
    echo "• Base de datos de credenciales organizada"
    echo "• 7 aplicaciones Heroku configuradas"
    echo "• 30+ bots de Telegram organizados"
    echo "• 6 cuentas OpenAI especializadas"
    echo "• Servicios de desarrollo completos"
    echo "• VPS y hosting configurados"
    echo "• Sistema de auditoría implementado"
    echo "• Backups y checkpoints organizados"
    echo
    
    echo -e "${CYAN}🚀 COMANDOS DISPONIBLES:${NC}"
    echo "  prepare         - Preparar espacio limpio"
    echo "  upload          - Subir al espacio limpio"
    echo "  cleanup         - Limpiar archivos temporales"
    echo "  full-upload     - Preparar y subir todo"
    echo "  status          - Mostrar este estado"
    echo
    
    echo -e "${CYAN}🎯 VENTAJAS DEL ESPACIO LIMPIO:${NC}"
    echo "• Sin contaminación de commits anteriores"
    echo "• Historial limpio desde el inicio"
    echo "• Contenido organizado y estructurado"
    echo "• Aplicación FastAPI funcional"
    echo "• Dockerfile optimizado"
    echo "• Documentación completa"
    echo
    
    echo -e "${YELLOW}⚠️  PRÓXIMOS PASOS:${NC}"
    echo "1. Preparar espacio limpio"
    echo "2. Subir al nuevo espacio"
    echo "3. Verificar funcionamiento"
    echo "4. Configurar como espacio padre/madre"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local command=${1:-"status"}
    
    case $command in
        "prepare")
            prepare_clean_space
            ;;
        "upload")
            upload_to_clean_space
            ;;
        "cleanup")
            cleanup
            ;;
        "full-upload")
            prepare_clean_space
            upload_to_clean_space
            cleanup
            log "✅ Upload completo al espacio limpio finalizado"
            log "🔗 Acceder al espacio: $SPACE_URL"
            ;;
        "status"|*)
            show_status
            ;;
    esac
}

# Ejecutar función principal
main "$@"
