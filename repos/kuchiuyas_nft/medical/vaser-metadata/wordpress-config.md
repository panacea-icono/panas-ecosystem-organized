# ⚙️ Configuración de WordPress - Ecosistema Panacea

## 📋 Configuración Requerida

### 1. wp-config.php

Agrega estas constantes al archivo `wp-config.php`:

```php
// Telegram Bot Tokens
define('VASER_BOT_TOKEN', '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao');
define('PLASTIC_SURGEON_BOT_TOKEN', '7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4');
define('LIPOSUCCION_BOT_TOKEN', '8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis');
define('KUCHIUYAS_BOT_TOKEN', '7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4');

// OpenAI API Keys
define('OPENAI_API_KEY_FIBONACCI', 'your_openai_api_key_here');
define('OPENAI_API_KEY_KUCHIUYAS', 'your_openai_api_key_here');

// Telegram Channel IDs
define('VASER_CHANNEL_ID', '-1002155388339');
define('PANAS_TOKEN_CHANNEL', '@PANAS_TOKEN');
define('KUCHI_COIN_CHANNEL', '@KUCHI_COIN');
define('NFT_KUCHIUYA_CHANNEL', '@NFT_KUCHIUYA');

// Heroku Apps
define('HEROKU_FIBONACCI', 'https://fibonacci-b33f2f33a8ad.herokuapp.com');
define('HEROKU_KUCHIUYAS_ALGORAND', 'https://kuchiuyas-algorand-d0bd2e62d823.herokuapp.com');
define('HEROKU_BACKEND_DEVELOPER', 'https://backend-developer-d160b40c29bc.herokuapp.com');
define('HEROKU_API_PANACEA', 'https://api-panacea-638dc550fab6.herokuapp.com');
define('HEROKU_TON_TELEGRAM', 'https://ton-telegram-orquestador-185e533131f8.herokuapp.com');
define('HEROKU_KUCHIUYAS_72', 'https://kuchiuyas-72a39bde11fc.herokuapp.com');

// Contact Information
define('WHATSAPP', '+59169674560');
define('PHONE', '+59177122210');
define('TECHNICAL', '+59176123237');
define('EMAIL', 'repositorios.panacea@gmail.com');

// Wallet Addresses
define('DR_IGNACIO_WALLET', 'FrsW6JC2Em2iEjNyKtEmFpw5jRdjcuZ1Gbx4kAK4xX1S');
define('GS_WALLET', 'A1keUDicm5qfjipjjwhabK5eQtvBKkcdWGvDXMqvbZ3w');
define('ECOSYSTEM_WALLET_3', '3JaHy92QMnXuaQ63toKjMQVnGFP1ttpYFBi2HfDtGEDd');
```

### 2. Permalinks

Configura los permalinks en WordPress:
- Ve a **Configuración > Enlaces permanentes**
- Selecciona **Nombre de la entrada**
- Guarda los cambios

### 3. Plugin Vaser Token Telegram Bot

El plugin debe estar activado y configurado:

```php
// Verificar que el plugin esté activo
if (is_plugin_active('vaser-token-telegram-bot/vaser-token-telegram-bot.php')) {
    // Plugin activo
}
```

### 4. Base de Datos

Crear las tablas necesarias:

