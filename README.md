# 🚀 PANAS ECOSYSTEM - ECOSISTEMA ORGANIZADO

## 📋 DESCRIPCIÓN
Ecosistema completo de PANAS con todas las plataformas configuradas y organizadas.

## 🎯 PLATAFORMAS CONFIGURADAS
- 25 Bots de Telegram
- 6 Servicios OpenAI especializados
- Shopify, Vercel, GitHub, Heroku
- 8 Entornos sincronizados
- 8 Repositorios organizados

## 🚀 COMANDOS PRINCIPALES
```bash
# Verificar ecosistema
./scripts/verification/verify-all-platforms.sh

# Monitorear bots
./scripts/monitoring/monitor-bots.sh

# Iniciar desarrollo
./scripts/development/start-development.sh [plataforma]
```

## 📁 ESTRUCTURA
- `config/` - Configuraciones de todas las plataformas
- `scripts/` - Scripts de automatización
- `repos/` - Repositorios organizados
- `docs/` - Documentación completa

## 🔒 SEGURIDAD
Todas las credenciales están en archivos de configuración seguros.

## 🎯 PRÓXIMOS PASOS
1. Configurar credenciales localmente
2. Ejecutar scripts de verificación
3. Iniciar desarrollo en plataformas específicas

## 🌐 Space Maestro en Hugging Face
- URL: https://huggingface.co/spaces/DRDELATV/panacea-icono-sicronizada-automatizada
- Corre en Docker (FastAPI + Uvicorn)
- Endpoints: `/`, `/health`, `/info`, `/snapshot`

## 🔄 Sincronizar snapshot al Space
- Script: `scripts/huggingface/sync_space_snapshot.sh`
- Uso: `bash scripts/huggingface/sync_space_snapshot.sh [ruta_del_space]`
- Incluye documentación, configs saneadas y manifiestos mínimos de cada repo.
- No sube `repos/` completo ni credenciales reales.

## 🔐 Buenas prácticas de credenciales
- No subas `.env` reales ni tokens a repos públicos.
- Usa `config/credentials/master.env.template` como plantilla con claves vacías.
- Define los secretos del Space desde la UI (Settings → Secrets) de Hugging Face.
