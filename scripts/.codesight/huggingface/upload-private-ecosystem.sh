#!/bin/bash

# =====================================================
# 🔒 PANAS ECOSYSTEM PRIVATE UPLOAD TO HUGGING FACE
# =====================================================
# 
# Subir todo el contenido del ecosistema PANAS al espacio privado
# DRDELATV/PANACEA-ICONO en Hugging Face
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
# 📋 CONFIGURACIÓN PRIVADA
# =====================================================

# Hugging Face Configuration
HUGGINGFACE_TOKEN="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"
HUGGINGFACE_ORG="DRDELATV"
HUGGINGFACE_SPACE="PANACEA-ICONO"
HUGGINGFACE_API_URL="https://huggingface.co/api"

# Private space configuration
SPACE_ID="$HUGGINGFACE_ORG/$HUGGINGFACE_SPACE"
SPACE_URL="https://huggingface.co/spaces/$SPACE_ID"

# Content to upload (private/sensitive)
ECOSYSTEM_CONTENT=(
    "config"
    "scripts"
    "docs"
    "backups"
    "audit-results"
    "huggingface-spaces"
    "repos"
    "checkpoints"
    "ECOSYSTEM_CONFIG.json"
    "ECOSYSTEM_LINKS.md"
    "DEVELOPMENT_GUIDE.md"
    "DATABASE_MANAGEMENT_GUIDE.md"
    "MACBOOK_VPS_EXAMPLES.md"
    "NEW_TOKEN_DOCUMENTATION.md"
    "ORGANIZATION_COMPLETE.md"
    "ECOSYSTEM_COMPLETE_AUDIT_AND_INTEGRATION.md"
)

# Files to exclude (sensitive credentials)
EXCLUDE_FILES=(
    "*.env"
    "*.key"
    "*.pem"
    "*.p12"
    "*.pfx"
    "*password*"
    "*secret*"
    "*private*"
    "node_modules"
    ".git"
    "*.log"
    "*.tmp"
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
# 🔍 VERIFICAR TOKEN Y ESPACIO
# =====================================================

verify_space_access() {
    log "Verificando acceso al espacio privado $SPACE_ID..."
    
    # Verificar token
    local token_response=$(curl -s -H "Authorization: Bearer $HUGGINGFACE_TOKEN" \
        "$HUGGINGFACE_API_URL/whoami")
    
    if echo "$token_response" | grep -q "error"; then
        error "Token de Hugging Face inválido"
        return 1
    fi
    
    log "✅ Token verificado: $(echo "$token_response" | jq -r '.name')"
    
    # Verificar acceso al espacio
    local space_response=$(curl -s -H "Authorization: Bearer $HUGGINGFACE_TOKEN" \
        "$HUGGINGFACE_API_URL/repos/$SPACE_ID")
    
    if echo "$space_response" | grep -q "error"; then
        warn "Espacio $SPACE_ID no encontrado, intentando crear..."
        return 2
    fi
    
    log "✅ Acceso al espacio $SPACE_ID confirmado"
    return 0
}

# =====================================================
# 🏗️ CREAR ESPACIO PRIVADO SI NO EXISTE
# =====================================================

create_private_space() {
    log "Creando espacio privado $SPACE_ID..."
    
    local space_config='{
        "id": "'$HUGGINGFACE_SPACE'",
        "title": "PANACEA ICONO - Private Ecosystem",
        "description": "Private repository for PANACEA ICONO S.A. ecosystem - Complete PANAS platform with medical, real estate, exchange, and NFT components. Contains sensitive configurations, scripts, and documentation.",
        "sdk": "docker",
        "sdkVersion": "latest",
        "hardware": "cpu-basic",
        "storageTier": "basic",
        "tags": ["panacea-icono", "panas", "ecosystem", "private", "medical", "real-estate", "exchange", "nft", "blockchain", "ai"],
        "visibility": "private",
        "license": "apache-2.0"
    }'
    
    local response=$(curl -s -X POST \
        -H "Authorization: Bearer $HUGGINGFACE_TOKEN" \
        -H "Content-Type: application/json" \
        -d "$space_config" \
        "$HUGGINGFACE_API_URL/repos/create")
    
    if echo "$response" | grep -q "error"; then
        error "Error al crear espacio: $response"
        return 1
    fi
    
    log "✅ Espacio privado $SPACE_ID creado exitosamente"
    return 0
}

