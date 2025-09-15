#!/bin/bash

# =====================================================
# 🤖 N8N AUTOMATION SETUP
# =====================================================
# 
# Script para configurar n8n para automatización
# del ecosistema PANAS en VPS srv867213.hstgr.cloud
# 
# ⚠️  IMPORTANTE: Ejecutar como root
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
}

info() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')] INFO: $1${NC}"
}

# =====================================================
# 📋 VARIABLES DE CONFIGURACIÓN
# =====================================================

VPS_HOSTNAME="srv867213.hstgr.cloud"
VPS_IP="145.223.89.50"
VPS_USER="panas"

# Directorios
N8N_ROOT="/opt/panas/n8n"
N8N_DATA="$N8N_ROOT/data"
N8N_CONFIG="$N8N_ROOT/config"
N8N_WORKFLOWS="$N8N_ROOT/workflows"
N8N_CREDENTIALS="$N8N_ROOT/credentials"
N8N_LOGS="$N8N_ROOT/logs"

# Configuración n8n
N8N_PORT=5678
N8N_HOST="srv867213.hstgr.cloud"
N8N_PROTOCOL="https"
N8N_ADMIN_USER="admin"
N8N_ADMIN_PASSWORD="panas_admin_2024"
N8N_ENCRYPTION_KEY="panas_n8n_encryption_2024"

# =====================================================
# 🔍 VERIFICACIONES INICIALES
# =====================================================

check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "Este script debe ejecutarse como root"
        exit 1
    fi
    log "Verificación de root: OK"
}

check_nodejs() {
    if ! command -v node &> /dev/null; then
        error "Node.js no está instalado"
        exit 1
    fi
    
    local node_version=$(node --version)
    log "Node.js versión: $node_version"
}

check_npm() {
    if ! command -v npm &> /dev/null; then
        error "npm no está instalado"
        exit 1
    fi
    
    local npm_version=$(npm --version)
    log "npm versión: $npm_version"
}

# =====================================================
# 📁 CREACIÓN DE ESTRUCTURA N8N
# =====================================================

create_n8n_structure() {
    log "Creando estructura de directorios n8n..."
    
    # Crear directorios principales
    mkdir -p $N8N_ROOT
    mkdir -p $N8N_DATA
    mkdir -p $N8N_CONFIG
    mkdir -p $N8N_WORKFLOWS
    mkdir -p $N8N_CREDENTIALS
    mkdir -p $N8N_LOGS
    
    # Crear subdirectorios
    mkdir -p $N8N_WORKFLOWS/{panas-landing,panas-orchestrator,medical-app,real-estate,exchange,monitoring,security,backup}
    mkdir -p $N8N_CREDENTIALS/{api-keys,database-connections,webhook-secrets}
    mkdir -p $N8N_CONFIG/{database,ssl,webhooks}
    
    # Configurar permisos
    chown -R $VPS_USER:$VPS_USER $N8N_ROOT
    chmod -R 755 $N8N_ROOT
    
    log "Estructura n8n creada"
}

# =====================================================
# 🐳 INSTALACIÓN DE N8N
# =====================================================

install_n8n() {
    log "Instalando n8n..."
    
    # Instalar n8n globalmente
    npm install -g n8n
    
    # Verificar instalación
    local n8n_version=$(n8n --version)
    log "n8n versión: $n8n_version"
    
    # Crear usuario para n8n
    if ! id "n8n" &>/dev/null; then
        useradd -r -s /bin/false -d $N8N_ROOT n8n
        chown -R n8n:n8n $N8N_ROOT
    fi
    
    log "n8n instalado correctamente"
}

# =====================================================
# ⚙️ CONFIGURACIÓN DE N8N
# =====================================================