```sql
-- Tabla de usuarios del bot
CREATE TABLE IF NOT EXISTS wp_vaser_bot_users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    username VARCHAR(255),
    first_name VARCHAR(255),
    last_name VARCHAR(255),
    language VARCHAR(10) DEFAULT 'es',
    registration_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_activity DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    UNIQUE KEY user_id (user_id)
);

-- Tabla de consultas médicas
CREATE TABLE IF NOT EXISTS wp_vaser_consultations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    consultation_type VARCHAR(100),
    message TEXT,
    response TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'pending',
    FOREIGN KEY (user_id) REFERENCES wp_vaser_bot_users(user_id)
);

-- Tabla de compras de tokens
CREATE TABLE IF NOT EXISTS wp_vaser_token_purchases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    token_type VARCHAR(50),
    amount DECIMAL(20,8),
    price_usd DECIMAL(10,2),
    price_bs DECIMAL(10,2),
    transaction_hash VARCHAR(255),
    wallet_address VARCHAR(255),
    status VARCHAR(50) DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES wp_vaser_bot_users(user_id)
);

-- Tabla de sorteos
CREATE TABLE IF NOT EXISTS wp_vaser_sweepstakes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    ticket_number VARCHAR(50),
    qualification_method VARCHAR(100),
    qualification_amount DECIMAL(10,2),
    status VARCHAR(50) DEFAULT 'active',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES wp_vaser_bot_users(user_id)
);
```

### 5. REST API Endpoints

El plugin registra estos endpoints:

```
GET/POST /wp-json/vaser-telegram-bot/v1/webhook
GET /wp-json/vaser-telegram-bot/v1/status
GET /wp-json/vaser-telegram-bot/v1/users
GET /wp-json/vaser-telegram-bot/v1/consultations
```

### 6. Configuración de Seguridad

Agregar al `.htaccess`:

```apache
# Proteger archivos sensibles
<Files ".env">
    Order allow,deny
    Deny from all
</Files>

<Files "*.log">
    Order allow,deny
    Deny from all
</Files>

# Headers de seguridad
<IfModule mod_headers.c>
    Header always set X-Content-Type-Options nosniff
    Header always set X-Frame-Options DENY
    Header always set X-XSS-Protection "1; mode=block"
</IfModule>
```

### 7. Configuración de Caché

Para mejorar el rendimiento:

```php
// En wp-config.php
define('WP_CACHE', true);
define('WPCACHEHOME', '/path/to/wp-content/cache/');
```

### 8. Logs y Debugging

Habilitar logs para debugging:

```php
// En wp-config.php
define('WP_DEBUG', true);
define('WP_DEBUG_LOG', true);
define('WP_DEBUG_DISPLAY', false);
define('SCRIPT_DEBUG', true);
```

### 9. Configuración de Email

Para notificaciones por email:

```php
// En wp-config.php
define('SMTP_HOST', 'smtp.gmail.com');
define('SMTP_PORT', 587);
define('SMTP_USERNAME', 'repositorios.panacea@gmail.com');
define('SMTP_PASSWORD', 'your-app-password');
define('SMTP_SECURE', 'tls');
```

### 10. Verificación de Configuración

Crear un archivo de verificación:

```php
<?php
// verify-config.php
require_once('wp-config.php');

echo "🔍 Verificando configuración de Panacea...\n\n";

// Verificar constantes
$constants = [
    'VASER_BOT_TOKEN',
    'PLASTIC_SURGEON_BOT_TOKEN',
    'LIPOSUCCION_BOT_TOKEN',
    'OPENAI_API_KEY_FIBONACCI',
    'VASER_CHANNEL_ID',
    'DR_IGNACIO_WALLET',
    'GS_WALLET'
];

foreach ($constants as $constant) {
    if (defined($constant)) {
        echo "✅ $constant: " . (strlen(constant($constant)) > 20 ? 'Configurado' : constant($constant)) . "\n";
    } else {
        echo "❌ $constant: No definido\n";
    }
}

echo "\n🎉 Verificación completada\n";
?>
```

## 🚀 Instrucciones de Activación

1. **Subir archivos** a Hostinger
2. **Configurar wp-config.php** con las constantes
3. **Activar el plugin** Vaser Token Telegram Bot
4. **Ejecutar el script** de configuración
5. **Probar los bots** con los comandos

## 📞 Soporte

Si tienes problemas:
- Revisa los logs de WordPress
- Verifica la configuración de la base de datos
- Confirma que los webhooks estén activos
- Contacta: +591 69674560
