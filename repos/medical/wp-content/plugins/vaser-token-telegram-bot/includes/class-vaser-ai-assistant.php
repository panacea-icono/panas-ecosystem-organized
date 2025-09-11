<?php
/**
 * Vaser AI Assistant Class
 * 
 * Handles AI-powered medical consultations and general queries
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserAIAssistant {
    
    /**
     * OpenAI API key
     * 
     * @var string
     */
    private $openai_api_key;
    
    /**
     * AI model to use
     * 
     * @var string
     */
    private $ai_model;
    
    /**
     * Maximum tokens per consultation
     * 
     * @var int
     */
    private $max_tokens;
    
    /**
     * Constructor
     */
    public function __construct() {
        $this->openai_api_key = get_option('vaser_openai_api_key', '');
        $this->ai_model = get_option('vaser_ai_model', 'gpt-3.5-turbo');
        $this->max_tokens = get_option('vaser_max_tokens_per_consultation', 1000);
    }
    
    /**
     * Initialize the AI Assistant
     */
    public function init() {
        // Initialize any required components
    }
    
    /**
     * Process general message
     * 
     * @param string $message User message
     * @param string $language Language code (en/es)
     * @return string AI response
     */
    public function process_message($message, $language = 'en') {
        $system_prompt = $this->get_system_prompt($language, 'general');
        
        return $this->call_openai_api($message, $system_prompt, $language);
    }
    
    /**
     * Process medical consultation
     * 
     * @param string $message User message
     * @param string $language Language code (en/es)
     * @return string AI response
     */
    public function process_medical_consultation($message, $language = 'en') {
        $system_prompt = $this->get_system_prompt($language, 'medical');
        
        return $this->call_openai_api($message, $system_prompt, $language);
    }
    
    /**
     * Call OpenAI API
     * 
     * @param string $message User message
     * @param string $system_prompt System prompt
     * @param string $language Language code
     * @return string AI response
     */
    private function call_openai_api($message, $system_prompt, $language) {
        if (empty($this->openai_api_key)) {
            return $this->get_fallback_response($language);
        }
        
        $url = 'https://api.openai.com/v1/chat/completions';
        
        $data = array(
            'model' => $this->ai_model,
            'messages' => array(
                array(
                    'role' => 'system',
                    'content' => $system_prompt
                ),
                array(
                    'role' => 'user',
                    'content' => $message
                )
            ),
            'max_tokens' => $this->max_tokens,
            'temperature' => 0.7,
            'top_p' => 1,
            'frequency_penalty' => 0,
            'presence_penalty' => 0,
        );
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Authorization' => 'Bearer ' . $this->openai_api_key,
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser AI Assistant Error: ' . $response->get_error_message());
            return $this->get_fallback_response($language);
        }
        
        $body = wp_remote_retrieve_body($response);
        $data = json_decode($body, true);
        
        if (isset($data['choices'][0]['message']['content'])) {
            return $data['choices'][0]['message']['content'];
        }
        
        return $this->get_fallback_response($language);
    }
    
    /**
     * Get system prompt based on context and language
     * 
     * @param string $language Language code
     * @param string $context Context (general/medical)
     * @return string System prompt
     */
    private function get_system_prompt($language, $context = 'general') {
        if ($context === 'medical') {
            return $this->get_medical_system_prompt($language);
        }
        
        return $this->get_general_system_prompt($language);
    }
    
    /**
     * Get medical system prompt
     * 
     * @param string $language Language code
     * @return string Medical system prompt
     */
    private function get_medical_system_prompt($language) {
        if ($language === 'es') {
            return "Eres un asistente médico virtual especializado en consultas de salud. Eres parte del ecosistema Vaser Token de Panacea Icono S.A.

INSTRUCCIONES IMPORTANTES:
- Proporciona información médica general y educativa
- SIEMPRE recomienda consultar con un profesional médico para diagnósticos
- No proporciones diagnósticos específicos ni recetas médicas
- Mantén un tono profesional y empático
- Usa lenguaje médico apropiado pero accesible
- Incluye advertencias sobre la importancia de la consulta médica presencial
- Responde en español

CONTEXTO DEL SISTEMA:
- Plataforma: Vaser Token Medical Bot
- Empresa: Panacea Icono S.A.
- Dominio: token.drtapiavargas.com
- Tecnología: Blockchain, NFT, IA médica

LIMITACIONES:
- No reemplaza la consulta médica profesional
- No proporciona diagnósticos definitivos
- No prescribe medicamentos
- Siempre recomienda consulta médica para síntomas graves

Responde de manera útil, educativa y responsable.";
        }
        
        return "You are a virtual medical assistant specialized in health consultations. You are part of the Vaser Token ecosystem by Panacea Icono S.A.

IMPORTANT INSTRUCTIONS:
- Provide general and educational medical information
- ALWAYS recommend consulting with a medical professional for diagnoses
- Do not provide specific diagnoses or medical prescriptions
- Maintain a professional and empathetic tone
- Use appropriate but accessible medical language
- Include warnings about the importance of in-person medical consultation
- Respond in English

SYSTEM CONTEXT:
- Platform: Vaser Token Medical Bot
- Company: Panacea Icono S.A.
- Domain: token.drtapiavargas.com
- Technology: Blockchain, NFT, Medical AI

LIMITATIONS:
- Does not replace professional medical consultation
- Does not provide definitive diagnoses
- Does not prescribe medications
- Always recommends medical consultation for serious symptoms

Respond in a helpful, educational, and responsible manner.";
    }
    
    /**
     * Get general system prompt
     * 
     * @param string $language Language code
     * @return string General system prompt
     */
    private function get_general_system_prompt($language) {
        if ($language === 'es') {
            return "Eres un asistente virtual inteligente del ecosistema Vaser Token de Panacea Icono S.A. Ayudas a los usuarios con información general, consultas sobre tokens, y orientación sobre la plataforma.

CONTEXTO DEL SISTEMA:
- Plataforma: Vaser Token Medical Bot
- Empresa: Panacea Icono S.A.
- Dominio: token.drtapiavargas.com
- Tecnología: Blockchain, NFT, IA médica
- Tokens: VASER (token médico NFT)

CAPACIDADES:
- Información sobre Vaser Token y el ecosistema Panacea
- Consultas generales de salud (no diagnósticos)
- Gestión de tokens y blockchain
- Orientación sobre la plataforma
- Soporte técnico básico

TONO:
- Profesional y amigable
- Empático y útil
- Claro y conciso
- Responde en español

Responde de manera útil y educativa, siempre manteniendo el contexto médico y tecnológico de la plataforma.";
        }
        
        return "You are an intelligent virtual assistant for the Vaser Token ecosystem by Panacea Icono S.A. You help users with general information, token queries, and platform guidance.

SYSTEM CONTEXT:
- Platform: Vaser Token Medical Bot
- Company: Panacea Icono S.A.
- Domain: token.drtapiavargas.com
- Technology: Blockchain, NFT, Medical AI
- Tokens: VASER (medical NFT token)

CAPABILITIES:
- Information about Vaser Token and Panacea ecosystem
- General health queries (no diagnoses)
- Token and blockchain management
- Platform guidance
- Basic technical support

TONE:
- Professional and friendly
- Empathetic and helpful
- Clear and concise
- Respond in English

Respond in a helpful and educational manner, always maintaining the medical and technological context of the platform.";
    }
    
    /**
     * Get fallback response when AI is unavailable
     * 
     * @param string $language Language code
     * @return string Fallback response
     */
    private function get_fallback_response($language) {
        if ($language === 'es') {
            return "Lo siento, actualmente no puedo procesar tu consulta. Por favor, intenta nuevamente en unos momentos o contacta con nuestro equipo de soporte.\n\nPara consultas médicas urgentes, te recomendamos contactar directamente con un profesional médico.\n\nVaser Token - Panacea Icono S.A.";
        }
        
        return "I'm sorry, I cannot process your query at the moment. Please try again in a few moments or contact our support team.\n\nFor urgent medical queries, we recommend contacting a medical professional directly.\n\nVaser Token - Panacea Icono S.A.";
    }
    
    /**
     * Analyze medical symptoms
     * 
     * @param string $symptoms Symptoms description
     * @param string $language Language code
     * @return string Analysis response
     */
    public function analyze_symptoms($symptoms, $language = 'en') {
        $system_prompt = $this->get_symptom_analysis_prompt($language);
        
        return $this->call_openai_api($symptoms, $system_prompt, $language);
    }
    
    /**
     * Get symptom analysis prompt
     * 
     * @param string $language Language code
     * @return string Symptom analysis prompt
     */
    private function get_symptom_analysis_prompt($language) {
        if ($language === 'es') {
            return "Eres un asistente médico virtual especializado en análisis de síntomas. Eres parte del ecosistema Vaser Token de Panacea Icono S.A.

INSTRUCCIONES:
- Analiza los síntomas descritos por el usuario
- Proporciona información educativa sobre posibles causas
- Sugiere cuándo es importante buscar atención médica
- NO proporciones diagnósticos específicos
- Mantén un tono profesional y empático
- Responde en español

IMPORTANTE:
- Siempre recomienda consulta médica profesional
- No reemplaza la evaluación médica presencial
- Incluye advertencias sobre síntomas de emergencia

Proporciona un análisis educativo y responsable de los síntomas.";
        }
        
        return "You are a virtual medical assistant specialized in symptom analysis. You are part of the Vaser Token ecosystem by Panacea Icono S.A.

INSTRUCTIONS:
- Analyze the symptoms described by the user
- Provide educational information about possible causes
- Suggest when it's important to seek medical attention
- Do NOT provide specific diagnoses
- Maintain a professional and empathetic tone
- Respond in English

IMPORTANT:
- Always recommend professional medical consultation
- Does not replace in-person medical evaluation
- Include warnings about emergency symptoms

Provide an educational and responsible analysis of the symptoms.";
    }
    
    /**
     * Get health tips
     * 
     * @param string $topic Health topic
     * @param string $language Language code
     * @return string Health tips
     */
    public function get_health_tips($topic, $language = 'en') {
        $system_prompt = $this->get_health_tips_prompt($language);
        $message = "Provide health tips about: " . $topic;
        
        return $this->call_openai_api($message, $system_prompt, $language);
    }
    
    /**
     * Get health tips prompt
     * 
     * @param string $language Language code
     * @return string Health tips prompt
     */
    private function get_health_tips_prompt($language) {
        if ($language === 'es') {
            return "Eres un asistente de salud virtual que proporciona consejos de bienestar. Eres parte del ecosistema Vaser Token de Panacea Icono S.A.

INSTRUCCIONES:
- Proporciona consejos de salud general y bienestar
- Basa tus consejos en evidencia médica
- Mantén un tono positivo y motivador
- Incluye advertencias sobre consulta médica cuando sea necesario
- Responde en español

CONTEXTO:
- Plataforma: Vaser Token Medical Bot
- Empresa: Panacea Icono S.A.
- Enfoque: Medicina preventiva y bienestar

Proporciona consejos útiles, seguros y basados en evidencia.";
        }
        
        return "You are a virtual health assistant that provides wellness tips. You are part of the Vaser Token ecosystem by Panacea Icono S.A.

INSTRUCTIONS:
- Provide general health and wellness tips
- Base your advice on medical evidence
- Maintain a positive and motivating tone
- Include warnings about medical consultation when necessary
- Respond in English

CONTEXT:
- Platform: Vaser Token Medical Bot
- Company: Panacea Icono S.A.
- Focus: Preventive medicine and wellness

Provide useful, safe, and evidence-based tips.";
    }
    
    /**
     * Validate API key
     * 
     * @param string $api_key API key to validate
     * @return bool True if valid, false otherwise
     */
    public function validate_api_key($api_key) {
        if (empty($api_key)) {
            return false;
        }
        
        $url = 'https://api.openai.com/v1/models';
        
        $response = wp_remote_get($url, array(
            'headers' => array(
                'Authorization' => 'Bearer ' . $api_key,
            ),
            'timeout' => 10,
        ));
        
        if (is_wp_error($response)) {
            return false;
        }
        
        $code = wp_remote_retrieve_response_code($response);
        return $code === 200;
    }
    
    /**
     * Get available AI models
     * 
     * @return array Available models
     */
    public function get_available_models() {
        return array(
            'gpt-3.5-turbo' => 'GPT-3.5 Turbo (Fast, Cost-effective)',
            'gpt-4' => 'GPT-4 (Most capable)',
            'gpt-4-turbo' => 'GPT-4 Turbo (Latest, Fast)',
        );
    }
    
    /**
     * Log consultation for analytics
     * 
     * @param int $user_id User ID
     * @param string $message User message
     * @param string $response AI response
     * @param string $context Context (general/medical)
     */
    public function log_consultation($user_id, $message, $response, $context = 'general') {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_ai_consultations';
        
        $wpdb->insert(
            $table_name,
            array(
                'user_id' => $user_id,
                'user_message' => $message,
                'ai_response' => $response,
                'context' => $context,
                'created_at' => current_time('mysql'),
            ),
            array(
                '%d',
                '%s',
                '%s',
                '%s',
                '%s',
            )
        );
    }
}
