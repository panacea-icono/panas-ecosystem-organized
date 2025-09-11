<?php
/**
 * Vaser GPT Integration Class
 *
 * Handles GPT integration with OpenAI, Heroku, Docker, Hugging Face, GitHub and web
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserGPTIntegration {

    /**
     * OpenAI configuration
     *
     * @var array
     */
    private $openai_config = array(
        'api_key' => '',
        'model' => 'gpt-4',
        'max_tokens' => 2000,
        'temperature' => 0.7,
        'top_p' => 1,
        'frequency_penalty' => 0,
        'presence_penalty' => 0
    );

    /**
     * Heroku configuration
     *
     * @var array
     */
    private $heroku_config = array(
        'app_name' => 'vaser-gpt-api',
        'region' => 'us',
        'stack' => 'container',
        'dyno_type' => 'basic',
        'web_url' => 'https://vaser-gpt-api.herokuapp.com'
    );

    /**
     * Docker configuration
     *
     * @var array
     */
    private $docker_config = array(
        'image' => 'vaser-gpt-api',
        'port' => 8080,
        'environment' => array(
            'OPENAI_API_KEY' => '',
            'TELEGRAM_BOT_TOKEN' => '',
            'DATABASE_URL' => '',
            'REDIS_URL' => ''
        )
    );

    /**
     * Hugging Face configuration
     *
     * @var array
     */
    private $huggingface_config = array(
        'space_name' => 'vaser-medical-gpt',
        'space_url' => 'https://huggingface.co/spaces/vaser-medical-gpt',
        'model_name' => 'microsoft/DialoGPT-medium',
        'api_token' => ''
    );

    /**
     * GitHub configuration
     *
     * @var array
     */
    private $github_config = array(
        'repository' => 'panacea-icono/vaser-gpt-api',
        'branch' => 'main',
        'webhook_url' => 'https://vaser-gpt-api.herokuapp.com/webhook/github',
        'deploy_key' => ''
    );

    /**
     * Web integration configuration
     *
     * @var array
     */
    private $web_config = array(
        'frontend_url' => 'https://token.drtapiavargas.com',
        'api_url' => 'https://vaser-gpt-api.herokuapp.com',
        'webhook_url' => 'https://vaser-gpt-api.herokuapp.com/webhook/telegram',
        'admin_url' => 'https://token.drtapiavargas.com/wp-admin'
    );

    /**
     * Medical specializations
     *
     * @var array
     */
    private $medical_specializations = array(
        'plastic_surgery' => 'Cirugía Plástica y Reconstructiva',
        'medical_education' => 'Educación Médica y Académica',
        'surgical_simulation' => 'Simulación Quirúrgica',
        'patient_consultation' => 'Consultas Médicas',
        'token_economics' => 'Economía de Tokens Médicos'
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
        add_action('vaser_gpt_automation', array($this, 'run_gpt_automation'));
        add_action('vaser_gpt_webhook', array($this, 'handle_webhook'));
    }

    /**
     * Initialize GPT integration
     */
    public function init() {
        // Load configuration from environment variables
        $this->load_configuration();

        // Schedule GPT automation
        if (!wp_next_scheduled('vaser_gpt_automation')) {
            wp_schedule_event(time(), 'hourly', 'vaser_gpt_automation');
        }
    }

    /**
     * Load configuration from environment variables
     */
    private function load_configuration() {
        // Load OpenAI API key
        $this->openai_config['api_key'] = getenv('OPENAI_API_KEY') ?: get_option('vaser_openai_api_key', '');

        // Load Telegram bot token
        $this->docker_config['environment']['TELEGRAM_BOT_TOKEN'] = getenv('VASER_TELEGRAM_BOT_TOKEN') ?: get_option('vaser_telegram_bot_token', '');

        // Load database URL
        $this->docker_config['environment']['DATABASE_URL'] = getenv('DATABASE_URL') ?: get_option('vaser_database_url', '');

        // Load Redis URL
        $this->docker_config['environment']['REDIS_URL'] = getenv('REDIS_URL') ?: get_option('vaser_redis_url', '');

        // Load Hugging Face API token
        $this->huggingface_config['api_token'] = getenv('HUGGINGFACE_API_TOKEN') ?: get_option('vaser_huggingface_api_token', '');

        // Load GitHub deploy key
        $this->github_config['deploy_key'] = getenv('GITHUB_DEPLOY_KEY') ?: get_option('vaser_github_deploy_key', '');
    }

    /**
     * Run GPT automation
     */
    public function run_gpt_automation() {
        $this->update_medical_knowledge();
        $this->process_pending_consultations();
        $this->generate_educational_content();
        $this->update_surgical_simulations();
    }

    /**
     * Update medical knowledge base
     */
    public function update_medical_knowledge() {
        $knowledge_updates = array(
            'plastic_surgery' => $this->get_plastic_surgery_updates(),
            'medical_education' => $this->get_medical_education_updates(),
            'surgical_simulation' => $this->get_surgical_simulation_updates(),
            'patient_consultation' => $this->get_patient_consultation_updates()
        );

        foreach ($knowledge_updates as $specialization => $updates) {
            $this->update_specialization_knowledge($specialization, $updates);
        }
    }

    /**
     * Get plastic surgery updates
     *
     * @return array Updates
     */
    private function get_plastic_surgery_updates() {
        return array(
            'new_techniques' => array(
                'VASER liposuction' => 'Técnica avanzada de liposucción con ultrasonido',
                'Rhinoplasty 3D' => 'Rinoplastia con modelado 3D',
                'Breast augmentation' => 'Aumento de senos con técnicas modernas',
                'Facelift procedures' => 'Procedimientos de lifting facial'
            ),
            'safety_protocols' => array(
                'Pre-operative assessment' => 'Evaluación pre-operatoria completa',
                'Post-operative care' => 'Cuidados post-operatorios especializados',
                'Complication management' => 'Manejo de complicaciones',
                'Patient follow-up' => 'Seguimiento de pacientes'
            ),
            'clinic_services' => array(
                'Consultations' => 'Consultas médicas especializadas',
                'Surgeries' => 'Cirugías plásticas y reconstructivas',
                'Follow-up' => 'Seguimiento post-operatorio',
                'Emergency care' => 'Atención de emergencias'
            )
        );
    }

    /**
     * Get medical education updates
     *
     * @return array Updates
     */
    private function get_medical_education_updates() {
        return array(
            'curriculum' => array(
                'Anatomy' => 'Anatomía humana especializada',
                'Physiology' => 'Fisiología del cuerpo humano',
                'Pathology' => 'Patología médica',
                'Pharmacology' => 'Farmacología clínica'
            ),
            'simulations' => array(
                'Virtual surgery' => 'Simulaciones quirúrgicas virtuales',
                '3D modeling' => 'Modelado 3D de procedimientos',
                'Interactive learning' => 'Aprendizaje interactivo',
                'Case studies' => 'Casos de estudio reales'
            ),
            'certifications' => array(
                'Medical degree' => 'Título médico universitario',
                'Specialization' => 'Especialización en cirugía plástica',
                'Continuous education' => 'Educación médica continua',
                'International standards' => 'Estándares internacionales'
            )
        );
    }

    /**
     * Get surgical simulation updates
     *
     * @return array Updates
     */
    private function get_surgical_simulation_updates() {
        return array(
            'technologies' => array(
                'VR simulation' => 'Simulación de realidad virtual',
                'AR guidance' => 'Guía de realidad aumentada',
                '3D printing' => 'Impresión 3D de modelos',
                'AI assistance' => 'Asistencia de inteligencia artificial'
            ),
            'procedures' => array(
                'Rhinoplasty' => 'Simulación de rinoplastia',
                'Breast surgery' => 'Simulación de cirugía de senos',
                'Liposuction' => 'Simulación de liposucción',
                'Facelift' => 'Simulación de lifting facial'
            ),
            'training' => array(
                'Medical students' => 'Entrenamiento para estudiantes de medicina',
                'Residents' => 'Entrenamiento para residentes',
                'Specialists' => 'Entrenamiento para especialistas',
                'Continuous learning' => 'Aprendizaje continuo'
            )
        );
    }

    /**
     * Get patient consultation updates
     *
     * @return array Updates
     */
    private function get_patient_consultation_updates() {
        return array(
            'consultation_types' => array(
                'Initial consultation' => 'Consulta inicial',
                'Follow-up' => 'Consulta de seguimiento',
                'Pre-operative' => 'Consulta pre-operatoria',
                'Post-operative' => 'Consulta post-operatoria'
            ),
            'assessment_methods' => array(
                'Physical examination' => 'Examen físico completo',
                'Medical history' => 'Historia médica detallada',
                'Imaging studies' => 'Estudios de imagen',
                'Laboratory tests' => 'Pruebas de laboratorio'
            ),
            'treatment_planning' => array(
                'Surgical planning' => 'Planificación quirúrgica',
                'Risk assessment' => 'Evaluación de riesgos',
                'Recovery planning' => 'Planificación de recuperación',
                'Cost estimation' => 'Estimación de costos'
            )
        );
    }

    /**
     * Update specialization knowledge
     *
     * @param string $specialization Specialization name
     * @param array $updates Knowledge updates
     */
    private function update_specialization_knowledge($specialization, $updates) {
        // Update knowledge base in database
        $knowledge_data = array(
            'specialization' => $specialization,
            'updates' => $updates,
            'timestamp' => current_time('mysql'),
            'source' => 'gpt_integration'
        );

        update_option("vaser_gpt_knowledge_{$specialization}", $knowledge_data);
    }

    /**
     * Process pending consultations
     */
    public function process_pending_consultations() {
        $consultations = $this->get_pending_consultations();

        foreach ($consultations as $consultation) {
            $response = $this->generate_consultation_response($consultation);
            $this->send_consultation_response($consultation, $response);
        }
    }

    /**
     * Get pending consultations
     *
     * @return array Pending consultations
     */
    private function get_pending_consultations() {
        // Get consultations from database
        global $wpdb;

        $table_name = $wpdb->prefix . 'vaser_consultations';
        $consultations = $wpdb->get_results(
            "SELECT * FROM {$table_name} WHERE status = 'pending' AND created_at > DATE_SUB(NOW(), INTERVAL 24 HOUR)",
            ARRAY_A
        );

        return $consultations ?: array();
    }

    /**
     * Generate consultation response
     *
     * @param array $consultation Consultation data
     * @return string Response
     */
    private function generate_consultation_response($consultation) {
        $prompt = $this->build_medical_prompt($consultation);
        $response = $this->call_openai_api($prompt);

        return $response;
    }

    /**
     * Build medical prompt
     *
     * @param array $consultation Consultation data
     * @return string Prompt
     */
    private function build_medical_prompt($consultation) {
        $specialization = $consultation['specialization'] ?? 'general';
        $patient_question = $consultation['question'] ?? '';
        $medical_history = $consultation['medical_history'] ?? '';

        $prompt = "Eres un asistente médico especializado en {$this->medical_specializations[$specialization]}. ";
        $prompt .= "Eres parte del equipo de Clínica Vaser en Sucre, Bolivia, dirigida por el Dr. Tapia Vargas. ";
        $prompt .= "Tu especialidad es la cirugía plástica y la educación médica.\n\n";

        $prompt .= "Pregunta del paciente: {$patient_question}\n\n";

        if ($medical_history) {
            $prompt .= "Historia médica: {$medical_history}\n\n";
        }

        $prompt .= "Proporciona una respuesta médica profesional, educativa y útil. ";
        $prompt .= "Incluye información sobre VASER Token si es relevante para el tratamiento. ";
        $prompt .= "Recuerda que esta es solo para fines educativos y no sustituye la consulta médica profesional.\n\n";

        $prompt .= "Responde en español y mantén un tono profesional pero accesible.";

        return $prompt;
    }

    /**
     * Call OpenAI API
     *
     * @param string $prompt Prompt text
     * @return string Response
     */
    private function call_openai_api($prompt) {
        $api_key = $this->openai_config['api_key'];

        if (empty($api_key)) {
            return "Error: OpenAI API key not configured.";
        }

        $data = array(
            'model' => $this->openai_config['model'],
            'messages' => array(
                array(
                    'role' => 'system',
                    'content' => 'Eres un asistente médico especializado en cirugía plástica y educación médica. Eres parte del equipo de Clínica Vaser en Sucre, Bolivia.'
                ),
                array(
                    'role' => 'user',
                    'content' => $prompt
                )
            ),
            'max_tokens' => $this->openai_config['max_tokens'],
            'temperature' => $this->openai_config['temperature'],
            'top_p' => $this->openai_config['top_p'],
            'frequency_penalty' => $this->openai_config['frequency_penalty'],
            'presence_penalty' => $this->openai_config['presence_penalty']
        );

        $response = wp_remote_post('https://api.openai.com/v1/chat/completions', array(
            'headers' => array(
                'Authorization' => 'Bearer ' . $api_key,
                'Content-Type' => 'application/json'
            ),
            'body' => json_encode($data),
            'timeout' => 30
        ));

        if (is_wp_error($response)) {
            return "Error: " . $response->get_error_message();
        }

        $body = wp_remote_retrieve_body($response);
        $data = json_decode($body, true);

        if (isset($data['choices'][0]['message']['content'])) {
            return $data['choices'][0]['message']['content'];
        }

        return "Error: Unable to generate response.";
    }

    /**
     * Send consultation response
     *
     * @param array $consultation Consultation data
     * @param string $response Response text
     */
    private function send_consultation_response($consultation, $response) {
        $telegram_api = new VaserTelegramAPI();

        $message = "🩺 <b>Consulta Médica - Clínica Vaser</b>\n\n";
        $message .= "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n";
        $message .= "{$response}\n\n";
        $message .= "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n";
        $message .= "🌐 <b>Web:</b> https://drtapiavargas.com\n";
        $message .= "💰 <b>VASER Token:</b> Descuentos en servicios médicos\n\n";
        $message .= "⚠️ <i>Esta respuesta es solo para fines educativos y no sustituye la consulta médica profesional.</i>";

        $data = array(
            'chat_id' => $consultation['user_id'],
            'text' => $message,
            'parse_mode' => 'HTML'
        );

        $telegram_api->send_message($data);

        // Update consultation status
        $this->update_consultation_status($consultation['id'], 'completed');
    }

    /**
     * Update consultation status
     *
     * @param int $consultation_id Consultation ID
     * @param string $status New status
     */
    private function update_consultation_status($consultation_id, $status) {
        global $wpdb;

        $table_name = $wpdb->prefix . 'vaser_consultations';
        $wpdb->update(
            $table_name,
            array('status' => $status),
            array('id' => $consultation_id)
        );
    }

    /**
     * Generate educational content
     */
    public function generate_educational_content() {
        $topics = array(
            'plastic_surgery_basics' => 'Fundamentos de Cirugía Plástica',
            'surgical_techniques' => 'Técnicas Quirúrgicas',
            'patient_care' => 'Cuidado del Paciente',
            'medical_ethics' => 'Ética Médica'
        );

        foreach ($topics as $topic_key => $topic_name) {
            $content = $this->generate_topic_content($topic_key, $topic_name);
            $this->publish_educational_content($topic_key, $content);
        }
    }

    /**
     * Generate topic content
     *
     * @param string $topic_key Topic key
     * @param string $topic_name Topic name
     * @return string Content
     */
    private function generate_topic_content($topic_key, $topic_name) {
        $prompt = "Genera contenido educativo sobre {$topic_name} para estudiantes de medicina y profesionales de la salud. ";
        $prompt .= "El contenido debe ser técnico pero accesible, incluir ejemplos prácticos y referencias a la Clínica Vaser. ";
        $prompt .= "Incluye información sobre VASER Token cuando sea relevante. ";
        $prompt .= "Responde en español y mantén un tono profesional.";

        return $this->call_openai_api($prompt);
    }

    /**
     * Publish educational content
     *
     * @param string $topic_key Topic key
     * @param string $content Content
     */
    private function publish_educational_content($topic_key, $content) {
        // Publish to WordPress
        $post_data = array(
            'post_title' => "Educación Médica: {$topic_key}",
            'post_content' => $content,
            'post_status' => 'publish',
            'post_type' => 'medical_education',
            'meta_input' => array(
                'topic_key' => $topic_key,
                'generated_by' => 'gpt_integration',
                'clinic' => 'Clínica Vaser'
            )
        );

        wp_insert_post($post_data);

        // Send to Telegram channels
        $this->send_educational_content_to_channels($topic_key, $content);
    }

    /**
     * Send educational content to channels
     *
     * @param string $topic_key Topic key
     * @param string $content Content
     */
    private function send_educational_content_to_channels($topic_key, $content) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "📚 <b>Contenido Educativo Médico</b>\n\n";
        $message .= "🎓 <b>Tema:</b> {$topic_key}\n\n";
        $message .= substr($content, 0, 500) . "...\n\n";
        $message .= "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n";
        $message .= "🌐 <b>Web:</b> https://drtapiavargas.com\n";
        $message .= "💰 <b>VASER Token:</b> Educación médica tokenizada";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Update surgical simulations
     */
    public function update_surgical_simulations() {
        $simulations = array(
            'rhinoplasty' => 'Simulación de Rinoplastia',
            'breast_augmentation' => 'Simulación de Aumento de Senos',
            'liposuction' => 'Simulación de Liposucción',
            'facelift' => 'Simulación de Lifting Facial'
        );

        foreach ($simulations as $simulation_key => $simulation_name) {
            $simulation_data = $this->generate_simulation_data($simulation_key, $simulation_name);
            $this->update_simulation_database($simulation_key, $simulation_data);
        }
    }

    /**
     * Generate simulation data
     *
     * @param string $simulation_key Simulation key
     * @param string $simulation_name Simulation name
     * @return array Simulation data
     */
    private function generate_simulation_data($simulation_key, $simulation_name) {
        $prompt = "Genera datos de simulación para {$simulation_name}. ";
        $prompt .= "Incluye pasos del procedimiento, puntos de atención, riesgos potenciales y resultados esperados. ";
        $prompt .= "El contenido debe ser técnico y detallado para uso en simulaciones médicas. ";
        $prompt .= "Responde en español y mantén un tono profesional.";

        $content = $this->call_openai_api($prompt);

        return array(
            'simulation_key' => $simulation_key,
            'simulation_name' => $simulation_name,
            'content' => $content,
            'steps' => $this->extract_simulation_steps($content),
            'risks' => $this->extract_simulation_risks($content),
            'results' => $this->extract_simulation_results($content),
            'timestamp' => current_time('mysql')
        );
    }

    /**
     * Extract simulation steps
     *
     * @param string $content Content
     * @return array Steps
     */
    private function extract_simulation_steps($content) {
        // Extract steps from content using regex or AI
        preg_match_all('/\d+\.\s*([^\.]+)/', $content, $matches);
        return $matches[1] ?? array();
    }

    /**
     * Extract simulation risks
     *
     * @param string $content Content
     * @return array Risks
     */
    private function extract_simulation_risks($content) {
        // Extract risks from content using regex or AI
        preg_match_all('/Riesgo[s]?:?\s*([^\.]+)/i', $content, $matches);
        return $matches[1] ?? array();
    }

    /**
     * Extract simulation results
     *
     * @param string $content Content
     * @return array Results
     */
    private function extract_simulation_results($content) {
        // Extract results from content using regex or AI
        preg_match_all('/Resultado[s]?:?\s*([^\.]+)/i', $content, $matches);
        return $matches[1] ?? array();
    }

    /**
     * Update simulation database
     *
     * @param string $simulation_key Simulation key
     * @param array $simulation_data Simulation data
     */
    private function update_simulation_database($simulation_key, $simulation_data) {
        update_option("vaser_simulation_{$simulation_key}", $simulation_data);
    }

    /**
     * Handle webhook
     */
    public function handle_webhook() {
        $input = file_get_contents('php://input');
        $data = json_decode($input, true);

        if (isset($data['message'])) {
            $this->process_telegram_message($data['message']);
        }

        if (isset($data['github'])) {
            $this->process_github_webhook($data['github']);
        }
    }

    /**
     * Process Telegram message
     *
     * @param array $message Message data
     */
    private function process_telegram_message($message) {
        $user_id = $message['from']['id'];
        $text = $message['text'] ?? '';
        $chat_id = $message['chat']['id'];

        // Check if message is a medical consultation
        if (strpos($text, '/consulta') === 0 || strpos($text, '/consultation') === 0) {
            $this->handle_medical_consultation($user_id, $text, $chat_id);
        }

        // Check if message is a simulation request
        if (strpos($text, '/simulacion') === 0 || strpos($text, '/simulation') === 0) {
            $this->handle_simulation_request($user_id, $text, $chat_id);
        }
    }

    /**
     * Handle medical consultation
     *
     * @param int $user_id User ID
     * @param string $text Message text
     * @param int $chat_id Chat ID
     */
    private function handle_medical_consultation($user_id, $text, $chat_id) {
        // Extract question from message
        $question = str_replace(array('/consulta', '/consultation'), '', $text);
        $question = trim($question);

        if (empty($question)) {
            $response = "Por favor, proporciona tu pregunta médica después del comando /consulta.";
        } else {
            // Create consultation record
            $consultation_id = $this->create_consultation_record($user_id, $question, $chat_id);

            // Generate response
            $response = $this->generate_consultation_response(array(
                'id' => $consultation_id,
                'question' => $question,
                'user_id' => $user_id,
                'specialization' => 'general'
            ));
        }

        // Send response
        $telegram_api = new VaserTelegramAPI();
        $telegram_api->send_message(array(
            'chat_id' => $chat_id,
            'text' => $response,
            'parse_mode' => 'HTML'
        ));
    }

    /**
     * Handle simulation request
     *
     * @param int $user_id User ID
     * @param string $text Message text
     * @param int $chat_id Chat ID
     */
    private function handle_simulation_request($user_id, $text, $chat_id) {
        // Extract simulation type from message
        $simulation_type = str_replace(array('/simulacion', '/simulation'), '', $text);
        $simulation_type = trim($simulation_type);

        if (empty($simulation_type)) {
            $response = "Por favor, especifica el tipo de simulación después del comando /simulacion.\n\nTipos disponibles:\n• rinoplastia\n• aumento_senos\n• liposuccion\n• lifting_facial";
        } else {
            // Get simulation data
            $simulation_data = get_option("vaser_simulation_{$simulation_type}", array());

            if (empty($simulation_data)) {
                $response = "Simulación no encontrada. Tipos disponibles:\n• rinoplastia\n• aumento_senos\n• liposuccion\n• lifting_facial";
            } else {
                $response = "🎯 <b>Simulación: {$simulation_data['simulation_name']}</b>\n\n";
                $response .= "{$simulation_data['content']}\n\n";
                $response .= "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n";
                $response .= "🌐 <b>Web:</b> https://drtapiavargas.com\n";
                $response .= "💰 <b>VASER Token:</b> Simulaciones médicas tokenizadas";
            }
        }

        // Send response
        $telegram_api = new VaserTelegramAPI();
        $telegram_api->send_message(array(
            'chat_id' => $chat_id,
            'text' => $response,
            'parse_mode' => 'HTML'
        ));
    }

    /**
     * Create consultation record
     *
     * @param int $user_id User ID
     * @param string $question Question text
     * @param int $chat_id Chat ID
     * @return int Consultation ID
     */
    private function create_consultation_record($user_id, $question, $chat_id) {
        global $wpdb;

        $table_name = $wpdb->prefix . 'vaser_consultations';

        $wpdb->insert(
            $table_name,
            array(
                'user_id' => $user_id,
                'chat_id' => $chat_id,
                'question' => $question,
                'status' => 'pending',
                'created_at' => current_time('mysql')
            )
        );

        return $wpdb->insert_id;
    }

    /**
     * Process GitHub webhook
     *
     * @param array $github_data GitHub data
     */
    private function process_github_webhook($github_data) {
        // Handle GitHub webhook for deployment
        if (isset($github_data['ref']) && $github_data['ref'] === 'refs/heads/main') {
            $this->trigger_heroku_deployment();
        }
    }

    /**
     * Trigger Heroku deployment
     */
    private function trigger_heroku_deployment() {
        // Trigger Heroku deployment via API
        $heroku_api_key = getenv('HEROKU_API_KEY') ?: get_option('vaser_heroku_api_key', '');

        if (!empty($heroku_api_key)) {
            $response = wp_remote_post("https://api.heroku.com/apps/{$this->heroku_config['app_name']}/releases", array(
                'headers' => array(
                    'Authorization' => 'Bearer ' . $heroku_api_key,
                    'Content-Type' => 'application/json',
                    'Accept' => 'application/vnd.heroku+json; version=3'
                ),
                'body' => json_encode(array(
                    'source_blob' => array(
                        'url' => 'https://github.com/' . $this->github_config['repository'] . '/archive/main.tar.gz'
                    )
                ))
            ));
        }
    }

    /**
     * Get configuration
     *
     * @return array Configuration
     */
    public function get_configuration() {
        return array(
            'openai' => $this->openai_config,
            'heroku' => $this->heroku_config,
            'docker' => $this->docker_config,
            'huggingface' => $this->huggingface_config,
            'github' => $this->github_config,
            'web' => $this->web_config
        );
    }

    /**
     * Generate integration summary
     *
     * @return string Summary
     */
    public function generate_integration_summary() {
        return "🤖 <b>Integración GPT Completa</b>\n\n" .
               "🧠 <b>OpenAI:</b> GPT-4 para consultas médicas\n" .
               "☁️ <b>Heroku:</b> API desplegada en la nube\n" .
               "🐳 <b>Docker:</b> Contenedores para desarrollo\n" .
               "🤗 <b>Hugging Face:</b> Modelos de IA médica\n" .
               "🐙 <b>GitHub:</b> Control de versiones y CI/CD\n" .
               "🌐 <b>Web:</b> Integración con página web\n\n" .
               "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n" .
               "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
               "💰 <b>VASER Token:</b> Servicios médicos tokenizados";
    }
}