configure_n8n() {
    log "Configurando n8n..."
    
    # Crear archivo de configuración
    cat > $N8N_CONFIG/n8n.conf << 'EOF'
# PANAS Ecosystem n8n Configuration

# Configuración básica
N8N_HOST=srv867213.hstgr.cloud
N8N_PORT=5678
N8N_PROTOCOL=https

# Configuración de base de datos
DB_TYPE=postgresql
DB_POSTGRESDB_HOST=localhost
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=panas_ecosystem
DB_POSTGRESDB_USER=panas_user
DB_POSTGRESDB_PASSWORD=panas_secure_password_2024

# Configuración de seguridad
N8N_ENCRYPTION_KEY=panas_n8n_encryption_2024
N8N_USER_MANAGEMENT_DISABLED=false
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=panas_admin_2024

# Configuración de webhooks
WEBHOOK_URL=https://srv867213.hstgr.cloud:5678/webhook
N8N_WEBHOOK_URL=https://srv867213.hstgr.cloud:5678/webhook

# Configuración de logs
N8N_LOG_LEVEL=info
N8N_LOG_OUTPUT=file
N8N_LOG_FILE=/opt/panas/n8n/logs/n8n.log

# Configuración de archivos
N8N_DEFAULT_BINARY_DATA_MODE=filesystem
N8N_BINARY_DATA_TTL=24

# Configuración de tiempo de ejecución
N8N_EXECUTION_TIMEOUT=3600
N8N_MAX_EXECUTION_TIMEOUT=7200

# Configuración de memoria
N8N_METRICS=true
N8N_PAYLOAD_SIZE_MAX=16

# Configuración de seguridad adicional
N8N_DISABLE_UI=false
N8N_DISABLE_PRODUCTION_MAIN_PROCESS=false
N8N_SKIP_WEBHOOK_DEREGISTRATION_SHUTDOWN=false

# Configuración de CORS
N8N_CORS_ORIGIN=*
N8N_CORS_CREDENTIALS=true

# Configuración de rate limiting
N8N_RATE_LIMIT_STORAGE_MEMORY_MAX_COUNT=10000
N8N_RATE_LIMIT_STORAGE_MEMORY_TTL=300000
EOF

    # Crear archivo de variables de entorno
    cat > $N8N_CONFIG/.env << 'EOF'
# PANAS Ecosystem n8n Environment Variables

# Configuración básica
N8N_HOST=srv867213.hstgr.cloud
N8N_PORT=5678
N8N_PROTOCOL=https

# Base de datos
DB_TYPE=postgresql
DB_POSTGRESDB_HOST=localhost
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=panas_ecosystem
DB_POSTGRESDB_USER=panas_user
DB_POSTGRESDB_PASSWORD=panas_secure_password_2024

# Seguridad
N8N_ENCRYPTION_KEY=panas_n8n_encryption_2024
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=panas_admin_2024

# Webhooks
WEBHOOK_URL=https://srv867213.hstgr.cloud:5678/webhook
N8N_WEBHOOK_URL=https://srv867213.hstgr.cloud:5678/webhook

# Logs
N8N_LOG_LEVEL=info
N8N_LOG_OUTPUT=file
N8N_LOG_FILE=/opt/panas/n8n/logs/n8n.log

# Configuración adicional
N8N_DEFAULT_BINARY_DATA_MODE=filesystem
N8N_BINARY_DATA_TTL=24
N8N_EXECUTION_TIMEOUT=3600
N8N_MAX_EXECUTION_TIMEOUT=7200
N8N_METRICS=true
N8N_PAYLOAD_SIZE_MAX=16
EOF

    # Configurar permisos
    chown -R $VPS_USER:$VPS_USER $N8N_CONFIG
    chmod 600 $N8N_CONFIG/.env
    
    log "n8n configurado correctamente"
}

# =====================================================
# 🔧 CONFIGURACIÓN DE PM2
# =====================================================

