<?php
/**
 * Plugin Name: Vaser Token Telegram Bot
 * Plugin URI: https://token.drtapiavargas.com
 * Description: Telegram bot integration for Vaser Token medical NFT platform. Provides medical consultations, token management, and AI-powered health assistance in English and Spanish.
 * Version: 1.0.0
 * Author: Panacea Icono S.A.
 * Author URI: https://panacea.com
 * License: GPL v2 or later
 * License URI: https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain: vaser-token-telegram-bot
 * Domain Path: /languages
 * Requires at least: 5.0
 * Tested up to: 6.4
 * Requires PHP: 7.4
 * Network: false
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

// Define plugin constants
define('VASER_TELEGRAM_BOT_VERSION', '1.0.0');
define('VASER_TELEGRAM_BOT_PLUGIN_DIR', plugin_dir_path(__FILE__));
define('VASER_TELEGRAM_BOT_PLUGIN_URL', plugin_dir_url(__FILE__));
define('VASER_TELEGRAM_BOT_PLUGIN_FILE', __FILE__);

/**
 * Main Vaser Token Telegram Bot Class
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */
class VaserTokenTelegramBot {

    /**
     * Single instance of the class
     *
     * @var VaserTokenTelegramBot
     */
    private static $instance = null;

    /**
     * Telegram Bot API instance
     *
     * @var VaserTelegramAPI
     */
    public $telegram_api;

    /**
     * AI Assistant instance
     *
     * @var VaserAIAssistant
     */
    public $ai_assistant;

    /**
     * Token Manager instance
     *
     * @var VaserTokenManager
     */
    public $token_manager;

    /**
     * Get single instance
     *
     * @return VaserTokenTelegramBot
     */
    public static function get_instance() {
        if (null === self::$instance) {
            self::$instance = new self();
        }
        return self::$instance;
    }

    /**
     * Constructor
     */
    private function __construct() {
        $this->init_hooks();
        $this->load_dependencies();
        $this->init_components();
    }

    /**
     * Initialize WordPress hooks
     */
    private function init_hooks() {
        add_action('init', array($this, 'init'));
        add_action('wp_enqueue_scripts', array($this, 'enqueue_scripts'));
        add_action('admin_enqueue_scripts', array($this, 'admin_enqueue_scripts'));
        add_action('rest_api_init', array($this, 'register_rest_routes'));
        add_action('wp_ajax_vaser_telegram_webhook', array($this, 'handle_telegram_webhook'));
        add_action('wp_ajax_nopriv_vaser_telegram_webhook', array($this, 'handle_telegram_webhook'));

        // Activation and deactivation hooks
        register_activation_hook(__FILE__, array($this, 'activate'));
        register_deactivation_hook(__FILE__, array($this, 'deactivate'));
    }

    /**
     * Load plugin dependencies
     */
    private function load_dependencies() {
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-telegram-api.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-ai-assistant.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-token-manager.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-user-manager.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-medical-consultation.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-admin.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-i18n.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-landing.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-clinic-integration.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-channel-integration.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-panas-token-channel.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-panas-growth-automation.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-panas-phone-integration.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-worldcup-sweepstakes.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-social-media-integration.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-gpt-integration.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-token-sales.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-sales-automation.php';
        require_once VASER_TELEGRAM_BOT_PLUGIN_DIR . 'includes/class-vaser-web3-payments.php';
    }

    /**
     * Initialize plugin components
     */
    private function init_components() {
        $this->telegram_api = new VaserTelegramAPI();
        $this->ai_assistant = new VaserAIAssistant();
        $this->token_manager = new VaserTokenManager();
        $this->user_manager = new VaserUserManager();
        $this->medical_consultation = new VaserMedicalConsultation();
        $this->admin = new VaserAdmin();
        $this->i18n = new VaserI18n();
        $this->landing = new VaserLanding();
        $this->clinic_integration = new VaserClinicIntegration();
        $this->channel_integration = new VaserChannelIntegration();
        $this->panas_token_channel = new PanasTokenChannel();
        $this->panas_growth_automation = new PanasGrowthAutomation();
        $this->panas_phone_integration = new PanasPhoneIntegration();
        $this->worldcup_sweepstakes = new VaserWorldCupSweepstakes();
        $this->social_media_integration = new SocialMediaIntegration();
        $this->gpt_integration = new VaserGPTIntegration();
        $this->token_sales = new VaserTokenSales();
        $this->sales_automation = new VaserSalesAutomation();
        $this->web3_payments = new VaserWeb3Payments();
    }

