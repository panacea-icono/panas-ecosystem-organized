# Configuración Central de Escaneo - Ecosistema PANAS

Este directorio contiene todas las configuraciones centrales para el escaneo y análisis del mega repositorio PANAS Ecosystem.

## Archivos de Configuración

### 1. Configuración Principal
- **`ecosystem-scan-config.yml`** - Configuración central de escaneo para todo el ecosistema
- **`README.md`** - Este archivo de documentación

### 2. Herramientas de Análisis de Código
- **`.eslintrc.js`** - Configuración de ESLint para JavaScript/TypeScript
- **`.prettierrc`** - Configuración de Prettier para formateo de código
- **`.pylintrc`** - Configuración de Pylint para Python
- **`phpcs.xml`** - Configuración de PHP CodeSniffer para PHP
- **`.markdownlint.json`** - Configuración de MarkdownLint para documentación

### 3. Herramientas de Seguridad
- **`.semgrep.yml`** - Configuración de Semgrep para análisis de seguridad
- **`trivy.yaml`** - Configuración de Trivy para escaneo de vulnerabilidades
- **`syft.yaml`** - Configuración de Syft para generación de SBOM

### 4. Herramientas de Calidad
- **`sonar-project.properties`** - Configuración de SonarQube para análisis de calidad

## Uso

### Escaneo Completo del Ecosistema
```bash
# Ejecutar escaneo completo
./scripts/.codesight/scan_configs/run-full-scan.sh

# Escaneo de seguridad
./scripts/.codesight/scan_configs/run-security-scan.sh

# Escaneo de calidad
./scripts/.codesight/scan_configs/run-quality-scan.sh
```

### Escaneo Individual por Repositorio
```bash
# Escanear repositorio específico
./scripts/.codesight/scan_configs/scan-repo.sh repos/panas-landing

# Escanear todos los repositorios core
./scripts/.codesight/scan_configs/scan-core-repos.sh
```

## Configuración de Repositorios

### Repositorios Principales
- `repos/panas-landing` - Frontend principal (PHP/WordPress)
- `repos/panas-token-estable` - Token estable (TypeScript/Algorand)
- `repos/panas-pay-interface` - Interfaz de pagos (TypeScript/React)
- `repos/panas-exchange` - Exchange (Node.js/Express)
- `repos/panas-real-estate-tokenization` - Tokenización inmobiliaria (PHP/WordPress)
- `repos/panas-medical-app` - Aplicación médica (JavaScript/React)
- `repos/panas-medical-tokens` - Tokens médicos (Python/Algorand)
- `repos/panas-ecosystem-orchestrator` - Orquestador (Python/Docker)
- `repos/kuchiuyas_nft` - NFTs (Python/FastAPI)
- `repos/kuchiuyas-ecosystem` - Ecosistema Kuchiuyas (PHP/WordPress)
- `repos/Facebook-telegram-Docker-bot` - Bot (Python/Docker)
- `repos/infrastructure` - Infraestructura (Bash/Docker)
- `repos/medical` - Módulo médico (JavaScript/API)
- `repos/marketing` - Marketing (HTML/CSS/JavaScript)

### Repositorios Core
- `repos/core/panas-core` - SDK central (TypeScript/Node.js)
- `repos/core/panas-exchange` - Core exchange (TypeScript/Node.js)
- `repos/core/panas-pay-interface` - Core pay interface (TypeScript/React)
- `repos/core/panas-token-estable` - Core token estable (TypeScript/Algorand)

### Repositorios Especializados
- `repos/real-estate/panas-real-estate-tokenization` - Core real estate (PHP/WordPress)

## Tecnologías Soportadas

### Frontend
- JavaScript/TypeScript
- React/Next.js
- PHP/WordPress
- HTML/CSS

### Backend
- Node.js/Express
- Python/FastAPI
- PHP/WordPress
- Java/Spring

### Blockchain
- Algorand (ASA)
- Web3
- Smart Contracts

### Infraestructura
- Docker/Docker Compose
- Kubernetes
- CI/CD (GitHub Actions)
- VPS (Hostinger)

## Reportes

Los reportes se generan en:
- `reports/scan_results/` - Reportes de escaneo
- `reports/security/` - Reportes de seguridad
- `reports/quality/` - Reportes de calidad
- `reports/sbom/` - Software Bill of Materials

## Integración

### CI/CD
- GitHub Actions
- GitLab CI
- Jenkins
- CircleCI

### Notificaciones
- Email
- Slack
- Webhook

### Herramientas Externas
- SonarQube
- Trivy
- Syft
- Semgrep
- ESLint
- Prettier
- Pylint
- PHP CodeSniffer
- MarkdownLint