setup_pm2() {
    log "Configurando PM2 para n8n..."
    
    # Instalar PM2 si no está instalado
    if ! command -v pm2 &> /dev/null; then
        npm install -g pm2
    fi
    
    # Crear archivo de configuración PM2
    cat > $N8N_CONFIG/ecosystem.config.js << 'EOF'
module.exports = {
  apps: [
    {
      name: 'panas-n8n',
      script: 'n8n',
      args: 'start',
      cwd: '/opt/panas/n8n',
      instances: 1,
      autorestart: true,
      watch: false,
      max_memory_restart: '1G',
      env: {
        NODE_ENV: 'production',
        N8N_HOST: 'srv867213.hstgr.cloud',
        N8N_PORT: '5678',
        N8N_PROTOCOL: 'https',
        WEBHOOK_URL: 'https://srv867213.hstgr.cloud:5678/webhook',
        N8N_ENCRYPTION_KEY: 'panas_n8n_encryption_2024',
        DB_TYPE: 'postgresql',
        DB_POSTGRESDB_HOST: 'localhost',
        DB_POSTGRESDB_PORT: '5432',
        DB_POSTGRESDB_DATABASE: 'panas_ecosystem',
        DB_POSTGRESDB_USER: 'panas_user',
        DB_POSTGRESDB_PASSWORD: 'panas_secure_password_2024',
        N8N_USER_MANAGEMENT_DISABLED: 'false',
        N8N_BASIC_AUTH_ACTIVE: 'true',
        N8N_BASIC_AUTH_USER: 'admin',
        N8N_BASIC_AUTH_PASSWORD: 'panas_admin_2024',
        N8N_LOG_LEVEL: 'info',
        N8N_LOG_OUTPUT: 'file',
        N8N_LOG_FILE: '/opt/panas/n8n/logs/n8n.log',
        N8N_DEFAULT_BINARY_DATA_MODE: 'filesystem',
        N8N_BINARY_DATA_TTL: '24',
        N8N_EXECUTION_TIMEOUT: '3600',
        N8N_MAX_EXECUTION_TIMEOUT: '7200',
        N8N_METRICS: 'true',
        N8N_PAYLOAD_SIZE_MAX: '16'
      },
      error_file: '/opt/panas/n8n/logs/error.log',
      out_file: '/opt/panas/n8n/logs/out.log',
      log_file: '/opt/panas/n8n/logs/combined.log',
      time: true
    }
  ]
};
EOF

    # Configurar PM2 para iniciar automáticamente
    pm2 start $N8N_CONFIG/ecosystem.config.js
    pm2 save
    pm2 startup systemd -u $VPS_USER --hp /home/$VPS_USER
    
    log "PM2 configurado correctamente"
}

# =====================================================
# 🔐 CONFIGURACIÓN DE CREDENCIALES
# =====================================================