    /**
     * Initialize plugin
     */
    public function init() {
        // Load text domain for internationalization
        load_plugin_textdomain('vaser-token-telegram-bot', false, dirname(plugin_basename(__FILE__)) . '/languages');

        // Initialize components
        $this->telegram_api->init();
        $this->ai_assistant->init();
        $this->token_manager->init();
    }

    /**
     * Enqueue frontend scripts and styles
     */
    public function enqueue_scripts() {
        wp_enqueue_script(
            'vaser-telegram-bot-frontend',
            VASER_TELEGRAM_BOT_PLUGIN_URL . 'assets/js/frontend.js',
            array('jquery'),
            VASER_TELEGRAM_BOT_VERSION,
            true
        );

        wp_enqueue_style(
            'vaser-telegram-bot-frontend',
            VASER_TELEGRAM_BOT_PLUGIN_URL . 'assets/css/frontend.css',
            array(),
            VASER_TELEGRAM_BOT_VERSION
        );

        // Localize script for AJAX
        wp_localize_script('vaser-telegram-bot-frontend', 'vaserTelegramBot', array(
            'ajaxUrl' => admin_url('admin-ajax.php'),
            'nonce' => wp_create_nonce('vaser_telegram_bot_nonce'),
            'strings' => array(
                'error' => __('Error occurred. Please try again.', 'vaser-token-telegram-bot'),
                'success' => __('Success!', 'vaser-token-telegram-bot'),
                'loading' => __('Loading...', 'vaser-token-telegram-bot'),
            )
        ));
    }

    /**
     * Enqueue admin scripts and styles
     */
    public function admin_enqueue_scripts($hook) {
        if (strpos($hook, 'vaser-telegram-bot') === false) {
            return;
        }

        wp_enqueue_script(
            'vaser-telegram-bot-admin',
            VASER_TELEGRAM_BOT_PLUGIN_URL . 'assets/js/admin.js',
            array('jquery'),
            VASER_TELEGRAM_BOT_VERSION,
            true
        );

        wp_enqueue_style(
            'vaser-telegram-bot-admin',
            VASER_TELEGRAM_BOT_PLUGIN_URL . 'assets/css/admin.css',
            array(),
            VASER_TELEGRAM_BOT_VERSION
        );
    }

    /**
     * Register REST API routes
     */
    public function register_rest_routes() {
        register_rest_route('vaser-token/v1', '/telegram/webhook', array(
            'methods' => 'POST',
            'callback' => array($this, 'handle_telegram_webhook'),
            'permission_callback' => '__return_true',
        ));

        register_rest_route('vaser-token/v1', '/telegram/set-webhook', array(
            'methods' => 'POST',
            'callback' => array($this, 'set_telegram_webhook'),
            'permission_callback' => array($this, 'check_admin_permissions'),
        ));

        register_rest_route('vaser-token/v1', '/medical/consultation', array(
            'methods' => 'POST',
            'callback' => array($this, 'handle_medical_consultation'),
            'permission_callback' => '__return_true',
        ));

        register_rest_route('vaser-token/v1', '/token/balance', array(
            'methods' => 'GET',
            'callback' => array($this, 'get_token_balance'),
            'permission_callback' => '__return_true',
        ));
    }

