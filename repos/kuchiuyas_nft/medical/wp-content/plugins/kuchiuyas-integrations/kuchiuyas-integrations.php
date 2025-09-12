<?php
/**
 * Plugin Name: Kuchiuyas Integrations
 * Description: Telegram/Discord webhooks, shortcodes y endpoints de IA para Kuchiuyas. Optimizado para Hostinger.
 * Version: 1.0.0
 * Author: Panacea Icono S.A.
 * Requires at least: 5.8
 * Requires PHP: 7.4
 * Text Domain: kuchiuyas-integrations
 */

if (!defined('ABSPATH')) { exit; }

class Kuchiuyas_Integrations {
    const OPTS = [
        'telegram_bot_username' => '',
        'telegram_webhook_secret' => '',
        'discord_invite_url' => '',
        'discord_webhook_secret' => '',
        'hf_api_url' => '',
        'hf_api_token' => '',
        'github_webhook_secret' => '',
    ];

    public function __construct() {
        add_action('rest_api_init', [$this, 'register_routes']);
        add_shortcode('kuchiuyas_telegram_button', [$this, 'sc_telegram_button']);
        add_shortcode('kuchiuyas_discord_button', [$this, 'sc_discord_button']);
        add_action('admin_menu', [$this, 'add_settings_page']);
        add_action('admin_init', [$this, 'register_settings']);
    }

    /* ---------------------------- REST ROUTES ---------------------------- */
    public function register_routes() {
        register_rest_route('kuchiuyas/v1', '/healthcheck', [
            'methods' => 'GET',
            'permission_callback' => '__return_true',
            'callback' => function() { return new WP_REST_Response(['ok' => true, 'ts' => time()], 200); },
        ]);

        register_rest_route('kuchiuyas/v1', '/telegram/webhook', [
            'methods' => 'POST',
            'permission_callback' => '__return_true',
            'callback' => [$this, 'handle_telegram_webhook'],
        ]);

        register_rest_route('kuchiuyas/v1', '/discord/webhook', [
            'methods' => 'POST',
            'permission_callback' => '__return_true',
            'callback' => [$this, 'handle_discord_webhook'],
        ]);

        register_rest_route('kuchiuyas/v1', '/ai/query', [
            'methods' => 'POST',
            'permission_callback' => '__return_true',
            'callback' => [$this, 'handle_ai_query'],
        ]);

        register_rest_route('kuchiuyas/v1', '/github/webhook', [
            'methods' => 'POST',
            'permission_callback' => '__return_true',
            'callback' => [$this, 'handle_github_webhook'],
        ]);
    }

    private function check_secret(WP_REST_Request $req, $opt_key) {
        $secret = $this->get_option($opt_key);
        if (!$secret) { return false; }
        $qs = $req->get_param('secret');
        $hdr = $req->get_header('x-kuchiuyas-secret');
        return hash_equals($secret, (string)$qs) || hash_equals($secret, (string)$hdr);
    }

    public function handle_telegram_webhook(WP_REST_Request $req) {
        if (!$this->check_secret($req, 'telegram_webhook_secret')) {
            return new WP_REST_Response(['error' => 'unauthorized'], 401);
        }
        $payload = $req->get_json_params();
        update_option('kuchiuyas_last_telegram', [ 'when' => time(), 'payload' => wp_json_encode($payload) ]);
        do_action('kuchiuyas_telegram_webhook', $payload);
        return new WP_REST_Response(['ok' => true], 200);
    }

    public function handle_discord_webhook(WP_REST_Request $req) {
        if (!$this->check_secret($req, 'discord_webhook_secret')) {
            return new WP_REST_Response(['error' => 'unauthorized'], 401);
        }
        $payload = $req->get_json_params();
        update_option('kuchiuyas_last_discord', [ 'when' => time(), 'payload' => wp_json_encode($payload) ]);
        do_action('kuchiuyas_discord_webhook', $payload);
        return new WP_REST_Response(['ok' => true], 200);
    }

