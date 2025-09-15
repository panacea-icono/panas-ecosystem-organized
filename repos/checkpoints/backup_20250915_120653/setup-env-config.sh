#!/bin/bash

# === PANAS ECOSYSTEM - CONFIGURACIÓN DE VARIABLES DE ENTORNO ===
# Script para configurar variables de entorno en todos los repositorios

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 PANAS ECOSYSTEM - Configuración de Variables de Entorno${NC}"
echo "=================================================="

# Función para crear .env.example si no existe
create_env_example() {
    local repo_path="$1"
    local template_file="$2"
    
    if [ -f "$repo_path/env.example.template" ]; then
        echo -e "${GREEN}✅ Copiando $template_file a $repo_path/.env.example${NC}"
        cp "$repo_path/env.example.template" "$repo_path/.env.example"
    else
        echo -e "${YELLOW}⚠️  Template no encontrado en $repo_path${NC}"
    fi
}

# Función para configurar variables en Heroku
setup_heroku_vars() {
    local app_name="$1"
    echo -e "${BLUE}🔧 Configurando variables en Heroku para $app_name${NC}"
    
    # Variables críticas de PANAS
    heroku config:set \
        OPENAI_API_KEY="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" \
        HUGGINGFACE_API_KEY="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" \
        PANAS_INDEX_WEIGHTS='{"USD":0.4,"EUR":0.3,"GBP":0.15,"JPY":0.1,"CAD":0.05}' \
        GOVERNANCE_UPDATE_INTERVAL_DAYS=30 \
        DAO_MULTISIG_ADDRESS="0x21b227d8085b4522805b6a6dc838e1a8206baa91" \
        ALGORAND_INDEXER="https://algoindexer.algoexplorerapi.io" \
        ALGORAND_NODE="https://node.algoexplorerapi.io" \
        SOLANA_RPC="https://api.mainnet-beta.solana.com" \
        BSC_RPC="https://bsc-dataseed.binance.org" \
        TON_API="https://toncenter.com/api/v2/jsonRPC" \
        VERCEL_TOKEN="eIhe5OXfe9gq7SeUPHAD0Xpw" \
        VERCEL_DOMAIN="panas.app" \
        VERCEL_PROJECT_ID="prj_8V2CEf88FXnIGzRNW88nnXe6dDAU" \
        NODE_ENV="production" \
        RELEASE_CHANNEL="stable" \
        -a "$app_name"
}

# Directorio base
BASE_DIR="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos"

echo -e "${BLUE}📁 Configurando archivos .env.example en repositorios${NC}"

# 1. panas-real-estate-tokenization
if [ -d "$BASE_DIR/panas-real-estate-tokenization" ]; then
    create_env_example "$BASE_DIR/panas-real-estate-tokenization" "env.example.template"
fi

# 2. panas-token-estable
if [ -d "$BASE_DIR/panas-token-estable" ]; then
    create_env_example "$BASE_DIR/panas-token-estable" "env.example.template"
fi

# 3. Copiar templates existentes
echo -e "${BLUE}📋 Copiando templates existentes${NC}"

# Facebook-telegram-Docker-bot
if [ -f "$BASE_DIR/Facebook-telegram-Docker-bot/env.example" ]; then
    echo -e "${GREEN}✅ Facebook-telegram-Docker-bot/env.example ya existe${NC}"
fi

# kuchiuyas_nft
if [ -f "$BASE_DIR/kuchiuyas_nft/env.example" ]; then
    echo -e "${GREEN}✅ kuchiuyas_nft/env.example ya existe${NC}"
fi

# panas-medical-app
if [ -f "$BASE_DIR/panas-medical-app/env.example" ]; then
    echo -e "${GREEN}✅ panas-medical-app/env.example ya existe${NC}"
fi

echo -e "${BLUE}🔧 Configuración de Heroku Apps${NC}"

# Apps principales de PANAS
APPS=(
    "panas-token-api"
    "panas-real-estate-tokenization"
    "api-panacea"
    "kuchiuyas-algorand"
    "backend-developer"
    "fibonacci"
)

for app in "${APPS[@]}"; do
    echo -e "${YELLOW}¿Configurar variables para $app? (y/n)${NC}"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        setup_heroku_vars "$app"
    fi
done

echo -e "${GREEN}✅ Configuración completada${NC}"
echo -e "${BLUE}📝 Próximos pasos:${NC}"
echo "1. Revisar archivos .env.example creados"
echo "2. Copiar .env.example a .env en cada proyecto"
echo "3. Configurar variables específicas (mnemónicos, tokens, etc.)"
echo "4. Ejecutar scripts de validación:"
echo "   - python3 scripts/validate_env.py"
echo "   - node scripts/validate-env.mjs"

echo -e "${BLUE}🔐 Variables críticas que necesitan configuración manual:${NC}"
echo "- ALGORAND_MNEMONIC: Frase mnemónica de Algorand"
echo "- TON_WALLET_MNEMONIC: Frase mnemónica de TON"
echo "- SOLANA_WALLET_MNEMONIC: Frase mnemónica de Solana"
echo "- TELEGRAM_BOT_TOKEN: Tokens de bots específicos"
echo "- DATABASE_URL: URLs de base de datos específicas"
echo "- HEROKU_API_KEY: API key de Heroku"

echo -e "${GREEN}🎉 Configuración de variables de entorno completada${NC}"
