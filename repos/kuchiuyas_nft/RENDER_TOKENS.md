# Tokens para Render - Kuchiuyas Bots

## Discord Bot (kuchiuyas-discord-bot)
```
APP_ID=tu_app_id_discord
PUBLIC_KEY=tu_public_key_discord  
DISCORD_TOKEN=tu_discord_token
PORT=3000
```

## WhatsApp Bot (kuchiuyas-whatsapp-bot)
```
WHATSAPP_TOKEN=tu_whatsapp_token_meta
WHATSAPP_PHONE_NUMBER_ID=tu_phone_number_id
META_VERIFY_TOKEN=tu_verify_token_meta
PORT=3001
```

## Messenger Bot (kuchiuyas-messenger-bot)
```
MESSENGER_PAGE_TOKEN=tu_page_token_messenger
META_VERIFY_TOKEN=tu_verify_token_meta
PORT=3002
```

## Telegram Bot (kuchiuyas-telegram-bot)
```
TELEGRAM_BOT_TOKEN=7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao
OPENAI_API_KEY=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
```

## URLs de Webhook
- **Discord**: `https://kuchiuyas-discord-bot.onrender.com/interactions`
- **WhatsApp**: `https://kuchiuyas-whatsapp-bot.onrender.com/webhook`
- **Messenger**: `https://kuchiuyas-messenger-bot.onrender.com/webhook`

## Pasos para desplegar:
1. Conectar repo `kuchiuyas_nft` a Render
2. Crear servicios desde `render.yaml`
3. Copiar tokens de arriba en cada servicio
4. Configurar webhooks en Discord/Meta con las URLs
5. ¡Listo! 🚀

## Notas:
- Usa el bot principal Vaser Token para Telegram
- Meta Verify Token es el mismo para WhatsApp y Messenger
- Todos los bots tienen estilo "humano" con delays y botones