    /**
     * Handle Telegram webhook
     */
    public function handle_telegram_webhook($request = null) {
        // Get webhook data
        if ($request) {
            $data = $request->get_json_params();
        } else {
            $data = json_decode(file_get_contents('php://input'), true);
        }

        // Verify webhook token
        $webhook_token = get_option('vaser_telegram_webhook_token');
        if (!$webhook_token || !isset($_GET['token']) || $_GET['token'] !== $webhook_token) {
            wp_die('Unauthorized', 'Unauthorized', array('response' => 401));
        }

        // Process message
        if (isset($data['message'])) {
            $this->process_telegram_message($data['message']);
        }

        // Process callback query
        if (isset($data['callback_query'])) {
            $this->process_callback_query($data['callback_query']);
        }

        return new WP_REST_Response(array('status' => 'ok'), 200);
    }

    /**
     * Process Telegram message
     */
    private function process_telegram_message($message) {
        $chat_id = $message['chat']['id'];
        $user_id = $message['from']['id'];
        $text = $message['text'] ?? '';
        $language = $this->detect_language($text);

        // Register or update user
        $this->user_manager->register_telegram_user($user_id, $message['from'], $language);

        // Process command or text
        if (strpos($text, '/') === 0) {
            $this->process_command($chat_id, $user_id, $text, $language);
        } else {
            $this->process_text_message($chat_id, $user_id, $text, $language);
        }
    }

    /**
     * Process command
     */
    private function process_command($chat_id, $user_id, $command, $language) {
        $commands = array(
            '/start' => 'handle_start_command',
            '/help' => 'handle_help_command',
            '/consultation' => 'handle_consultation_command',
            '/balance' => 'handle_balance_command',
            '/profile' => 'handle_profile_command',
            '/settings' => 'handle_settings_command',
            '/language' => 'handle_language_command',
        );

        $command_name = explode(' ', $command)[0];

        if (isset($commands[$command_name])) {
            $this->{$commands[$command_name]}($chat_id, $user_id, $command, $language);
        } else {
            $this->send_message($chat_id, $this->get_text('unknown_command', $language), $language);
        }
    }

    /**
     * Process text message
     */
    private function process_text_message($chat_id, $user_id, $text, $language) {
        // Check if user is in consultation mode
        $consultation_mode = get_user_meta($user_id, 'vaser_consultation_mode', true);

        if ($consultation_mode) {
            $this->handle_consultation_message($chat_id, $user_id, $text, $language);
        } else {
            // Use AI assistant for general queries
            $response = $this->ai_assistant->process_message($text, $language);
            $this->send_message($chat_id, $response, $language);
        }
    }

    /**
     * Handle start command
     */
    private function handle_start_command($chat_id, $user_id, $command, $language) {
        $welcome_text = $this->get_text('welcome_message', $language);
        $keyboard = $this->get_main_keyboard($language);

        $this->send_message($chat_id, $welcome_text, $language, $keyboard);
    }

    /**
     * Handle help command
     */
    private function handle_help_command($chat_id, $user_id, $command, $language) {
        $help_text = $this->get_text('help_message', $language);
        $this->send_message($chat_id, $help_text, $language);
    }

    /**
     * Handle consultation command
     */
    private function handle_consultation_command($chat_id, $user_id, $command, $language) {
        // Check token balance
        $balance = $this->token_manager->get_user_balance($user_id);
        $consultation_cost = get_option('vaser_consultation_cost', 10);

        if ($balance < $consultation_cost) {
            $message = $this->get_text('insufficient_tokens', $language);
            $this->send_message($chat_id, $message, $language);
            return;
        }

        // Start consultation
        update_user_meta($user_id, 'vaser_consultation_mode', true);
        update_user_meta($user_id, 'vaser_consultation_start', time());

        $message = $this->get_text('consultation_started', $language);
        $this->send_message($chat_id, $message, $language);
    }