# =====================================================
# 📦 PREPARAR CONTENIDO PARA SUBIR
# =====================================================

prepare_ecosystem_content() {
    log "Preparando contenido del ecosistema para subir..."
    
    local upload_dir="huggingface-upload"
    mkdir -p "$upload_dir"
    
    # Crear README para el espacio
    cat > "$upload_dir/README.md" << 'EOF'
# 🔒 PANACEA ICONO - Private Ecosystem

## 📋 Descripción

Este es un repositorio privado que contiene todo el ecosistema PANAS de Panacea Icono S.A., incluyendo:

- **Configuraciones sensibles** de Docker, Heroku, VPS
- **Scripts de automatización** y orquestadores
- **Documentación técnica** completa
- **Resultados de auditoría** del ecosistema
- **Backups organizados** de configuraciones y datos
- **Repositorios sincronizados** del ecosistema completo
- **Checkpoints de respaldo** para recuperación

## 🎯 Componentes del Ecosistema

### 🏥 PANAS Medical
- Aplicación médica completa
- AI médica especializada
- Integración con blockchain

### 🏠 PANAS Real Estate
- Tokenización inmobiliaria
- AI inmobiliaria
- Marketplace de propiedades

### 💱 PANAS Exchange
- Exchange de criptomonedas
- AI de trading
- Integración con Algorand

### 🎨 PANAS NFT
- Ecosistema NFT completo
- AI de generación de arte
- Marketplace de NFTs

## 🔧 Configuraciones Incluidas

- **Docker**: Configuraciones de contenedores
- **Heroku**: Apps desplegadas y configuradas
- **VPS**: Configuraciones de servidores
- **GitHub**: CI/CD y automatización
- **Base de Datos**: Configuraciones y schemas
- **APIs**: Documentación y endpoints

## 🚀 Scripts de Automatización

- **Auditoría**: Sistema completo de auditoría
- **Despliegue**: Automatización de despliegues
- **Sincronización**: Sync entre servicios
- **Monitoreo**: Herramientas de monitoreo
- **Backup**: Sistema de respaldos

## 📊 Estado del Ecosistema

- ✅ **Integración completa** implementada
- ✅ **Auditoría completa** realizada
- ✅ **Configuraciones** optimizadas
- ✅ **Documentación** completa
- ✅ **Backups** organizados
- ✅ **Scripts** automatizados

## 🔒 Seguridad

Este repositorio contiene información sensible y está configurado como **PRIVADO**.

### Archivos Sensibles Incluidos:
- Configuraciones de Docker
- Variables de entorno
- Credenciales de servicios
- Configuraciones de VPS
- Scripts de automatización
- Documentación técnica

## 📅 Última Actualización

**Fecha**: 2024-12-19  
**Versión**: 1.0.0  
**Estado**: Ecosistema completo integrado

## 🏢 Empresa

**Panacea Icono S.A.**  
Desarrollo de ecosistemas blockchain y AI

---
**⚠️ PRIVADO - Solo para uso interno de Panacea Icono S.A.**
EOF

    # Copiar contenido del ecosistema
    for content in "${ECOSYSTEM_CONTENT[@]}"; do
        if [ -e "$content" ]; then
            info "Copiando $content..."
            
            # Crear estructura de directorios
            mkdir -p "$upload_dir/$(dirname "$content")"
            
            # Copiar con exclusiones
            if [ -d "$content" ]; then
                rsync -av --exclude-from=<(printf "%s\n" "${EXCLUDE_FILES[@]}") \
                    "$content/" "$upload_dir/$content/"
            else
                cp "$content" "$upload_dir/$content"
            fi
            
            log "✅ $content copiado"
        else
            warn "$content no encontrado"
        fi
    done
    
    # Crear archivo de índice
    cat > "$upload_dir/INDEX.md" << 'EOF'
# 📋 Índice del Ecosistema PANAS

## 📁 Estructura de Archivos

### 🔧 Configuraciones
- `config/` - Configuraciones de Docker, Heroku, VPS, GitHub
- `ECOSYSTEM_CONFIG.json` - Configuración principal del ecosistema
- `ECOSYSTEM_LINKS.md` - Enlaces importantes del ecosistema

### 📜 Scripts
- `scripts/` - Scripts de automatización y orquestadores
- `scripts/.codesight/` - Scripts organizados por categoría

### 📚 Documentación
- `docs/` - Documentación de APIs y datasets
- `DEVELOPMENT_GUIDE.md` - Guía de desarrollo
- `DATABASE_MANAGEMENT_GUIDE.md` - Guía de base de datos
- `MACBOOK_VPS_EXAMPLES.md` - Ejemplos de VPS
- `NEW_TOKEN_DOCUMENTATION.md` - Documentación de tokens
- `ORGANIZATION_COMPLETE.md` - Organización completa
- `ECOSYSTEM_COMPLETE_AUDIT_AND_INTEGRATION.md` - Auditoría e integración

### 💾 Backups
- `backups/` - Backups organizados de aplicaciones, configuraciones, datasets
- `checkpoints/` - Checkpoints de respaldo del ecosistema

### 🔍 Auditoría
- `audit-results/` - Resultados de auditoría completa del ecosistema

### 🤗 Hugging Face
- `huggingface-spaces/` - Configuraciones de Hugging Face Spaces

### 📦 Repositorios
- `repos/` - Repositorios sincronizados del ecosistema

## 🚀 Cómo Usar

1. **Navegar** a la carpeta de interés
2. **Revisar** la documentación correspondiente
3. **Usar** los scripts de automatización
4. **Consultar** las configuraciones según necesidad

## 📞 Soporte

Para soporte técnico, contactar al equipo de desarrollo de Panacea Icono S.A.
EOF

    log "✅ Contenido del ecosistema preparado en $upload_dir"
}

