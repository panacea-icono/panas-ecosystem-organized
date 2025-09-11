# Clínica Vaser Integration - Panacea Icono S.A.

## Overview
This document describes the integration between VASER Token platform and Clínica Vaser, located at Calle Colo 526, Sucre, Bolivia.

## Services Integration

### Medical Services
- **Plastic Surgery Consultations**: AI-powered pre and post-operative guidance
- **Medical Education**: Interactive learning modules for surgical procedures
- **Tokenized Healthcare**: VASER tokens for medical services and consultations
- **Telegram Bots**: 2 specialized bots for medical assistance and token management

### Accommodation & Catering
- **Partner**: bomgo.club
- **Services**: Patient accommodation, medical catering, transportation
- **Integration**: Direct booking through VASER Token platform

## Technical Implementation

### Shortcodes Available
- `[vaser_clinic_info]` - Display clinic information and services
- `[vaser_accommodation]` - Show accommodation and catering options
- `[vaser_token_hub]` - Main platform hub with all services

### API Endpoints
- `/wp-json/vaser-token/v1/telegram/webhook` - Telegram bot webhook
- `/wp-json/vaser-token/v1/medical/consultation` - Medical consultation API
- `/wp-json/vaser-token/v1/token/balance` - Token balance API

### Database Tables
- `wp_vaser_telegram_users` - Telegram user data
- `wp_vaser_medical_consultations` - Consultation records
- `wp_vaser_token_transactions` - Token transaction history

## Configuration

### Environment Variables
```bash
VASER_TELEGRAM_BOT_TOKEN=your_bot_token
VASER_TELEGRAM_WEBHOOK_TOKEN=your_webhook_secret
VASER_OPENAI_API_KEY=your_openai_key
VASER_ALGORAND_NETWORK=testnet
VASER_ASSET_ID=your_asa_id
```

### WordPress Settings
- Go to WP Admin → Vaser Token Bot → Settings
- Configure Telegram bot credentials
- Set OpenAI API key for AI responses
- Configure Algorand network settings

## Deployment

### Hostinger (Frontend)
1. Upload `wp-content/` folder to Hostinger
2. Activate "Vaser Token Telegram Bot" plugin
3. Configure settings in WP Admin
4. Set up webhook for Telegram bot

### Heroku (Backend)
1. Deploy using `heroku.yml` configuration
2. Set environment variables
3. Configure database (JawsDB Maria)
4. Set up CORS for frontend integration

### Vercel (Frontend App)
1. Connect GitHub repository
2. Set environment variables
3. Configure API endpoints to Heroku backend

## Medical Disclaimer
This platform provides educational medical information and is not a substitute for professional medical advice. Always consult with qualified healthcare providers at Clínica Vaser for medical concerns.

## Contact Information
- **Clínica Vaser**: Calle Colo 526, Sucre, Bolivia
- **Website**: https://drtapiavargas.com
- **Accommodation**: https://bomgo.club
- **Token Platform**: https://token.drtapiavargas.com

## Support
For technical support or medical inquiries, contact:
- Technical: support@panacea.com
- Medical: info@drtapiavargas.com
- Accommodation: booking@bomgo.club
