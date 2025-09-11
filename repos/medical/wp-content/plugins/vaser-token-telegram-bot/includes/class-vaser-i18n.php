<?php
/**
 * Vaser Internationalization Class
 * 
 * Handles internationalization and localization
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserI18n {
    
    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'load_textdomain'));
    }
    
    /**
     * Load plugin textdomain
     */
    public function load_textdomain() {
        load_plugin_textdomain(
            'vaser-token-telegram-bot',
            false,
            dirname(plugin_basename(VASER_TELEGRAM_BOT_PLUGIN_FILE)) . '/languages'
        );
    }
    
    /**
     * Get supported languages
     * 
     * @return array Supported languages
     */
    public function get_supported_languages() {
        return array(
            'en' => array(
                'name' => 'English',
                'native_name' => 'English',
                'flag' => '🇺🇸',
                'code' => 'en',
            ),
            'es' => array(
                'name' => 'Spanish',
                'native_name' => 'Español',
                'flag' => '🇪🇸',
                'code' => 'es',
            ),
        );
    }
    
    /**
     * Get language name by code
     * 
     * @param string $code Language code
     * @return string Language name
     */
    public function get_language_name($code) {
        $languages = $this->get_supported_languages();
        return isset($languages[$code]) ? $languages[$code]['name'] : 'English';
    }
    
    /**
     * Get native language name by code
     * 
     * @param string $code Language code
     * @return string Native language name
     */
    public function get_native_language_name($code) {
        $languages = $this->get_supported_languages();
        return isset($languages[$code]) ? $languages[$code]['native_name'] : 'English';
    }
    
    /**
     * Get language flag by code
     * 
     * @param string $code Language code
     * @return string Language flag emoji
     */
    public function get_language_flag($code) {
        $languages = $this->get_supported_languages();
        return isset($languages[$code]) ? $languages[$code]['flag'] : '🇺🇸';
    }
    
    /**
     * Detect language from text
     * 
     * @param string $text Text to analyze
     * @return string Detected language code
     */
    public function detect_language($text) {
        // Simple language detection based on common words
        $spanish_words = array(
            'hola', 'gracias', 'por favor', 'sí', 'no', 'buenos días', 'buenas tardes',
            'consulta', 'médico', 'doctor', 'salud', 'enfermedad', 'síntomas',
            'dolor', 'fiebre', 'cabeza', 'estómago', 'pecho', 'espalda'
        );
        
        $english_words = array(
            'hello', 'thank you', 'please', 'yes', 'no', 'good morning', 'good afternoon',
            'consultation', 'medical', 'doctor', 'health', 'disease', 'symptoms',
            'pain', 'fever', 'head', 'stomach', 'chest', 'back'
        );
        
        $text_lower = strtolower($text);
        
        $spanish_count = 0;
        $english_count = 0;
        
        foreach ($spanish_words as $word) {
            if (strpos($text_lower, $word) !== false) {
                $spanish_count++;
            }
        }
        
        foreach ($english_words as $word) {
            if (strpos($text_lower, $word) !== false) {
                $english_count++;
            }
        }
        
        // Return the language with more matches
        if ($spanish_count > $english_count) {
            return 'es';
        } elseif ($english_count > $spanish_count) {
            return 'en';
        }
        
        // Default to English if no clear preference
        return 'en';
    }
    
    /**
     * Get localized text
     * 
     * @param string $key Text key
     * @param string $language Language code
     * @param array $args Arguments for text replacement
     * @return string Localized text
     */
    public function get_text($key, $language = 'en', $args = array()) {
        $texts = $this->get_all_texts();
        
        $text = isset($texts[$language][$key]) ? $texts[$language][$key] : 
                (isset($texts['en'][$key]) ? $texts['en'][$key] : $key);
        
        // Replace arguments if provided
        if (!empty($args)) {
            foreach ($args as $arg_key => $arg_value) {
                $text = str_replace('{' . $arg_key . '}', $arg_value, $text);
            }
        }
        
        return $text;
    }
    
    /**
     * Get all localized texts
     * 
     * @return array All texts organized by language
     */
    private function get_all_texts() {
        return array(
            'en' => array(
                // Welcome and help messages
                'welcome_message' => "🏥 Welcome to Vaser Token Medical Bot!\n\nI'm your AI-powered medical assistant. I can help you with:\n\n• Medical consultations\n• Health information\n• Token management\n• Profile settings\n\nUse /help to see all available commands.",
                'help_message' => "📋 Available Commands:\n\n/start - Start the bot\n/help - Show this help\n/consultation - Start medical consultation\n/balance - Check token balance\n/profile - View profile\n/settings - Bot settings\n/language - Change language\n\n💡 You can also just type your questions and I'll help you!",
                'unknown_command' => "❌ Unknown command. Use /help to see available commands.",
                
                // Consultation messages
                'insufficient_tokens' => "❌ Insufficient tokens for consultation. You need at least {required} VASER tokens. Your current balance: {balance} tokens.",
                'consultation_started' => "🩺 Medical consultation started! You have {duration} minutes to ask questions. Type 'end' to finish early.",
                'consultation_ended' => "✅ Consultation ended. Thank you for using Vaser Token Medical Bot!",
                'consultation_expired' => "⏰ Your consultation has expired. Please start a new one if needed.",
                
                // Token messages
                'balance_info' => "💰 Your VASER Token Balance: {balance} tokens\n💵 USD Value: ${usd_value}\n\nUse tokens for medical consultations and premium features.",
                'tokens_deducted' => "💸 {amount} VASER tokens deducted for consultation.",
                'tokens_added' => "🎉 {amount} VASER tokens added to your account!",
                
                // Profile messages
                'profile_info' => "👤 Your Profile:\n\nName: {name}\nUsername: @{username}\nLanguage: {language}\nMember since: {member_since}\nToken balance: {balance} VASER",
                
                // Language messages
                'language_changed' => "🌐 Language changed to {language}",
                'select_language' => "🌐 Select your preferred language:",
                
                // Button texts
                'consultation_btn' => "🩺 Consultation",
                'balance_btn' => "💰 Balance",
                'profile_btn' => "👤 Profile",
                'help_btn' => "❓ Help",
                'language_btn' => "🌐 Language",
                'settings_btn' => "⚙️ Settings",
                'back_btn' => "⬅️ Back",
                'cancel_btn' => "❌ Cancel",
                'confirm_btn' => "✅ Confirm",
                
                // Error messages
                'error_generic' => "❌ An error occurred. Please try again later.",
                'error_network' => "🌐 Network error. Please check your connection.",
                'error_unauthorized' => "🔒 Unauthorized access. Please contact support.",
                'error_maintenance' => "🔧 System maintenance in progress. Please try again later.",
                
                // Success messages
                'success_generic' => "✅ Success!",
                'success_saved' => "💾 Settings saved successfully!",
                'success_updated' => "🔄 Information updated successfully!",
                
                // Medical disclaimer
                'medical_disclaimer' => "⚠️ Medical Disclaimer:\n\nThis bot provides general health information and is not a substitute for professional medical advice, diagnosis, or treatment. Always consult with a qualified healthcare provider for medical concerns.",
                
                // Company info
                'company_info' => "🏢 Vaser Token - Panacea Icono S.A.\n🌐 token.drtapiavargas.com\n🔗 Blockchain Medical Platform",
            ),
            
            'es' => array(
                // Welcome and help messages
                'welcome_message' => "🏥 ¡Bienvenido al Bot Médico Vaser Token!\n\nSoy tu asistente médico con IA. Puedo ayudarte con:\n\n• Consultas médicas\n• Información de salud\n• Gestión de tokens\n• Configuración de perfil\n\nUsa /help para ver todos los comandos disponibles.",
                'help_message' => "📋 Comandos Disponibles:\n\n/start - Iniciar el bot\n/help - Mostrar esta ayuda\n/consultation - Iniciar consulta médica\n/balance - Verificar saldo de tokens\n/profile - Ver perfil\n/settings - Configuración del bot\n/language - Cambiar idioma\n\n💡 ¡También puedes escribir tus preguntas y te ayudaré!",
                'unknown_command' => "❌ Comando desconocido. Usa /help para ver los comandos disponibles.",
                
                // Consultation messages
                'insufficient_tokens' => "❌ Tokens insuficientes para consulta. Necesitas al menos {required} tokens VASER. Tu saldo actual: {balance} tokens.",
                'consultation_started' => "🩺 ¡Consulta médica iniciada! Tienes {duration} minutos para hacer preguntas. Escribe 'end' para terminar antes.",
                'consultation_ended' => "✅ Consulta terminada. ¡Gracias por usar el Bot Médico Vaser Token!",
                'consultation_expired' => "⏰ Tu consulta ha expirado. Por favor inicia una nueva si es necesario.",
                
                // Token messages
                'balance_info' => "💰 Tu Saldo de Tokens VASER: {balance} tokens\n💵 Valor en USD: ${usd_value}\n\nUsa tokens para consultas médicas y funciones premium.",
                'tokens_deducted' => "💸 {amount} tokens VASER deducidos por consulta.",
                'tokens_added' => "🎉 ¡{amount} tokens VASER agregados a tu cuenta!",
                
                // Profile messages
                'profile_info' => "👤 Tu Perfil:\n\nNombre: {name}\nUsuario: @{username}\nIdioma: {language}\nMiembro desde: {member_since}\nSaldo de tokens: {balance} VASER",
                
                // Language messages
                'language_changed' => "🌐 Idioma cambiado a {language}",
                'select_language' => "🌐 Selecciona tu idioma preferido:",
                
                // Button texts
                'consultation_btn' => "🩺 Consulta",
                'balance_btn' => "💰 Saldo",
                'profile_btn' => "👤 Perfil",
                'help_btn' => "❓ Ayuda",
                'language_btn' => "🌐 Idioma",
                'settings_btn' => "⚙️ Configuración",
                'back_btn' => "⬅️ Atrás",
                'cancel_btn' => "❌ Cancelar",
                'confirm_btn' => "✅ Confirmar",
                
                // Error messages
                'error_generic' => "❌ Ocurrió un error. Por favor intenta de nuevo más tarde.",
                'error_network' => "🌐 Error de red. Por favor verifica tu conexión.",
                'error_unauthorized' => "🔒 Acceso no autorizado. Por favor contacta soporte.",
                'error_maintenance' => "🔧 Mantenimiento del sistema en progreso. Por favor intenta de nuevo más tarde.",
                
                // Success messages
                'success_generic' => "✅ ¡Éxito!",
                'success_saved' => "💾 ¡Configuración guardada exitosamente!",
                'success_updated' => "🔄 ¡Información actualizada exitosamente!",
                
                // Medical disclaimer
                'medical_disclaimer' => "⚠️ Descargo Médico:\n\nEste bot proporciona información general de salud y no sustituye el consejo, diagnóstico o tratamiento médico profesional. Siempre consulta con un proveedor de atención médica calificado para preocupaciones médicas.",
                
                // Company info
                'company_info' => "🏢 Vaser Token - Panacea Icono S.A.\n🌐 token.drtapiavargas.com\n🔗 Plataforma Médica Blockchain",
            ),
        );
    }
    
    /**
     * Format number according to language
     * 
     * @param int $number Number to format
     * @param string $language Language code
     * @return string Formatted number
     */
    public function format_number($number, $language = 'en') {
        if ($language === 'es') {
            return number_format($number, 0, ',', '.');
        }
        
        return number_format($number);
    }
    
    /**
     * Format currency according to language
     * 
     * @param float $amount Amount to format
     * @param string $currency Currency code
     * @param string $language Language code
     * @return string Formatted currency
     */
    public function format_currency($amount, $currency = 'USD', $language = 'en') {
        if ($language === 'es') {
            return '$' . number_format($amount, 2, ',', '.');
        }
        
        return '$' . number_format($amount, 2, '.', ',');
    }
    
    /**
     * Format date according to language
     * 
     * @param string $date Date string
     * @param string $language Language code
     * @return string Formatted date
     */
    public function format_date($date, $language = 'en') {
        $timestamp = strtotime($date);
        
        if ($language === 'es') {
            return date('d/m/Y H:i', $timestamp);
        }
        
        return date('m/d/Y H:i', $timestamp);
    }
    
    /**
     * Get time ago string
     * 
     * @param string $date Date string
     * @param string $language Language code
     * @return string Time ago string
     */
    public function get_time_ago($date, $language = 'en') {
        $timestamp = strtotime($date);
        $time_ago = time() - $timestamp;
        
        if ($language === 'es') {
            if ($time_ago < 60) {
                return 'hace ' . $time_ago . ' segundos';
            } elseif ($time_ago < 3600) {
                return 'hace ' . floor($time_ago / 60) . ' minutos';
            } elseif ($time_ago < 86400) {
                return 'hace ' . floor($time_ago / 3600) . ' horas';
            } else {
                return 'hace ' . floor($time_ago / 86400) . ' días';
            }
        }
        
        if ($time_ago < 60) {
            return $time_ago . ' seconds ago';
        } elseif ($time_ago < 3600) {
            return floor($time_ago / 60) . ' minutes ago';
        } elseif ($time_ago < 86400) {
            return floor($time_ago / 3600) . ' hours ago';
        } else {
            return floor($time_ago / 86400) . ' days ago';
        }
    }
}
