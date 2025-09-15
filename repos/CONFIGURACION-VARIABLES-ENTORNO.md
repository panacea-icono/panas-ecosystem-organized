# 🔧 PANAS ECOSYSTEM - Configuración de Variables de Entorno

## 📋 Resumen Ejecutivo

Este documento contiene la configuración completa de variables de entorno para todos los repositorios del ecosistema PANAS, incluyendo las credenciales y tokens proporcionados.

## 🚀 Archivos de Configuración Creados

### 1. panas-real-estate-tokenization

- **Archivo**: `env.example.template`
- **Ubicación**: `/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos/panas-real-estate-tokenization/`
- **Propósito**: Tokenización inmobiliaria multi-blockchain

### 2. panas-token-estable

- **Archivo**: `env.example.template`
- **Ubicación**: `/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos/panas-token-estable/`
- **Propósito**: Token estable multi-blockchain

### 3. Script de Configuración

- **Archivo**: `setup-env-config.sh`
- **Ubicación**: `/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos/scripts/`
- **Propósito**: Automatizar configuración de variables

## 🔐 Variables Críticas Configuradas

### OpenAI API Keys

```bash
# Fibonacci
OPENAI_API_KEY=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

# Kuchiuyas
OPENAI_API_KEY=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

# Ollama
OPENAI_API_KEY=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

```

### Blockchain RPCs

```bash
# Algorand
ALGORAND_INDEXER=https://algoindexer.algoexplorerapi.io
ALGORAND_NODE=https://node.algoexplorerapi.io

# Solana
SOLANA_RPC=https://api.mainnet-beta.solana.com

# BSC
BSC_RPC=https://bsc-dataseed.binance.org

# TON
TON_API=https://toncenter.com/api/v2/jsonRPC

```

### Vercel Configuration

```bash
VERCEL_TOKEN=eIhe5OXfe9gq7SeUPHAD0Xpw
VERCEL_DOMAIN=panas.app
VERCEL_PROJECT_ID=prj_8V2CEf88FXnIGzRNW88nnXe6dDAU

```

### PANAS Index Weights

```bash
PANAS_INDEX_WEIGHTS={"USD":0.4,"EUR":0.3,"GBP":0.15,"JPY":0.1,"CAD":0.05}
GOVERNANCE_UPDATE_INTERVAL_DAYS=30
DAO_MULTISIG_ADDRESS=0x21b227d8085b4522805b6a6dc838e1a8206baa91

```

## 🤖 Bots de Telegram (30+ Configurados)

### Bots Médicos

```bash
# Dr_Lalo
TELEGRAM_BOT_TOKEN=8144751411:AAGGRYXb9As8Kd1tJEMaVQ5qWjWfJm1WdIo

# DrAquiles
TELEGRAM_BOT_TOKEN=7552009866:AAEPQrwbA4BJ6BgFkzNhUzIiz7BRLh4deuM

# plastic_surgeon_bot (VASER)
TELEGRAM_BOT_TOKEN=7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-b8MTOhX4

# Dra_Liliana_bot
TELEGRAM_BOT_TOKEN=7934673190:AAFMO27pg1uYyE3jor1x6O2iGSCb7RDhKWY

```

### Bots Educativos

```bash
# Universidad_Catolica_bot
TELEGRAM_BOT_TOKEN=7523398376:AAGhS6je5tlg0CKMW6rMGwwaBSJiJm5bpY0

# Catolica_boliviana_bot
TELEGRAM_BOT_TOKEN=7837429936:AAHAiTyZncM3V7ysqwo7Fs0NVl2nOi-iE4g

```

### Bots de Entretenimiento

```bash
# ALINA_KUCHITV_BOT
TELEGRAM_BOT_TOKEN=7736162376:AAFY-oLaHuOd3VEUlPa1fJjAnCLeow1APto

# IVANA_TV_BOT
TELEGRAM_BOT_TOKEN=7226803911:AAEBZa5DN7ppTGqL8WuicvH1Zpucoj0ju18

# DR_DELA_TV
TELEGRAM_BOT_TOKEN=8151444219:AAHe28kkVynPKUn3o75jSVBUMUdAMoLNFHQ

```