    public function handle_ai_query(WP_REST_Request $req) {
        $body = $req->get_json_params();
        $prompt = isset($body['prompt']) ? (string)$body['prompt'] : '';
        if ($prompt === '') {
            return new WP_REST_Response(['error' => 'missing prompt'], 400);
        }

        $hf_url = $this->get_option('hf_api_url');
        $hf_tok = $this->get_option('hf_api_token');
        if (!$hf_url) {
            return new WP_REST_Response([
                'output' => 'Configuración de IA no definida. Agrega tu endpoint de Hugging Face en Ajustes → Kuchiuyas.',
                'debug' => true,
            ], 200);
        }

        $args = [
            'timeout' => 20,
            'headers' => array_filter([
                'Content-Type' => 'application/json',
                $hf_tok ? 'Authorization' : '' => $hf_tok ? ('Bearer ' . $hf_tok) : null,
            ]),
            'body' => wp_json_encode(['inputs' => $prompt]),
        ];
        $res = wp_remote_post($hf_url, $args);
        if (is_wp_error($res)) {
            return new WP_REST_Response(['error' => $res->get_error_message()], 502);
        }
        $code = wp_remote_retrieve_response_code($res);
        $data = wp_remote_retrieve_body($res);
        return new WP_REST_Response([
            'status' => $code,
            'output' => $data,
        ], 200);
    }

    public function handle_github_webhook(WP_REST_Request $req) {
        $secret = $this->get_option('github_webhook_secret');
        if ($secret) {
            $sig = $req->get_header('x-hub-signature-256');
            $raw = $req->get_body();
            $calc = 'sha256=' . hash_hmac('sha256', $raw, $secret);
            if (!$sig || !hash_equals($calc, $sig)) {
                return new WP_REST_Response(['error' => 'bad signature'], 401);
            }
        }
        $ev = $req->get_header('x-github-event');
        $payload = $req->get_json_params();
        update_option('kuchiuyas_last_github', [ 'when' => time(), 'event' => $ev, 'payload' => wp_json_encode($payload) ]);
        do_action('kuchiuyas_github_webhook', $ev, $payload);
        return new WP_REST_Response(['ok' => true], 200);
    }

    /* ---------------------------- SHORTCODES ----------------------------- */
    public function sc_telegram_button($atts) {
        $atts = shortcode_atts([
            'text' => __('Hablar en Telegram', 'kuchiuyas-integrations'),
            'username' => $this->get_option('telegram_bot_username'),
        ], $atts, 'kuchiuyas_telegram_button');
        $username = ltrim((string)$atts['username'], '@');
        if (!$username) { return ''; }
        $url = esc_url('https://t.me/' . $username);
        $label = esc_html($atts['text']);
        return '<a class="ku-btn ku-btn-primary" href="' . $url . '" target="_blank" rel="noopener">' . $label . '</a>';
    }

    public function sc_discord_button($atts) {
        $atts = shortcode_atts([
            'text' => __('Unirme a Discord', 'kuchiuyas-integrations'),
            'invite' => $this->get_option('discord_invite_url'),
        ], $atts, 'kuchiuyas_discord_button');
        $invite = (string)$atts['invite'];
        if (!$invite) { return ''; }
        $url = esc_url($invite);
        $label = esc_html($atts['text']);
        return '<a class="ku-btn ku-btn-accent" href="' . $url . '" target="_blank" rel="noopener">' . $label . '</a>';
    }

    /* ----------------------------- SETTINGS ----------------------------- */
    public function add_settings_page() {
        add_options_page(
            __('Kuchiuyas', 'kuchiuyas-integrations'),
            __('Kuchiuyas', 'kuchiuyas-integrations'),
            'manage_options',
            'kuchiuyas-integrations',
            [$this, 'render_settings_page']
        );
    }