    /**
     * Handle consultation message
     */
    private function handle_consultation_message($chat_id, $user_id, $text, $language) {
        // Process with AI medical assistant
        $response = $this->ai_assistant->process_medical_consultation($text, $language);

        // Send response
        $this->send_message($chat_id, $response, $language);

        // Check if consultation should end
        $consultation_start = get_user_meta($user_id, 'vaser_consultation_start', true);
        $consultation_duration = get_option('vaser_consultation_duration', 1800); // 30 minutes

        if (time() - $consultation_start > $consultation_duration) {
            $this->end_consultation($chat_id, $user_id, $language);
        }
    }

    /**
     * End consultation
     */
    private function end_consultation($chat_id, $user_id, $language) {
        update_user_meta($user_id, 'vaser_consultation_mode', false);
        delete_user_meta($user_id, 'vaser_consultation_start');

        // Deduct tokens
        $consultation_cost = get_option('vaser_consultation_cost', 10);
        $this->token_manager->deduct_tokens($user_id, $consultation_cost);

        $message = $this->get_text('consultation_ended', $language);
        $this->send_message($chat_id, $message, $language);
    }

    /**
     * Send message to Telegram
     */
    private function send_message($chat_id, $text, $language, $keyboard = null) {
        $data = array(
            'chat_id' => $chat_id,
            'text' => $text,
            'parse_mode' => 'HTML',
        );

        if ($keyboard) {
            $data['reply_markup'] = json_encode($keyboard);
        }

        return $this->telegram_api->send_message($data);
    }

    /**
     * Get main keyboard
     */
    private function get_main_keyboard($language) {
        return array(
            'keyboard' => array(
                array(
                    $this->get_text('consultation_btn', $language),
                    $this->get_text('balance_btn', $language)
                ),
                array(
                    $this->get_text('profile_btn', $language),
                    $this->get_text('help_btn', $language)
                ),
                array(
                    $this->get_text('language_btn', $language)
                )
            ),
            'resize_keyboard' => true,
            'one_time_keyboard' => false,
        );
    }

    /**
     * Detect language from text
     */
    private function detect_language($text) {
        // Simple language detection based on common words
        $spanish_words = array('hola', 'gracias', 'por favor', 'sí', 'no', 'buenos días', 'buenas tardes');
        $english_words = array('hello', 'thank you', 'please', 'yes', 'no', 'good morning', 'good afternoon');

        $text_lower = strtolower($text);

        foreach ($spanish_words as $word) {
            if (strpos($text_lower, $word) !== false) {
                return 'es';
            }
        }

        foreach ($english_words as $word) {
            if (strpos($text_lower, $word) !== false) {
                return 'en';
            }
        }

        return 'en'; // Default to English
    }

    /**
     * Get localized text
     */
    private function get_text($key, $language = 'en') {
        $texts = array(
            'en' => array(
                'welcome_message' => "🏥 Welcome to Vaser Token Medical Bot!\n\nI'm your AI-powered medical assistant. I can help you with:\n\n• Medical consultations\n• Health information\n• Token management\n• Profile settings\n\nUse /help to see all available commands.",
                'help_message' => "📋 Available Commands:\n\n/start - Start the bot\n/help - Show this help\n/consultation - Start medical consultation\n/balance - Check token balance\n/profile - View profile\n/settings - Bot settings\n/language - Change language\n\n💡 You can also just type your questions and I'll help you!",
                'unknown_command' => "❌ Unknown command. Use /help to see available commands.",
                'insufficient_tokens' => "❌ Insufficient tokens for consultation. You need at least 10 VASER tokens.",
                'consultation_started' => "🩺 Medical consultation started! You have 30 minutes to ask questions. Type 'end' to finish early.",
                'consultation_ended' => "✅ Consultation ended. Thank you for using Vaser Token Medical Bot!",
                'consultation_btn' => "🩺 Consultation",
                'balance_btn' => "💰 Balance",
                'profile_btn' => "👤 Profile",
                'help_btn' => "❓ Help",
                'language_btn' => "🌐 Language",
            ),
            'es' => array(
                'welcome_message' => "🏥 ¡Bienvenido al Bot Médico Vaser Token!\n\nSoy tu asistente médico con IA. Puedo ayudarte con:\n\n• Consultas médicas\n• Información de salud\n• Gestión de tokens\n• Configuración de perfil\n\nUsa /help para ver todos los comandos disponibles.",
                'help_message' => "📋 Comandos Disponibles:\n\n/start - Iniciar el bot\n/help - Mostrar esta ayuda\n/consultation - Iniciar consulta médica\n/balance - Verificar saldo de tokens\n/profile - Ver perfil\n/settings - Configuración del bot\n/language - Cambiar idioma\n\n💡 ¡También puedes escribir tus preguntas y te ayudaré!",
                'unknown_command' => "❌ Comando desconocido. Usa /help para ver los comandos disponibles.",
                'insufficient_tokens' => "❌ Tokens insuficientes para consulta. Necesitas al menos 10 tokens VASER.",
                'consultation_started' => "🩺 ¡Consulta médica iniciada! Tienes 30 minutos para hacer preguntas. Escribe 'end' para terminar antes.",
                'consultation_ended' => "✅ Consulta terminada. ¡Gracias por usar el Bot Médico Vaser Token!",
                'consultation_btn' => "🩺 Consulta",
                'balance_btn' => "💰 Saldo",
                'profile_btn' => "👤 Perfil",
                'help_btn' => "❓ Ayuda",
                'language_btn' => "🌐 Idioma",
            ),
        );

        return $texts[$language][$key] ?? $texts['en'][$key] ?? $key;
    }

