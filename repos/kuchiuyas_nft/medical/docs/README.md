# Kuchiuyas NFT + Bots

Este proyecto combina NFTs con bots multicanal (Telegram, Discord, WhatsApp, Messenger).

## Carpetas clave
- `medical/docs/`: guías técnicas migradas.
- `medical/vaser-metadata/`: metadata (perfiles, token.json, etc.).
- `workspace/services/telegram-bot/`: bot Telegraf con estilo humano.
- `workspace/discord-example-app/`: Discord Interactions con respuestas empáticas.
- `workspace/services/whatsapp-bot/`: webhook WhatsApp Cloud API.
- `workspace/services/messenger-bot/`: webhook Messenger con typing y quick replies.

## Variables básicas
- Telegram: `TELEGRAM_BOT_TOKEN`
- Discord: `APP_ID`, `PUBLIC_KEY`, `DISCORD_TOKEN`, `PORT`
- WhatsApp: `WHATSAPP_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `META_VERIFY_TOKEN`, `PORT=3001`
- Messenger: `MESSENGER_PAGE_TOKEN`, `META_VERIFY_TOKEN`, `PORT=3002`
- IA opcional: `OPENAI_API_KEY`

## Comandos rápidos
- Telegram: `cd workspace/services/telegram-bot && npm i && TELEGRAM_BOT_TOKEN=xxxxx npm run dev`
- Discord: `cd workspace/discord-example-app && npm i && npm run register && npm run dev`
- WhatsApp: `cd workspace/services/whatsapp-bot && npm i && WHATSAPP_TOKEN=... WHATSAPP_PHONE_NUMBER_ID=... META_VERIFY_TOKEN=... npm run dev`
- Messenger: `cd workspace/services/messenger-bot && npm i && MESSENGER_PAGE_TOKEN=... META_VERIFY_TOKEN=... npm run dev`

## Estilo "humano"
- Saludos variables, typing/delays cortos, respuestas breves y botones.
