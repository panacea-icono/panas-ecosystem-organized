<?php
/**
 * Vaser Lottery System Class
 *
 * Handles lottery system with random numbers and token distribution
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserLotterySystem {

    /**
     * Lottery types
     *
     * @var array
     */
    private $lottery_types = array(
        'worldcup_sweepstakes' => array(
            'name' => 'Sorteo Mundial VASER',
            'description' => 'Sorteo para viaje al Mundial si Bolivia clasifica',
            'requirement' => '1000 VASER tokens',
            'prize' => 'Viaje al Mundial + estadía',
            'draw_date' => '2024-03-15',
            'announcement_date' => '2024-12-01'
        ),
        'monthly_surgery' => array(
            'name' => 'Sorteo Mensual Cirugía',
            'description' => 'Descuento del 50% en cirugía plástica',
            'requirement' => '500 VASER tokens',
            'prize' => '50% descuento en cirugía',
            'draw_date' => 'monthly',
            'announcement_date' => 'monthly'
        ),
        'weekly_consultation' => array(
            'name' => 'Sorteo Semanal Consulta',
            'description' => 'Consulta gratuita con Dr. Tapia Vargas',
            'requirement' => '100 VASER tokens',
            'prize' => 'Consulta gratuita',
            'draw_date' => 'weekly',
            'announcement_date' => 'weekly'
        ),
        'daily_token' => array(
            'name' => 'Sorteo Diario Tokens',
            'description' => '100 VASER tokens gratis',
            'requirement' => '50 VASER tokens',
            'prize' => '100 VASER tokens',
            'draw_date' => 'daily',
            'announcement_date' => 'daily'
        )
    );

    /**
     * Storage platforms
     *
     * @var array
     */
    private $storage_platforms = array(
        'heroku' => array(
            'name' => 'Heroku',
            'api_url' => 'https://vaser-lottery-api.herokuapp.com',
            'enabled' => true
        ),
        'github' => array(
            'name' => 'GitHub',
            'api_url' => 'https://api.github.com/repos/panacea-icono/vaser-lottery',
            'enabled' => true
        ),
        'huggingface' => array(
            'name' => 'Hugging Face',
            'api_url' => 'https://huggingface.co/spaces/DRDELATV/vaser-lottery',
            'enabled' => true
        )
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
        add_action('vaser_lottery_automation', array($this, 'run_lottery_automation'));
    }

    /**
     * Initialize lottery system
     */
    public function init() {
        // Schedule lottery automation
        if (!wp_next_scheduled('vaser_lottery_automation')) {
            wp_schedule_event(time(), 'hourly', 'vaser_lottery_automation');
        }
    }

    /**
     * Run lottery automation
     */
    public function run_lottery_automation() {
        $this->process_daily_lottery();
        $this->process_weekly_lottery();
        $this->process_monthly_lottery();
        $this->process_worldcup_sweepstakes();
    }

    /**
     * Generate random lottery number
     *
     * @param string $lottery_type Lottery type
     * @param int $user_id User ID
     * @return array Lottery data
     */
    public function generate_lottery_number($lottery_type, $user_id) {
        // Generate cryptographically secure random number
        $random_number = $this->generate_secure_random_number();

        // Create lottery entry
        $lottery_data = array(
            'lottery_type' => $lottery_type,
            'user_id' => $user_id,
            'lottery_number' => $random_number,
            'timestamp' => current_time('mysql'),
            'status' => 'active',
            'platform' => $this->select_storage_platform(),
            'token_reward' => $this->calculate_token_reward($lottery_type),
            'entry_method' => $this->get_entry_method($user_id)
        );

        // Store in multiple platforms
        $this->store_lottery_data($lottery_data);

        // Send confirmation
        $this->send_lottery_confirmation($lottery_data);

        return $lottery_data;
    }

    /**
     * Generate secure random number
     *
     * @return string Random number
     */
    private function generate_secure_random_number() {
        // Generate 8-digit random number
        $random_number = '';
        for ($i = 0; $i < 8; $i++) {
            $random_number .= random_int(0, 9);
        }

        // Add timestamp for uniqueness
        $timestamp = substr(time(), -4);

        return $timestamp . $random_number;
    }

    /**
     * Select storage platform
     *
     * @return string Platform name
     */
    private function select_storage_platform() {
        $enabled_platforms = array_filter($this->storage_platforms, function($platform) {
            return $platform['enabled'];
        });

        $platform_names = array_keys($enabled_platforms);
        return $platform_names[array_rand($platform_names)];
    }

    /**
     * Calculate token reward
     *
     * @param string $lottery_type Lottery type
     * @return int Token reward
     */
    private function calculate_token_reward($lottery_type) {
        $rewards = array(
            'worldcup_sweepstakes' => 1000,
            'monthly_surgery' => 500,
            'weekly_consultation' => 100,
            'daily_token' => 50
        );

        return isset($rewards[$lottery_type]) ? $rewards[$lottery_type] : 0;
    }

    /**
     * Get entry method
     *
     * @param int $user_id User ID
     * @return string Entry method
     */
    private function get_entry_method($user_id) {
        // Check if user has VASER tokens
        $vaser_tokens = $this->get_user_vaser_tokens($user_id);

        if ($vaser_tokens >= 1000) {
            return 'vaser_token_holder';
        } elseif ($vaser_tokens >= 500) {
            return 'vaser_token_partial';
        } else {
            return 'consultation_surgery';
        }
    }

    /**
     * Get user VASER tokens
     *
     * @param int $user_id User ID
     * @return int Token count
     */
    private function get_user_vaser_tokens($user_id) {
        // This would typically fetch from database
        return 1000; // Placeholder
    }

    /**
     * Store lottery data
     *
     * @param array $lottery_data Lottery data
     */
    private function store_lottery_data($lottery_data) {
        // Store in WordPress options
        $lottery_entries = get_option('vaser_lottery_entries', array());
        $lottery_entries[] = $lottery_data;
        update_option('vaser_lottery_entries', $lottery_entries);

        // Store in Heroku
        $this->store_in_heroku($lottery_data);

        // Store in GitHub
        $this->store_in_github($lottery_data);

        // Store in Hugging Face
        $this->store_in_huggingface($lottery_data);
    }

    /**
     * Store in Heroku
     *
     * @param array $lottery_data Lottery data
     */
    private function store_in_heroku($lottery_data) {
        $heroku_url = $this->storage_platforms['heroku']['api_url'] . '/api/lottery';

        $response = wp_remote_post($heroku_url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
                'Authorization' => 'Bearer ' . get_option('vaser_heroku_api_key', '')
            ),
            'body' => json_encode($lottery_data),
            'timeout' => 30
        ));

        if (is_wp_error($response)) {
            error_log('Error storing lottery data in Heroku: ' . $response->get_error_message());
        }
    }

    /**
     * Store in GitHub
     *
     * @param array $lottery_data Lottery data
     */
    private function store_in_github($lottery_data) {
        $github_url = $this->storage_platforms['github']['api_url'] . '/contents/lottery-entries.json';

        // Get current file content
        $current_content = $this->get_github_file_content();
        $lottery_entries = json_decode($current_content, true) ?: array();
        $lottery_entries[] = $lottery_data;

        $file_content = json_encode($lottery_entries, JSON_PRETTY_PRINT);
        $encoded_content = base64_encode($file_content);

        $response = wp_remote_put($github_url, array(
            'headers' => array(
                'Authorization' => 'token ' . get_option('vaser_github_token', ''),
                'Content-Type' => 'application/json'
            ),
            'body' => json_encode(array(
                'message' => 'Add lottery entry: ' . $lottery_data['lottery_number'],
                'content' => $encoded_content
            )),
            'timeout' => 30
        ));

        if (is_wp_error($response)) {
            error_log('Error storing lottery data in GitHub: ' . $response->get_error_message());
        }
    }

    /**
     * Store in Hugging Face
     *
     * @param array $lottery_data Lottery data
     */
    private function store_in_huggingface($lottery_data) {
        $huggingface_url = $this->storage_platforms['huggingface']['api_url'] . '/api/lottery';

        $response = wp_remote_post($huggingface_url, array(
            'headers' => array(
                'Content-Type' => 'application/json',
                'Authorization' => 'Bearer ' . get_option('vaser_huggingface_token', '')
            ),
            'body' => json_encode($lottery_data),
            'timeout' => 30
        ));

        if (is_wp_error($response)) {
            error_log('Error storing lottery data in Hugging Face: ' . $response->get_error_message());
        }
    }

    /**
     * Get GitHub file content
     *
     * @return string File content
     */
    private function get_github_file_content() {
        $github_url = $this->storage_platforms['github']['api_url'] . '/contents/lottery-entries.json';

        $response = wp_remote_get($github_url, array(
            'headers' => array(
                'Authorization' => 'token ' . get_option('vaser_github_token', '')
            ),
            'timeout' => 30
        ));

        if (is_wp_error($response)) {
            return '[]';
        }

        $body = wp_remote_retrieve_body($response);
        $data = json_decode($body, true);

        return isset($data['content']) ? base64_decode($data['content']) : '[]';
    }

    /**
     * Send lottery confirmation
     *
     * @param array $lottery_data Lottery data
     */
    private function send_lottery_confirmation($lottery_data) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🎰 <b>¡Número de Sorteo Generado!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Detalles del Sorteo:</b>\n" .
                   "• Tipo: {$this->lottery_types[$lottery_data['lottery_type']]['name']}\n" .
                   "• Número: {$lottery_data['lottery_number']}\n" .
                   "• Fecha: {$lottery_data['timestamp']}\n" .
                   "• Plataforma: {$lottery_data['platform']}\n" .
                   "• Tokens: {$lottery_data['token_reward']} VASER\n" .
                   "• Método: {$lottery_data['entry_method']}\n\n" .
                   "🎁 <b>Premio:</b> {$this->lottery_types[$lottery_data['lottery_type']]['prize']}\n" .
                   "📅 <b>Sorteo:</b> {$this->lottery_types[$lottery_data['lottery_type']]['draw_date']}\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Process daily lottery
     */
    private function process_daily_lottery() {
        $current_time = current_time('H:i');

        if ($current_time === '12:00') {
            $this->draw_lottery('daily_token');
        }
    }

    /**
     * Process weekly lottery
     */
    private function process_weekly_lottery() {
        $current_day = strtolower(current_time('l'));
        $current_time = current_time('H:i');

        if ($current_day === 'sunday' && $current_time === '14:00') {
            $this->draw_lottery('weekly_consultation');
        }
    }

    /**
     * Process monthly lottery
     */
    private function process_monthly_lottery() {
        $current_day = (int)current_time('j');
        $current_time = current_time('H:i');

        if ($current_day === 1 && $current_time === '16:00') {
            $this->draw_lottery('monthly_surgery');
        }
    }

    /**
     * Process World Cup sweepstakes
     */
    private function process_worldcup_sweepstakes() {
        $current_date = current_time('Y-m-d');
        $announcement_date = '2024-12-01';
        $draw_date = '2024-03-15';

        if ($current_date === $announcement_date) {
            $this->announce_worldcup_sweepstakes();
        } elseif ($current_date === $draw_date) {
            $this->draw_worldcup_sweepstakes();
        }
    }

    /**
     * Draw lottery
     *
     * @param string $lottery_type Lottery type
     */
    private function draw_lottery($lottery_type) {
        $lottery_entries = get_option('vaser_lottery_entries', array());
        $active_entries = array_filter($lottery_entries, function($entry) use ($lottery_type) {
            return $entry['lottery_type'] === $lottery_type && $entry['status'] === 'active';
        });

        if (empty($active_entries)) {
            return;
        }

        // Select random winner
        $winner = $active_entries[array_rand($active_entries)];

        // Update winner status
        $this->update_winner_status($winner);

        // Send winner notification
        $this->send_winner_notification($winner);

        // Send general announcement
        $this->send_lottery_announcement($lottery_type, $winner);
    }

    /**
     * Update winner status
     *
     * @param array $winner Winner data
     */
    private function update_winner_status($winner) {
        $lottery_entries = get_option('vaser_lottery_entries', array());

        foreach ($lottery_entries as &$entry) {
            if ($entry['lottery_number'] === $winner['lottery_number']) {
                $entry['status'] = 'winner';
                $entry['win_date'] = current_time('mysql');
                break;
            }
        }

        update_option('vaser_lottery_entries', $lottery_entries);
    }

    /**
     * Send winner notification
     *
     * @param array $winner Winner data
     */
    private function send_winner_notification($winner) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🎉 <b>¡FELICITACIONES! ¡HAS GANADO!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Detalles del Premio:</b>\n" .
                   "• Número ganador: {$winner['lottery_number']}\n" .
                   "• Premio: {$this->lottery_types[$winner['lottery_type']]['prize']}\n" .
                   "• Fecha: {$winner['win_date']}\n" .
                   "• Plataforma: {$winner['platform']}\n\n" .
                   "📞 <b>Para reclamar tu premio:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Send lottery announcement
     *
     * @param string $lottery_type Lottery type
     * @param array $winner Winner data
     */
    private function send_lottery_announcement($lottery_type, $winner) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🎰 <b>Sorteo Realizado - {$this->lottery_types[$lottery_type]['name']}</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "🏆 <b>Ganador:</b> Número {$winner['lottery_number']}\n" .
                   "🎁 <b>Premio:</b> {$this->lottery_types[$lottery_type]['prize']}\n" .
                   "📅 <b>Fecha:</b> {$winner['win_date']}\n\n" .
                   "🎯 <b>Próximo Sorteo:</b> " . $this->get_next_lottery_date($lottery_type) . "\n\n" .
                   "📞 <b>Participa:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Get next lottery date
     *
     * @param string $lottery_type Lottery type
     * @return string Next lottery date
     */
    private function get_next_lottery_date($lottery_type) {
        $next_dates = array(
            'daily_token' => 'Mañana 12:00 PM',
            'weekly_consultation' => 'Próximo domingo 2:00 PM',
            'monthly_surgery' => 'Próximo día 1, 4:00 PM',
            'worldcup_sweepstakes' => '15 de marzo de 2024'
        );

        return isset($next_dates[$lottery_type]) ? $next_dates[$lottery_type] : 'Próximamente';
    }

    /**
     * Announce World Cup sweepstakes
     */
    private function announce_worldcup_sweepstakes() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🏆 <b>¡SORTEO MUNDIAL VASER ANUNCIADO!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Detalles del Sorteo:</b>\n" .
                   "• Premio: Viaje al Mundial + estadía\n" .
                   "• Requisito: 1000 VASER tokens\n" .
                   "• Fecha de sorteo: 15 de marzo de 2024\n" .
                   "• Condición: Solo si Bolivia clasifica\n\n" .
                   "🎁 <b>¿Cómo participar?</b>\n" .
                   "• Tener 1000 VASER tokens\n" .
                   "• Consulta o cirugía en la clínica\n" .
                   "• Número automático generado\n\n" .
                   "📞 <b>Para participar:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Draw World Cup sweepstakes
     */
    private function draw_worldcup_sweepstakes() {
        $lottery_entries = get_option('vaser_lottery_entries', array());
        $worldcup_entries = array_filter($lottery_entries, function($entry) {
            return $entry['lottery_type'] === 'worldcup_sweepstakes' && $entry['status'] === 'active';
        });

        if (empty($worldcup_entries)) {
            return;
        }

        // Select random winner
        $winner = $worldcup_entries[array_rand($worldcup_entries)];

        // Update winner status
        $this->update_winner_status($winner);

        // Send winner notification
        $this->send_worldcup_winner_notification($winner);
    }

    /**
     * Send World Cup winner notification
     *
     * @param array $winner Winner data
     */
    private function send_worldcup_winner_notification($winner) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🏆 <b>¡GANADOR DEL SORTEO MUNDIAL VASER!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎉 <b>¡FELICITACIONES!</b>\n" .
                   "• Número ganador: {$winner['lottery_number']}\n" .
                   "• Premio: Viaje al Mundial + estadía\n" .
                   "• Fecha: {$winner['win_date']}\n" .
                   "• Plataforma: {$winner['platform']}\n\n" .
                   "✈️ <b>¡Disfruta tu viaje al Mundial!</b>\n" .
                   "📞 <b>Para coordinar:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Get lottery statistics
     *
     * @return array Lottery statistics
     */
    public function get_lottery_statistics() {
        $lottery_entries = get_option('vaser_lottery_entries', array());

        $stats = array(
            'total_entries' => count($lottery_entries),
            'active_entries' => count(array_filter($lottery_entries, function($entry) {
                return $entry['status'] === 'active';
            })),
            'winners' => count(array_filter($lottery_entries, function($entry) {
                return $entry['status'] === 'winner';
            })),
            'lottery_types' => array_count_values(array_column($lottery_entries, 'lottery_type')),
            'platforms' => array_count_values(array_column($lottery_entries, 'platform')),
            'entry_methods' => array_count_values(array_column($lottery_entries, 'entry_method'))
        );

        return $stats;
    }

    /**
     * Get lottery types
     *
     * @return array Lottery types
     */
    public function get_lottery_types() {
        return $this->lottery_types;
    }

    /**
     * Get storage platforms
     *
     * @return array Storage platforms
     */
    public function get_storage_platforms() {
        return $this->storage_platforms;
    }
}