    /**
     * Check admin permissions
     */
    public function check_admin_permissions() {
        return current_user_can('manage_options');
    }

    /**
     * Plugin activation
     */
    public function activate() {
        // Create database tables
        $this->create_tables();

        // Set default options
        $this->set_default_options();

        // Flush rewrite rules
        flush_rewrite_rules();
    }

    /**
     * Plugin deactivation
     */
    public function deactivate() {
        // Clean up scheduled events
        wp_clear_scheduled_hook('vaser_telegram_bot_cleanup');

        // Flush rewrite rules
        flush_rewrite_rules();
    }

    /**
     * Create database tables
     */
    private function create_tables() {
        global $wpdb;

        $charset_collate = $wpdb->get_charset_collate();

        // Telegram users table
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        $sql = "CREATE TABLE $table_name (
            id mediumint(9) NOT NULL AUTO_INCREMENT,
            telegram_id bigint(20) NOT NULL,
            username varchar(255),
            first_name varchar(255),
            last_name varchar(255),
            language varchar(10) DEFAULT 'en',
            created_at datetime DEFAULT CURRENT_TIMESTAMP,
            updated_at datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            UNIQUE KEY telegram_id (telegram_id)
        ) $charset_collate;";

        require_once(ABSPATH . 'wp-admin/includes/upgrade.php');
        dbDelta($sql);

        // Medical consultations table
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        $sql = "CREATE TABLE $table_name (
            id mediumint(9) NOT NULL AUTO_INCREMENT,
            user_id bigint(20) NOT NULL,
            telegram_id bigint(20) NOT NULL,
            consultation_data longtext,
            ai_response longtext,
            tokens_used int(11) DEFAULT 0,
            created_at datetime DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            KEY user_id (user_id),
            KEY telegram_id (telegram_id)
        ) $charset_collate;";

        dbDelta($sql);
    }

    /**
     * Set default options
     */
    private function set_default_options() {
        add_option('vaser_telegram_bot_token', '');
        add_option('vaser_telegram_webhook_token', wp_generate_password(32, false));
        add_option('vaser_consultation_cost', 10);
        add_option('vaser_consultation_duration', 1800);
        add_option('vaser_ai_model', 'gpt-3.5-turbo');
        add_option('vaser_max_tokens_per_consultation', 1000);
    }
}

// Initialize the plugin
function vaser_token_telegram_bot() {
    return VaserTokenTelegramBot::get_instance();
}

// Start the plugin
vaser_token_telegram_bot();
