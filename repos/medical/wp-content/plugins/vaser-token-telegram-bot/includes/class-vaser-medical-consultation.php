<?php
/**
 * Vaser Medical Consultation Class
 * 
 * Handles medical consultation management and tracking
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserMedicalConsultation {
    
    /**
     * Constructor
     */
    public function __construct() {
        // Initialize medical consultation manager
    }
    
    /**
     * Start a new consultation
     * 
     * @param int $user_id User ID
     * @param int $telegram_id Telegram user ID
     * @param string $language Language code
     * @return int|false Consultation ID or false on error
     */
    public function start_consultation($user_id, $telegram_id, $language = 'en') {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        
        // Check if user has an active consultation
        $active_consultation = $this->get_active_consultation($user_id);
        if ($active_consultation) {
            return $active_consultation->id;
        }
        
        // Create new consultation
        $result = $wpdb->insert(
            $table_name,
            array(
                'user_id' => $user_id,
                'telegram_id' => $telegram_id,
                'language' => $language,
                'status' => 'active',
                'started_at' => current_time('mysql'),
                'created_at' => current_time('mysql'),
            ),
            array('%d', '%d', '%s', '%s', '%s', '%s')
        );
        
        if ($result === false) {
            error_log('Vaser Medical Consultation Error: Failed to create consultation');
            return false;
        }
        
        $consultation_id = $wpdb->insert_id;
        
        // Set user consultation mode
        update_user_meta($user_id, 'vaser_consultation_mode', true);
        update_user_meta($user_id, 'vaser_consultation_id', $consultation_id);
        
        return $consultation_id;
    }
    
    /**
     * End a consultation
     * 
     * @param int $consultation_id Consultation ID
     * @param string $reason Reason for ending
     * @return bool True if successful, false otherwise
     */
    public function end_consultation($consultation_id, $reason = 'completed') {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        
        // Get consultation data
        $consultation = $wpdb->get_row($wpdb->prepare(
            "SELECT * FROM $table_name WHERE id = %d",
            $consultation_id
        ));
        
        if (!$consultation) {
            return false;
        }
        
        // Update consultation
        $result = $wpdb->update(
            $table_name,
            array(
                'status' => 'completed',
                'ended_at' => current_time('mysql'),
                'end_reason' => $reason,
                'updated_at' => current_time('mysql'),
            ),
            array('id' => $consultation_id),
            array('%s', '%s', '%s', '%s'),
            array('%d')
        );
        
        if ($result === false) {
            return false;
        }
        
        // Remove user consultation mode
        delete_user_meta($consultation->user_id, 'vaser_consultation_mode');
        delete_user_meta($consultation->user_id, 'vaser_consultation_id');
        
        // Calculate and deduct tokens
        $this->calculate_consultation_cost($consultation_id);
        
        return true;
    }
    
    /**
     * Add message to consultation
     * 
     * @param int $consultation_id Consultation ID
     * @param string $user_message User message
     * @param string $ai_response AI response
     * @return bool True if successful, false otherwise
     */
    public function add_consultation_message($consultation_id, $user_message, $ai_response) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_consultation_messages';
        
        $result = $wpdb->insert(
            $table_name,
            array(
                'consultation_id' => $consultation_id,
                'user_message' => $user_message,
                'ai_response' => $ai_response,
                'created_at' => current_time('mysql'),
            ),
            array('%d', '%s', '%s', '%s')
        );
        
        return $result !== false;
    }
    
    /**
     * Get active consultation for user
     * 
     * @param int $user_id User ID
     * @return object|false Active consultation or false if none
     */
    public function get_active_consultation($user_id) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        
        $consultation = $wpdb->get_row($wpdb->prepare(
            "SELECT * FROM $table_name WHERE user_id = %d AND status = 'active' ORDER BY started_at DESC LIMIT 1",
            $user_id
        ));
        
        return $consultation;
    }
    
    /**
     * Get consultation by ID
     * 
     * @param int $consultation_id Consultation ID
     * @return object|false Consultation data or false if not found
     */
    public function get_consultation($consultation_id) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        
        $consultation = $wpdb->get_row($wpdb->prepare(
            "SELECT * FROM $table_name WHERE id = %d",
            $consultation_id
        ));
        
        return $consultation;
    }
    
    /**
     * Get consultation messages
     * 
     * @param int $consultation_id Consultation ID
     * @return array Consultation messages
     */
    public function get_consultation_messages($consultation_id) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_consultation_messages';
        
        $messages = $wpdb->get_results($wpdb->prepare(
            "SELECT * FROM $table_name WHERE consultation_id = %d ORDER BY created_at ASC",
            $consultation_id
        ));
        
        return $messages ? $messages : array();
    }
    
    /**
     * Get user consultation history
     * 
     * @param int $user_id User ID
     * @param int $limit Number of consultations to retrieve
     * @return array Consultation history
     */
    public function get_user_consultation_history($user_id, $limit = 10) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        
        $consultations = $wpdb->get_results($wpdb->prepare(
            "SELECT * FROM $table_name WHERE user_id = %d ORDER BY started_at DESC LIMIT %d",
            $user_id,
            $limit
        ));
        
        return $consultations ? $consultations : array();
    }
    
    /**
     * Calculate consultation cost
     * 
     * @param int $consultation_id Consultation ID
     * @return int Tokens to deduct
     */
    private function calculate_consultation_cost($consultation_id) {
        $consultation = $this->get_consultation($consultation_id);
        
        if (!$consultation) {
            return 0;
        }
        
        // Get consultation duration
        $start_time = strtotime($consultation->started_at);
        $end_time = strtotime($consultation->ended_at);
        $duration = $end_time - $start_time;
        
        // Get message count
        $messages = $this->get_consultation_messages($consultation_id);
        $message_count = count($messages);
        
        // Calculate cost based on duration and messages
        $base_cost = get_option('vaser_consultation_base_cost', 5);
        $duration_cost = ceil($duration / 300) * 2; // 2 tokens per 5 minutes
        $message_cost = $message_count * 1; // 1 token per message
        
        $total_cost = $base_cost + $duration_cost + $message_cost;
        
        // Update consultation with cost
        global $wpdb;
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        
        $wpdb->update(
            $table_name,
            array(
                'tokens_used' => $total_cost,
                'duration_seconds' => $duration,
                'message_count' => $message_count,
            ),
            array('id' => $consultation_id),
            array('%d', '%d', '%d'),
            array('%d')
        );
        
        // Deduct tokens from user
        $token_manager = new VaserTokenManager();
        $token_manager->deduct_tokens($consultation->user_id, $total_cost);
        
        return $total_cost;
    }
    
    /**
     * Get consultation statistics
     * 
     * @return array Consultation statistics
     */
    public function get_consultation_statistics() {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        
        $stats = array();
        
        // Total consultations
        $stats['total_consultations'] = $wpdb->get_var("SELECT COUNT(*) FROM $table_name");
        
        // Active consultations
        $stats['active_consultations'] = $wpdb->get_var("SELECT COUNT(*) FROM $table_name WHERE status = 'active'");
        
        // Completed consultations
        $stats['completed_consultations'] = $wpdb->get_var("SELECT COUNT(*) FROM $table_name WHERE status = 'completed'");
        
        // Average consultation duration
        $avg_duration = $wpdb->get_var("SELECT AVG(duration_seconds) FROM $table_name WHERE status = 'completed'");
        $stats['average_duration_minutes'] = $avg_duration ? round($avg_duration / 60, 2) : 0;
        
        // Total tokens used
        $stats['total_tokens_used'] = $wpdb->get_var("SELECT SUM(tokens_used) FROM $table_name WHERE status = 'completed'");
        
        // Consultations by language
        $stats['consultations_by_language'] = $wpdb->get_results(
            "SELECT language, COUNT(*) as count FROM $table_name GROUP BY language"
        );
        
        // Recent consultations (last 24 hours)
        $stats['recent_consultations'] = $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM $table_name WHERE created_at >= %s",
            date('Y-m-d H:i:s', strtotime('-24 hours'))
        ));
        
        return $stats;
    }
    
    /**
     * Check if consultation has expired
     * 
     * @param int $consultation_id Consultation ID
     * @return bool True if expired, false otherwise
     */
    public function is_consultation_expired($consultation_id) {
        $consultation = $this->get_consultation($consultation_id);
        
        if (!$consultation || $consultation->status !== 'active') {
            return false;
        }
        
        $max_duration = get_option('vaser_consultation_max_duration', 3600); // 1 hour
        $start_time = strtotime($consultation->started_at);
        $current_time = time();
        
        return ($current_time - $start_time) > $max_duration;
    }
    
    /**
     * Clean up expired consultations
     * 
     * @return int Number of consultations cleaned up
     */
    public function cleanup_expired_consultations() {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        
        // Get expired consultations
        $expired_consultations = $wpdb->get_results(
            "SELECT id FROM $table_name WHERE status = 'active' AND started_at < DATE_SUB(NOW(), INTERVAL 1 HOUR)"
        );
        
        $cleaned_count = 0;
        
        foreach ($expired_consultations as $consultation) {
            if ($this->end_consultation($consultation->id, 'expired')) {
                $cleaned_count++;
            }
        }
        
        return $cleaned_count;
    }
    
    /**
     * Export consultation data
     * 
     * @param int $consultation_id Consultation ID
     * @return array Consultation export data
     */
    public function export_consultation($consultation_id) {
        $consultation = $this->get_consultation($consultation_id);
        $messages = $this->get_consultation_messages($consultation_id);
        
        if (!$consultation) {
            return false;
        }
        
        $export_data = array(
            'consultation' => array(
                'id' => $consultation->id,
                'user_id' => $consultation->user_id,
                'telegram_id' => $consultation->telegram_id,
                'language' => $consultation->language,
                'status' => $consultation->status,
                'started_at' => $consultation->started_at,
                'ended_at' => $consultation->ended_at,
                'duration_seconds' => $consultation->duration_seconds,
                'tokens_used' => $consultation->tokens_used,
                'message_count' => $consultation->message_count,
            ),
            'messages' => array(),
        );
        
        foreach ($messages as $message) {
            $export_data['messages'][] = array(
                'user_message' => $message->user_message,
                'ai_response' => $message->ai_response,
                'created_at' => $message->created_at,
            );
        }
        
        return $export_data;
    }
    
    /**
     * Create consultation tables
     */
    public function create_tables() {
        global $wpdb;
        
        $charset_collate = $wpdb->get_charset_collate();
        
        // Medical consultations table
        $table_name = $wpdb->prefix . 'vaser_medical_consultations';
        $sql = "CREATE TABLE $table_name (
            id mediumint(9) NOT NULL AUTO_INCREMENT,
            user_id bigint(20) NOT NULL,
            telegram_id bigint(20) NOT NULL,
            language varchar(10) DEFAULT 'en',
            status varchar(20) DEFAULT 'active',
            started_at datetime DEFAULT CURRENT_TIMESTAMP,
            ended_at datetime NULL,
            end_reason varchar(50) NULL,
            duration_seconds int(11) DEFAULT 0,
            tokens_used int(11) DEFAULT 0,
            message_count int(11) DEFAULT 0,
            created_at datetime DEFAULT CURRENT_TIMESTAMP,
            updated_at datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            KEY user_id (user_id),
            KEY telegram_id (telegram_id),
            KEY status (status)
        ) $charset_collate;";
        
        require_once(ABSPATH . 'wp-admin/includes/upgrade.php');
        dbDelta($sql);
        
        // Consultation messages table
        $table_name = $wpdb->prefix . 'vaser_consultation_messages';
        $sql = "CREATE TABLE $table_name (
            id mediumint(9) NOT NULL AUTO_INCREMENT,
            consultation_id mediumint(9) NOT NULL,
            user_message longtext NOT NULL,
            ai_response longtext NOT NULL,
            created_at datetime DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            KEY consultation_id (consultation_id)
        ) $charset_collate;";
        
        dbDelta($sql);
    }
}
