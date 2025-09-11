# 🤖 Guía de Integración Completa - Bots de Telegram Panacea

## 📋 Resumen del Sistema

El ecosistema Panacea Icono S.A. incluye **4 bots de Telegram** especializados:

1. **Vaser Token Bot** - Bot principal del ecosistema
2. **Plastic Surgeon Bot** - Asistente médico especializado
3. **Liposuccion Bot** - Bot de cirugía plástica
4. **Kuchiuyas Bot** - Bot de NFTs y arte digital

## 🔧 Configuración de Bots

### 1. Vaser Token Bot (Principal)
- **Token**: `7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao`
- **Canal**: `-1002155388339`
- **Funciones**: Venta de tokens, información médica, sorteos

### 2. Plastic Surgeon Bot
- **Token**: `7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4`
- **Funciones**: Consultas médicas, simulaciones quirúrgicas

### 3. Liposuccion Bot
- **Token**: `8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis`
- **Funciones**: Especializado en liposucción y cirugía plástica

### 4. Kuchiuyas Bot
- **Token**: `7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4`
- **Funciones**: NFTs, arte digital, colecciones

## 🚀 Instrucciones de Activación

### Paso 1: Configurar Variables de Entorno

Crea un archivo `.env` en la raíz del proyecto:

```bash
# Telegram Bot Tokens
VASER_BOT_TOKEN=7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao
PLASTIC_SURGEON_BOT_TOKEN=7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4
LIPOSUCCION_BOT_TOKEN=8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis
KUCHIUYAS_BOT_TOKEN=7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4

# OpenAI API Keys
OPENAI_API_KEY_FIBONACCI=your_openai_api_key_here
OPENAI_API_KEY_KUCHIUYAS=your_openai_api_key_here

# Telegram Channel IDs
VASER_CHANNEL_ID=-1002155388339
PANAS_TOKEN_CHANNEL=@PANAS_TOKEN
KUCHI_COIN_CHANNEL=@KUCHI_COIN
NFT_KUCHIUYA_CHANNEL=@NFT_KUCHIUYA

# Heroku Apps
HEROKU_FIBONACCI=https://fibonacci-b33f2f33a8ad.herokuapp.com
HEROKU_KUCHIUYAS_ALGORAND=https://kuchiuyas-algorand-d0bd2e62d823.herokuapp.com
HEROKU_BACKEND_DEVELOPER=https://backend-developer-d160b40c29bc.herokuapp.com
HEROKU_API_PANACEA=https://api-panacea-638dc550fab6.herokuapp.com
HEROKU_TON_TELEGRAM=https://ton-telegram-orquestador-185e533131f8.herokuapp.com
HEROKU_KUCHIUYAS_72=https://kuchiuyas-72a39bde11fc.herokuapp.com

# Contact Information
WHATSAPP=+59169674560
PHONE=+59177122210
TECHNICAL=+59176123237
EMAIL=repositorios.panacea@gmail.com

# Wallet Addresses
DR_IGNACIO_WALLET=FrsW6JC2Em2iEjNyKtEmFpw5jRdjcuZ1Gbx4kAK4xX1S
GS_WALLET=A1keUDicm5qfjipjjwhabK5eQtvBKkcdWGvDXMqvbZ3w
ECOSYSTEM_WALLET_3=3JaHy92QMnXuaQ63toKjMQVnGFP1ttpYFBi2HfDtGEDd
```

### Paso 2: Configurar Webhooks

Para cada bot, configura el webhook:

```bash
# Vaser Token Bot
curl -X POST "https://api.telegram.org/bot7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao/setWebhook" \
  -d "url=https://token.drtapiavargas.com/wp-json/vaser-telegram-bot/v1/webhook"

# Plastic Surgeon Bot
curl -X POST "https://api.telegram.org/bot7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4/setWebhook" \
  -d "url=https://token.drtapiavargas.com/wp-json/vaser-telegram-bot/v1/webhook"

# Liposuccion Bot
curl -X POST "https://api.telegram.org/bot8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis/setWebhook" \
  -d "url=https://token.drtapiavargas.com/wp-json/vaser-telegram-bot/v1/webhook"
```

### Paso 3: Configurar Canales

1. **Canal Principal VASER** (`-1002155388339`):
   - Agrega todos los bots como administradores
   - Configura permisos para enviar mensajes
   - Activa comandos automáticos

2. **Canal PANAS_TOKEN** (`@PANAS_TOKEN`):
   - Bot de crecimiento automático
   - Integración con redes sociales
   - Sistema de recompensas

## 🎯 Comandos Disponibles

### Comandos Principales