setup_credentials() {
    log "Configurando credenciales n8n..."
    
    # Crear archivo de credenciales API
    cat > $N8N_CREDENTIALS/api-keys/panas-apis.json << 'EOF'
{
  "heroku": {
    "auth_token_1": "HRKU-AAvAF8M6OfQpjKu8gXo9zNbyJshwMnQqWyHRiEH5lFvA_____w1_x6ZBtgMM",
    "auth_token_2": "HRKU-AAHgneeCQ5lFC4i6DQjv2kbyJshwMnQqWyHRiEH5lFvA_____wJJSKSYr-wT"
  },
  "openai": {
    "kuchiuyas_key": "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",
    "fibonacci_key": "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",
    "ollama_key": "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"
  },
  "telegram": {
    "alina_token": "7736162376:AAFY-oLaHuOd3VEUlPa1fJjAnCLeow1APto",
    "anastasia_token": "8113198067:AAEevfvj5k_aAzr-4fbgjxpGbpzq_PCT-Uk",
    "dr_lalo_token": "8144751411:AAGGRYXb9As8Kd1tJEMaVQ5qWjWfJm1WdIo",
    "panas_token_bot": "7828486767:AAHQQ98T2orrJfDOJEyZ1_8HSvSuJ08bJzA"
  },
  "github": {
    "pat_1": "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",
    "pat_2": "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"
  },
  "vercel": {
    "api_key_1": "zQH5Z6UcVPqS3n0taELmTeXs",
    "api_key_2": "eIhe5OXfe9gq7SeUPHAD0Xpw"
  },
  "docker": {
    "token": "dckr_pat_qYiyIIO3B8ciqJVg79Ee42OTqb0"
  },
  "huggingface": {
    "token": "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"
  }
}
EOF

    # Crear archivo de conexiones de base de datos
    cat > $N8N_CREDENTIALS/database-connections/panas-databases.json << 'EOF'
{
  "postgresql": {
    "host": "localhost",
    "port": 5432,
    "database": "panas_ecosystem",
    "user": "panas_user",
    "password": "panas_secure_password_2024",
    "ssl": false
  },
  "redis": {
    "host": "localhost",
    "port": 6379,
    "password": "panas_redis_password_2024",
    "db": 0
  },
  "mongodb": {
    "host": "localhost",
    "port": 27017,
    "database": "panas_ecosystem",
    "user": "panas_admin",
    "password": "panas_mongo_password_2024"
  }
}
EOF

    # Crear archivo de secretos de webhook
    cat > $N8N_CREDENTIALS/webhook-secrets/panas-webhooks.json << 'EOF'
{
  "panas-landing": "panas_landing_webhook_secret_2024",
  "panas-orchestrator": "panas_orchestrator_webhook_secret_2024",
  "medical-app": "medical_app_webhook_secret_2024",
  "real-estate": "real_estate_webhook_secret_2024",
  "exchange": "exchange_webhook_secret_2024",
  "backup-automation": "backup_automation_webhook_secret_2024",
  "monitoring": "monitoring_webhook_secret_2024",
  "security": "security_webhook_secret_2024"
}
EOF

    # Configurar permisos
    chown -R $VPS_USER:$VPS_USER $N8N_CREDENTIALS
    chmod 600 $N8N_CREDENTIALS/api-keys/*.json
    chmod 600 $N8N_CREDENTIALS/database-connections/*.json
    chmod 600 $N8N_CREDENTIALS/webhook-secrets/*.json
    
    log "Credenciales n8n configuradas"
}

# =====================================================
# 🔄 CREACIÓN DE WORKFLOWS
# =====================================================

create_workflows() {
    log "Creando workflows de automatización..."
    
    # Workflow para monitoreo del sistema
    cat > $N8N_WORKFLOWS/monitoring/system-monitor.json << 'EOF'
{
  "name": "PANAS System Monitor",
  "nodes": [
    {
      "parameters": {
        "rule": {
          "interval": [
            {
              "field": "minutes",
              "value": 5
            }
          ]
        }
      },
      "id": "trigger",
      "name": "Every 5 Minutes",
      "type": "n8n-nodes-base.scheduleTrigger",
      "typeVersion": 1.1,
      "position": [240, 300]
    },
    {
      "parameters": {
        "command": "df -h /opt | tail -1 | awk '{print $5}' | cut -d'%' -f1"
      },
      "id": "disk-usage",
      "name": "Check Disk Usage",
      "type": "n8n-nodes-base.executeCommand",
      "typeVersion": 1,
      "position": [460, 300]
    },
    {
      "parameters": {
        "conditions": {
          "number": [
            {
              "value1": "={{ $json.output }}",
              "operation": "larger",
              "value2": 80
            }
          ]
        }
      },
      "id": "disk-check",
      "name": "Disk Usage > 80%?",
      "type": "n8n-nodes-base.if",
      "typeVersion": 1,
      "position": [680, 300]
    },
    {
      "parameters": {
        "chatId": "104233824699580798071",
        "text": "⚠️ PANAS System Alert: Disk usage is {{ $json.output }}%"
      },
      "id": "telegram-alert",
      "name": "Send Telegram Alert",
      "type": "n8n-nodes-base.telegram",
      "typeVersion": 1.1,
      "position": [900, 200]
    }
  ],
  "connections": {
    "Every 5 Minutes": {
      "main": [
        [
          {
            "node": "Check Disk Usage",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Check Disk Usage": {
      "main": [
        [
          {
            "node": "Disk Usage > 80%?",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Disk Usage > 80%?": {
      "main": [
        [
          {
            "node": "Send Telegram Alert",
            "type": "main",
            "index": 0
          }
        ]
      ]
    }
  },
  "active": true,
  "settings": {},
  "versionId": "1"
}
EOF

    # Workflow para backup automático
    cat > $N8N_WORKFLOWS/backup/backup-automation.json << 'EOF'
{
  "name": "PANAS Backup Automation",
  "nodes": [
    {
      "parameters": {
        "rule": {
          "interval": [
            {
              "field": "hours",
              "value": 24
            }
          ]
        }
      },
      "id": "trigger",
      "name": "Daily Backup Trigger",
      "type": "n8n-nodes-base.scheduleTrigger",
      "typeVersion": 1.1,
      "position": [240, 300]
    },
    {
      "parameters": {
        "command": "/opt/panas/backups/scripts/backup-automation.sh daily"
      },
      "id": "backup-command",
      "name": "Execute Backup",
      "type": "n8n-nodes-base.executeCommand",
      "typeVersion": 1,
      "position": [460, 300]
    },
    {
      "parameters": {
        "conditions": {
          "number": [
            {
              "value1": "={{ $json.exitCode }}",
              "operation": "equal",
              "value2": 0
            }
          ]
        }
      },
      "id": "backup-check",
      "name": "Backup Success?",
      "type": "n8n-nodes-base.if",
      "typeVersion": 1,
      "position": [680, 300]
    },
    {
      "parameters": {
        "chatId": "104233824699580798071",
        "text": "✅ PANAS Daily Backup Completed Successfully"
      },
      "id": "success-notification",
      "name": "Success Notification",
      "type": "n8n-nodes-base.telegram",
      "typeVersion": 1.1,
      "position": [900, 200]
    },
    {
      "parameters": {
        "chatId": "104233824699580798071",
        "text": "❌ PANAS Daily Backup Failed - Check logs immediately"
      },
      "id": "error-notification",
      "name": "Error Notification",
      "type": "n8n-nodes-base.telegram",
      "typeVersion": 1.1,
      "position": [900, 400]
    }
  ],
  "connections": {
    "Daily Backup Trigger": {
      "main": [
        [
          {
            "node": "Execute Backup",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Execute Backup": {
      "main": [
        [
          {
            "node": "Backup Success?",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Backup Success?": {
      "main": [
        [
          {
            "node": "Success Notification",
            "type": "main",
            "index": 0
          }
        ],
        [
          {
            "node": "Error Notification",
            "type": "main",
            "index": 0
          }
        ]
      ]
    }
  },
  "active": true,
  "settings": {},
  "versionId": "1"
}
EOF

    # Workflow para monitoreo de servicios
    cat > $N8N_WORKFLOWS/monitoring/service-monitor.json << 'EOF'
{
  "name": "PANAS Service Monitor",
  "nodes": [
    {
      "parameters": {
        "rule": {
          "interval": [
            {
              "field": "minutes",
              "value": 10
            }
          ]
        }
      },
      "id": "trigger",
      "name": "Every 10 Minutes",
      "type": "n8n-nodes-base.scheduleTrigger",
      "typeVersion": 1.1,
      "position": [240, 300]
    },
    {
      "parameters": {
        "command": "systemctl is-active --quiet nginx postgresql redis-server docker && echo 'OK' || echo 'FAILED'"
      },
      "id": "service-check",
      "name": "Check Services",
      "type": "n8n-nodes-base.executeCommand",
      "typeVersion": 1,
      "position": [460, 300]
    },
    {
      "parameters": {
        "conditions": {
          "string": [
            {
              "value1": "={{ $json.output }}",
              "operation": "notEqual",
              "value2": "OK"
            }
          ]
        }
      },
      "id": "service-status",
      "name": "Services OK?",
      "type": "n8n-nodes-base.if",
      "typeVersion": 1,
      "position": [680, 300]
    },
    {
      "parameters": {
        "chatId": "104233824699580798071",
        "text": "⚠️ PANAS Service Alert: One or more services are down. Status: {{ $json.output }}"
      },
      "id": "service-alert",
      "name": "Service Alert",
      "type": "n8n-nodes-base.telegram",
      "typeVersion": 1.1,
      "position": [900, 400]
    }
  ],
  "connections": {
    "Every 10 Minutes": {
      "main": [
        [
          {
            "node": "Check Services",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Check Services": {
      "main": [
        [
          {
            "node": "Services OK?",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Services OK?": {
      "main": [
        [
          {
            "node": "Service Alert",
            "type": "main",
            "index": 0
          }
        ]
      ]
    }
  },
  "active": true,
  "settings": {},
  "versionId": "1"
}
EOF

    # Workflow para deployment automático
    cat > $N8N_WORKFLOWS/panas-orchestrator/deployment-automation.json << 'EOF'
{
  "name": "PANAS Deployment Automation",
  "nodes": [
    {
      "parameters": {
        "httpMethod": "POST",
        "path": "deploy",
        "options": {}
      },
      "id": "webhook",
      "name": "Deployment Webhook",
      "type": "n8n-nodes-base.webhook",
      "typeVersion": 1.1,
      "position": [240, 300],
      "webhookId": "deploy-webhook"
    },
    {
      "parameters": {
        "conditions": {
          "string": [
            {
              "value1": "={{ $json.body.service }}",
              "operation": "equal",
              "value2": "panas-landing"
            }
          ]
        }
      },
      "id": "service-check",
      "name": "Service = panas-landing?",
      "type": "n8n-nodes-base.if",
      "typeVersion": 1,
      "position": [460, 300]
    },
    {
      "parameters": {
        "command": "cd /opt/panas/apps/panas-landing && git pull origin main && docker compose up -d --build"
      },
      "id": "deploy-landing",
      "name": "Deploy Landing",
      "type": "n8n-nodes-base.executeCommand",
      "typeVersion": 1,
      "position": [680, 200]
    },
    {
      "parameters": {
        "command": "cd /opt/panas/apps/panas-orchestrator && git pull origin main && docker compose up -d --build"
      },
      "id": "deploy-orchestrator",
      "name": "Deploy Orchestrator",
      "type": "n8n-nodes-base.executeCommand",
      "typeVersion": 1,
      "position": [680, 400]
    },
    {
      "parameters": {
        "chatId": "104233824699580798071",
        "text": "🚀 PANAS Deployment: {{ $json.body.service }} deployed successfully"
      },
      "id": "deployment-notification",
      "name": "Deployment Notification",
      "type": "n8n-nodes-base.telegram",
      "typeVersion": 1.1,
      "position": [900, 300]
    }
  ],
  "connections": {
    "Deployment Webhook": {
      "main": [
        [
          {
            "node": "Service = panas-landing?",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Service = panas-landing?": {
      "main": [
        [
          {
            "node": "Deploy Landing",
            "type": "main",
            "index": 0
          }
        ],
        [
          {
            "node": "Deploy Orchestrator",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Deploy Landing": {
      "main": [
        [
          {
            "node": "Deployment Notification",
            "type": "main",
            "index": 0
          }
        ]
      ]
    },
    "Deploy Orchestrator": {
      "main": [
        [
          {
            "node": "Deployment Notification",
            "type": "main",
            "index": 0
          }
        ]
      ]
    }
  },
  "active": true,
  "settings": {},
  "versionId": "1"
}
EOF

    # Configurar permisos
    chown -R $VPS_USER:$VPS_USER $N8N_WORKFLOWS
    
    log "Workflows de automatización creados"
}

# =====================================================
# 🔧 CONFIGURACIÓN DE NGINX
# =====================================================

configure_nginx() {
    log "Configurando Nginx para n8n..."
    
    # Crear configuración de Nginx para n8n
    cat > /etc/nginx/sites-available/n8n << 'EOF'
server {
    listen 80;
    server_name srv867213.hstgr.cloud;
    
    # Redirect HTTP to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name srv867213.hstgr.cloud;
    
    # SSL Configuration
    ssl_certificate /etc/letsencrypt/live/srv867213.hstgr.cloud/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/srv867213.hstgr.cloud/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-RSA-AES256-GCM-SHA512:DHE-RSA-AES256-GCM-SHA512:ECDHE-RSA-AES256-GCM-SHA384:DHE-RSA-AES256-GCM-SHA384;
    ssl_prefer_server_ciphers off;
    
    # Security Headers
    add_header X-Frame-Options DENY;
    add_header X-Content-Type-Options nosniff;
    add_header X-XSS-Protection "1; mode=block";
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    
    # Proxy to n8n
    location / {
        proxy_pass http://localhost:5678;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }
    
    # Webhook endpoints
    location /webhook/ {
        proxy_pass http://localhost:5678/webhook/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # Health check endpoint
    location /healthz {
        proxy_pass http://localhost:5678/healthz;
        access_log off;
    }
}
EOF
    
    # Habilitar sitio
    ln -sf /etc/nginx/sites-available/n8n /etc/nginx/sites-enabled/
    
    # Verificar configuración
    nginx -t
    
    # Reiniciar Nginx
    systemctl reload nginx
    
    log "Nginx configurado para n8n"
}

# =====================================================
# 📊 CONFIGURACIÓN DE MONITOREO
# =====================================================

setup_monitoring() {
    log "Configurando monitoreo para n8n..."
    
    # Crear script de monitoreo
    cat > $N8N_ROOT/monitor-n8n.sh << 'EOF'
#!/bin/bash

# PANAS n8n Monitoring Script
LOG_FILE="/opt/panas/n8n/logs/monitor.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Check if n8n is running
if ! pm2 list | grep -q "panas-n8n.*online"; then
    echo "$DATE - ERROR: n8n is not running" >> $LOG_FILE
    pm2 restart panas-n8n
    echo "$DATE - INFO: n8n restarted" >> $LOG_FILE
else
    echo "$DATE - INFO: n8n is running" >> $LOG_FILE
fi

# Check n8n health endpoint
if curl -f http://localhost:5678/healthz > /dev/null 2>&1; then
    echo "$DATE - INFO: n8n health check passed" >> $LOG_FILE
else
    echo "$DATE - ERROR: n8n health check failed" >> $LOG_FILE
fi

# Check database connection
if pg_isready -h localhost -p 5432 -U panas_user -d panas_ecosystem > /dev/null 2>&1; then
    echo "$DATE - INFO: Database connection OK" >> $LOG_FILE
else
    echo "$DATE - ERROR: Database connection failed" >> $LOG_FILE
fi

# Check disk space
DISK_USAGE=$(df /opt | tail -1 | awk '{print $5}' | cut -d'%' -f1)
if [ $DISK_USAGE -gt 80 ]; then
    echo "$DATE - WARNING: Disk usage is $DISK_USAGE%" >> $LOG_FILE
fi
EOF
    
    chmod +x $N8N_ROOT/monitor-n8n.sh
    
    # Agregar a cron
    echo "*/5 * * * * root $N8N_ROOT/monitor-n8n.sh" >> /etc/cron.d/panas-n8n-monitor
    
    log "Monitoreo de n8n configurado"
}