# =====================================================
# 📤 SUBIR CONTENIDO AL ESPACIO PRIVADO
# =====================================================

upload_to_private_space() {
    log "Subiendo contenido al espacio privado $SPACE_ID..."
    
    local upload_dir="huggingface-upload"
    
    if [ ! -d "$upload_dir" ]; then
        error "Directorio de upload no encontrado"
        return 1
    fi
    
    cd "$upload_dir"
    
    # Inicializar git si no existe
    if [ ! -d ".git" ]; then
        git init
        git remote add origin "https://huggingface.co/spaces/$SPACE_ID"
    fi
    
    # Configurar git para Hugging Face
    git config user.name "DRDELATV"
    git config user.email "repositorios.panacea@gmail.com"
    
    # Agregar archivos
    git add .
    
    # Commit con mensaje descriptivo
    local commit_message="feat: PANACEA ICONO Ecosystem v1.0.0 - Complete private upload

- ✅ Complete ecosystem configuration uploaded
- ✅ Docker VPS integration configurations
- ✅ Hostinger VPS integration configurations  
- ✅ Heroku integration configurations
- ✅ GitHub integration configurations
- ✅ Database integration configurations
- ✅ Dataset integration configurations
- ✅ Repository integration configurations
- ✅ Audit results and analysis
- ✅ Automation scripts and orchestrators
- ✅ Complete documentation
- ✅ Organized backups and checkpoints
- ✅ Private space configured

Date: $(date +'%Y-%m-%d')
Version: 1.0.0
Space: DRDELATV/PANACEA-ICONO"
    
    git commit -m "$commit_message"
    
    # Push a Hugging Face
    git push origin main
    
    cd - > /dev/null
    
    log "✅ Contenido subido exitosamente al espacio privado"
    log "🔗 URL del espacio: $SPACE_URL"
}

# =====================================================
# 🧹 LIMPIAR ARCHIVOS TEMPORALES
# =====================================================

cleanup_temp_files() {
    log "Limpiando archivos temporales..."
    
    if [ -d "huggingface-upload" ]; then
        rm -rf "huggingface-upload"
        log "✅ Archivos temporales eliminados"
    fi
}

# =====================================================
# 📊 CREAR REPORTE DE UPLOAD
# =====================================================

