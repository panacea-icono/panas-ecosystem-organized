#!/bin/bash

# Script simplificado para sincronizar con Hostinger usando alias SSH
set -e

echo "🚀 Sincronizando ecosistema Kuchiuyas con Hostinger..."

# Función para sincronizar un directorio
sync_repo() {
    local repo_name=$1
    local local_repo_path="./$repo_name"
    local remote_repo_path="~/kuchiuyas-ecosystem/$repo_name"
    
    echo "📁 Sincronizando $repo_name..."
    
    # Crear directorio en Hostinger si no existe
    ssh hostinger "mkdir -p $remote_repo_path"
    
    # Sincronizar archivos (excluyendo .git)
    rsync -avz --delete \
        --exclude='.git' \
        --exclude='node_modules' \
        --exclude='.env' \
        --exclude='*.log' \
        --exclude='.DS_Store' \
        -e "ssh" \
        "$local_repo_path/" \
        "hostinger:$remote_repo_path/"
    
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
    ssh hostinger "mkdir -p ~/kuchiuyas-ecosystem/Facebook-telegram-Docker-bot"
    
    rsync -avz --delete \
        --exclude='.git' \
        --exclude='node_modules' \
        --exclude='.env' \
        --exclude='*.log' \
        --exclude='.DS_Store' \
        -e "ssh" \
        "../Facebook-telegram-Docker-bot/" \
        "hostinger:~/kuchiuyas-ecosystem/Facebook-telegram-Docker-bot/"
    
    echo "✅ Facebook-telegram-Docker-bot sincronizado"
else
    echo "⚠️  Facebook-telegram-Docker-bot no encontrado localmente"
fi

echo "🎉 Sincronización completada!"
echo "📋 Verificando en Hostinger..."

# Verificar sincronización
ssh hostinger "ls -la ~/kuchiuyas-ecosystem/"

echo "✨ Proceso completado exitosamente!"