# =====================================================
# 📊 RESUMEN DE CONFIGURACIÓN
# =====================================================

show_n8n_summary() {
    echo
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}  🤖 N8N AUTOMATION SETUP COMPLETE  🤖${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo
    echo -e "${CYAN}🤖 N8N CONFIGURATION:${NC}"
    echo -e "   URL: https://srv867213.hstgr.cloud:5678"
    echo -e "   Admin User: $N8N_ADMIN_USER"
    echo -e "   Admin Password: $N8N_ADMIN_PASSWORD"
    echo -e "   Webhook URL: https://srv867213.hstgr.cloud:5678/webhook"
    echo
    echo -e "${CYAN}📁 N8N DIRECTORIES:${NC}"
    echo -e "   Root: $N8N_ROOT"
    echo -e "   Data: $N8N_DATA"
    echo -e "   Config: $N8N_CONFIG"
    echo -e "   Workflows: $N8N_WORKFLOWS"
    echo -e "   Credentials: $N8N_CREDENTIALS"
    echo -e "   Logs: $N8N_LOGS"
    echo
    echo -e "${CYAN}🔄 WORKFLOWS CREATED:${NC}"
    echo -e "   📊 System Monitor (every 5 minutes)"
    echo -e "   💾 Backup Automation (daily)"
    echo -e "   🔧 Service Monitor (every 10 minutes)"
    echo -e "   🚀 Deployment Automation (webhook)"
    echo
    echo -e "${CYAN}🔐 CREDENTIALS CONFIGURED:${NC}"
    echo -e "   🔑 API Keys: Heroku, OpenAI, Telegram, GitHub"
    echo -e "   🗄️ Database: PostgreSQL, Redis, MongoDB"
    echo -e "   🔗 Webhooks: All PANAS services"
    echo
    echo -e "${CYAN}📊 MONITORING:${NC}"
    echo -e "   Health Check: http://srv867213.hstgr.cloud:5678/healthz"
    echo -e "   PM2 Status: pm2 status panas-n8n"
    echo -e "   Logs: $N8N_LOGS/"
    echo -e "   Monitor Script: $N8N_ROOT/monitor-n8n.sh"
    echo
    echo -e "${CYAN}🌐 NGINX CONFIGURATION:${NC}"
    echo -e "   SSL: Enabled with Let's Encrypt"
    echo -e "   Proxy: localhost:5678"
    echo -e "   Webhooks: /webhook/ endpoint"
    echo
    echo -e "${YELLOW}⚠️  IMPORTANT:${NC}"
    echo -e "   1. Acceder a https://srv867213.hstgr.cloud:5678"
    echo -e "   2. Configurar workflows adicionales"
    echo -e "   3. Probar webhooks y automatizaciones"
    echo -e "   4. Configurar notificaciones"
    echo -e "   5. Monitorear logs regularmente"
    echo
    echo -e "${GREEN}✅ n8n automation configurado el $(date)${NC}"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🤖 PANAS N8N AUTOMATION SETUP  🤖${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    check_root
    check_nodejs
    check_npm
    
    create_n8n_structure
    install_n8n
    configure_n8n
    setup_pm2
    setup_credentials
    create_workflows
    configure_nginx
    setup_monitoring
    
    show_n8n_summary
}

# Ejecutar función principal
main "$@"
