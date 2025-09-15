<?php
/**
 * Plugin Name: Kuchiuyas AI Integration
 * Description: Integración de IA para el ecosistema Kuchiuyas
 * Version: 1.0.0
 * Author: Panacea Icono S.A.
 * License: GPL v2 or later
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

// Define plugin constants
define('KUCHIUYAS_AI_VERSION', '1.0.0');
define('KUCHIUYAS_AI_PLUGIN_URL', plugin_dir_url(__FILE__));
define('KUCHIUYAS_AI_PLUGIN_PATH', plugin_dir_path(__FILE__));

// Include required files
require_once KUCHIUYAS_AI_PLUGIN_PATH . 'includes/class-ai-integration.php';
require_once KUCHIUYAS_AI_PLUGIN_PATH . 'includes/class-huggingface-api.php';
require_once KUCHIUYAS_AI_PLUGIN_PATH . 'includes/class-openai-api.php';

// Initialize the plugin
function kuchiuyas_ai_init() {
    new Kuchiuyas_AI_Integration();
}
add_action('plugins_loaded', 'kuchiuyas_ai_init');

// Activation hook
register_activation_hook(__FILE__, 'kuchiuyas_ai_activate');
function kuchiuyas_ai_activate() {
    // Create necessary database tables
    global $wpdb;
    
    $table_name = $wpdb->prefix . 'kuchiuyas_ai_logs';
    $charset_collate = $wpdb->get_charset_collate();
    
    $sql = "CREATE TABLE $table_name (
        id mediumint(9) NOT NULL AUTO_INCREMENT,
        user_id bigint(20) NOT NULL,
        prompt text NOT NULL,
        response text NOT NULL,
        model varchar(100) NOT NULL,
        type varchar(50) NOT NULL,
        created_at datetime DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (id)
    ) $charset_collate;";
    
    require_once(ABSPATH . 'wp-admin/includes/upgrade.php');
    dbDelta($sql);
    
    // Set default options
    update_option('kuchiuyas_ai_version', KUCHIUYAS_AI_VERSION);
    update_option('kuchiuyas_ai_huggingface_api_key', '');
    update_option('kuchiuyas_ai_openai_api_key', '');
}

// Deactivation hook
register_deactivation_hook(__FILE__, 'kuchiuyas_ai_deactivate');
function kuchiuyas_ai_deactivate() {
    // Clean up if necessary
    wp_clear_scheduled_hook('kuchiuyas_ai_cleanup_logs');
}

// Add admin menu
add_action('admin_menu', 'kuchiuyas_ai_admin_menu');
function kuchiuyas_ai_admin_menu() {
    add_menu_page(
        'Kuchiuyas AI',
        'Kuchiuyas AI',
        'manage_options',
        'kuchiuyas-ai',
        'kuchiuyas_ai_admin_page',
        'dashicons-robot',
        30
    );
    
    add_submenu_page(
        'kuchiuyas-ai',
        'Configuración',
        'Configuración',
        'manage_options',
        'kuchiuyas-ai-settings',
        'kuchiuyas_ai_settings_page'
    );
    
    add_submenu_page(
        'kuchiuyas-ai',
        'Logs',
        'Logs',
        'manage_options',
        'kuchiuyas-ai-logs',
        'kuchiuyas_ai_logs_page'
    );
}

// Admin page callback
function kuchiuyas_ai_admin_page() {
    ?>
    <div class="wrap">
        <h1>Kuchiuyas AI Integration</h1>
        <div class="kuchiuyas-ai-dashboard">
            <div class="dashboard-widget">
                <h2>Generación de Texto</h2>
                <p>Genera contenido de texto usando modelos de IA avanzados.</p>
                <button class="button button-primary" onclick="testTextGeneration()">Probar Generación</button>
            </div>
            
            <div class="dashboard-widget">
                <h2>Generación de Imágenes</h2>
                <p>Crea imágenes únicas usando inteligencia artificial.</p>
                <button class="button button-primary" onclick="testImageGeneration()">Probar Generación</button>
            </div>
            
            <div class="dashboard-widget">
                <h2>Estadísticas</h2>
                <p>Ve las estadísticas de uso de la IA.</p>
                <button class="button" onclick="showStats()">Ver Estadísticas</button>
            </div>
        </div>
    </div>
    
    <script>
    function testTextGeneration() {
        // Test text generation functionality
        alert('Funcionalidad de prueba de generación de texto');
    }
    
    function testImageGeneration() {
        // Test image generation functionality
        alert('Funcionalidad de prueba de generación de imágenes');
    }
    
    function showStats() {
        // Show usage statistics
        alert('Mostrando estadísticas de uso');
    }
    </script>
    
    <style>
    .kuchiuyas-ai-dashboard {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
        gap: 20px;
        margin-top: 20px;
    }
    
    .dashboard-widget {
        background: #fff;
        border: 1px solid #ccd0d4;
        border-radius: 4px;
        padding: 20px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.1);
    }
    
    .dashboard-widget h2 {
        margin-top: 0;
        color: #2E8B57;
    }
    </style>
    <?php
}

// Settings page callback
function kuchiuyas_ai_settings_page() {
    if (isset($_POST['submit'])) {
        update_option('kuchiuyas_ai_huggingface_api_key', sanitize_text_field($_POST['huggingface_api_key']));
        update_option('kuchiuyas_ai_openai_api_key', sanitize_text_field($_POST['openai_api_key']));
        echo '<div class="notice notice-success"><p>Configuración guardada correctamente.</p></div>';
    }
    
    $hf_key = get_option('kuchiuyas_ai_huggingface_api_key', '');
    $openai_key = get_option('kuchiuyas_ai_openai_api_key', '');
    ?>
    <div class="wrap">
        <h1>Configuración de Kuchiuyas AI</h1>
        <form method="post" action="">
            <table class="form-table">
                <tr>
                    <th scope="row">Hugging Face API Key</th>
                    <td>
                        <input type="password" name="huggingface_api_key" value="<?php echo esc_attr($hf_key); ?>" class="regular-text" />
                        <p class="description">Tu clave de API de Hugging Face para generación de contenido.</p>
                    </td>
                </tr>
                <tr>
                    <th scope="row">OpenAI API Key</th>
                    <td>
                        <input type="password" name="openai_api_key" value="<?php echo esc_attr($openai_key); ?>" class="regular-text" />
                        <p class="description">Tu clave de API de OpenAI para modelos avanzados.</p>
                    </td>
                </tr>
            </table>
            <?php submit_button(); ?>
        </form>
    </div>
    <?php
}

// Logs page callback
function kuchiuyas_ai_logs_page() {
    global $wpdb;
    $table_name = $wpdb->prefix . 'kuchiuyas_ai_logs';
    
    $logs = $wpdb->get_results("SELECT * FROM $table_name ORDER BY created_at DESC LIMIT 50");
    ?>
    <div class="wrap">
        <h1>Logs de Kuchiuyas AI</h1>
        <table class="wp-list-table widefat fixed striped">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Usuario</th>
                    <th>Prompt</th>
                    <th>Modelo</th>
                    <th>Tipo</th>
                    <th>Fecha</th>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($logs as $log) : ?>
                <tr>
                    <td><?php echo $log->id; ?></td>
                    <td><?php echo get_userdata($log->user_id)->display_name ?? 'N/A'; ?></td>
                    <td><?php echo wp_trim_words($log->prompt, 10); ?></td>
                    <td><?php echo esc_html($log->model); ?></td>
                    <td><?php echo esc_html($log->type); ?></td>
                    <td><?php echo $log->created_at; ?></td>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <?php
}
