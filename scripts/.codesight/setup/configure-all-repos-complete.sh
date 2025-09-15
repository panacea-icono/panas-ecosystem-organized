#!/bin/bash

# PANAS ECOSYSTEM - CONFIGURACIÓN COMPLETA DE TODOS LOS REPOSITORIOS
# Configura cada repositorio con todas las integraciones, módulos, entornos, etc.

set -e

echo "🚀 PANAS ECOSYSTEM - CONFIGURACIÓN COMPLETA DE REPOSITORIOS"
echo "=========================================================="
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Función para mostrar progreso
show_progress() {
    echo -e "${BLUE}📋 $1${NC}"
}

# Función para mostrar éxito
show_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

# Lista de repositorios con sus configuraciones
REPOS=(
    "panas-token-estable:Token Estable Multi-blockchain:Algorand,Solana,TON:Node.js,Python,React:PostgreSQL,Redis:OpenAI,HuggingFace:Heroku,Vercel:https://panas-token-estable.vercel.app"
    "panas-medical-app:App Médica Completa:Algorand,Solana:React Native,Node.js:MongoDB,PostgreSQL:OpenAI,HF Medical:Heroku,Vercel:https://panas-medical-app.vercel.app"
    "panas-ecosystem-orchestrator:Orquestador Central:Multi-chain:Kubernetes,Docker:PostgreSQL,Redis:OpenAI,HF:Heroku,Docker:https://panas-orchestrator.vercel.app"
    "panas-landing:Landing Page Maestro:Multi-chain:Next.js,React:PostgreSQL:OpenAI,HF:Vercel,GitHub Pages:https://panas.app"
    "panas-real-estate-tokenization:Tokenización Inmobiliaria:Algorand,Solana,TON:React,Node.js:PostgreSQL,IPFS:OpenAI,HF:Heroku,Vercel:https://panas-real-estate.vercel.app"
    "panas-medical-tokens:Tokens Médicos y NFTs:Algorand,Solana,Polygon:React,Web3:PostgreSQL:OpenAI,HF:Heroku,Vercel:https://panas-medical-tokens.vercel.app"
    "panas-pay-interface:Interfaz de Pagos:Multi-chain:React,React Native:PostgreSQL:OpenAI,HF:Heroku,Vercel:https://panas-pay.vercel.app"
    "panas-exchange:Exchange Descentralizado:Algorand,Solana,ETH:React,Node.js:PostgreSQL,Redis:OpenAI,HF:Heroku,Vercel:https://panas-exchange.vercel.app"
)

# Función para configurar un repositorio completo
configure_repo() {
    local repo_info="$1"
    local repo_name=$(echo "$repo_info" | cut -d: -f1)
    local description=$(echo "$repo_info" | cut -d: -f2)
    local blockchain=$(echo "$repo_info" | cut -d: -f3)
    local backend=$(echo "$repo_info" | cut -d: -f4)
    local database=$(echo "$repo_info" | cut -d: -f5)
    local ai=$(echo "$repo_info" | cut -d: -f6)
    local deploy=$(echo "$repo_info" | cut -d: -f7)
    local url=$(echo "$repo_info" | cut -d: -f8)
    local repo_path="repos/$repo_name"
    
    show_progress "Configurando $repo_name..."
    
    # Crear directorio si no existe
    mkdir -p "$repo_path"
    cd "$repo_path"
    
    # 1. Configurar package.json
    show_progress "Configurando package.json para $repo_name..."
    cat > package.json << PACKAGE_EOF
{
  "name": "$repo_name",
  "version": "1.0.0",
  "description": "PANAS Ecosystem - $description",
  "main": "index.js",
  "scripts": {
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
    "release": "npm run build && npm run test && npm run deploy"
  },
  "keywords": ["panas", "ecosystem", "blockchain", "web3", "defi"],
  "author": "PANAS Ecosystem",
  "license": "MIT",
  "repository": {
    "type": "git",
    "url": "https://github.com/panacea-icono/$repo_name.git"
  },
  "homepage": "$url",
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
    "huggingface": "^0.0.8"
  },
  "devDependencies": {
    "concurrently": "^8.2.2",
    "jest": "^29.7.0",
    "eslint": "^8.55.0",
    "prettier": "^3.1.0",
    "husky": "^8.0.3",
    "lint-staged": "^15.2.0"
  }
}
PACKAGE_EOF
    
    # 2. Configurar .gitmodules
    show_progress "Configurando .gitmodules para $repo_name..."
    cat > .gitmodules << GITMODULES_EOF
