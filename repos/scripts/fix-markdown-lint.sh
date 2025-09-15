#!/bin/bash

# =============================================================================
# Script para Corregir Errores de Markdownlint Automáticamente
# PANAS Ecosystem - Panacea Icono S.A.
# =============================================================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}🔧 Script de Corrección de Markdownlint - PANAS Ecosystem${NC}"
    echo ""
    echo "Uso: $0 [OPCIONES] [ARCHIVO/DIRECTORIO]"
    echo ""
    echo "OPCIONES:"
    echo "  -h, --help              Mostrar esta ayuda"
    echo "  -a, --all               Procesar todos los archivos .md del directorio actual"
    echo "  -r, --recursive         Procesar recursivamente todos los archivos .md"
    echo "  -c, --check-only        Solo verificar errores sin corregir"
    echo "  -v, --verbose           Mostrar información detallada"
    echo "  -b, --backup            Crear backup antes de modificar archivos"
    echo ""
    echo "EJEMPLOS:"
    echo "  $0 README.md                    # Corregir un archivo específico"
    echo "  $0 -a                          # Corregir todos los .md del directorio"
    echo "  $0 -r docs/                    # Corregir recursivamente en docs/"
    echo "  $0 -c README.md                # Solo verificar errores"
    echo "  $0 -b -a                       # Corregir con backup"
    echo ""
    echo "ERRORES QUE CORRIGE:"
    echo "  - MD022: Headings should be surrounded by blank lines"
    echo "  - MD032: Lists should be surrounded by blank lines"
    echo "  - MD034: No bare URLs (convierte a enlaces)"
    echo "  - MD031: Fenced code blocks should be surrounded by blank lines"
    echo "  - MD047: Files should end with a single newline"
    echo "  - MD026: No trailing punctuation in headings"
    echo "  - MD040: Fenced code blocks should have a language specified"
}

# Variables por defecto
CHECK_ONLY=false
VERBOSE=false
BACKUP=false
RECURSIVE=false
TARGET=""

# Procesar argumentos
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -a|--all)
            TARGET="."
            ;;
        -r|--recursive)
            RECURSIVE=true
            ;;
        -c|--check-only)
            CHECK_ONLY=true
            ;;
        -v|--verbose)
            VERBOSE=true
            ;;
        -b|--backup)
            BACKUP=true
            ;;
        -*)
            echo -e "${RED}❌ Opción desconocida: $1${NC}"
            show_help
            exit 1
            ;;
        *)
            TARGET="$1"
            ;;
    esac
    shift
done

# Si no se especifica target, usar directorio actual
if [[ -z "$TARGET" ]]; then
    TARGET="."
fi

# Función para logging
log() {
    if [[ "$VERBOSE" == "true" ]]; then
        echo -e "${BLUE}[INFO]${NC} $1"
    fi
}

# Función para mostrar errores
error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Función para mostrar éxito
success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# Función para mostrar advertencias
warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Verificar si markdownlint está instalado
check_markdownlint() {
    if ! command -v markdownlint &> /dev/null; then
        error "markdownlint no está instalado"
        echo "Instalar con: npm install -g markdownlint-cli"
        exit 1
    fi
    log "markdownlint encontrado"
}

# Crear backup si se solicita
create_backup() {
    local file="$1"
    if [[ "$BACKUP" == "true" ]]; then
        cp "$file" "${file}.backup.$(date +%Y%m%d_%H%M%S)"
        log "Backup creado para $file"
    fi
}

