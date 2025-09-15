#!/bin/bash
# PANAS Ecosystem - Unify Dependencies
# ====================================

set -e

echo "🔧 Unificando dependencias del ecosistema PANAS..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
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
REPOS_DIR="$BASE_DIR/repos"

# Verificar que existe el directorio base
if [ ! -d "$BASE_DIR" ]; then
    error "Directorio base no encontrado: $BASE_DIR"
    exit 1
fi

# Verificar si jq está instalado
if ! command -v jq &> /dev/null; then
    warning "jq no está instalado. Instalando..."
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command -v brew &> /dev/null; then
            brew install jq
        else
            error "Homebrew no está instalado. Instala jq manualmente: https://stedolan.github.io/jq/"
            exit 1
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        sudo apt-get update && sudo apt-get install -y jq
    else
        error "Sistema operativo no soportado. Instala jq manualmente: https://stedolan.github.io/jq/"
        exit 1
    fi
fi

# Dependencias unificadas
UNIFIED_DEPS='{
  "dependencies": {
    "axios": "^1.6.2",
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "helmet": "^7.1.0",
    "dotenv": "^16.3.1",
    "mongoose": "^8.0.3",
    "redis": "^5.0.1",
    "jsonwebtoken": "^9.0.2",
    "bcryptjs": "^2.4.3",
    "openai": "^4.20.1",
    "huggingface": "^0.0.8",
    "algosdk": "^2.7.0",
    "@solana/web3.js": "^1.95.0",
    "ethers": "^6.13.1",
    "@ton/ton": "^15.0.0",
    "telegraf": "^4.15.6",
    "discord.js": "^14.14.1",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "next": "^14.0.4"
  },
  "devDependencies": {
    "concurrently": "^8.2.2",
    "jest": "^29.7.0",
    "eslint": "^8.55.0",
    "prettier": "^3.1.0",
    "husky": "^8.0.3",
    "lint-staged": "^15.2.0",
    "typescript": "^5.6.2",
    "ts-node": "^10.9.2",
    "@types/node": "^20.10.5",
    "@types/react": "^18.2.45",
    "@types/react-dom": "^18.2.18"
  }
}'

