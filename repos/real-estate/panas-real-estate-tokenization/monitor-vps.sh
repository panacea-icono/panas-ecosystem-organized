#!/bin/bash

# Script de monitoreo para VPS Hostinger
# PANAS Real Estate Tokenization

echo "📊 Monitoreo del sistema PANAS Real Estate Tokenization"
echo "=================================================="

# Función para mostrar estado del servicio
check_service() {
    local service_name="$1"
    local status=$(systemctl is-active $service_name)
    
    if [ "$status" = "active" ]; then
        echo "✅ $service_name: Activo"
    else
        echo "❌ $service_name: Inactivo"
    fi
}

# Función para mostrar uso de recursos
show_resources() {
    echo ""
    echo "💻 Recursos del sistema:"
    echo "   - CPU: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)%"
    echo "   - Memoria: $(free -h | awk 'NR==2{printf "%.1f%%", $3*100/$2}')"
    echo "   - Disco: $(df -h / | awk 'NR==2{print $5}')"
    echo "   - Uptime: $(uptime -p)"
}

# Función para mostrar logs recientes
show_logs() {
    echo ""
    echo "📝 Logs recientes de la aplicación:"
    echo "   - Últimas 10 líneas de error:"
    pm2 logs panas-real-estate --err --lines 10 --nostream
    echo ""
    echo "   - Últimas 10 líneas de output:"
    pm2 logs panas-real-estate --out --lines 10 --nostream
}

# Función para mostrar estado de la base de datos
check_database() {
    echo ""
    echo "📊 Estado de la base de datos:"
    
    # Verificar si MongoDB está corriendo
    if systemctl is-active --quiet mongod; then
        echo "✅ MongoDB: Activo"
        
        # Mostrar estadísticas de la base de datos
        echo "   - Tamaño de la base de datos:"
        mongo panas_real_estate --eval "db.stats().dataSize" --quiet
        
        echo "   - Colecciones:"
        mongo panas_real_estate --eval "db.getCollectionNames()" --quiet
        
        echo "   - Documentos por colección:"
        mongo panas_real_estate --eval "
        db.getCollectionNames().forEach(function(collection) {
            print(collection + ': ' + db[collection].countDocuments());
        });
        " --quiet
    else
        echo "❌ MongoDB: Inactivo"
    fi
}

# Función para mostrar estado de la aplicación
check_application() {
    echo ""
    echo "🚀 Estado de la aplicación:"
    
    # Verificar PM2
    if command -v pm2 &> /dev/null; then
        echo "   - Procesos PM2:"
        pm2 status
        
        echo "   - Uso de memoria por proceso:"
        pm2 list | grep panas-real-estate
    else
        echo "❌ PM2 no está instalado"
    fi
    
    # Verificar si la aplicación responde
    echo "   - Health check:"
    if curl -s http://localhost:5000/api/health > /dev/null; then
        echo "✅ Aplicación respondiendo correctamente"
    else
        echo "❌ Aplicación no responde"
    fi
}

# Función para mostrar estado de Nginx
check_nginx() {
    echo ""
    echo "🌐 Estado de Nginx:"
    
    if systemctl is-active --quiet nginx; then
        echo "✅ Nginx: Activo"
        
        # Mostrar configuración activa
        echo "   - Configuración activa:"
        nginx -T 2>/dev/null | grep -A 5 "server_name"
        
        # Mostrar estadísticas de conexiones
        echo "   - Conexiones activas:"
        curl -s http://localhost/nginx_status 2>/dev/null || echo "   - Estadísticas no disponibles"
    else
        echo "❌ Nginx: Inactivo"
    fi
}

# Función para mostrar estado de SSL
check_ssl() {
    echo ""
    echo "🔒 Estado de SSL:"
    
    if [ -f "/etc/letsencrypt/live/panas-real-estate.com/fullchain.pem" ]; then
        echo "✅ Certificado SSL encontrado"
        
        # Mostrar información del certificado
        echo "   - Información del certificado:"
        openssl x509 -in /etc/letsencrypt/live/panas-real-estate.com/fullchain.pem -text -noout | grep -A 2 "Validity"
    else
        echo "⚠️ Certificado SSL no encontrado (usando HTTP)"
    fi
}

# Función para mostrar espacio en disco
check_disk_space() {
    echo ""
    echo "💾 Espacio en disco:"
    df -h | grep -E "(Filesystem|/dev/)"
    
    echo ""
    echo "📁 Directorios más grandes:"
    du -sh /opt/panas-real-estate/* 2>/dev/null | sort -hr | head -5
}

# Función para mostrar procesos activos
show_processes() {
    echo ""
    echo "🔄 Procesos activos relacionados:"
    ps aux | grep -E "(node|mongod|nginx)" | grep -v grep
}

# Función para mostrar puertos abiertos
show_ports() {
    echo ""
    echo "🔌 Puertos abiertos:"
    netstat -tlnp | grep -E ":(80|443|5000|27017)"
}

# Función para mostrar estadísticas de red
show_network() {
    echo ""
    echo "🌐 Estadísticas de red:"
    echo "   - IP externa: $(curl -s ifconfig.me)"
    echo "   - IP local: $(hostname -I | awk '{print $1}')"
    echo "   - Conexiones activas: $(netstat -an | grep ESTABLISHED | wc -l)"
}

# Función principal
main() {
    echo "🕐 Fecha y hora: $(date)"
    echo ""
    
    # Verificar servicios del sistema
    echo "🔧 Servicios del sistema:"
    check_service "mongod"
    check_service "nginx"
    
    # Mostrar recursos
    show_resources
    
    # Verificar aplicación
    check_application
    
    # Verificar base de datos
    check_database
    
    # Verificar Nginx
    check_nginx
    
    # Verificar SSL
    check_ssl
    
    # Mostrar espacio en disco
    check_disk_space
    
    # Mostrar procesos
    show_processes
    
    # Mostrar puertos
    show_ports
    
    # Mostrar estadísticas de red
    show_network
    
    # Mostrar logs
    show_logs
    
    echo ""
    echo "=================================================="
    echo "📊 Monitoreo completado"
    echo ""
    echo "🛠️ Comandos útiles:"
    echo "   - Reiniciar aplicación: pm2 restart panas-real-estate"
    echo "   - Ver logs en tiempo real: pm2 logs panas-real-estate"
    echo "   - Reiniciar Nginx: sudo systemctl restart nginx"
    echo "   - Reiniciar MongoDB: sudo systemctl restart mongod"
    echo "   - Ver este reporte: ./monitor-vps.sh"
    echo ""
}

# Ejecutar función principal
main
