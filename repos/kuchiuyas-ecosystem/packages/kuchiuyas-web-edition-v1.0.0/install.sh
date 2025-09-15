#!/bin/bash

# 🎉 Kuchiuyas Web Edition v1.0.0 - Instalador Automático
# Desarrollado por: Panacea Icono S.A.
# Fecha: 15 de Septiembre, 2025

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Función para imprimir mensajes con colores
print_message() {
    echo -e "${2}${1}${NC}"
}

print_header() {
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                    🎉 KUCHIUYAS WEB EDITION                  ║"
    echo "║                        v1.0.0 - INSTALADOR                  ║"
    echo "║                                                              ║"
    echo "║              Desarrollado por: Panacea Icono S.A.            ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Función para verificar dependencias
check_dependencies() {
    print_message "🔍 Verificando dependencias..." $BLUE
    
    # Verificar si WordPress está instalado
    if [ ! -f "wp-config.php" ]; then
        print_message "❌ Error: No se encontró wp-config.php. Asegúrate de estar en el directorio raíz de WordPress." $RED
        exit 1
    fi
    
    # Verificar si WP-CLI está disponible
    if ! command -v wp &> /dev/null; then
        print_message "⚠️  Advertencia: WP-CLI no está instalado. Algunas funciones automáticas no estarán disponibles." $YELLOW
    fi
    
    # Verificar permisos
    if [ ! -w "wp-content/themes" ] || [ ! -w "wp-content/plugins" ]; then
        print_message "❌ Error: No tienes permisos de escritura en wp-content/themes o wp-content/plugins" $RED
        exit 1
    fi
    
    print_message "✅ Dependencias verificadas correctamente" $GREEN
}

# Función para instalar el tema
install_theme() {
    print_message "🎨 Instalando Kuchiuyas Child Theme..." $BLUE
    
    # Crear directorio del tema si no existe
    mkdir -p wp-content/themes/kuchiuyas-child-theme
    
    # Copiar archivos del tema
    cp -r theme-development/kuchiuyas-child-theme/* wp-content/themes/kuchiuyas-child-theme/
    
    # Verificar instalación
    if [ -f "wp-content/themes/kuchiuyas-child-theme/style.css" ]; then
        print_message "✅ Tema instalado correctamente" $GREEN
    else
        print_message "❌ Error al instalar el tema" $RED
        exit 1
    fi
}

# Función para instalar el plugin
install_plugin() {
    print_message "🤖 Instalando Kuchiuyas AI Integration Plugin..." $BLUE
    
    # Crear directorio del plugin si no existe
    mkdir -p wp-content/plugins/kuchiuyas-ai-integration
    
    # Copiar archivos del plugin
    cp -r plugins-custom/kuchiuyas-ai-integration/* wp-content/plugins/kuchiuyas-ai-integration/
    
    # Verificar instalación
    if [ -f "wp-content/plugins/kuchiuyas-ai-integration/kuchiuyas-ai-integration.php" ]; then
        print_message "✅ Plugin instalado correctamente" $GREEN
    else
        print_message "❌ Error al instalar el plugin" $RED
        exit 1
    fi
}

# Función para activar tema y plugin
activate_components() {
    print_message "⚡ Activando tema y plugin..." $BLUE
    
    # Activar tema
    if command -v wp &> /dev/null; then
        wp theme activate kuchiuyas-child-theme
        print_message "✅ Tema activado" $GREEN
    else
        print_message "⚠️  Tema instalado. Actívalo manualmente desde el panel de administración." $YELLOW
    fi
    
    # Activar plugin
    if command -v wp &> /dev/null; then
        wp plugin activate kuchiuyas-ai-integration
        print_message "✅ Plugin activado" $GREEN
    else
        print_message "⚠️  Plugin instalado. Actívalo manualmente desde el panel de administración." $YELLOW
    fi
}

# Función para configurar permisos
set_permissions() {
    print_message "🔐 Configurando permisos..." $BLUE
    
    # Establecer permisos para archivos
    find wp-content/themes/kuchiuyas-child-theme -type f -exec chmod 644 {} \;
    find wp-content/plugins/kuchiuyas-ai-integration -type f -exec chmod 644 {} \;
    
    # Establecer permisos para directorios
    find wp-content/themes/kuchiuyas-child-theme -type d -exec chmod 755 {} \;
    find wp-content/plugins/kuchiuyas-ai-integration -type d -exec chmod 755 {} \;
    
    print_message "✅ Permisos configurados correctamente" $GREEN
}

# Función para mostrar información de configuración
show_config_info() {
    print_message "📋 Información de configuración:" $CYAN
    echo ""
    echo "🌐 URLs importantes:"
    echo "   • Sitio principal: https://kuchiuyas.com"
    echo "   • Panel admin: https://kuchiuyas.com/wp-admin"
    echo "   • Configuración IA: https://kuchiuyas.com/wp-admin/admin.php?page=kuchiuyas-ai"
    echo ""
    echo "🔧 Próximos pasos:"
    echo "   1. Configurar claves de API en el panel de administración"
    echo "   2. Personalizar contenido con información específica"
    echo "   3. Probar las funcionalidades de generación de IA"
    echo "   4. Configurar productos en WooCommerce"
    echo ""
    echo "📚 Documentación:"
    echo "   • README.md - Guía completa de uso"
    echo "   • RESUMEN_EDICION_WEB_COMPLETADA.md - Resumen del proyecto"
    echo "   • COMMIT_FINAL_EXITOSO.md - Documentación técnica"
    echo ""
}

# Función para crear archivo de configuración
create_config_file() {
    print_message "📝 Creando archivo de configuración..." $BLUE
    
    cat > kuchiuyas-config.env << EOF
# Kuchiuyas Web Edition v1.0.0 - Configuración
# Desarrollado por: Panacea Icono S.A.

# URLs del sitio
SITE_URL=https://kuchiuyas.com
ADMIN_URL=https://kuchiuyas.com/wp-admin
AI_CONFIG_URL=https://kuchiuyas.com/wp-admin/admin.php?page=kuchiuyas-ai

# Configuración de APIs (configurar en WordPress)
OPENAI_API_KEY=your_openai_api_key_here
HUGGINGFACE_API_TOKEN=your_huggingface_token_here

# Configuración de Hostinger (para sincronización)
HOSTINGER_SSH_HOST=145.223.89.50
HOSTINGER_SSH_PORT=65002
HOSTINGER_SSH_USER=u485132360

# Información del paquete
PACKAGE_VERSION=1.0.0
PACKAGE_DATE=2025-09-15
PACKAGE_AUTHOR=Panacea Icono S.A.
PACKAGE_EMAIL=repositorios.panacea@gmail.com
EOF
    
    print_message "✅ Archivo de configuración creado: kuchiuyas-config.env" $GREEN
}

# Función principal
main() {
    print_header
    
    print_message "🚀 Iniciando instalación de Kuchiuyas Web Edition v1.0.0..." $GREEN
    echo ""
    
    # Verificar dependencias
    check_dependencies
    echo ""
    
    # Instalar tema
    install_theme
    echo ""
    
    # Instalar plugin
    install_plugin
    echo ""
    
    # Activar componentes
    activate_components
    echo ""
    
    # Configurar permisos
    set_permissions
    echo ""
    
    # Crear archivo de configuración
    create_config_file
    echo ""
    
    # Mostrar información de configuración
    show_config_info
    
    print_message "🎉 ¡Instalación completada exitosamente!" $GREEN
    print_message "La página web de Kuchiuyas está lista para usar." $GREEN
    echo ""
    print_message "Para más información, consulta la documentación incluida." $CYAN
}

# Ejecutar función principal
main "$@"
