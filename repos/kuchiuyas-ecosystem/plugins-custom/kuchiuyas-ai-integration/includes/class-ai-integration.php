<?php
class Kuchiuyas_AI_Integration {
    
    public function __construct() {
        add_action('wp_enqueue_scripts', array($this, 'enqueue_scripts'));
        add_action('wp_ajax_generate_text', array($this, 'generate_text'));
        add_action('wp_ajax_nopriv_generate_text', array($this, 'generate_text'));
        add_action('wp_ajax_generate_image', array($this, 'generate_image'));
        add_action('wp_ajax_nopriv_generate_image', array($this, 'generate_image'));
        add_shortcode('kuchiuyas_ai_generator', array($this, 'ai_generator_shortcode'));
    }
    
    public function enqueue_scripts() {
        wp_enqueue_script('kuchiuyas-ai-js', KUCHIUYAS_AI_PLUGIN_URL . 'assets/js/ai-integration.js', array('jquery'), KUCHIUYAS_AI_VERSION, true);
        wp_enqueue_style('kuchiuyas-ai-css', KUCHIUYAS_AI_PLUGIN_URL . 'assets/css/ai-integration.css', array(), KUCHIUYAS_AI_VERSION);
        
        // Localize script for AJAX
        wp_localize_script('kuchiuyas-ai-js', 'kuchiuyas_ai_ajax', array(
            'ajax_url' => admin_url('admin-ajax.php'),
            'nonce' => wp_create_nonce('kuchiuyas_ai_nonce')
        ));
    }
    
    public function generate_text() {
        check_ajax_referer('kuchiuyas_ai_nonce', 'nonce');
        
        $prompt = sanitize_text_field($_POST['prompt']);
        $model = sanitize_text_field($_POST['model']);
        
        if (empty($prompt)) {
            wp_send_json_error('El prompt no puede estar vacío');
        }
        
        // Try Hugging Face first
        $huggingface = new Kuchiuyas_HuggingFace_API();
        $result = $huggingface->generate_text($prompt, $model);
        
        if ($result) {
            // Log the generation
            $this->log_generation('text', $prompt, $result, $model);
            wp_send_json_success($result);
        }
        
        // Fallback to OpenAI if available
        $openai = new Kuchiuyas_OpenAI_API();
        $result = $openai->generate_text($prompt, $model);
        
        if ($result) {
            $this->log_generation('text', $prompt, $result, $model);
            wp_send_json_success($result);
        }
        
        wp_send_json_error('No se pudo generar el contenido. Verifica la configuración de la API.');
    }
    
    public function generate_image() {
        check_ajax_referer('kuchiuyas_ai_nonce', 'nonce');
        
        $prompt = sanitize_text_field($_POST['prompt']);
        $model = sanitize_text_field($_POST['model']);
        
        if (empty($prompt)) {
            wp_send_json_error('El prompt no puede estar vacío');
        }
        
        // Try Hugging Face for image generation
        $huggingface = new Kuchiuyas_HuggingFace_API();
        $result = $huggingface->generate_image($prompt, $model);
        
        if ($result) {
            $this->log_generation('image', $prompt, $result, $model);
            wp_send_json_success($result);
        }
        
        // Fallback to OpenAI DALL-E if available
        $openai = new Kuchiuyas_OpenAI_API();
        $result = $openai->generate_image($prompt, $model);
        
        if ($result) {
            $this->log_generation('image', $prompt, $result, $model);
            wp_send_json_success($result);
        }
        
        wp_send_json_error('No se pudo generar la imagen. Verifica la configuración de la API.');
    }
    
    public function ai_generator_shortcode($atts) {
        $atts = shortcode_atts(array(
            'type' => 'text',
            'model' => 'gpt2',
            'title' => 'AI Generator'
        ), $atts);
        
        ob_start();
        ?>
        <div class="kuchiuyas-ai-generator" data-type="<?php echo esc_attr($atts['type']); ?>" data-model="<?php echo esc_attr($atts['model']); ?>">
            <h3><?php echo esc_html($atts['title']); ?></h3>
            <div class="ai-input-section">
                <textarea placeholder="Escribe tu prompt aquí..." class="ai-prompt-input"></textarea>
                <button class="kuchiuyas-button generate-btn">Generar</button>
            </div>
            <div class="ai-loading">
                <div class="spinner"></div>
                <p>Generando contenido con IA...</p>
            </div>
            <div class="ai-output-section">
                <div class="ai-result"></div>
            </div>
        </div>
        <?php
        return ob_get_clean();
    }
    
    private function log_generation($type, $prompt, $response, $model) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'kuchiuyas_ai_logs';
        
        $wpdb->insert(
            $table_name,
            array(
                'user_id' => get_current_user_id(),
                'prompt' => $prompt,
                'response' => $response,
                'model' => $model,
                'type' => $type,
                'created_at' => current_time('mysql')
            ),
            array('%d', '%s', '%s', '%s', '%s', '%s')
        );
    }
}
