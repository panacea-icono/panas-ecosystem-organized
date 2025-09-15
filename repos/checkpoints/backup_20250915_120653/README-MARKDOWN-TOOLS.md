# 🔧 Scripts de Herramientas Markdown - PANAS Ecosystem

Este directorio contiene scripts automatizados para mantener la calidad y consistencia de todos los archivos Markdown en el ecosistema PANAS.

## 📋 Scripts Disponibles

### 1. `setup-markdown-tools.sh` - Configuración Inicial
Script completo para configurar todas las herramientas de markdown en el proyecto.

**Uso:**
```bash
./scripts/setup-markdown-tools.sh
```

**Características:**
- ✅ Instala markdownlint-cli y cSpell globalmente
- ✅ Crea configuraciones para VS Code
- ✅ Configura pre-commit hooks
- ✅ Crea Makefile con comandos útiles
- ✅ Configura archivos de configuración personalizados

### 2. `fix-markdown-lint.sh` - Corrección Completa
Script avanzado para corregir errores de markdownlint con múltiples opciones.

**Uso:**
```bash
# Ver ayuda
./scripts/fix-markdown-lint.sh --help

# Corregir archivo específico
./scripts/fix-markdown-lint.sh README.md

# Corregir todos los archivos del directorio
./scripts/fix-markdown-lint.sh -a

# Corrección recursiva
./scripts/fix-markdown-lint.sh -r docs/

# Solo verificar errores (sin corregir)
./scripts/fix-markdown-lint.sh -c README.md

# Corrección con backup
./scripts/fix-markdown-lint.sh -b -a

# Modo verbose
./scripts/fix-markdown-lint.sh -v README.md
```

**Opciones:**
- `-h, --help` - Mostrar ayuda
- `-a, --all` - Procesar todos los archivos .md del directorio
- `-r, --recursive` - Procesar recursivamente
- `-c, --check-only` - Solo verificar errores
- `-v, --verbose` - Mostrar información detallada
- `-b, --backup` - Crear backup antes de modificar

### 3. `fix-markdown-quick.sh` - Corrección Rápida
Script simple para correcciones rápidas de markdown.

**Uso:**
```bash
# Corregir todos los README.md del directorio actual
./scripts/fix-markdown-quick.sh

# Corregir archivos específicos
./scripts/fix-markdown-quick.sh README.md docs/guide.md
```

## 🔧 Comandos Makefile

Después de ejecutar `setup-markdown-tools.sh`, tendrás disponibles estos comandos:

```bash
make markdown-check    # Verificar errores de markdownlint
make markdown-fix      # Corregir errores de markdownlint
make markdown-fix-all  # Corregir todos los archivos recursivamente
make markdown-quick    # Corrección rápida
make spell-check       # Verificar ortografía con cSpell
make spell-fix         # Abrir configuración de cSpell
make setup             # Configurar herramientas
make clean-backups     # Limpiar archivos de backup
make help              # Ver todos los comandos
```

## 🎯 Errores que Corrigen

### Markdownlint (MD022, MD032, MD034, MD031, MD047, MD026, MD040)
- **MD022**: Headings should be surrounded by blank lines
- **MD032**: Lists should be surrounded by blank lines
- **MD034**: No bare URLs (convierte a enlaces)
- **MD031**: Fenced code blocks should be surrounded by blank lines
- **MD047**: Files should end with a single newline
- **MD026**: No trailing punctuation in headings
- **MD040**: Fenced code blocks should have a language specified

### cSpell
- Palabras en español comunes
- Términos técnicos del ecosistema PANAS
- Variables de entorno específicas
- Códigos e identificadores técnicos
- Términos de blockchain y Web3

## 📁 Archivos de Configuración

### `.cspell.json`
Diccionario personalizado con más de 300 palabras en español y términos técnicos:
- Palabras comunes en español
- Términos del ecosistema PANAS
- Variables de entorno
- Términos de blockchain (Algorand, Solana, TON, etc.)

### `.markdownlint.json`
Configuración personalizada de markdownlint:
```json
{
  "default": true,
  "MD013": false,
  "MD033": false,
  "MD041": false,
  "MD024": {"siblings_only": true},
  "MD029": {"style": "ordered"}
}
```

### `.vscode/settings.json`
Configuración para VS Code:
- cSpell habilitado para español e inglés
- markdownlint configurado
- Formato automático al guardar
- Rutas ignoradas configuradas

## 🚀 Flujo de Trabajo Recomendado

### 1. Configuración Inicial (Una sola vez)
```bash
# Instalar y configurar herramientas
./scripts/setup-markdown-tools.sh

# Verificar instalación
make markdown-check
```

### 2. Desarrollo Diario
```bash
# Corrección rápida antes de commit
make markdown-quick

# Verificación completa
make markdown-check
```

### 3. Antes de Commit
```bash
# Verificar todos los archivos
make markdown-check

# Corregir si hay errores
make markdown-fix

# Verificar ortografía
make spell-check
```

### 4. Mantenimiento Periódico
```bash
# Limpiar backups antiguos
make clean-backups

# Verificar configuración
make setup
```

## 🔍 Pre-commit Hooks

El script de configuración crea automáticamente un pre-commit hook que:
- Verifica archivos markdown modificados
- Ejecuta markdownlint
- Previene commits con errores de formato
- Sugiere comandos de corrección

## 📊 Estadísticas del Diccionario

El diccionario de cSpell incluye:

### Categorías de Palabras:
- **Español común**: 150+ palabras básicas
- **Términos técnicos**: 100+ términos específicos
- **Variables de entorno**: 50+ variables del ecosistema
- **Blockchain/Web3**: 30+ términos especializados
- **Nombres propios**: 20+ nombres de proyectos y marcas

### Cobertura:
- ✅ Documentación en español
- ✅ Variables de entorno
- ✅ Configuraciones técnicas
- ✅ Términos de blockchain
- ✅ Nombres de proyectos PANAS

## 🛠️ Troubleshooting

### Error: "markdownlint not found"
```bash
npm install -g markdownlint-cli
```

### Error: "cSpell not found"
```bash
npm install -g cspell
```

### Error: "Permission denied"
```bash
chmod +x scripts/*.sh
```

### Problemas con pre-commit hook
```bash
chmod +x .git/hooks/pre-commit
```

## 📝 Personalización

### Agregar nuevas palabras al diccionario:
1. Editar `.cspell.json`
2. Agregar palabras en la sección `"words"`
3. Reiniciar VS Code si es necesario

### Modificar reglas de markdownlint:
1. Editar `.markdownlint.json`
2. Ajustar reglas según necesidades del proyecto

### Crear scripts personalizados:
1. Usar `fix-markdown-lint.sh` como base
2. Modificar lógica de procesamiento
3. Agregar al Makefile si es necesario

## 🤝 Contribución

Para agregar nuevas funcionalidades:

1. **Nuevos scripts**: Agregar en `scripts/` con permisos ejecutables
2. **Nuevas palabras**: Actualizar `.cspell.json`
3. **Nuevas reglas**: Modificar `.markdownlint.json`
4. **Documentación**: Actualizar este README

## 📞 Soporte

- **Issues**: Crear issue en el repositorio
- **Documentación**: Ver archivos de configuración
- **Comandos**: Usar `--help` en cualquier script

---

**¡Mantén la documentación del ecosistema PANAS siempre perfecta!** 🚀