# Función para corregir errores de markdownlint
fix_markdown_file() {
    local file="$1"
    local temp_file="${file}.tmp"
    
    log "Procesando: $file"
    
    # Crear backup si se solicita
    create_backup "$file"
    
    # Leer el archivo y aplicar correcciones
    awk '
    BEGIN {
        in_code_block = 0
        code_block_lang = ""
        prev_line = ""
        prev_empty = 0
        needs_trailing_newline = 1
    }
    
    {
        current_line = $0
        is_empty = (length(current_line) == 0)
        is_heading = (match(current_line, /^#+ /))
        is_list_item = (match(current_line, /^[\s]*[-*+]\s/) || match(current_line, /^[\s]*[0-9]+\.\s/))
        is_fence_start = (match(current_line, /^```/))
        is_fence_end = (match(current_line, /^```/) && in_code_block)
        is_bare_url = (match(current_line, /https?:\/\/[^\s\)]+/) && !match(current_line, /\[.*\]\(.*\)/))
        
        # Manejar bloques de código
        if (is_fence_start && !in_code_block) {
            in_code_block = 1
            code_block_lang = substr(current_line, 4)
            if (code_block_lang == "") {
                # Agregar lenguaje por defecto si no está especificado
                current_line = "```text"
            }
        } else if (is_fence_end && in_code_block) {
            in_code_block = 0
            code_block_lang = ""
        }
        
        # Solo procesar si no estamos en un bloque de código
        if (!in_code_block) {
            # MD022: Headings should be surrounded by blank lines
            if (is_heading && !prev_empty && prev_line != "") {
                print ""
            }
            
            # MD032: Lists should be surrounded by blank lines
            if (is_list_item && !prev_empty && prev_line != "" && !is_heading) {
                print ""
            }
            
            # MD031: Fenced code blocks should be surrounded by blank lines
            if (is_fence_start && !prev_empty && prev_line != "") {
                print ""
            }
            
            # MD034: No bare URLs - convertir a enlaces
            if (is_bare_url) {
                gsub(/https?:\/\/[^\s\)]+/, "[&](&)", current_line)
            }
            
            # MD026: No trailing punctuation in headings
            if (is_heading) {
                gsub(/[.!?]+$/, "", current_line)
            }
            
            # MD032: Espacio después de listas
            if (prev_list_item && is_empty && !is_list_item && !is_heading) {
                # Ya está bien
            }
        }
        
        # Imprimir línea procesada
        print current_line
        
        # Actualizar estado
        prev_line = current_line
        prev_empty = is_empty
        prev_list_item = is_list_item
        needs_trailing_newline = !is_empty
    }
    
    END {
        # MD047: Files should end with a single newline
        if (needs_trailing_newline) {
            print ""
        }
    }
    ' "$file" > "$temp_file"
    
    # Reemplazar archivo original
    mv "$temp_file" "$file"
    
    success "Archivo corregido: $file"
}

# Función para verificar errores sin corregir
check_markdown_file() {
    local file="$1"
    local errors=$(markdownlint "$file" 2>&1 || true)
    
    if [[ -n "$errors" ]]; then
        warning "Errores encontrados en $file:"
        echo "$errors" | sed 's/^/  /'
        return 1
    else
        success "Sin errores en $file"
        return 0
    fi
}

# Función para encontrar archivos markdown
find_markdown_files() {
    local target="$1"
    
    if [[ "$RECURSIVE" == "true" ]]; then
        find "$target" -name "*.md" -type f
    else
        if [[ -f "$target" ]]; then
            echo "$target"
        elif [[ -d "$target" ]]; then
            find "$target" -maxdepth 1 -name "*.md" -type f
        else
            error "Archivo o directorio no encontrado: $target"
            exit 1
        fi
    fi
}

# Función principal
main() {
    echo -e "${BLUE}🔧 Iniciando corrección de Markdownlint...${NC}"
    echo ""
    
    # Verificar markdownlint
    check_markdownlint
    
    # Encontrar archivos
    local files=($(find_markdown_files "$TARGET"))
    
    if [[ ${#files[@]} -eq 0 ]]; then
        warning "No se encontraron archivos .md en $TARGET"
        exit 0
    fi
    
    echo -e "${BLUE}📁 Archivos encontrados: ${#files[@]}${NC}"
    for file in "${files[@]}"; do
        echo "  - $file"
    done
    echo ""
    
    local total_errors=0
    local processed_files=0
    
    # Procesar cada archivo
    for file in "${files[@]}"; do
        if [[ "$CHECK_ONLY" == "true" ]]; then
            if ! check_markdown_file "$file"; then
                ((total_errors++))
            fi
        else
            fix_markdown_file "$file"
            # Verificar si quedan errores después de la corrección
            if ! check_markdown_file "$file" >/dev/null 2>&1; then
                warning "Algunos errores persisten en $file"
                ((total_errors++))
            fi
        fi
        ((processed_files++))
    done
    
    echo ""
    echo -e "${BLUE}📊 Resumen:${NC}"
    echo "  - Archivos procesados: $processed_files"
    echo "  - Archivos con errores: $total_errors"
    
    if [[ $total_errors -eq 0 ]]; then
        success "¡Todos los archivos están correctos!"
    else
        warning "Algunos archivos aún tienen errores que requieren corrección manual"
    fi
    
    echo ""
    echo -e "${GREEN}✅ Proceso completado${NC}"
}

# Ejecutar función principal
main "$@"
