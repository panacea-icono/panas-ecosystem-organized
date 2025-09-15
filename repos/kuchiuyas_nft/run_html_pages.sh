#!/bin/bash

echo "🇧🇴 EJECUTANDO PÁGINAS HTML - VAMOS AL MUNDIAL CON VASER 🇧🇴"
echo "=============================================================="

# Verificar que Python esté instalado
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 no está instalado. Instálalo primero."
    exit 1
fi

# Crear directorio temporal para servir las páginas
mkdir -p temp_html
cp *.html temp_html/

echo "📁 Páginas HTML disponibles:"
echo "• landing_mundial_vaser.html (completa)"
echo "• landing_mundial_simple.html (móvil)"
echo "• redes_sociales_mundial.html (social)"
echo "• precios_mundial.html (precios)"
echo "• holders_mundial.html (holders)"
echo ""

echo "🌐 Iniciando servidor local en puerto 8000..."
echo "📱 Abre tu navegador y ve a:"
echo "   • http://localhost:8000/landing_mundial_vaser.html"
echo "   • http://localhost:8000/landing_mundial_simple.html"
echo "   • http://localhost:8000/redes_sociales_mundial.html"
echo "   • http://localhost:8000/precios_mundial.html"
echo "   • http://localhost:8000/holders_mundial.html"
echo ""

echo "⏹️  Para detener el servidor presiona Ctrl+C"
echo ""

# Cambiar al directorio temporal y ejecutar servidor
cd temp_html
python3 -m http.server 8000
