<?php
/**
 * Vaser User Manager Class
 * 
 * Handles user management and Telegram user integration
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserUserManager {
    
    /**
     * Constructor
     */
    public function __construct() {
        // Initialize user manager
    }
    
    /**
     * Register or update Telegram user
     * 
     * @param int $telegram_id Telegram user ID
     * @param array $user_data Telegram user data
     * @param string $language User language preference
     * @return int WordPress user ID
     */
    public function register_telegram_user($telegram_id, $user_data, $language = 'en') {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        
        // Check if user already exists
        $existing_user = $wpdb->get_row($wpdb->prepare(
            "SELECT * FROM $table_name WHERE telegram_id = %d",
            $telegram_id
        ));
        
        if ($existing_user) {
            // Update existing user
            $wpdb->update(
                $table_name,
                array(
                    'username' => $user_data['username'] ?? '',
                    'first_name' => $user_data['first_name'] ?? '',
                    'last_name' => $user_data['last_name'] ?? '',
                    'language' => $language,
                    'updated_at' => current_time('mysql'),
                ),
                array('telegram_id' => $telegram_id),
                array('%s', '%s', '%s', '%s', '%s'),
                array('%d')
            );
            
            return $this->get_or_create_wordpress_user($telegram_id, $user_data);
        }
        
        // Create new user
        $wpdb->insert(
            $table_name,
            array(
                'telegram_id' => $telegram_id,
                'username' => $user_data['username'] ?? '',
                'first_name' => $user_data['first_name'] ?? '',
                'last_name' => $user_data['last_name'] ?? '',
                'language' => $language,
                'created_at' => current_time('mysql'),
                'updated_at' => current_time('mysql'),
            ),
            array('%d', '%s', '%s', '%s', '%s', '%s', '%s')
        );
        
        return $this->get_or_create_wordpress_user($telegram_id, $user_data);
    }
    
    /**
     * Get or create WordPress user for Telegram user
     * 
     * @param int $telegram_id Telegram user ID
     * @param array $user_data Telegram user data
     * @return int WordPress user ID
     */
    private function get_or_create_wordpress_user($telegram_id, $user_data) {
        // Check if WordPress user already exists
        $existing_wp_user = get_users(array(
            'meta_key' => 'vaser_telegram_id',
            'meta_value' => $telegram_id,
            'number' => 1,
        ));
        
        if (!empty($existing_wp_user)) {
            return $existing_wp_user[0]->ID;
        }
        
        // Create new WordPress user
        $username = $this->generate_username($user_data);
        $email = $this->generate_email($telegram_id, $user_data);
        
        $user_id = wp_create_user($username, wp_generate_password(), $email);
        
        if (is_wp_error($user_id)) {
            // If username exists, try with a different one
            $username = $username . '_' . $telegram_id;
            $user_id = wp_create_user($username, wp_generate_password(), $email);
            
            if (is_wp_error($user_id)) {
                error_log('Vaser User Manager Error: ' . $user_id->get_error_message());
                return 0;
            }
        }
        
        // Set user meta
        update_user_meta($user_id, 'vaser_telegram_id', $telegram_id);
        update_user_meta($user_id, 'vaser_telegram_username', $user_data['username'] ?? '');
        update_user_meta($user_id, 'vaser_telegram_first_name', $user_data['first_name'] ?? '');
        update_user_meta($user_id, 'vaser_telegram_last_name', $user_data['last_name'] ?? '');
        update_user_meta($user_id, 'vaser_user_type', 'telegram');
        update_user_meta($user_id, 'vaser_registration_date', current_time('mysql'));
        
        // Set display name
        $display_name = trim(($user_data['first_name'] ?? '') . ' ' . ($user_data['last_name'] ?? ''));
        if (empty($display_name)) {
            $display_name = $user_data['username'] ?? 'Telegram User';
        }
        
        wp_update_user(array(
            'ID' => $user_id,
            'display_name' => $display_name,
        ));
        
        return $user_id;
    }
    
    /**
     * Generate username from Telegram user data
     * 
     * @param array $user_data Telegram user data
     * @return string Generated username
     */
    private function generate_username($user_data) {
        $username = $user_data['username'] ?? '';
        
        if (!empty($username)) {
            return 'tg_' . $username;
        }
        
        $first_name = $user_data['first_name'] ?? '';
        $last_name = $user_data['last_name'] ?? '';
        
        if (!empty($first_name)) {
            $username = strtolower($first_name);
            if (!empty($last_name)) {
                $username .= '_' . strtolower($last_name);
            }
            return 'tg_' . $username;
        }
        
        return 'tg_user_' . time();
    }
    
    /**
     * Generate email for Telegram user
     * 
     * @param int $telegram_id Telegram user ID
     * @param array $user_data Telegram user data
     * @return string Generated email
     */
    private function generate_email($telegram_id, $user_data) {
        $username = $user_data['username'] ?? 'user';
        return $username . '_' . $telegram_id . '@vaser-token.local';
    }
    
    /**
     * Get user by Telegram ID
     * 
     * @param int $telegram_id Telegram user ID
     * @return array|false User data or false if not found
     */
    public function get_user_by_telegram_id($telegram_id) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        
        $user = $wpdb->get_row($wpdb->prepare(
            "SELECT * FROM $table_name WHERE telegram_id = %d",
            $telegram_id
        ));
        
        if (!$user) {
            return false;
        }
        
        // Get WordPress user
        $wp_user = get_users(array(
            'meta_key' => 'vaser_telegram_id',
            'meta_value' => $telegram_id,
            'number' => 1,
        ));
        
        $user_data = array(
            'telegram_id' => $user->telegram_id,
            'username' => $user->username,
            'first_name' => $user->first_name,
            'last_name' => $user->last_name,
            'language' => $user->language,
            'created_at' => $user->created_at,
            'updated_at' => $user->updated_at,
            'wp_user_id' => !empty($wp_user) ? $wp_user[0]->ID : 0,
        );
        
        return $user_data;
    }
    
    /**
     * Update user language preference
     * 
     * @param int $telegram_id Telegram user ID
     * @param string $language Language code
     * @return bool True if successful, false otherwise
     */
    public function update_user_language($telegram_id, $language) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        
        $result = $wpdb->update(
            $table_name,
            array(
                'language' => $language,
                'updated_at' => current_time('mysql'),
            ),
            array('telegram_id' => $telegram_id),
            array('%s', '%s'),
            array('%d')
        );
        
        // Also update WordPress user meta
        $wp_user = get_users(array(
            'meta_key' => 'vaser_telegram_id',
            'meta_value' => $telegram_id,
            'number' => 1,
        ));
        
        if (!empty($wp_user)) {
            update_user_meta($wp_user[0]->ID, 'vaser_language', $language);
        }
        
        return $result !== false;
    }
    
    /**
     * Get user statistics
     * 
     * @return array User statistics
     */
    public function get_user_statistics() {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        
        $stats = array();
        
        // Total users
        $stats['total_users'] = $wpdb->get_var("SELECT COUNT(*) FROM $table_name");
        
        // Users by language
        $stats['users_by_language'] = $wpdb->get_results(
            "SELECT language, COUNT(*) as count FROM $table_name GROUP BY language"
        );
        
        // Recent registrations (last 24 hours)
        $stats['recent_registrations'] = $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM $table_name WHERE created_at >= %s",
            date('Y-m-d H:i:s', strtotime('-24 hours'))
        ));
        
        // Active users (last 7 days)
        $stats['active_users'] = $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM $table_name WHERE updated_at >= %s",
            date('Y-m-d H:i:s', strtotime('-7 days'))
        ));
        
        return $stats;
    }
    
    /**
     * Get user profile data
     * 
     * @param int $telegram_id Telegram user ID
     * @return array User profile data
     */
    public function get_user_profile($telegram_id) {
        $user_data = $this->get_user_by_telegram_id($telegram_id);
        
        if (!$user_data) {
            return false;
        }
        
        $profile = array(
            'telegram_id' => $user_data['telegram_id'],
            'username' => $user_data['username'],
            'name' => trim($user_data['first_name'] . ' ' . $user_data['last_name']),
            'language' => $user_data['language'],
            'member_since' => $user_data['created_at'],
            'last_active' => $user_data['updated_at'],
        );
        
        // Add wallet information if available
        if ($user_data['wp_user_id']) {
            $wallet_address = get_user_meta($user_data['wp_user_id'], 'vaser_wallet_address', true);
            if ($wallet_address) {
                $profile['wallet_address'] = $wallet_address;
                
                // Get token balance
                $token_manager = new VaserTokenManager();
                $profile['token_balance'] = $token_manager->get_user_balance($user_data['wp_user_id']);
            }
        }
        
        return $profile;
    }
    
    /**
     * Update user activity
     * 
     * @param int $telegram_id Telegram user ID
     * @return bool True if successful, false otherwise
     */
    public function update_user_activity($telegram_id) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        
        $result = $wpdb->update(
            $table_name,
            array('updated_at' => current_time('mysql')),
            array('telegram_id' => $telegram_id),
            array('%s'),
            array('%d')
        );
        
        return $result !== false;
    }
    
    /**
     * Delete user data
     * 
     * @param int $telegram_id Telegram user ID
     * @return bool True if successful, false otherwise
     */
    public function delete_user($telegram_id) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        
        // Delete from telegram users table
        $result = $wpdb->delete(
            $table_name,
            array('telegram_id' => $telegram_id),
            array('%d')
        );
        
        // Delete WordPress user if exists
        $wp_user = get_users(array(
            'meta_key' => 'vaser_telegram_id',
            'meta_value' => $telegram_id,
            'number' => 1,
        ));
        
        if (!empty($wp_user)) {
            wp_delete_user($wp_user[0]->ID);
        }
        
        return $result !== false;
    }
    
    /**
     * Get users by language
     * 
     * @param string $language Language code
     * @return array Users with specified language
     */
    public function get_users_by_language($language) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        
        $users = $wpdb->get_results($wpdb->prepare(
            "SELECT * FROM $table_name WHERE language = %s ORDER BY updated_at DESC",
            $language
        ));
        
        return $users ? $users : array();
    }
    
    /**
     * Search users
     * 
     * @param string $search_term Search term
     * @return array Matching users
     */
    public function search_users($search_term) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_telegram_users';
        
        $users = $wpdb->get_results($wpdb->prepare(
            "SELECT * FROM $table_name WHERE 
                username LIKE %s OR 
                first_name LIKE %s OR 
                last_name LIKE %s 
            ORDER BY updated_at DESC",
            '%' . $search_term . '%',
            '%' . $search_term . '%',
            '%' . $search_term . '%'
        ));
        
        return $users ? $users : array();
    }
}