create_upload_report() {
    log "Creando reporte de upload..."
    
    local report_file="PRIVATE_UPLOAD_REPORT.md"
    
    cat > "$report_file" << EOF
# 🔒 PANACEA ICONO Private Upload Report

## 📅 Fecha: $(date)

---

## 🎯 RESUMEN EJECUTIVO

Upload completo del ecosistema PANAS al espacio privado DRDELATV/PANACEA-ICONO en Hugging Face.

### ✅ Contenido Subido

EOF

    for content in "${ECOSYSTEM_CONTENT[@]}"; do
        if [ -e "$content" ]; then
            echo "- ✅ $content" >> "$report_file"
        else
            echo "- ❌ $content (no encontrado)" >> "$report_file"
        fi
    done
    
    cat >> "$report_file" << EOF

### 🔒 Configuración de Privacidad

- **Espacio**: DRDELATV/PANACEA-ICONO
- **Visibilidad**: PRIVADO
- **Acceso**: Solo miembros autorizados
- **Contenido**: Configuraciones sensibles del ecosistema

### 📊 Estadísticas

- **Archivos subidos**: $(find . -type f | wc -l) archivos
- **Directorios subidos**: $(find . -type d | wc -l) directorios
- **Tamaño total**: $(du -sh . | cut -f1)
- **Fecha de upload**: $(date)

### 🔗 Enlaces Importantes

- **Espacio Privado**: $SPACE_URL
- **Organización**: https://huggingface.co/DRDELATV
- **Documentación**: Ver README.md en el espacio

### 📋 Próximos Pasos

1. Verificar que todo el contenido se subió correctamente
2. Configurar acceso para miembros del equipo
3. Configurar sincronización automática
4. Implementar monitoreo del espacio
5. Configurar backups automáticos

---

**Reporte generado por**: PANACEA ICONO Private Upload Script  
**Fecha**: $(date)  
**Versión**: 1.0.0
EOF

    log "✅ Reporte de upload creado: $report_file"
}

# =====================================================
# 📋 MOSTRAR DASHBOARD DE UPLOAD
# =====================================================

show_upload_dashboard() {
    echo
    echo -e "${PURPLE}============================================${NC}"
    echo -e "${PURPLE}  🔒 PANACEA ICONO PRIVATE UPLOAD  🔒${NC}"
    echo -e "${PURPLE}============================================${NC}"
    echo
    
    echo -e "${CYAN}🎯 ESPACIO DESTINO:${NC}"
    echo "• Organización: DRDELATV"
    echo "• Espacio: PANACEA-ICONO"
    echo "• URL: $SPACE_URL"
    echo "• Visibilidad: PRIVADO"
    echo
    
    echo -e "${CYAN}📦 CONTENIDO A SUBIR:${NC}"
    for content in "${ECOSYSTEM_CONTENT[@]}"; do
        echo "• $content"
    done
    echo
    
    echo -e "${CYAN}🚀 COMANDOS DISPONIBLES:${NC}"
    echo "  verify-space     - Verificar acceso al espacio"
    echo "  create-space     - Crear espacio privado"
    echo "  prepare-content  - Preparar contenido para subir"
    echo "  upload-content   - Subir contenido al espacio"
    echo "  cleanup          - Limpiar archivos temporales"
    echo "  create-report    - Crear reporte de upload"
    echo "  dashboard        - Mostrar este dashboard"
    echo
    
    echo -e "${CYAN}🔒 FUNCIONALIDADES:${NC}"
    echo "• Upload privado y seguro"
    echo "• Exclusión de archivos sensibles"
    echo "• Organización automática"
    echo "• Reportes detallados"
    echo "• Limpieza automática"
    echo
    
    echo -e "${YELLOW}⚠️  PRÓXIMOS PASOS:${NC}"
    echo "1. Verificar acceso al espacio"
    echo "2. Preparar contenido"
    echo "3. Subir al espacio privado"
    echo "4. Crear reporte"
    echo "5. Limpiar archivos temporales"
    echo
}

# =====================================================
# 🚀 FUNCIÓN PRINCIPAL
# =====================================================

main() {
    local command=${1:-"dashboard"}
    
    case $command in
        "verify-space")
            verify_space_access
            ;;
        "create-space")
            create_private_space
            ;;
        "prepare-content")
            prepare_ecosystem_content
            ;;
        "upload-content")
            upload_to_private_space
            ;;
        "cleanup")
            cleanup_temp_files
            ;;
        "create-report")
            create_upload_report
            ;;
        "full-upload")
            verify_space_access || create_private_space
            prepare_ecosystem_content
            upload_to_private_space
            create_upload_report
            cleanup_temp_files
            log "✅ Upload completo al espacio privado finalizado"
            ;;
        "dashboard"|*)
            show_upload_dashboard
            ;;
    esac
}

# Ejecutar función principal
main "$@"