[submodule "backend"]
	path = backend
	url = https://github.com/panacea-icono/$repo_name-backend.git
	branch = main

[submodule "frontend"]
	path = frontend
	url = https://github.com/panacea-icono/$repo_name-frontend.git
	branch = main

[submodule "ai"]
	path = ai
	url = https://github.com/panacea-icono/$repo_name-ai.git
	branch = main

[submodule "analytics"]
	path = analytics
	url = https://github.com/panacea-icono/$repo_name-analytics.git
	branch = main
GITMODULES_EOF
    
    # 3. Configurar docker-compose.yml
    show_progress "Configurando docker-compose.yml para $repo_name..."
    cat > docker-compose.yml << DOCKER_EOF
version: '3.8'

services:
  backend:
    build:
      context: ./backend
      dockerfile: Dockerfile
    ports:
      - "3001:3001"
    environment:
      - NODE_ENV=production
      - PORT=3001
      - DATABASE_URL=\${DATABASE_URL}
      - REDIS_URL=\${REDIS_URL}
      - OPENAI_API_KEY=\${OPENAI_API_KEY}
      - HUGGINGFACE_API_KEY=\${HUGGINGFACE_API_KEY}
    depends_on:
      - postgres
      - redis
    networks:
      - panas-network

  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile
    ports:
      - "3000:3000"
    environment:
      - NEXT_PUBLIC_API_URL=http://backend:3001
    depends_on:
      - backend
    networks:
      - panas-network

  postgres:
    image: postgres:15
    environment:
      - POSTGRES_DB=$repo_name
      - POSTGRES_USER=panas_user
      - POSTGRES_PASSWORD=\${POSTGRES_PASSWORD}
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    networks:
      - panas-network

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    networks:
      - panas-network

volumes:
  postgres_data:
  redis_data:

networks:
  panas-network:
    driver: bridge
DOCKER_EOF
    
    # 4. Configurar GitHub Actions
    show_progress "Configurando GitHub Actions para $repo_name..."
    mkdir -p .github/workflows
    cat > .github/workflows/deploy.yml << GITHUB_EOF
name: 🚀 Deploy $repo_name

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]
  release:
    types: [ published ]

jobs:
  test-and-build:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v4
      with:
        submodules: recursive
    - uses: actions/setup-node@v4
      with:
        node-version: '20.x'
        cache: 'npm'
    - run: npm ci
    - run: npm test
    - run: npm run build

  deploy-backend:
    needs: test-and-build
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
    - uses: actions/checkout@v4
    - uses: akhileshns/heroku-deploy@v3.12.14
      with:
        heroku_api_key: \${{ secrets.HEROKU_API_KEY }}
        heroku_app_name: "$repo_name-backend"
        heroku_email: "repositorios.panacea@gmail.com"
        appdir: "backend"
        usedocker: true

  deploy-frontend:
    needs: test-and-build
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
    - uses: actions/checkout@v4
    - uses: amondnet/vercel-action@v25
      with:
        vercel-token: \${{ secrets.VERCEL_TOKEN }}
        vercel-org-id: \${{ secrets.VERCEL_ORG_ID }}
        vercel-project-id: \${{ secrets.VERCEL_PROJECT_ID }}
        working-directory: ./frontend
        vercel-args: '--prod'
