#!/bin/bash

# Script para activar el tema y plugin de Kuchiuyas en WordPress
set -e

echo "🎨 Activando tema y plugin de Kuchiuyas en WordPress..."

# Activar el child theme
echo "📱 Activando child theme..."
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp theme activate kuchiuyas-child-theme"

# Activar el plugin de IA
echo "🤖 Activando plugin de IA..."
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp plugin activate kuchiuyas-ai-integration"

# Crear algunas páginas de ejemplo
echo "📄 Creando páginas de ejemplo..."
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp post create --post_type=page --post_title='Herramientas de IA' --post_content='[kuchiuyas_ai_generator type=\"text\" model=\"gpt2\" title=\"Generador de Texto\"]' --post_status=publish"

ssh hostinger "cd domains/kuchiuyas.com/public_html && wp post create --post_type=page --post_title='Generador de Imágenes' --post_content='[kuchiuyas_ai_generator type=\"image\" model=\"stabilityai/stable-diffusion-2-1\" title=\"Generador de Imágenes\"]' --post_status=publish"

# Crear algunos proyectos de IA de ejemplo
echo "🚀 Creando proyectos de IA de ejemplo..."
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp post create --post_type=ai_projects --post_title='Chatbot Inteligente' --post_content='Un chatbot avanzado que utiliza IA para responder preguntas y mantener conversaciones naturales.' --post_status=publish"

ssh hostinger "cd domains/kuchiuyas.com/public_html && wp post create --post_type=ai_projects --post_title='Generador de Contenido' --post_content='Sistema de IA que genera contenido automáticamente para blogs, redes sociales y marketing.' --post_status=publish"

# Crear algunos servicios de ejemplo
echo "🛠️ Creando servicios de ejemplo..."
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp post create --post_type=kuchiuyas_services --post_title='Consultoría en IA' --post_content='Servicios de consultoría para implementar soluciones de inteligencia artificial en tu empresa.' --post_status=publish"

ssh hostinger "cd domains/kuchiuyas.com/public_html && wp post create --post_type=kuchiuyas_services --post_title='Desarrollo de Bots' --post_title='Desarrollo de Bots' --post_content='Desarrollo de bots personalizados para Telegram, WhatsApp y otras plataformas.' --post_status=publish"

# Configurar el menú
echo "📋 Configurando menú..."
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp menu create 'Kuchiuyas Main Menu'"

# Agregar páginas al menú
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp menu item add-post kuchiuyas-main-menu 1"
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp menu item add-post kuchiuyas-main-menu 2"
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp menu item add-post kuchiuyas-main-menu 3"

# Asignar menú a la ubicación
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp menu location assign kuchiuyas-main-menu kuchiuyas-primary"

# Limpiar cache
echo "🧹 Limpiando cache..."
ssh hostinger "cd domains/kuchiuyas.com/public_html && wp cache flush"

echo "✅ ¡Tema y plugin activados exitosamente!"
echo ""
echo "🌐 Tu sitio web está listo en: https://kuchiuyas.com"
echo "🔧 Panel de administración: https://kuchiuyas.com/wp-admin"
echo "🤖 Configuración de IA: https://kuchiuyas.com/wp-admin/admin.php?page=kuchiuyas-ai"
echo ""
echo "📋 Próximos pasos:"
echo "1. Configurar las claves de API en el panel de administración"
echo "2. Personalizar el contenido y diseño"
echo "3. Probar las funcionalidades de IA"
echo "4. Configurar WooCommerce para e-commerce"