#### Información General
- `/clinic_info` - Información de la clínica
- `/accommodation` - Alojamiento y catering
- `/token_status` - Estado del ecosistema
- `/bot_status` - Estado del bot
- `/help_channel` - Ayuda completa

#### Servicios Médicos
- `/medical_tip` - Consejo médico del día
- `/surgery_guide` - Guía de cirugía plástica
- `/book_consultation` - Agendar consulta

#### Compras de Tokens
- `/comprar` - Ver opciones de compra
- `/comprar_vaser` - Comprar VASER Token
- `/comprar_kuchi` - Comprar Kuchi Coin (150 Bs)
- `/comprar_panas` - Comprar PANAS Token
- `/comprar_nft` - Comprar NFTs Kuchiuya

#### Precios
- `/precios` - Ver precios del ecosistema
- `/precios_vaser` - Precios VASER Token
- `/precios_kuchi` - Precios Kuchi Coin
- `/precios_panas` - Precios PANAS Token
- `/precios_nft` - Precios NFTs Kuchiuya

#### Sorteo Mundial
- `/sorteo_mundial` - Información del sorteo
- `/registrar_sorteo` - Registrar para el sorteo
- `/mi_boleto` - Ver mi boleto

#### Información del Doctor
- `/dr_ignacio` - Información del Dr. Ignacio Tapia Vargas

#### Wallets del Ecosistema
- `/gs_wallet` - Wallet principal del ecosistema
- `/ecosystem_wallet_3` - Wallet secundaria del ecosistema

## 🧪 Pruebas del Sistema

### Prueba 1: Bot Principal VASER
1. Envía `/start` al bot
2. Prueba `/token_status`
3. Prueba `/comprar_kuchi`
4. Verifica que muestre el precio de 150 Bs

### Prueba 2: Comandos de Precios
1. Envía `/precios_kuchi`
2. Verifica que muestre los packs con descuentos
3. Prueba `/precios` para ver todo el ecosistema

### Prueba 3: Información Médica
1. Envía `/clinic_info`
2. Prueba `/medical_tip`
3. Verifica información del Dr. Ignacio

### Prueba 4: Sorteo Mundial
1. Envía `/sorteo_mundial`
2. Prueba `/registrar_sorteo`
3. Verifica requisitos de Kuchi Coin

## 🔗 URLs de Prueba

### Bots de Telegram
- **Vaser Token Bot**: https://t.me/VaserTokenBot
- **Plastic Surgeon Bot**: https://t.me/vaser_plastic_surgeon_bot
- **Liposuccion Bot**: https://t.me/Liposuccion_bot

### Canales
- **Canal Principal**: https://t.me/VASER_CHANNEL
- **PANAS Token**: https://t.me/PANAS_TOKEN

### Plataformas Web
- **Sitio Principal**: https://token.drtapiavargas.com
- **Clínica**: https://drtapiavargas.com
- **Alojamiento**: https://bomgo.club

## 📱 Integración con Redes Sociales

### Automatización de Crecimiento
- **Facebook**: @kuchiuya, @drtapiavargas, @vaserlipobolivia
- **Instagram**: @dr_ignacio_tapia
- **TikTok**: @dr_ignacio_tapia
- **YouTube**: @dr_ignacio_tapia

### Sistema de Recompensas
- **PANAS Token** por engagement
- **Descuentos médicos** por participación
- **Acceso exclusivo** a contenido premium

## 🚨 Solución de Problemas

### Error: Bot no responde
1. Verifica que el webhook esté configurado
2. Revisa los logs del servidor
3. Confirma que el token sea correcto

### Error: Comandos no funcionan
1. Verifica permisos del bot en el canal
2. Revisa la configuración de la base de datos
3. Confirma que las clases estén cargadas

### Error: Precios incorrectos
1. Verifica el archivo `token.json`
2. Revisa los métodos de precios en el bot
3. Confirma la configuración de la base de datos

## 📊 Monitoreo

### Métricas Importantes
- **Usuarios activos** por bot
- **Comandos más utilizados**
- **Conversiones de venta**
- **Engagement en canales**

### Logs a Revisar
- **Webhook logs** en WordPress
- **Error logs** del servidor
- **Base de datos** de usuarios
- **Transacciones** de tokens

## 🎉 ¡Sistema Listo!

El ecosistema Panacea está completamente integrado con:

✅ **4 Bots de Telegram** especializados  
✅ **Sistema de tokens** (VASER, Kuchi Coin, PANAS, NFTs)  
✅ **Integración médica** con Clínica Vaser  
✅ **Sorteo Mundial** Bolivia 2026  
✅ **Crecimiento automático** de canales  
✅ **Sistema de recompensas** con tokens  
✅ **Integración Web3** completa  

**¡Puedes empezar a probar el sistema ahora mismo!** 🚀