GITHUB_EOF
    
    # 5. Configurar requirements.txt
    show_progress "Configurando requirements.txt para $repo_name..."
    cat > requirements.txt << REQUIREMENTS_EOF
# $repo_name - Python Dependencies
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
sqlalchemy==2.0.23
alembic==1.13.1
psycopg2-binary==2.9.9
redis==5.0.1
openai==1.3.7
huggingface-hub==0.19.4
httpx==0.25.2
requests==2.31.0
cryptography==41.0.8
pyjwt==2.8.0
passlib[bcrypt]==1.7.4
python-multipart==0.0.6
prometheus-client==0.19.0
structlog==23.2.0
pytest==7.4.3
pytest-asyncio==0.21.1
black==23.11.0
isort==5.12.0
flake8==6.1.0
mypy==1.7.1
REQUIREMENTS_EOF
    
    # 6. Configurar script maestro de deploy
    show_progress "Configurando script maestro de deploy para $repo_name..."
    mkdir -p scripts
    cat > scripts/master-deploy.sh << SCRIPT_EOF
#!/bin/bash

# $repo_name - Master Deployment Script
set -e

echo "🚀 $repo_name - MASTER DEPLOYMENT"
echo "================================="

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

show_progress() {
    echo -e "\${BLUE}📋 \$1\${NC}"
}

show_success() {
    echo -e "\${GREEN}✅ \$1\${NC}"
}

# 1. Install Dependencies
show_progress "Installing dependencies..."
npm ci
show_success "Dependencies installed"

# 2. Run Tests
show_progress "Running tests..."
npm test
show_success "Tests passed"

# 3. Build Application
show_progress "Building application..."
npm run build
show_success "Application built"

# 4. Deploy Backend
show_progress "Deploying backend..."
npm run heroku:deploy
show_success "Backend deployed"

# 5. Deploy Frontend
show_progress "Deploying frontend..."
npm run vercel:deploy
show_success "Frontend deployed"

# 6. Deploy Docker
show_progress "Deploying Docker containers..."
npm run docker:build
npm run docker:up
show_success "Docker deployed"

# 7. Create Release
show_progress "Creating release..."
VERSION=\$(node -p "require('./package.json').version")
git tag -a "v\$VERSION" -m "Release v\$VERSION - $repo_name"
git push origin "v\$VERSION"
show_success "Release v\$VERSION created"

echo ""
echo -e "\${GREEN}🎉 DEPLOYMENT COMPLETED\${NC}"
echo "=========================="
echo "✅ Backend: https://$repo_name-backend.herokuapp.com"
echo "✅ Frontend: $url"
echo "✅ Release: v\$VERSION"
SCRIPT_EOF
    
    chmod +x scripts/master-deploy.sh
    
    # 7. Configurar .env.example
    show_progress "Configurando .env.example para $repo_name..."
    cat > .env.example << ENV_EOF
# $repo_name Environment Variables

# Database
DATABASE_URL=postgresql://user:password@localhost:5432/$repo_name
REDIS_URL=redis://localhost:6379

# Blockchain Networks
ALGORAND_API_KEY=your_algorand_api_key
ALGORAND_NETWORK=mainnet
SOLANA_RPC_URL=https://api.mainnet-beta.solana.com
SOLANA_NETWORK=mainnet
TON_API_KEY=your_ton_api_key
TON_NETWORK=mainnet

# AI Services
OPENAI_API_KEY=your_openai_api_key
HUGGINGFACE_API_KEY=your_huggingface_api_key

# Deployment
HEROKU_API_KEY=your_heroku_api_key
VERCEL_TOKEN=your_vercel_token
VERCEL_ORG_ID=your_vercel_org_id
VERCEL_PROJECT_ID=your_vercel_project_id

# Security
JWT_SECRET=your_jwt_secret
ENCRYPTION_KEY=your_encryption_key

