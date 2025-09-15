#!/bin/bash

# Script para sincronizar repositorios de Kuchiuyas con Hostinger
set -e

echo "🚀 Iniciando sincronización con Hostinger..."

# Configuración
HOSTINGER_HOST="u485132360@145.223.89.50"
HOSTINGER_PORT="65002"
HOSTINGER_PATH="~/kuchiuyas-ecosystem"
LOCAL_PATH="/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos/kuchiuyas-ecosystem"

# Función para sincronizar un directorio
sync_repo() {
    local repo_name=$1
    local local_repo_path="$LOCAL_PATH/$repo_name"
    local remote_repo_path="$HOSTINGER_PATH/$repo_name"
    
    echo "📁 Sincronizando $repo_name..."
    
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
    
    echo "✅ $repo_name sincronizado"
}

# Sincronizar todos los repositorios
echo "🔄 Sincronizando repositorios..."

# Verificar que los repositorios locales existen
if [ -d "kuchiuyasM" ]; then
    sync_repo "kuchiuyasM"
else
    echo "⚠️  kuchiuyasM no encontrado localmente"
fi

if [ -d "REDES" ]; then
    sync_repo "REDES"
else
    echo "⚠️  REDES no encontrado localmente"
fi

if [ -d "kuchiuyas" ]; then
    sync_repo "kuchiuyas"
else
    echo "⚠️  kuchiuyas no encontrado localmente"
fi

# Sincronizar el proyecto Facebook-telegram-Docker-bot
if [ -d "../Facebook-telegram-Docker-bot" ]; then
    echo "📁 Sincronizando Facebook-telegram-Docker-bot..."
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
    
    echo "✅ Facebook-telegram-Docker-bot sincronizado"
else
    echo "⚠️  Facebook-telegram-Docker-bot no encontrado localmente"
fi

echo "🎉 Sincronización completada!"
echo "📋 Verificando en Hostinger..."

# Verificar sincronización
ssh -p $HOSTINGER_PORT $HOSTINGER_HOST "ls -la $HOSTINGER_PATH/"

echo "✨ Proceso completado exitosamente!"