    public function register_settings() {
        register_setting('kuchiuyas_integrations', 'kuchiuyas_integrations_options', [
            'type' => 'array', 'sanitize_callback' => [$this, 'sanitize_options']
        ]);

        add_settings_section('kuchiuyas_integrations_main', __('Ajustes', 'kuchiuyas-integrations'), function(){
            echo '<p>' . esc_html__('Configura webhooks y endpoints de IA. Usa el secreto como query ?secret=... o header X-Kuchiuyas-Secret.', 'kuchiuyas-integrations') . '</p>';
        }, 'kuchiuyas-integrations');

        $fields = [
            ['telegram_bot_username', __('Usuario del bot de Telegram (sin @)', 'kuchiuyas-integrations')],
            ['telegram_webhook_secret', __('Secreto Webhook Telegram', 'kuchiuyas-integrations')],
            ['discord_invite_url', __('URL de invitación Discord', 'kuchiuyas-integrations')],
            ['discord_webhook_secret', __('Secreto Webhook Discord', 'kuchiuyas-integrations')],
            ['hf_api_url', __('Hugging Face API URL', 'kuchiuyas-integrations')],
            ['hf_api_token', __('Hugging Face API Token', 'kuchiuyas-integrations')],
            ['github_webhook_secret', __('Secreto Webhook GitHub', 'kuchiuyas-integrations')],
        ];

        foreach ($fields as $f) {
            add_settings_field($f[0], $f[1], [$this, 'render_field'], 'kuchiuyas-integrations', 'kuchiuyas_integrations_main', ['key' => $f[0]]);
        }
    }

    public function sanitize_options($opts) {
        $clean = [];
        foreach (self::OPTS as $k => $default) {
            $v = isset($opts[$k]) ? (string)$opts[$k] : '';
            $clean[$k] = $k === 'hf_api_token' ? trim($v) : sanitize_text_field($v);
        }
        return $clean;
    }

    public function render_field($args) {
        $key = $args['key'];
        $val = esc_attr($this->get_option($key));
        $type = in_array($key, ['telegram_webhook_secret','discord_webhook_secret','hf_api_token','github_webhook_secret'], true) ? 'password' : 'text';
        printf('<input type="%s" name="kuchiuyas_integrations_options[%s]" value="%s" class="regular-text" />', $type, esc_attr($key), $val);
    }

    public function render_settings_page() {
        ?>
        <div class="wrap">
            <h1>Kuchiuyas — Integraciones</h1>
            <form method="post" action="options.php">
                <?php settings_fields('kuchiuyas_integrations'); ?>
                <?php do_settings_sections('kuchiuyas-integrations'); ?>
                <?php submit_button(); ?>
            </form>
            <hr />
            <h2>Endpoints</h2>
            <ul>
                <li><code><?php echo esc_html(rest_url('kuchiuyas/v1/healthcheck')); ?></code></li>
                <li><code><?php echo esc_html(rest_url('kuchiuyas/v1/telegram/webhook')); ?></code> (?secret=...)</li>
                <li><code><?php echo esc_html(rest_url('kuchiuyas/v1/discord/webhook')); ?></code> (?secret=...)</li>
                <li><code><?php echo esc_html(rest_url('kuchiuyas/v1/ai/query')); ?></code> (POST {"prompt":"..."})</li>
                <li><code><?php echo esc_html(rest_url('kuchiuyas/v1/github/webhook')); ?></code> (Header firma X-Hub-Signature-256)</li>
            </ul>
        </div>
        <?php
    }

    /* ------------------------------ HELPERS ----------------------------- */
    private function get_option($key) {
        $opts = get_option('kuchiuyas_integrations_options');
        $opts = is_array($opts) ? $opts : [];
        $defaults = self::OPTS;
        return isset($opts[$key]) ? $opts[$key] : ($defaults[$key] ?? '');
    }
}

add_action('plugins_loaded', function() {
    new Kuchiuyas_Integrations();
});