# Función para actualizar package.json
update_package_json() {
    local repo_path="$1"
    local package_file="$repo_path/package.json"
    
    if [ -f "$package_file" ]; then
        log "Actualizando dependencias en $(basename "$repo_path")..."
        
        # Crear backup
        cp "$package_file" "$package_file.backup.$(date +%Y%m%d_%H%M%S)"
        
        # Verificar que el archivo JSON es válido
        if ! jq empty "$package_file" 2>/dev/null; then
            error "package.json inválido en $repo_path"
            return 1
        fi
        
        # Fusionar dependencias unificadas
        if jq --argjson unified "$UNIFIED_DEPS" '
            .dependencies = (.dependencies // {} | . * $unified.dependencies) |
            .devDependencies = (.devDependencies // {} | . * $unified.devDependencies) |
            .scripts = (.scripts // {} | . + {
                "dev": "concurrently \"npm run dev:backend\" \"npm run dev:frontend\"",
                "dev:backend": "cd backend && npm run dev",
                "dev:frontend": "cd frontend && npm run dev",
                "build": "npm run build:backend && npm run build:frontend",
                "build:backend": "cd backend && npm run build",
                "build:frontend": "cd frontend && npm run build",
                "test": "npm run test:backend && npm run test:frontend",
                "test:backend": "cd backend && npm test",
                "test:frontend": "cd frontend && npm test",
                "deploy": "npm run deploy:backend && npm run deploy:frontend",
                "deploy:backend": "cd backend && npm run deploy",
                "deploy:frontend": "cd frontend && npm run deploy",
                "docker:build": "docker-compose build",
                "docker:up": "docker-compose up -d",
                "docker:down": "docker-compose down",
                "heroku:deploy": "git subtree push --prefix=backend heroku main",
                "vercel:deploy": "cd frontend && vercel --prod",
                "release": "npm run build && npm run test && npm run deploy",
                "lint": "eslint . --ext .js,.jsx,.ts,.tsx",
                "lint:fix": "eslint . --ext .js,.jsx,.ts,.tsx --fix",
                "format": "prettier --write .",
                "format:check": "prettier --check ."
            })
        ' "$package_file" > "$package_file.tmp"; then
            mv "$package_file.tmp" "$package_file"
            success "Dependencias unificadas en $(basename "$repo_path")"
            return 0
        else
            error "Error procesando package.json en $repo_path"
            rm -f "$package_file.tmp"
            return 1
        fi
    fi
    return 0
}

# Función para crear .env.example estándar
create_env_example() {
    local repo_path="$1"
    local env_file="$repo_path/.env.example"
    
    if [ ! -f "$env_file" ]; then
        log "Creando .env.example en $(basename "$repo_path")..."
        
        cat > "$env_file" << 'EOF'
# PANAS Ecosystem - Environment Variables
# ======================================

# Application
NODE_ENV=development
PORT=3000
API_VERSION=v1

# Database
DATABASE_URL=postgresql://panas_user:panas_password@localhost:5432/panas_db
REDIS_URL=redis://localhost:6379

# Security
JWT_SECRET=panas_jwt_secret_key_2024
BCRYPT_ROUNDS=12
CORS_ORIGIN=http://localhost:3000

# Blockchain
ALGORAND_ALGOD_URL=https://testnet-api.algonode.cloud
ALGORAND_INDEXER_URL=https://testnet-idx.algonode.cloud
ALGORAND_ACCOUNT_MNEMONIC=your_mnemonic_here
ALGORAND_ALGOD_TOKEN=your_token_here

SOLANA_RPC_URL=https://api.devnet.solana.com
SOLANA_WALLET_PATH=~/.config/solana/id.json

ETHEREUM_RPC_URL=https://sepolia.infura.io/v3/your_project_id
ETHEREUM_PRIVATE_KEY=your_private_key_here

TON_API_URL=https://testnet.toncenter.com/api/v2
TON_WALLET_MNEMONIC=your_mnemonic_here

# AI Services
OPENAI_API_KEY=your_openai_api_key
HUGGINGFACE_API_KEY=your_huggingface_token
ANTHROPIC_API_KEY=your_anthropic_api_key

# Bots
TELEGRAM_BOT_TOKEN=your_telegram_bot_token
TELEGRAM_WEBHOOK_URL=https://your-domain.com/webhook/telegram

DISCORD_BOT_TOKEN=your_discord_bot_token
DISCORD_CLIENT_ID=your_discord_client_id
DISCORD_CLIENT_SECRET=your_discord_client_secret

# External APIs
BINANCE_API_KEY=your_binance_api_key
BINANCE_SECRET_KEY=your_binance_secret_key

GOOGLE_API_KEY=your_google_api_key
GOOGLE_CLIENT_ID=your_google_client_id
GOOGLE_CLIENT_SECRET=your_google_client_secret

# Deployment
HEROKU_APP_NAME=panas-app-name
VERCEL_PROJECT_ID=your_vercel_project_id
VERCEL_TOKEN=your_vercel_token

# Monitoring
SENTRY_DSN=your_sentry_dsn
LOG_LEVEL=info
EOF
        
        success ".env.example creado en $(basename "$repo_path")"
    fi
}

# Función para crear docker-compose.yml estándar
create_docker_compose() {
    local repo_path="$1"
    local docker_file="$repo_path/docker-compose.yml"
    
    if [ ! -f "$docker_file" ]; then
        log "Creando docker-compose.yml en $(basename "$repo_path")..."
        
        cat > "$docker_file" << 'EOF'
version: '3.8'

services:
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
      - PORT=3000
    volumes:
      - .:/app
      - /app/node_modules
    depends_on:
      - database
      - redis

  database:
    image: postgres:15
    environment:
      - POSTGRES_DB=panas_db
      - POSTGRES_USER=panas_user
      - POSTGRES_PASSWORD=panas_password
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data

volumes:
  postgres_data:
  redis_data:
EOF
        
        success "docker-compose.yml creado en $(basename "$repo_path")"
    fi
}

# Buscar y actualizar todos los package.json
log "Buscando archivos package.json..."
package_files=$(find "$REPOS_DIR" -name "package.json" -type f)

if [ -z "$package_files" ]; then
    warning "No se encontraron archivos package.json"
else
    echo "$package_files" | while read -r package_file; do
        repo_path=$(dirname "$package_file")
        update_package_json "$repo_path"
        create_env_example "$repo_path"
        create_docker_compose "$repo_path"
    done
fi

log "Unificación de dependencias completada!"
success "Todas las dependencias han sido unificadas"

echo ""
echo "🎯 Próximos pasos:"
echo "1. Ejecutar: ./scripts/sync/sync-all-repos.sh"
echo "2. Verificar: que no hay conflictos de versiones"
echo "3. Probar: que todas las funcionalidades siguen funcionando"

exit 0
