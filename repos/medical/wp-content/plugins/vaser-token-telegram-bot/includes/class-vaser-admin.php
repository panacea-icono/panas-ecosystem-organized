<?php
/**
 * Vaser Admin Class
 * 
 * Handles admin interface and settings
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserAdmin {
    
    /**
     * Constructor
     */
    public function __construct() {
        add_action('admin_menu', array($this, 'add_admin_menu'));
        add_action('admin_init', array($this, 'register_settings'));
        add_action('admin_enqueue_scripts', array($this, 'admin_enqueue_scripts'));
    }
    
    /**
     * Add admin menu
     */
    public function add_admin_menu() {
        add_menu_page(
            __('Vaser Token Bot', 'vaser-token-telegram-bot'),
            __('Vaser Token Bot', 'vaser-token-telegram-bot'),
            'manage_options',
            'vaser-token-bot',
            array($this, 'admin_page'),
            'dashicons-robot',
            30
        );
        
        add_submenu_page(
            'vaser-token-bot',
            __('Settings', 'vaser-token-telegram-bot'),
            __('Settings', 'vaser-token-telegram-bot'),
            'manage_options',
            'vaser-token-bot-settings',
            array($this, 'settings_page')
        );
        
        add_submenu_page(
            'vaser-token-bot',
            __('Users', 'vaser-token-telegram-bot'),
            __('Users', 'vaser-token-telegram-bot'),
            'manage_options',
            'vaser-token-bot-users',
            array($this, 'users_page')
        );
        
        add_submenu_page(
            'vaser-token-bot',
            __('Consultations', 'vaser-token-telegram-bot'),
            __('Consultations', 'vaser-token-telegram-bot'),
            'manage_options',
            'vaser-token-bot-consultations',
            array($this, 'consultations_page')
        );
        
        add_submenu_page(
            'vaser-token-bot',
            __('Statistics', 'vaser-token-telegram-bot'),
            __('Statistics', 'vaser-token-telegram-bot'),
            'manage_options',
            'vaser-token-bot-statistics',
            array($this, 'statistics_page')
        );
    }
    
    /**
     * Register settings
     */
    public function register_settings() {
        // Telegram Bot Settings
        register_setting('vaser_telegram_bot_settings', 'vaser_telegram_bot_token');
        register_setting('vaser_telegram_bot_settings', 'vaser_telegram_webhook_token');
        
        // AI Settings
        register_setting('vaser_ai_settings', 'vaser_openai_api_key');
        register_setting('vaser_ai_settings', 'vaser_ai_model');
        register_setting('vaser_ai_settings', 'vaser_max_tokens_per_consultation');
        
        // Token Settings
        register_setting('vaser_token_settings', 'vaser_algorand_network');
        register_setting('vaser_token_settings', 'vaser_algorand_api_url');
        register_setting('vaser_token_settings', 'vaser_algorand_api_key');
        register_setting('vaser_token_settings', 'vaser_asset_id');
        
        // Consultation Settings
        register_setting('vaser_consultation_settings', 'vaser_consultation_cost');
        register_setting('vaser_consultation_settings', 'vaser_consultation_duration');
        register_setting('vaser_consultation_settings', 'vaser_consultation_max_duration');
        register_setting('vaser_consultation_settings', 'vaser_consultation_base_cost');
    }
    
    /**
     * Enqueue admin scripts
     */
    public function admin_enqueue_scripts($hook) {
        if (strpos($hook, 'vaser-token-bot') === false) {
            return;
        }
        
        wp_enqueue_script(
            'vaser-admin-js',
            VASER_TELEGRAM_BOT_PLUGIN_URL . 'assets/js/admin.js',
            array('jquery'),
            VASER_TELEGRAM_BOT_VERSION,
            true
        );
        
        wp_enqueue_style(
            'vaser-admin-css',
            VASER_TELEGRAM_BOT_PLUGIN_URL . 'assets/css/admin.css',
            array(),
            VASER_TELEGRAM_BOT_VERSION
        );
    }
    
    /**
     * Main admin page
     */
    public function admin_page() {
        $telegram_api = new VaserTelegramAPI();
        $bot_info = $telegram_api->get_me();
        $webhook_info = $telegram_api->get_webhook_info();
        
        ?>
        <div class="wrap">
            <h1><?php _e('Vaser Token Telegram Bot', 'vaser-token-telegram-bot'); ?></h1>
            
            <div class="vaser-admin-dashboard">
                <div class="vaser-status-cards">
                    <div class="vaser-card">
                        <h3><?php _e('Bot Status', 'vaser-token-telegram-bot'); ?></h3>
                        <?php if ($bot_info && $bot_info['ok']): ?>
                            <p class="status-success">✅ <?php _e('Connected', 'vaser-token-telegram-bot'); ?></p>
                            <p><strong><?php _e('Bot Name:', 'vaser-token-telegram-bot'); ?></strong> <?php echo esc_html($bot_info['result']['first_name']); ?></p>
                            <p><strong><?php _e('Username:', 'vaser-token-telegram-bot'); ?></strong> @<?php echo esc_html($bot_info['result']['username']); ?></p>
                        <?php else: ?>
                            <p class="status-error">❌ <?php _e('Not Connected', 'vaser-token-telegram-bot'); ?></p>
                        <?php endif; ?>
                    </div>
                    
                    <div class="vaser-card">
                        <h3><?php _e('Webhook Status', 'vaser-token-telegram-bot'); ?></h3>
                        <?php if ($webhook_info && $webhook_info['ok'] && !empty($webhook_info['result']['url'])): ?>
                            <p class="status-success">✅ <?php _e('Active', 'vaser-token-telegram-bot'); ?></p>
                            <p><strong><?php _e('URL:', 'vaser-token-telegram-bot'); ?></strong> <?php echo esc_html($webhook_info['result']['url']); ?></p>
                        <?php else: ?>
                            <p class="status-error">❌ <?php _e('Not Set', 'vaser-token-telegram-bot'); ?></p>
                        <?php endif; ?>
                    </div>
                    
                    <div class="vaser-card">
                        <h3><?php _e('Quick Stats', 'vaser-token-telegram-bot'); ?></h3>
                        <?php
                        $user_manager = new VaserUserManager();
                        $consultation_manager = new VaserMedicalConsultation();
                        $token_manager = new VaserTokenManager();
                        
                        $user_stats = $user_manager->get_user_statistics();
                        $consultation_stats = $consultation_manager->get_consultation_statistics();
                        $token_stats = $token_manager->get_token_statistics();
                        ?>
                        <p><strong><?php _e('Total Users:', 'vaser-token-telegram-bot'); ?></strong> <?php echo esc_html($user_stats['total_users']); ?></p>
                        <p><strong><?php _e('Active Consultations:', 'vaser-token-telegram-bot'); ?></strong> <?php echo esc_html($consultation_stats['active_consultations']); ?></p>
                        <p><strong><?php _e('Total Consultations:', 'vaser-token-telegram-bot'); ?></strong> <?php echo esc_html($consultation_stats['total_consultations']); ?></p>
                    </div>
                </div>
                
                <div class="vaser-actions">
                    <h2><?php _e('Quick Actions', 'vaser-token-telegram-bot'); ?></h2>
                    <p>
                        <a href="<?php echo admin_url('admin.php?page=vaser-token-bot-settings'); ?>" class="button button-primary">
                            <?php _e('Configure Settings', 'vaser-token-telegram-bot'); ?>
                        </a>
                        <a href="<?php echo admin_url('admin.php?page=vaser-token-bot-users'); ?>" class="button">
                            <?php _e('View Users', 'vaser-token-telegram-bot'); ?>
                        </a>
                        <a href="<?php echo admin_url('admin.php?page=vaser-token-bot-consultations'); ?>" class="button">
                            <?php _e('View Consultations', 'vaser-token-telegram-bot'); ?>
                        </a>
                    </p>
                </div>
            </div>
        </div>
        <?php
    }
    
    /**
     * Settings page
     */
    public function settings_page() {
        if (isset($_POST['submit'])) {
            $this->save_settings();
        }
        
        ?>
        <div class="wrap">
            <h1><?php _e('Vaser Token Bot Settings', 'vaser-token-telegram-bot'); ?></h1>
            
            <form method="post" action="">
                <?php wp_nonce_field('vaser_bot_settings', 'vaser_bot_settings_nonce'); ?>
                
                <div class="vaser-settings-tabs">
                    <nav class="nav-tab-wrapper">
                        <a href="#telegram" class="nav-tab nav-tab-active"><?php _e('Telegram Bot', 'vaser-token-telegram-bot'); ?></a>
                        <a href="#ai" class="nav-tab"><?php _e('AI Assistant', 'vaser-token-telegram-bot'); ?></a>
                        <a href="#tokens" class="nav-tab"><?php _e('Token Settings', 'vaser-token-telegram-bot'); ?></a>
                        <a href="#consultation" class="nav-tab"><?php _e('Consultation', 'vaser-token-telegram-bot'); ?></a>
                    </nav>
                    
                    <div id="telegram" class="tab-content active">
                        <h2><?php _e('Telegram Bot Configuration', 'vaser-token-telegram-bot'); ?></h2>
                        <table class="form-table">
                            <tr>
                                <th scope="row"><?php _e('Bot Token', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="text" name="vaser_telegram_bot_token" value="<?php echo esc_attr(get_option('vaser_telegram_bot_token')); ?>" class="regular-text" />
                                    <p class="description"><?php _e('Get your bot token from @BotFather on Telegram', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('Webhook Token', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="text" name="vaser_telegram_webhook_token" value="<?php echo esc_attr(get_option('vaser_telegram_webhook_token')); ?>" class="regular-text" readonly />
                                    <p class="description"><?php _e('Security token for webhook validation', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                        </table>
                    </div>
                    
                    <div id="ai" class="tab-content">
                        <h2><?php _e('AI Assistant Configuration', 'vaser-token-telegram-bot'); ?></h2>
                        <table class="form-table">
                            <tr>
                                <th scope="row"><?php _e('OpenAI API Key', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="password" name="vaser_openai_api_key" value="<?php echo esc_attr(get_option('vaser_openai_api_key')); ?>" class="regular-text" />
                                    <p class="description"><?php _e('Your OpenAI API key for AI responses', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('AI Model', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <select name="vaser_ai_model">
                                        <?php
                                        $ai_assistant = new VaserAIAssistant();
                                        $models = $ai_assistant->get_available_models();
                                        $current_model = get_option('vaser_ai_model', 'gpt-3.5-turbo');
                                        
                                        foreach ($models as $value => $label) {
                                            $selected = selected($current_model, $value, false);
                                            echo "<option value='$value' $selected>$label</option>";
                                        }
                                        ?>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('Max Tokens per Consultation', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="number" name="vaser_max_tokens_per_consultation" value="<?php echo esc_attr(get_option('vaser_max_tokens_per_consultation', 1000)); ?>" min="100" max="4000" />
                                    <p class="description"><?php _e('Maximum tokens to use per AI response', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                        </table>
                    </div>
                    
                    <div id="tokens" class="tab-content">
                        <h2><?php _e('Token Configuration', 'vaser-token-telegram-bot'); ?></h2>
                        <table class="form-table">
                            <tr>
                                <th scope="row"><?php _e('Algorand Network', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <select name="vaser_algorand_network">
                                        <option value="testnet" <?php selected(get_option('vaser_algorand_network', 'testnet'), 'testnet'); ?>><?php _e('Testnet', 'vaser-token-telegram-bot'); ?></option>
                                        <option value="mainnet" <?php selected(get_option('vaser_algorand_network', 'testnet'), 'mainnet'); ?>><?php _e('Mainnet', 'vaser-token-telegram-bot'); ?></option>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('Algorand API URL', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="url" name="vaser_algorand_api_url" value="<?php echo esc_attr(get_option('vaser_algorand_api_url', 'https://testnet-api.algonode.cloud')); ?>" class="regular-text" />
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('Algorand API Key', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="password" name="vaser_algorand_api_key" value="<?php echo esc_attr(get_option('vaser_algorand_api_key')); ?>" class="regular-text" />
                                    <p class="description"><?php _e('Optional API key for Algorand node', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('VASER Asset ID', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="number" name="vaser_asset_id" value="<?php echo esc_attr(get_option('vaser_asset_id')); ?>" class="regular-text" />
                                    <p class="description"><?php _e('Algorand Asset ID for VASER token', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                        </table>
                    </div>
                    
                    <div id="consultation" class="tab-content">
                        <h2><?php _e('Consultation Configuration', 'vaser-token-telegram-bot'); ?></h2>
                        <table class="form-table">
                            <tr>
                                <th scope="row"><?php _e('Consultation Cost (Tokens)', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="number" name="vaser_consultation_cost" value="<?php echo esc_attr(get_option('vaser_consultation_cost', 10)); ?>" min="1" />
                                    <p class="description"><?php _e('Base cost for starting a consultation', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('Consultation Duration (Seconds)', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="number" name="vaser_consultation_duration" value="<?php echo esc_attr(get_option('vaser_consultation_duration', 1800)); ?>" min="300" />
                                    <p class="description"><?php _e('Default consultation duration', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('Max Consultation Duration (Seconds)', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="number" name="vaser_consultation_max_duration" value="<?php echo esc_attr(get_option('vaser_consultation_max_duration', 3600)); ?>" min="600" />
                                    <p class="description"><?php _e('Maximum consultation duration before auto-expiry', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                            <tr>
                                <th scope="row"><?php _e('Base Consultation Cost (Tokens)', 'vaser-token-telegram-bot'); ?></th>
                                <td>
                                    <input type="number" name="vaser_consultation_base_cost" value="<?php echo esc_attr(get_option('vaser_consultation_base_cost', 5)); ?>" min="1" />
                                    <p class="description"><?php _e('Base cost for consultation calculation', 'vaser-token-telegram-bot'); ?></p>
                                </td>
                            </tr>
                        </table>
                    </div>
                </div>
                
                <?php submit_button(); ?>
            </form>
        </div>
        <?php
    }
    
    /**
     * Save settings
     */
    private function save_settings() {
        if (!wp_verify_nonce($_POST['vaser_bot_settings_nonce'], 'vaser_bot_settings')) {
            wp_die(__('Security check failed', 'vaser-token-telegram-bot'));
        }
        
        // Save Telegram settings
        update_option('vaser_telegram_bot_token', sanitize_text_field($_POST['vaser_telegram_bot_token']));
        update_option('vaser_telegram_webhook_token', sanitize_text_field($_POST['vaser_telegram_webhook_token']));
        
        // Save AI settings
        update_option('vaser_openai_api_key', sanitize_text_field($_POST['vaser_openai_api_key']));
        update_option('vaser_ai_model', sanitize_text_field($_POST['vaser_ai_model']));
        update_option('vaser_max_tokens_per_consultation', intval($_POST['vaser_max_tokens_per_consultation']));
        
        // Save token settings
        update_option('vaser_algorand_network', sanitize_text_field($_POST['vaser_algorand_network']));
        update_option('vaser_algorand_api_url', esc_url_raw($_POST['vaser_algorand_api_url']));
        update_option('vaser_algorand_api_key', sanitize_text_field($_POST['vaser_algorand_api_key']));
        update_option('vaser_asset_id', intval($_POST['vaser_asset_id']));
        
        // Save consultation settings
        update_option('vaser_consultation_cost', intval($_POST['vaser_consultation_cost']));
        update_option('vaser_consultation_duration', intval($_POST['vaser_consultation_duration']));
        update_option('vaser_consultation_max_duration', intval($_POST['vaser_consultation_max_duration']));
        update_option('vaser_consultation_base_cost', intval($_POST['vaser_consultation_base_cost']));
        
        add_action('admin_notices', function() {
            echo '<div class="notice notice-success is-dismissible"><p>' . __('Settings saved successfully!', 'vaser-token-telegram-bot') . '</p></div>';
        });
    }
    
    /**
     * Users page
     */
    public function users_page() {
        $user_manager = new VaserUserManager();
        $users = $user_manager->get_user_statistics();
        
        ?>
        <div class="wrap">
            <h1><?php _e('Vaser Token Bot Users', 'vaser-token-telegram-bot'); ?></h1>
            
            <div class="vaser-stats-grid">
                <div class="vaser-stat-card">
                    <h3><?php _e('Total Users', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($users['total_users']); ?></p>
                </div>
                <div class="vaser-stat-card">
                    <h3><?php _e('Recent Registrations', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($users['recent_registrations']); ?></p>
                </div>
                <div class="vaser-stat-card">
                    <h3><?php _e('Active Users (7 days)', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($users['active_users']); ?></p>
                </div>
            </div>
            
            <h2><?php _e('Users by Language', 'vaser-token-telegram-bot'); ?></h2>
            <table class="wp-list-table widefat fixed striped">
                <thead>
                    <tr>
                        <th><?php _e('Language', 'vaser-token-telegram-bot'); ?></th>
                        <th><?php _e('Count', 'vaser-token-telegram-bot'); ?></th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($users['users_by_language'] as $lang): ?>
                    <tr>
                        <td><?php echo esc_html($lang->language); ?></td>
                        <td><?php echo esc_html($lang->count); ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php
    }
    
    /**
     * Consultations page
     */
    public function consultations_page() {
        $consultation_manager = new VaserMedicalConsultation();
        $stats = $consultation_manager->get_consultation_statistics();
        
        ?>
        <div class="wrap">
            <h1><?php _e('Medical Consultations', 'vaser-token-telegram-bot'); ?></h1>
            
            <div class="vaser-stats-grid">
                <div class="vaser-stat-card">
                    <h3><?php _e('Total Consultations', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($stats['total_consultations']); ?></p>
                </div>
                <div class="vaser-stat-card">
                    <h3><?php _e('Active Consultations', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($stats['active_consultations']); ?></p>
                </div>
                <div class="vaser-stat-card">
                    <h3><?php _e('Completed Consultations', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($stats['completed_consultations']); ?></p>
                </div>
                <div class="vaser-stat-card">
                    <h3><?php _e('Average Duration (min)', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($stats['average_duration_minutes']); ?></p>
                </div>
            </div>
        </div>
        <?php
    }
    
    /**
     * Statistics page
     */
    public function statistics_page() {
        $user_manager = new VaserUserManager();
        $consultation_manager = new VaserMedicalConsultation();
        $token_manager = new VaserTokenManager();
        
        $user_stats = $user_manager->get_user_statistics();
        $consultation_stats = $consultation_manager->get_consultation_statistics();
        $token_stats = $token_manager->get_token_statistics();
        
        ?>
        <div class="wrap">
            <h1><?php _e('Vaser Token Bot Statistics', 'vaser-token-telegram-bot'); ?></h1>
            
            <div class="vaser-stats-grid">
                <div class="vaser-stat-card">
                    <h3><?php _e('Total Users', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($user_stats['total_users']); ?></p>
                </div>
                <div class="vaser-stat-card">
                    <h3><?php _e('Total Consultations', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($consultation_stats['total_consultations']); ?></p>
                </div>
                <div class="vaser-stat-card">
                    <h3><?php _e('Total Tokens Used', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($token_stats['total_circulation']); ?></p>
                </div>
                <div class="vaser-stat-card">
                    <h3><?php _e('Active Users', 'vaser-token-telegram-bot'); ?></h3>
                    <p class="stat-number"><?php echo esc_html($token_stats['active_users']); ?></p>
                </div>
            </div>
        </div>
        <?php
    }
}
