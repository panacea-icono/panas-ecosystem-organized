<?php
/**
 * Vaser Landing (Shortcode front page hub)
 */

if (!defined('ABSPATH')) {
    exit;
}

class VaserLanding {
    public function __construct() {
        add_shortcode('vaser_token_hub', array($this, 'render_hub'));
        add_shortcode('vaser_worldcup_sweepstakes', array($this, 'render_worldcup_sweepstakes'));
        add_action('wp_enqueue_scripts', array($this, 'styles'));
    }

    public function styles() {
        wp_register_style('vaser-landing', VASER_TELEGRAM_BOT_PLUGIN_URL . 'assets/css/frontend.css', array(), VASER_TELEGRAM_BOT_VERSION);
    }

    public function render_hub($atts = array()) {
        wp_enqueue_style('vaser-landing');

        $meta = $this->load_token_meta();

        $site = esc_url(home_url());
        $api  = esc_url(get_option('vaser_api_base_url', ''));
        $app  = esc_url(get_option('vaser_frontend_url', ''));
        $space = esc_url(get_option('vaser_hf_space_url', ''));
        $tg = esc_attr(get_option('vaser_telegram_public', ''));

        ob_start();
        ?>
        <section class="vaser-landing" style="max-width:960px;margin:40px auto;padding:24px;border:1px solid #e5e7eb;border-radius:12px;background:#fff;">
            <header style="margin-bottom:16px;">
                <h1 style="margin:0 0 8px;font-size:28px;">VASER Token — Medical Platform</h1>
                <p style="margin:0;color:#6b7280;">
                    <?php echo esc_html($meta['description_en'] ?? 'Medical NFT token and AI assistant'); ?>
                </p>
            </header>

            <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:16px;margin:24px 0;">
                <a href="<?php echo $app ?: $site; ?>" class="vaser-button" style="display:block;padding:14px 16px;border-radius:10px;background:linear-gradient(135deg,#667eea,#764ba2);color:#fff;text-align:center;text-decoration:none;">Open App (Frontend)</a>
                <?php if ($api): ?>
                <a href="<?php echo $api; ?>" class="vaser-button" style="display:block;padding:14px 16px;border-radius:10px;background:#111827;color:#fff;text-align:center;text-decoration:none;">API (Backend)</a>
                <?php endif; ?>
                <?php if ($space): ?>
                <a href="<?php echo $space; ?>" class="vaser-button" style="display:block;padding:14px 16px;border-radius:10px;background:#0ea5e9;color:#fff;text-align:center;text-decoration:none;">Medical Simulation</a>
                <?php endif; ?>
                <?php if ($tg): ?>
                <a href="https://t.me/<?php echo $tg; ?>" class="vaser-button" style="display:block;padding:14px 16px;border-radius:10px;background:#34a853;color:#fff;text-align:center;text-decoration:none;">Telegram Bot</a>
                <?php endif; ?>
            </div>

            <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:16px;">
                <div style="border:1px solid #e5e7eb;border-radius:10px;padding:16px;">
                    <h3 style="margin-top:0;">Token</h3>
                    <p style="margin:8px 0;">Symbol: <strong><?php echo esc_html($meta['symbol'] ?? 'VASER'); ?></strong></p>
                    <p style="margin:8px 0;">ASA: <strong><?php echo esc_html((string)($meta['asset_id'] ?? '')); ?></strong></p>
                    <p style="margin:8px 0;">Company: <?php echo esc_html($meta['company'] ?? 'Panacea Icono S.A.'); ?></p>
                </div>
                <div style="border:1px solid #e5e7eb;border-radius:10px;padding:16px;">
                    <h3 style="margin-top:0;">AI Assistant</h3>
                    <p style="margin:8px 0;">Bilingual EN/ES. Educational medical assistant and plastic surgery guidance.</p>
                </div>
                <div style="border:1px solid #e5e7eb;border-radius:10px;padding:16px;">
                    <h3 style="margin-top:0;">Disclaimer</h3>
                    <p style="margin:8px 0;color:#6b7280;"><?php echo esc_html($meta['disclaimer_en'] ?? 'Educational purposes only.'); ?></p>
                </div>
            </div>
        </section>
        <?php
        return ob_get_clean();
    }

    public function render_worldcup_sweepstakes($atts = array()) {
        wp_enqueue_style('vaser-landing');

        $worldcup_sweepstakes = new VaserWorldCupSweepstakes();
        return $worldcup_sweepstakes->generate_landing_announcement();
    }

    private function load_token_meta() {
        $path = WP_CONTENT_DIR . '/vaser-metadata/token.json';
        if (file_exists($path)) {
            $json = file_get_contents($path);
            $data = json_decode($json, true);
            if (is_array($data)) return $data;
        }
        return array();
    }
}


