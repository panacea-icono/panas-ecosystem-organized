# 🐷 KUCHIUYAS NFT ECOSYSTEM

> **Ecosistema completo de NFTs con IA y Blockchain - Panacea Icono S.A.**

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/panacea-icono/kuchiuyas-nft/releases/tag/v1.0.0)
[![License](https://img.shields.io/badge/license-MIT-yellow.svg)](LICENSE)
[![Status](https://img.shields.io/badge/status-Production%20Ready-brightgreen.svg)](https://github.com/panacea-icono/kuchiuyas-nft)

## 🎯 **VISIÓN DEL PROYECTO**

**Kuchiuyas** es un ecosistema revolucionario que combina **inteligencia artificial avanzada** con **blockchain multi-red** para crear la primera plataforma descentralizada de NFTs generados por IA.

### 🌟 **Características Principales**

- 🧠 **IA Generativa**: Creación automática de NFTs únicos
- ⚡ **Multi-Blockchain**: Algorand, Solana, Ethereum
- 🎨 **Multimedia**: Texto, imagen, audio y video generados por IA
- 🔗 **Descentralizado**: Sin custodia, control total del usuario
- 🚀 **Escalable**: Arquitectura preparada para millones de NFTs

## 🚀 **INSTALACIÓN RÁPIDA**

### **Prerrequisitos**

```bash
# Python 3.11+
python --version

# Node.js 18+
node --version

# Git
git --version

# Docker (opcional)
docker --version
```

### **Instalación Automática**

```bash
# Clonar repositorio
git clone https://github.com/panacea-icono/kuchiuyas-nft.git
cd kuchiuyas-nft

# Ejecutar instalación automática
./scripts/install.sh
```

### **Bots Multicanal (Nuevo)**

```bash
# Desarrollo Local (Docker)
cp env.local.example .env
# Editar .env con tus tokens
./run-local.sh

# Despliegue en Render
# 1. Conectar repo a Render
# 2. Crear servicios desde render.yaml  
# 3. Configurar tokens en RENDER_TOKENS.md
```

### **Instalación Manual**

```bash
# 1. Configurar Python
python3.11 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# 2. Configurar Node.js
npm install
cd frontend && npm install && cd ..

# 3. Configurar Docker
docker-compose build
docker-compose up -d

# 4. Configurar variables de entorno
cp env.example .env
# Editar .env con tus configuraciones
```

## 🔧 **CONFIGURACIÓN**

### **Variables de Entorno**

```bash
# Copiar archivo de ejemplo
cp env.example .env

# Configurar variables principales
ALGORAND_NETWORK=testnet
SOLANA_NETWORK=devnet
ETHEREUM_NETWORK=goerli
OPENAI_API_KEY=your_openai_key_here
HUGGINGFACE_API_TOKEN=your_huggingface_token_here
```

## 🎨 **GENERACIÓN DE NFTs**

### **Crear NFT Básico**

```python
from kuchiuyas.ai import NFTGenerator
from kuchiuyas.blockchain import AlgorandClient

# Inicializar generador
generator = NFTGenerator()

# Generar NFT
nft = await generator.generate_nft(
    prompt="Un cerdo libertario con sombrero de revolucionario",
    style="libertario_picaro",
    blockchain="algorand"
)

# Mint en Algorand
client = AlgorandClient()
asset_id = await client.mint_nft(nft)
```

## 🧪 **TESTING**

### **Ejecutar Tests**

```bash
# Tests de Python
python -m pytest tests/ -v

# Tests de Node.js
npm test

# Tests de integración
docker-compose -f docker-compose.test.yml up --abort-on-container-exit
```

## 🚀 **DESPLIEGUE**

### **Desarrollo Local**

```bash
# Iniciar todos los servicios
docker-compose up -d

# Ver logs
docker-compose logs -f

# Parar servicios
docker-compose down
```

### **Producción**

```bash
# Heroku
git push heroku main

# Docker
docker build -t kuchiuyas:latest .
docker run -p 8000:8000 kuchiuyas:latest
```

## 📊 **ESTADÍSTICAS DEL PROYECTO**

| Métrica | Valor |
|---------|-------|
| **📁 Directorios** | 50+ |
| **📄 Archivos** | 200+ |
| **🧠 Módulos AI** | 10+ |
| **⚡ Integraciones Blockchain** | 15+ |
| **🎨 Generadores de Contenido** | 8+ |
| **🔧 Scripts de Automatización** | 20+ |
| **📚 Documentación** | Completa |

## 🔗 **INTEGRACIONES**

### **Blockchain**

- ⚡ **Algorand**: Blockchain principal
- 🔗 **Solana**: Alta velocidad
- 🌐 **Ethereum**: Ecosistema maduro
- 📊 **IPFS**: Almacenamiento descentralizado

### **IA y Multimedia**

- 🧠 **OpenAI GPT-4**: Generación de texto
- 🎨 **Stable Diffusion**: Generación de imágenes
- 🔊 **ElevenLabs**: Síntesis de voz
- 🎬 **Text2Video**: Generación de video

## 🤝 **CONTRIBUCIÓN**

### **Cómo Contribuir**

1. **Fork** del repositorio
2. **Crear rama** feature: `git checkout -b feature/nueva-funcionalidad`
3. **Commit** cambios: `git commit -m 'Agregar nueva funcionalidad'`
4. **Push** a la rama: `git push origin feature/nueva-funcionalidad`
5. **Crear Pull Request**

## 📄 **LICENCIA**

Este proyecto está bajo la licencia **MIT**. Ver [LICENSE](LICENSE) para más detalles.

---

### 🎯 Kuchiuyas: NFTs inteligentes, libertad descentralizada, futuro asegurado! 🚀

*Última actualización: 30 de Agosto, 2025*  
*Versión: 1.0.0*  
*Estado: 🚀 Production Ready*