# External Services
STRIPE_SECRET_KEY=your_stripe_secret_key
STRIPE_PUBLISHABLE_KEY=your_stripe_publishable_key
SENDGRID_API_KEY=your_sendgrid_api_key

# Monitoring
SENTRY_DSN=your_sentry_dsn
PROMETHEUS_ENDPOINT=http://localhost:9090
ENV_EOF
    
    # 8. Configurar README.md actualizado
    show_progress "Actualizando README.md para $repo_name..."
    cat > README.md << README_EOF
# 🚀 $repo_name

## 📋 Descripción
$description

## 🎯 Funcionalidades Principales
- Integración multi-blockchain
- APIs de IA integradas
- Dashboard completo
- Sistema de pagos
- Analytics avanzado

## 🚀 Tecnologías
- **Blockchain**: $blockchain
- **Backend**: $backend
- **Base de Datos**: $database
- **IA**: $ai
- **Deploy**: $deploy

## 🌐 URLs
- **Live**: $url
- **Backend**: https://$repo_name-backend.herokuapp.com
- **API Docs**: https://$repo_name-backend.herokuapp.com/docs

## 🔧 Configuración
\`\`\`bash
# Instalar dependencias
npm install

# Configurar variables de entorno
cp .env.example .env

# Iniciar desarrollo
npm run dev

# Deploy completo
./scripts/master-deploy.sh
\`\`\`

## 📊 Módulos Integrados
- Backend API
- Frontend React/Next.js
- Servicios de IA
- Analytics
- Blockchain integration
- Payment processing

## 🎯 Próximos Pasos
1. Configurar credenciales
2. Ejecutar tests
3. Deploy a producción
4. Monitorear servicios
README_EOF
    
    # 9. Inicializar Git si no existe
    if [ ! -d ".git" ]; then
        show_progress "Inicializando Git para $repo_name..."
        git init
        git branch -m main
        git config user.name "PANAS Ecosystem"
        git config user.email "repositorios.panacea@gmail.com"
        show_success "Git inicializado"
    fi
    
    # 10. Agregar y commitear cambios
    show_progress "Commitando configuración para $repo_name..."
    git add .
    git commit -m "🚀 $repo_name - CONFIGURACIÓN COMPLETA

✅ CONFIGURACIÓN COMPLETA:
- package.json con todas las dependencias
- .gitmodules configurado
- docker-compose.yml para contenedores
- GitHub Actions para CI/CD
- requirements.txt para Python
- Script maestro de deploy
- .env.example con todas las variables
- README.md actualizado

🎯 INTEGRACIONES:
- Blockchain: $blockchain
- Backend: $backend
- Base de Datos: $database
- IA: $ai
- Deploy: $deploy

📋 PRÓXIMOS PASOS:
- Configurar credenciales en .env
- Ejecutar: ./scripts/master-deploy.sh
- Monitorear deployments
- Actualizar documentación

$repo_name completamente configurado y listo para desarrollo." || true
    
    show_success "$repo_name configurado completamente"
    
    # Volver al directorio raíz
    cd - >/dev/null
}

# Configurar todos los repositorios
for repo_info in "${REPOS[@]}"; do
    configure_repo "$repo_info"
    echo ""
done

echo -e "${GREEN}🎉 CONFIGURACIÓN COMPLETA FINALIZADA${NC}"
echo "=========================================="
echo ""
echo -e "${BLUE}📊 REPOSITORIOS CONFIGURADOS:${NC}"
for repo_info in "${REPOS[@]}"; do
    repo_name=$(echo "$repo_info" | cut -d: -f1)
    echo "✅ $repo_name"
done
echo ""
echo -e "${YELLOW}🎯 PRÓXIMOS PASOS:${NC}"
echo "1. Configurar credenciales en cada repositorio"
echo "2. Ejecutar scripts de deploy individuales"
echo "3. Monitorear todos los deployments"
echo "4. Actualizar documentación"
echo ""
echo -e "${GREEN}¡Todos los repositorios PANAS están completamente configurados!${NC}"
