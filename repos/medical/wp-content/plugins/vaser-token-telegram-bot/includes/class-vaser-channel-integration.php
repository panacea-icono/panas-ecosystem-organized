<?php
/**
 * Vaser Channel Integration Class
 *
 * Handles integration with Telegram channels and groups
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserChannelIntegration {

    /**
     * Main channel ID
     *
     * @var string
     */
    private $main_channel_id = '-1002155388339';

    /**
     * Channel information
     *
     * @var array
     */
    private $channel_info = array(
        'id' => '-1002155388339',
        'name' => 'VASER Token Medical Platform',
        'description' => 'Official channel for VASER Token medical consultations and Clínica Vaser services',
        'type' => 'supergroup'
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
    }

    /**
     * Initialize channel integration
     */
    public function init() {
        // Initialize any required components
    }

    /**
     * Send message to main channel
     *
     * @param string $message Message to send
     * @param array $options Additional options
     * @return array|false Response data or false on error
     */
    public function send_to_channel($message, $options = array()) {
        $telegram_api = new VaserTelegramAPI();

        $data = array_merge(array(
            'chat_id' => $this->main_channel_id,
            'text' => $message,
            'parse_mode' => 'HTML',
            'disable_web_page_preview' => false,
        ), $options);

        return $telegram_api->send_message($data);
    }

    /**
     * Send clinic announcement
     *
     * @param string $title Announcement title
     * @param string $content Announcement content
     * @param string $type Announcement type
     * @return array|false Response data or false on error
     */
    public function send_clinic_announcement($title, $content, $type = 'info') {
        $icon = $this->get_announcement_icon($type);
        $message = "{$icon} <b>{$title}</b>\n\n{$content}\n\n🏥 <i>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</i>\n🌐 <a href='https://drtapiavargas.com'>drtapiavargas.com</a>";

        return $this->send_to_channel($message, array(
            'disable_web_page_preview' => false
        ));
    }

    /**
     * Send token update
     *
     * @param array $token_data Token information
     * @return array|false Response data or false on error
     */
    public function send_token_update($token_data) {
        $message = "💰 <b>VASER Token Update</b>\n\n";
        $message .= "💎 Symbol: <code>{$token_data['symbol']}</code>\n";
        $message .= "📊 Price: <code>\${$token_data['price']}</code>\n";
        $message .= "🔄 Supply: <code>{$token_data['supply']}</code>\n";
        $message .= "📈 Change: <code>{$token_data['change']}%</code>\n\n";
        $message .= "🏥 <i>Medical NFT Platform by Panacea Icono S.A.</i>\n";
        $message .= "🌐 <a href='https://token.drtapiavargas.com'>token.drtapiavargas.com</a>";

        return $this->send_to_channel($message);
    }

    /**
     * Send medical consultation reminder
     *
     * @param array $consultation_data Consultation information
     * @return array|false Response data or false on error
     */
    public function send_consultation_reminder($consultation_data) {
        $message = "🩺 <b>Medical Consultation Reminder</b>\n\n";
        $message .= "👤 Patient: <code>{$consultation_data['patient_name']}</code>\n";
        $message .= "📅 Date: <code>{$consultation_data['date']}</code>\n";
        $message .= "⏰ Time: <code>{$consultation_data['time']}</code>\n";
        $message .= "🏥 Type: <code>{$consultation_data['type']}</code>\n\n";
        $message .= "📍 <i>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</i>\n";
        $message .= "🏨 <a href='https://bomgo.club'>Accommodation: bomgo.club</a>";

        return $this->send_to_channel($message);
    }

    /**
     * Send educational content
     *
     * @param string $topic Educational topic
     * @param string $content Educational content
     * @param string $category Content category
     * @return array|false Response data or false on error
     */
    public function send_educational_content($topic, $content, $category = 'general') {
        $icon = $this->get_education_icon($category);
        $message = "{$icon} <b>Medical Education: {$topic}</b>\n\n";
        $message .= "{$content}\n\n";
        $message .= "🎓 <i>Educational content by VASER Token Medical Platform</i>\n";
        $message .= "🏥 <a href='https://drtapiavargas.com'>Clínica Vaser</a> | ";
        $message .= "🌐 <a href='https://token.drtapiavargas.com'>VASER Platform</a>";

        return $this->send_to_channel($message);
    }

    /**
     * Send accommodation promotion
     *
     * @param array $accommodation_data Accommodation information
     * @return array|false Response data or false on error
     */
    public function send_accommodation_promotion($accommodation_data) {
        $message = "🏨 <b>Patient Accommodation Available</b>\n\n";
        $message .= "📍 <i>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</i>\n\n";
        $message .= "🛏️ <b>Services Include:</b>\n";
        $message .= "• Comfortable patient rooms\n";
        $message .= "• Medical catering service\n";
        $message .= "• Airport transportation\n";
        $message .= "• 24/7 patient assistance\n\n";
        $message .= "💰 <b>Rates:</b>\n";
        foreach ($accommodation_data['rates'] as $rate) {
            $message .= "• {$rate['type']}: \${$rate['price']} - {$rate['description']}\n";
        }
        $message .= "\n🏨 <a href='https://bomgo.club'>Book Now: bomgo.club</a>\n";
        $message .= "📞 <a href='https://drtapiavargas.com'>Contact Clinic</a>";

        return $this->send_to_channel($message);
    }

    /**
     * Get announcement icon based on type
     *
     * @param string $type Announcement type
     * @return string Icon emoji
     */
    private function get_announcement_icon($type) {
        $icons = array(
            'info' => 'ℹ️',
            'success' => '✅',
            'warning' => '⚠️',
            'error' => '❌',
            'medical' => '🩺',
            'surgery' => '🏥',
            'token' => '💰',
            'education' => '🎓'
        );

        return $icons[$type] ?? 'ℹ️';
    }

    /**
     * Get education icon based on category
     *
     * @param string $category Education category
     * @return string Icon emoji
     */
    private function get_education_icon($category) {
        $icons = array(
            'general' => '📚',
            'surgery' => '🏥',
            'anatomy' => '🫀',
            'plastic_surgery' => '💄',
            'token' => '💰',
            'technology' => '🤖'
        );

        return $icons[$category] ?? '📚';
    }

    /**
     * Get channel information
     *
     * @return array Channel information
     */
    public function get_channel_info() {
        return $this->channel_info;
    }

    /**
     * Set main channel ID
     *
     * @param string $channel_id Channel ID
     */
    public function set_main_channel_id($channel_id) {
        $this->main_channel_id = $channel_id;
        $this->channel_info['id'] = $channel_id;
    }

    /**
     * Send daily medical tip
     *
     * @param string $tip Medical tip content
     * @param string $category Tip category
     * @return array|false Response data or false on error
     */
    public function send_daily_tip($tip, $category = 'general') {
        $message = "💡 <b>Daily Medical Tip</b>\n\n";
        $message .= "{$tip}\n\n";
        $message .= "🏥 <i>Clínica Vaser - Your trusted medical partner</i>\n";
        $message .= "🌐 <a href='https://drtapiavargas.com'>drtapiavargas.com</a>";

        return $this->send_to_channel($message);
    }

    /**
     * Send bot status update
     *
     * @param string $status Bot status
     * @param array $stats Bot statistics
     * @return array|false Response data or false on error
     */
    public function send_bot_status($status, $stats = array()) {
        $message = "🤖 <b>VASER Bot Status: {$status}</b>\n\n";

        if (!empty($stats)) {
            $message .= "📊 <b>Statistics:</b>\n";
            $message .= "• Active Users: <code>{$stats['active_users']}</code>\n";
            $message .= "• Consultations: <code>{$stats['consultations']}</code>\n";
            $message .= "• Tokens Used: <code>{$stats['tokens_used']}</code>\n\n";
        }

        $message .= "🏥 <i>Clínica Vaser Integration Active</i>\n";
        $message .= "🌐 <a href='https://token.drtapiavargas.com'>VASER Platform</a>";

        return $this->send_to_channel($message);
    }
}
