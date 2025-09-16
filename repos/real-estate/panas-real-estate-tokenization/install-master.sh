#!/bin/bash

# Script maestro de instalación para VPS Hostinger
# PANAS Real Estate Tokenization

echo "🚀 PANAS Real Estate Tokenization - Instalación Maestra"
echo "======================================================"
echo ""

# Verificar si se está ejecutando como root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Este script debe ejecutarse como root"
    echo "   Usa: sudo ./install-master.sh"
    exit 1
fi

# Verificar conexión a internet
echo "🌐 Verificando conexión a internet..."
if ! ping -c 1 google.com &> /dev/null; then
    echo "❌ No hay conexión a internet"
    exit 1
fi
echo "✅ Conexión a internet OK"

# Mostrar información del sistema
echo ""
echo "💻 Información del sistema:"
echo "   - OS: $(lsb_release -d | cut -f2)"
echo "   - Kernel: $(uname -r)"
echo "   - Arquitectura: $(uname -m)"
echo "   - Memoria: $(free -h | awk 'NR==2{print $2}')"
echo "   - Disco: $(df -h / | awk 'NR==2{print $2}')"
echo ""

# Confirmar instalación
read -p "¿Continuar con la instalación? (y/n): " confirm
if [ "$confirm" != "y" ]; then
    echo "❌ Instalación cancelada"
    exit 1
fi

echo ""
echo "🔧 Iniciando instalación..."
echo ""

# Ejecutar script de instalación base
echo "📦 Paso 1/4: Instalando dependencias del sistema..."
./install-vps.sh

if [ $? -ne 0 ]; then
    echo "❌ Error en la instalación base"
    exit 1
fi

echo ""
echo "✅ Instalación base completada"
echo ""

# Ejecutar script de configuración
echo "⚙️ Paso 2/4: Configurando la aplicación..."
sudo -u panas bash -c "cd /opt/panas-real-estate && ./setup-vps.sh"

if [ $? -ne 0 ]; then
    echo "❌ Error en la configuración"
    exit 1
fi

echo ""
echo "✅ Configuración completada"
echo ""

# Ejecutar script de despliegue
echo "🚀 Paso 3/4: Desplegando la aplicación..."
./deploy-vps.sh

if [ $? -ne 0 ]; then
    echo "❌ Error en el despliegue"
    exit 1
fi

echo ""
echo "✅ Despliegue completado"
echo ""

# Preguntar sobre configuración de blockchain
echo "🔗 Paso 4/4: Configuración de blockchain"
read -p "¿Quieres configurar las credenciales de blockchain ahora? (y/n): " configure_blockchain

if [ "$configure_blockchain" = "y" ]; then
    echo "🔧 Configurando blockchain..."
    sudo -u panas bash -c "cd /opt/panas-real-estate && ./configure-blockchain.sh"
    
    if [ $? -ne 0 ]; then
        echo "⚠️ Error en la configuración de blockchain (puedes hacerlo después)"
    else
        echo "✅ Blockchain configurado"
    fi
else
    echo "⏭️ Saltando configuración de blockchain"
fi

echo ""
echo "🎉 ¡Instalación completada!"
echo ""

# Mostrar información final
echo "📊 Información del sistema:"
echo "   - IP del servidor: 31.97.166.138"
echo "   - Puerto de la aplicación: 5000"
echo "   - Puerto HTTP: 80"
echo "   - Puerto HTTPS: 443"
echo ""

echo "🔗 URLs de acceso:"
echo "   - Aplicación: http://31.97.166.138"
echo "   - API: http://31.97.166.138/api"
echo "   - Health Check: http://31.97.166.138/api/health"
echo ""

echo "🛠️ Comandos útiles:"
echo "   - Ver estado: pm2 status"
echo "   - Ver logs: pm2 logs panas-real-estate"
echo "   - Reiniciar: pm2 restart panas-real-estate"
echo "   - Monitoreo: ./monitor-vps.sh"
echo ""

echo "📝 Próximos pasos:"
echo "   1. Configura las variables de entorno en /opt/panas-real-estate/.env"
echo "   2. Agrega tus credenciales de Algorand y TON"
echo "   3. Configura un dominio si lo deseas"
echo "   4. Prueba la aplicación en http://31.97.166.138"
echo ""

echo "📚 Documentación:"
echo "   - VPS Deployment: VPS-DEPLOYMENT.md"
echo "   - API Documentation: README.md"
echo ""

echo "🎯 ¡Tu sistema de tokenización inmobiliaria está listo!"
echo ""

# Mostrar estado final
echo "📊 Estado actual del sistema:"
pm2 status 2>/dev/null || echo "   - PM2 no disponible"

echo ""
echo "🔍 Para ver el estado completo:"
echo "   ./monitor-vps.sh"
echo ""

echo "======================================================"
echo "🚀 Instalación completada exitosamente"
echo "======================================================"
