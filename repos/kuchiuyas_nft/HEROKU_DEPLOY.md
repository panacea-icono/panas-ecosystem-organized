# 🚀 Despliegue en Heroku - Kuchiuyas Bots

## Configuración Rápida

### 1. Usar app existente
```bash
# Ejecutar script de despliegue
./deploy-heroku.sh

# Seleccionar una de tus apps:
# - fibonacci-b33f2f33a8ad
# - kuchiuyas-algorand-d0bd2e62d823  
# - backend-developer-d160b40c29bc
# - api-panacea-638dc550fab6
```

### 2. Configurar variables en Heroku Dashboard
```
DISCORD_APP_ID=tu_app_id
DISCORD_PUBLIC_KEY=tu_public_key
DISCORD_TOKEN=tu_discord_token
WHATSAPP_TOKEN=tu_whatsapp_token
WHATSAPP_PHONE_NUMBER_ID=tu_phone_number_id
MESSENGER_PAGE_TOKEN=tu_messenger_token
META_VERIFY_TOKEN=tu_verify_token
```

### 3. URLs de webhook (reales, no localhost)
```
- Discord: https://tu-app.herokuapp.com/interactions
- WhatsApp: https://tu-app.herokuapp.com/whatsapp/webhook
- Messenger: https://tu-app.herokuapp.com/messenger/webhook
```

## Comandos útiles

```bash
# Ver logs
heroku logs --tail -a tu-app

# Escalar workers
heroku ps:scale web=1 worker=1 -a tu-app

# Reiniciar
heroku restart -a tu-app

# Ver estado
heroku ps -a tu-app
```

## Ventajas de Heroku vs localhost

✅ **URLs públicas reales** - Los webhooks funcionan directamente  
✅ **Escalado automático** - Se ajusta según demanda  
✅ **Logs centralizados** - Fácil debugging  
✅ **Variables de entorno** - Gestión segura de tokens  
✅ **HTTPS automático** - Seguridad garantizada  

## Estructura del proyecto

```
workspace/
├── gateway/           # Gateway unificado (web)
├── services/
│   ├── telegram-bot/  # Worker (long polling)
│   ├── whatsapp-bot/  # Webhook interno
│   └── messenger-bot/ # Webhook interno
└── discord-example-app/ # Webhook interno
```

## Próximos pasos

1. **Desplegar**: `./deploy-heroku.sh`
2. **Configurar webhooks** en Discord/Meta con las URLs de Heroku
3. **Probar** enviando mensajes a los bots
4. **Monitorear** con `heroku logs --tail`
