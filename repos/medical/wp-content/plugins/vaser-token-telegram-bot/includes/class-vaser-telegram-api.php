<?php
/**
 * Vaser Telegram API Class
 * 
 * Handles all Telegram Bot API interactions
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserTelegramAPI {
    
    /**
     * Telegram Bot API base URL
     * 
     * @var string
     */
    private $api_url = 'https://api.telegram.org/bot';
    
    /**
     * Bot token
     * 
     * @var string
     */
    private $bot_token;
    
    /**
     * Constructor
     */
    public function __construct() {
        // Prefer environment variable for security; fallback to WP option
        $envToken = getenv('VASER_TELEGRAM_BOT_TOKEN');
        $this->bot_token = !empty($envToken) ? $envToken : get_option('vaser_telegram_bot_token', '');
    }
    
    /**
     * Initialize the API
     */
    public function init() {
        // Set webhook if not already set
        $this->set_webhook_if_needed();
    }
    
    /**
     * Send message to Telegram
     * 
     * @param array $data Message data
     * @return array|false Response data or false on error
     */
    public function send_message($data) {
        $url = $this->api_url . $this->bot_token . '/sendMessage';
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Send photo to Telegram
     * 
     * @param array $data Photo data
     * @return array|false Response data or false on error
     */
    public function send_photo($data) {
        $url = $this->api_url . $this->bot_token . '/sendPhoto';
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Send document to Telegram
     * 
     * @param array $data Document data
     * @return array|false Response data or false on error
     */
    public function send_document($data) {
        $url = $this->api_url . $this->bot_token . '/sendDocument';
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Answer callback query
     * 
     * @param array $data Callback query data
     * @return array|false Response data or false on error
     */
    public function answer_callback_query($data) {
        $url = $this->api_url . $this->bot_token . '/answerCallbackQuery';
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Edit message text
     * 
     * @param array $data Edit message data
     * @return array|false Response data or false on error
     */
    public function edit_message_text($data) {
        $url = $this->api_url . $this->bot_token . '/editMessageText';
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Delete message
     * 
     * @param array $data Delete message data
     * @return array|false Response data or false on error
     */
    public function delete_message($data) {
        $url = $this->api_url . $this->bot_token . '/deleteMessage';
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Set webhook
     * 
     * @param string $webhook_url Webhook URL
     * @return array|false Response data or false on error
     */
    public function set_webhook($webhook_url) {
        $url = $this->api_url . $this->bot_token . '/setWebhook';
        
        $data = array(
            'url' => $webhook_url,
            'allowed_updates' => array('message', 'callback_query'),
        );
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Get webhook info
     * 
     * @return array|false Response data or false on error
     */
    public function get_webhook_info() {
        $url = $this->api_url . $this->bot_token . '/getWebhookInfo';
        
        $response = wp_remote_get($url, array(
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Delete webhook
     * 
     * @return array|false Response data or false on error
     */
    public function delete_webhook() {
        $url = $this->api_url . $this->bot_token . '/deleteWebhook';
        
        $response = wp_remote_post($url, array(
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Get bot info
     * 
     * @return array|false Response data or false on error
     */
    public function get_me() {
        $url = $this->api_url . $this->bot_token . '/getMe';
        
        $response = wp_remote_get($url, array(
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Set webhook if needed
     */
    private function set_webhook_if_needed() {
        if (empty($this->bot_token)) {
            return;
        }
        
        $webhook_info = $this->get_webhook_info();
        
        if (!$webhook_info || !$webhook_info['ok']) {
            return;
        }
        
        $current_webhook = $webhook_info['result']['url'] ?? '';
        $expected_webhook = $this->get_webhook_url();
        
        if ($current_webhook !== $expected_webhook) {
            $this->set_webhook($expected_webhook);
        }
    }
    
    /**
     * Get webhook URL
     * 
     * @return string Webhook URL
     */
    private function get_webhook_url() {
        // Prefer environment variable; fallback to WP option
        $envWebhook = getenv('VASER_TELEGRAM_WEBHOOK_TOKEN');
        $webhook_token = !empty($envWebhook) ? $envWebhook : get_option('vaser_telegram_webhook_token', '');
        $site_url = get_site_url();
        
        return $site_url . '/wp-json/vaser-token/v1/telegram/webhook?token=' . $webhook_token;
    }
    
    /**
     * Validate bot token
     * 
     * @param string $token Bot token to validate
     * @return bool True if valid, false otherwise
     */
    public function validate_bot_token($token) {
        if (empty($token)) {
            return false;
        }
        
        $url = $this->api_url . $token . '/getMe';
        
        $response = wp_remote_get($url, array(
            'timeout' => 10,
        ));
        
        if (is_wp_error($response)) {
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        $data = json_decode($body, true);
        
        return $data['ok'] ?? false;
    }
    
    /**
     * Send typing action
     * 
     * @param int $chat_id Chat ID
     * @return array|false Response data or false on error
     */
    public function send_chat_action($chat_id, $action = 'typing') {
        $url = $this->api_url . $this->bot_token . '/sendChatAction';
        
        $data = array(
            'chat_id' => $chat_id,
            'action' => $action,
        );
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Forward message
     * 
     * @param array $data Forward message data
     * @return array|false Response data or false on error
     */
    public function forward_message($data) {
        $url = $this->api_url . $this->bot_token . '/forwardMessage';
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Get file
     * 
     * @param string $file_id File ID
     * @return array|false Response data or false on error
     */
    public function get_file($file_id) {
        $url = $this->api_url . $this->bot_token . '/getFile';
        
        $data = array(
            'file_id' => $file_id,
        );
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
            ),
            'body' => json_encode($data),
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Download file
     * 
     * @param string $file_path File path from get_file
     * @return string|false File content or false on error
     */
    public function download_file($file_path) {
        $url = 'https://api.telegram.org/file/bot' . $this->bot_token . '/' . $file_path;
        
        $response = wp_remote_get($url, array(
            'timeout' => 60,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Telegram API Error: ' . $response->get_error_message());
            return false;
        }
        
        return wp_remote_retrieve_body($response);
    }
}
