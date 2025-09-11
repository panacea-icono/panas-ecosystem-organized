<?php
/**
 * Vaser Sales Automation Class
 *
 * Handles automated sales processes for VASER tokens
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserSalesAutomation {

    /**
     * Sales campaigns
     *
     * @var array
     */
    private $campaigns = array(
        'daily_promotion' => array(
            'name' => 'Promoción Diaria',
            'schedule' => 'daily',
            'time' => '09:00',
            'enabled' => true
        ),
        'weekly_offer' => array(
            'name' => 'Oferta Semanal',
            'schedule' => 'weekly',
            'day' => 'monday',
            'time' => '10:00',
            'enabled' => true
        ),
        'monthly_special' => array(
            'name' => 'Especial Mensual',
            'schedule' => 'monthly',
            'day' => 1,
            'time' => '11:00',
            'enabled' => true
        ),
        'price_alert' => array(
            'name' => 'Alerta de Precios',
            'schedule' => 'hourly',
            'enabled' => true
        ),
        'payment_reminder' => array(
            'name' => 'Recordatorio de Pago',
            'schedule' => 'daily',
            'time' => '15:00',
            'enabled' => true
        )
    );

    /**
     * Sales messages templates
     *
     * @var array
     */
    private $message_templates = array(
        'daily_promotion' => array(
            'es' => "💰 <b>¡VASER TOKENS DISPONIBLES AHORA!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Paquetes Disponibles:</b>\n" .
                   "• 100 tokens - \$10 USD (70 Bs)\n" .
                   "• 500 tokens - \$45 USD (315 Bs) - 10% descuento\n" .
                   "• 1000 tokens - \$80 USD (560 Bs) - 20% descuento\n" .
                   "• 2500 tokens - \$180 USD (1260 Bs) - 28% descuento\n" .
                   "• 5000 tokens - \$320 USD (2240 Bs) - 36% descuento\n\n" .
                   "💳 <b>Métodos de Pago:</b>\n" .
                   "• Algorand (ASA) - Sin comisión\n" .
                   "• Bitcoin, Ethereum, USDT\n" .
                   "• Transferencia bancaria\n" .
                   "• Efectivo en clínica\n\n" .
                   "🚀 <b>¡Compra ahora y obtén descuentos!</b>\n" .
                   "📞 <b>Contacto:</b> +591 69674560 | +591 77122210\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com",

            'en' => "💰 <b>VASER TOKENS AVAILABLE NOW!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
                   "🎯 <b>Available Packages:</b>\n" .
                   "• 100 tokens - \$10 USD (70 Bs)\n" .
                   "• 500 tokens - \$45 USD (315 Bs) - 10% discount\n" .
                   "• 1000 tokens - \$80 USD (560 Bs) - 20% discount\n" .
                   "• 2500 tokens - \$180 USD (1260 Bs) - 28% discount\n" .
                   "• 5000 tokens - \$320 USD (2240 Bs) - 36% discount\n\n" .
                   "💳 <b>Payment Methods:</b>\n" .
                   "• Algorand (ASA) - No fee\n" .
                   "• Bitcoin, Ethereum, USDT\n" .
                   "• Bank transfer\n" .
                   "• Cash at clinic\n\n" .
                   "🚀 <b>Buy now and get discounts!</b>\n" .
                   "📞 <b>Contact:</b> +591 69674560 | +591 77122210\n" .
                   "🌐 <b>Platform:</b> https://token.drtapiavargas.com"
        ),
        'weekly_offer' => array(
            'es' => "🎉 <b>OFERTA SEMANAL - VASER TOKENS</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "🔥 <b>Oferta Especial Esta Semana:</b>\n" .
                   "• 1000 VASER Tokens por solo \$70 USD (antes \$80)\n" .
                   "• 2500 VASER Tokens por solo \$150 USD (antes \$180)\n" .
                   "• 5000 VASER Tokens por solo \$250 USD (antes \$320)\n\n" .
                   "⏰ <b>Válido hasta el domingo</b>\n" .
                   "📞 <b>Compra ahora:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com",

            'en' => "🎉 <b>WEEKLY OFFER - VASER TOKENS</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "🔥 <b>Special Offer This Week:</b>\n" .
                   "• 1000 VASER Tokens for only \$70 USD (was \$80)\n" .
                   "• 2500 VASER Tokens for only \$150 USD (was \$180)\n" .
                   "• 5000 VASER Tokens for only \$250 USD (was \$320)\n\n" .
                   "⏰ <b>Valid until Sunday</b>\n" .
                   "📞 <b>Buy now:</b> +591 69674560\n" .
                   "🌐 <b>Platform:</b> https://token.drtapiavargas.com"
        ),
        'monthly_special' => array(
            'es' => "🏆 <b>ESPECIAL MENSUAL - VASER TOKENS</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "🎁 <b>Oferta Especial del Mes:</b>\n" .
                   "• Pack Familiar: 4 paquetes de 1000 tokens\n" .
                   "• Precio especial: \$280 USD (antes \$320)\n" .
                   "• Ideal para familias que visitan la clínica\n" .
                   "• Incluye alojamiento en bomgo.club\n\n" .
                   "📞 <b>Reserva:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com",

            'en' => "🏆 <b>MONTHLY SPECIAL - VASER TOKENS</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "🎁 <b>Special Offer of the Month:</b>\n" .
                   "• Family Pack: 4 packages of 1000 tokens each\n" .
                   "• Special price: \$280 USD (was \$320)\n" .
                   "• Perfect for families visiting the clinic\n" .
                   "• Includes accommodation at bomgo.club\n\n" .
                   "📞 <b>Book:</b> +591 69674560\n" .
                   "🌐 <b>Platform:</b> https://token.drtapiavargas.com"
        ),
        'price_alert' => array(
            'es' => "📊 <b>Alerta de Precios VASER Token</b>\n\n" .
                   "💰 <b>Precio Actual:</b> \${price} USD\n" .
                   "📈 <b>Cambio 24h:</b> {change}%\n\n" .
                   "🎯 <b>Mejores Ofertas:</b>\n" .
                   "• Paquete Premium (1000 tokens): \$80 USD\n" .
                   "• Paquete Profesional (2500 tokens): \$180 USD\n" .
                   "• Paquete Enterprise (5000 tokens): \$320 USD\n\n" .
                   "💡 <b>Tip:</b> Compra más tokens para mayor descuento\n" .
                   "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n" .
                   "📞 <b>Compra:</b> +591 69674560",

            'en' => "📊 <b>VASER Token Price Alert</b>\n\n" .
                   "💰 <b>Current Price:</b> \${price} USD\n" .
                   "📈 <b>24h Change:</b> {change}%\n\n" .
                   "🎯 <b>Best Offers:</b>\n" .
                   "• Premium Package (1000 tokens): \$80 USD\n" .
                   "• Professional Package (2500 tokens): \$180 USD\n" .
                   "• Enterprise Package (5000 tokens): \$320 USD\n\n" .
                   "💡 <b>Tip:</b> Buy more tokens for bigger discount\n" .
                   "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n" .
                   "📞 <b>Buy:</b> +591 69674560"
        ),
        'payment_reminder' => array(
            'es' => "⏰ <b>Recordatorio de Pago VASER Tokens</b>\n\n" .
                   "💳 <b>Métodos de Pago Aceptados:</b>\n" .
                   "🔗 <b>Algorand (ASA):</b> Pago directo con VASER Token\n" .
                   "₿ <b>Bitcoin:</b> Comisión 2.5%\n" .
                   "Ξ <b>Ethereum:</b> Comisión 3.0%\n" .
                   "💵 <b>USDT:</b> Comisión 1.0%\n" .
                   "🏦 <b>Transferencia Bancaria:</b> Sin comisión\n" .
                   "💵 <b>Efectivo:</b> Pago en Clínica Vaser\n\n" .
                   "🎯 <b>Ventajas de VASER Token:</b>\n" .
                   "• Descuentos en consultas médicas\n" .
                   "• Acceso a simulaciones quirúrgicas\n" .
                   "• Servicios de alojamiento\n" .
                   "• Educación médica especializada\n\n" .
                   "📞 <b>Para comprar:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com",

            'en' => "⏰ <b>VASER Token Payment Reminder</b>\n\n" .
                   "💳 <b>Accepted Payment Methods:</b>\n" .
                   "🔗 <b>Algorand (ASA):</b> Direct payment with VASER Token\n" .
                   "₿ <b>Bitcoin:</b> 2.5% fee\n" .
                   "Ξ <b>Ethereum:</b> 3.0% fee\n" .
                   "💵 <b>USDT:</b> 1.0% fee\n" .
                   "🏦 <b>Bank Transfer:</b> No fee\n" .
                   "💵 <b>Cash:</b> Payment at Clínica Vaser\n\n" .
                   "🎯 <b>VASER Token Benefits:</b>\n" .
                   "• Discounts on medical consultations\n" .
                   "• Access to surgical simulations\n" .
                   "• Accommodation services\n" .
                   "• Specialized medical education\n\n" .
                   "📞 <b>To buy:</b> +591 69674560\n" .
                   "🌐 <b>Platform:</b> https://token.drtapiavargas.com"
        )
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
        add_action('vaser_sales_automation', array($this, 'run_automation'));
    }

    /**
     * Initialize sales automation
     */
    public function init() {
        // Schedule automation
        if (!wp_next_scheduled('vaser_sales_automation')) {
            wp_schedule_event(time(), 'hourly', 'vaser_sales_automation');
        }
    }

    /**
     * Run sales automation
     */
    public function run_automation() {
        $this->check_daily_promotion();
        $this->check_weekly_offer();
        $this->check_monthly_special();
        $this->check_price_alert();
        $this->check_payment_reminder();
    }

    /**
     * Check daily promotion
     */
    private function check_daily_promotion() {
        $campaign = $this->campaigns['daily_promotion'];

        if (!$campaign['enabled']) {
            return;
        }

        $current_time = current_time('H:i');
        $scheduled_time = $campaign['time'];

        if ($current_time === $scheduled_time) {
            $this->send_daily_promotion();
        }
    }

    /**
     * Check weekly offer
     */
    private function check_weekly_offer() {
        $campaign = $this->campaigns['weekly_offer'];

        if (!$campaign['enabled']) {
            return;
        }

        $current_day = strtolower(current_time('l'));
        $current_time = current_time('H:i');

        if ($current_day === $campaign['day'] && $current_time === $campaign['time']) {
            $this->send_weekly_offer();
        }
    }

    /**
     * Check monthly special
     */
    private function check_monthly_special() {
        $campaign = $this->campaigns['monthly_special'];

        if (!$campaign['enabled']) {
            return;
        }

        $current_day = (int)current_time('j');
        $current_time = current_time('H:i');

        if ($current_day === $campaign['day'] && $current_time === $campaign['time']) {
            $this->send_monthly_special();
        }
    }

    /**
     * Check price alert
     */
    private function check_price_alert() {
        $campaign = $this->campaigns['price_alert'];

        if (!$campaign['enabled']) {
            return;
        }

        $price_change = $this->get_price_change();

        // Send alert if price change is significant
        if (abs($price_change) >= 5) {
            $this->send_price_alert($price_change);
        }
    }

    /**
     * Check payment reminder
     */
    private function check_payment_reminder() {
        $campaign = $this->campaigns['payment_reminder'];

        if (!$campaign['enabled']) {
            return;
        }

        $current_time = current_time('H:i');
        $scheduled_time = $campaign['time'];

        if ($current_time === $scheduled_time) {
            $this->send_payment_reminder();
        }
    }

    /**
     * Send daily promotion
     */
    private function send_daily_promotion() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message_es = $this->message_templates['daily_promotion']['es'];
        $message_en = $this->message_templates['daily_promotion']['en'];

        $vaser_channel->send_to_channel($message_es);
        $panas_channel->send_daily_content();

        // Log the promotion
        $this->log_campaign('daily_promotion', 'sent');
    }

    /**
     * Send weekly offer
     */
    private function send_weekly_offer() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message_es = $this->message_templates['weekly_offer']['es'];
        $message_en = $this->message_templates['weekly_offer']['en'];

        $vaser_channel->send_to_channel($message_es);
        $panas_channel->send_daily_content();

        // Log the offer
        $this->log_campaign('weekly_offer', 'sent');
    }

    /**
     * Send monthly special
     */
    private function send_monthly_special() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message_es = $this->message_templates['monthly_special']['es'];
        $message_en = $this->message_templates['monthly_special']['en'];

        $vaser_channel->send_to_channel($message_es);
        $panas_channel->send_daily_content();

        // Log the special
        $this->log_campaign('monthly_special', 'sent');
    }

    /**
     * Send price alert
     *
     * @param float $price_change Price change percentage
     */
    private function send_price_alert($price_change) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $current_price = $this->get_current_token_price();

        $message_es = str_replace(
            array('{price}', '{change}'),
            array($current_price, $price_change),
            $this->message_templates['price_alert']['es']
        );

        $message_en = str_replace(
            array('{price}', '{change}'),
            array($current_price, $price_change),
            $this->message_templates['price_alert']['en']
        );

        $vaser_channel->send_to_channel($message_es);
        $panas_channel->send_daily_content();

        // Log the alert
        $this->log_campaign('price_alert', 'sent', array('price_change' => $price_change));
    }

    /**
     * Send payment reminder
     */
    private function send_payment_reminder() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message_es = $this->message_templates['payment_reminder']['es'];
        $message_en = $this->message_templates['payment_reminder']['en'];

        $vaser_channel->send_to_channel($message_es);
        $panas_channel->send_daily_content();

        // Log the reminder
        $this->log_campaign('payment_reminder', 'sent');
    }

    /**
     * Get current token price
     *
     * @return float Current price
     */
    private function get_current_token_price() {
        // This would typically fetch from an API
        return 0.10; // $0.10 USD per token
    }

    /**
     * Get price change
     *
     * @return float Price change percentage
     */
    private function get_price_change() {
        // This would typically fetch from an API
        return 5.2; // +5.2%
    }

    /**
     * Log campaign activity
     *
     * @param string $campaign Campaign name
     * @param string $action Action performed
     * @param array $data Additional data
     */
    private function log_campaign($campaign, $action, $data = array()) {
        $log_data = array(
            'campaign' => $campaign,
            'action' => $action,
            'timestamp' => current_time('mysql'),
            'data' => $data
        );

        // Log to WordPress options
        $logs = get_option('vaser_sales_automation_logs', array());
        $logs[] = $log_data;

        // Keep only last 100 logs
        if (count($logs) > 100) {
            $logs = array_slice($logs, -100);
        }

        update_option('vaser_sales_automation_logs', $logs);
    }

    /**
     * Get campaign status
     *
     * @return array Campaign status
     */
    public function get_campaign_status() {
        return $this->campaigns;
    }

    /**
     * Enable/disable campaign
     *
     * @param string $campaign Campaign name
     * @param bool $enabled Enabled status
     */
    public function set_campaign_status($campaign, $enabled) {
        if (isset($this->campaigns[$campaign])) {
            $this->campaigns[$campaign]['enabled'] = $enabled;

            // Save to options
            update_option('vaser_sales_campaigns', $this->campaigns);
        }
    }

    /**
     * Get automation logs
     *
     * @return array Automation logs
     */
    public function get_automation_logs() {
        return get_option('vaser_sales_automation_logs', array());
    }

    /**
     * Clear automation logs
     */
    public function clear_automation_logs() {
        delete_option('vaser_sales_automation_logs');
    }

    /**
     * Get sales statistics
     *
     * @return array Sales statistics
     */
    public function get_sales_statistics() {
        $logs = $this->get_automation_logs();

        $stats = array(
            'total_campaigns' => count($this->campaigns),
            'enabled_campaigns' => count(array_filter($this->campaigns, function($campaign) {
                return $campaign['enabled'];
            })),
            'total_messages_sent' => count($logs),
            'campaigns_sent' => array_count_values(array_column($logs, 'campaign')),
            'last_activity' => !empty($logs) ? end($logs)['timestamp'] : null
        );

        return $stats;
    }
}
