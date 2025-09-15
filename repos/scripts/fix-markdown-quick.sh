#!/bin/bash

# =============================================================================
# Script Rápido para Corregir Errores de Markdownlint
# PANAS Ecosystem - Panacea Icono S.A.
# =============================================================================

# Colores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🔧 Corrección Rápida de Markdownlint${NC}"

# Función para corregir un archivo
fix_file() {
    local file="$1"
    echo -e "${BLUE}Procesando: $file${NC}"
    
    # Crear backup
    cp "$file" "${file}.backup"
    
    # Aplicar correcciones básicas con sed y awk
    awk '
    BEGIN { prev_empty = 1; prev_line = "" }
    {
        current_line = $0
        is_empty = (length(current_line) == 0)
        is_heading = (match(current_line, /^#+ /))
        is_list_item = (match(current_line, /^[\s]*[-*+]\s/) || match(current_line, /^[\s]*[0-9]+\.\s/))
        is_fence = (match(current_line, /^```/))
        
        # Agregar línea en blanco antes de encabezados si es necesario
        if (is_heading && !prev_empty && prev_line != "") {
            print ""
        }
        
        # Agregar línea en blanco antes de listas si es necesario
        if (is_list_item && !prev_empty && prev_line != "" && !is_heading) {
            print ""
        }
        
        # Agregar línea en blanco antes de bloques de código
        if (is_fence && !prev_empty && prev_line != "") {
            print ""
        }
        
        # Limpiar puntuación final en encabezados
        if (is_heading) {
            gsub(/[.!?]+$/, "", current_line)
        }
        
        # Especificar lenguaje en bloques de código vacíos
        if (match(current_line, /^```$/) && !match(current_line, /^```[a-zA-Z]/)) {
            current_line = "```text"
        }
        
        print current_line
        prev_line = current_line
        prev_empty = is_empty
    }
    END { print "" }  # Asegurar nueva línea al final
    ' "$file" > "${file}.tmp"
    
    mv "${file}.tmp" "$file"
    echo -e "${GREEN}✅ Corregido: $file${NC}"
}

# Procesar argumentos
if [[ $# -eq 0 ]]; then
    # Sin argumentos: procesar todos los README.md del directorio actual
    for file in README.md *.md; do
        if [[ -f "$file" ]]; then
            fix_file "$file"
        fi
    done
else
    # Con argumentos: procesar archivos especificados
    for file in "$@"; do
        if [[ -f "$file" ]]; then
            fix_file "$file"
        else
            echo "Archivo no encontrado: $file"
        fi
    done
fi

echo -e "${GREEN}🎉 Proceso completado${NC}"