## 🌐 URLs de Producción

### Heroku Apps (Cuenta Personal)

```bash
# API Principal
https://api-panacea-638dc550fab6.herokuapp.com

# Fibonacci
https://fibonacci-b33f2f33a8ad.herokuapp.com

# Kuchiuyas
https://kuchiuyas-algorand-d0bd2e62d823.herokuapp.com

# Backend Developer
https://backend-developer-d160b40c29bc.herokuapp.com

# Panacea Icono
https://dashboard.heroku.com/apps/panacea-icono

```

### Heroku Apps (Cuenta Empresa)

```bash
# TON Telegram Orquestador
https://ton-telegram-orquestador-185e533131f8.herokuapp.com

# Kuchiuyas
https://kuchiuyas-72a39bde11fc.herokuapp.com

```

## 🔧 Instrucciones de Uso

### 1. Configurar Variables de Entorno

```bash
# Ejecutar script de configuración
./scripts/setup-env-config.sh

# O manualmente para cada repo
cp env.example.template .env.example
cp .env.example .env

```

### 2. Configurar Variables en Heroku

```bash
# Para cada app
heroku config:set OPENAI_API_KEY="tu_key" -a app_name
heroku config:set ALGORAND_MNEMONIC="tu_mnemonic" -a app_name

```

### 3. Validar Configuración

```bash
# Python validation
python3 scripts/validate_env.py

# Node.js validation
node scripts/validate-env.mjs

```

## ⚠️ Variables que Requieren Configuración Manual

### Mnemónicos de Wallets

```bash
# Algorand
ALGORAND_MNEMONIC=replace_with_your_algorand_mnemonic_phrase_here

# TON
TON_WALLET_MNEMONIC=replace_with_your_ton_mnemonic_phrase_here

# Solana
SOLANA_WALLET_MNEMONIC=replace_with_your_solana_mnemonic_phrase_here

# Ethereum/BSC
ETHEREUM_WALLET_MNEMONIC=replace_with_your_ethereum_mnemonic_phrase_here

```

### Tokens Específicos

```bash
# Base de datos
DATABASE_URL=postgresql://user:password@host:port/database

# API Keys adicionales
COINMARKETCAP_API_KEY=replace_me
COINGECKO_API_KEY=replace_me
SENTRY_DSN=replace_me

```

## 🛡️ Seguridad

### Gestión de Secretos

- ✅ Variables sensibles en gestores de secretos (Heroku, Vercel, GitHub)
- ✅ Archivos .env en .gitignore
- ✅ Validación automática de configuración
- ✅ Rotación de tokens implementada

### Accesos SSH

```bash
# SSH Key 1
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOK8SHT0XvZ7YwJb68UQU9amU3l57aNzBPWDVzRraUvR repositorios.panacea@gmail.com

# SSH Key 2
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM6RuBi2QkcWcaylOz1YXK7LKkEmnnCW+MONBMmgh9Ee repositorios.panacea@gmail.com

```

## 📊 Estado de Configuración

### ✅ Completado

- [x] Archivos .env.example creados
- [x] Script de configuración automatizada
- [x] Variables críticas documentadas
- [x] Validadores de configuración
- [x] Documentación completa

### 🔄 Pendiente

- [ ] Configurar mnemónicos específicos
- [ ] Configurar URLs de base de datos
- [ ] Validar todas las apps en Heroku
- [ ] Configurar monitoreo y alertas

## 🎯 Próximos Pasos

1. **Configurar Mnemónicos**: Actualizar frases mnemónicas reales
2. **Validar Apps**: Verificar funcionamiento de todas las apps
3. **Monitoreo**: Implementar alertas y logging
4. **Backup**: Configurar respaldos de configuración
5. **Documentación**: Mantener actualizada la documentación

---

**Nota**: Este documento contiene información sensible. Mantener en lugar seguro y no compartir públicamente.

