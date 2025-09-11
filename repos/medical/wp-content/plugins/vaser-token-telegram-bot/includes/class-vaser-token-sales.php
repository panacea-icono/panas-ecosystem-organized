<?php
/**
 * Vaser Token Sales Class
 *
 * Handles VASER token sales through Telegram channels
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserTokenSales {

    /**
     * Token pricing tiers
     *
     * @var array
     */
    private $pricing_tiers = array(
        'starter' => array(
            'tokens' => 1000000,
            'price_usd' => 1.00,
            'price_bs' => 7.00,
            'discount' => 0,
            'description' => 'Paquete Inicial - 1M VASER Tokens'
        ),
        'basic' => array(
            'tokens' => 5000000,
            'price_usd' => 4.50,
            'price_bs' => 31.50,
            'discount' => 10,
            'description' => 'Paquete Básico - 5M VASER Tokens (10% descuento)'
        ),
        'premium' => array(
            'tokens' => 10000000,
            'price_usd' => 8.00,
            'price_bs' => 56.00,
            'discount' => 20,
            'description' => 'Paquete Premium - 10M VASER Tokens (20% descuento)'
        ),
        'professional' => array(
            'tokens' => 25000000,
            'price_usd' => 18.00,
            'price_bs' => 126.00,
            'discount' => 28,
            'description' => 'Paquete Profesional - 25M VASER Tokens (28% descuento)'
        ),
        'enterprise' => array(
            'tokens' => 50000000,
            'price_usd' => 32.00,
            'price_bs' => 224.00,
            'discount' => 36,
            'description' => 'Paquete Enterprise - 50M VASER Tokens (36% descuento)'
        ),
        'vip' => array(
            'tokens' => 100000000,
            'price_usd' => 56.00,
            'price_bs' => 392.00,
            'discount' => 44,
            'description' => 'Paquete VIP - 100M VASER Tokens (44% descuento)'
        ),
        'institutional' => array(
            'tokens' => 250000000,
            'price_usd' => 120.00,
            'price_bs' => 840.00,
            'discount' => 52,
            'description' => 'Paquete Institucional - 250M VASER Tokens (52% descuento)'
        ),
        'whale' => array(
            'tokens' => 1000000000,
            'price_usd' => 400.00,
            'price_bs' => 2800.00,
            'discount' => 60,
            'description' => 'Paquete Whale - 1B VASER Tokens (60% descuento)'
        )
    );

    /**
     * Payment methods
     *
     * @var array
     */
    private $payment_methods = array(
        'solana' => array(
            'name' => 'Solana (SPL)',
            'description' => 'Pago directo con VASER Token en Solana',
            'icon' => '☀️',
            'fee' => 0,
            'network' => 'Solana',
            'contract' => 'VASER_TOKEN_CONTRACT_ADDRESS'
        ),
        'ton_wallet' => array(
            'name' => 'TON Wallet',
            'description' => 'Pago con TON Wallet',
            'icon' => '💎',
            'fee' => 1.0,
            'network' => 'TON',
            'wallet' => 'TON Wallet'
        ),
        'exodus' => array(
            'name' => 'Exodus Wallet',
            'description' => 'Pago con Exodus Wallet',
            'icon' => '📱',
            'fee' => 1.5,
            'network' => 'Multi-chain',
            'wallet' => 'Exodus'
        ),
        'phantom' => array(
            'name' => 'Phantom Wallet',
            'description' => 'Pago con Phantom Wallet (Solana)',
            'icon' => '👻',
            'fee' => 0.5,
            'network' => 'Solana',
            'wallet' => 'Phantom'
        ),
        'now_wallet' => array(
            'name' => 'NOW Wallet',
            'description' => 'Pago con NOW Wallet',
            'icon' => '⚡',
            'fee' => 1.0,
            'network' => 'Multi-chain',
            'wallet' => 'NOW Wallet'
        ),
        'bitcoin' => array(
            'name' => 'Bitcoin',
            'description' => 'Pago con Bitcoin',
            'icon' => '₿',
            'fee' => 2.5,
            'network' => 'Bitcoin',
            'wallet' => 'Any Bitcoin Wallet'
        ),
        'ethereum' => array(
            'name' => 'Ethereum',
            'description' => 'Pago con Ethereum',
            'icon' => 'Ξ',
            'fee' => 3.0,
            'network' => 'Ethereum',
            'wallet' => 'Any Ethereum Wallet'
        ),
        'usdt' => array(
            'name' => 'USDT (Tether)',
            'description' => 'Pago con USDT',
            'icon' => '💵',
            'fee' => 1.0,
            'network' => 'Multi-chain',
            'wallet' => 'Any USDT Wallet'
        ),
        'bank_transfer' => array(
            'name' => 'Transferencia Bancaria',
            'description' => 'Transferencia bancaria en Bolivia',
            'icon' => '🏦',
            'fee' => 0,
            'network' => 'Traditional Banking',
            'wallet' => 'Bank Account'
        ),
        'cash' => array(
            'name' => 'Efectivo',
            'description' => 'Pago en efectivo en Clínica Vaser',
            'icon' => '💵',
            'fee' => 0,
            'network' => 'Physical',
            'wallet' => 'Cash Payment'
        )
    );

    /**
     * Sales channels
     *
     * @var array
     */
    private $sales_channels = array(
        'vaser_channel' => '-1002155388339',
        'panas_token' => '@PANAS_TOKEN',
        'clinic_whatsapp' => '+59169674560',
        'clinic_phone' => '+59177122210',
        'clinic_technical' => '+59176123237'
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
        add_action('vaser_token_sales_automation', array($this, 'run_sales_automation'));
    }

    /**
     * Initialize token sales
     */
    public function init() {
        // Schedule sales automation
        if (!wp_next_scheduled('vaser_token_sales_automation')) {
            wp_schedule_event(time(), 'hourly', 'vaser_token_sales_automation');
        }
    }

    /**
     * Run sales automation
     */
    public function run_sales_automation() {
        $this->send_daily_sales_promotion();
        $this->send_pricing_updates();
        $this->send_payment_reminders();
        $this->send_special_offers();
    }

    /**
     * Send daily sales promotion
     */
    public function send_daily_sales_promotion() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "💰 <b>¡VASER TOKENS DISPONIBLES AHORA!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Paquetes Disponibles:</b>\n" .
                   "• 1M tokens - \$1.00 USD (7 Bs)\n" .
                   "• 5M tokens - \$4.50 USD (31.50 Bs) - 10% descuento\n" .
                   "• 10M tokens - \$8.00 USD (56 Bs) - 20% descuento\n" .
                   "• 25M tokens - \$18.00 USD (126 Bs) - 28% descuento\n" .
                   "• 50M tokens - \$32.00 USD (224 Bs) - 36% descuento\n" .
                   "• 100M tokens - \$56.00 USD (392 Bs) - 44% descuento\n" .
                   "• 250M tokens - \$120.00 USD (840 Bs) - 52% descuento\n" .
                   "• 1B tokens - \$400.00 USD (2800 Bs) - 60% descuento\n\n" .
                   "💳 <b>Métodos de Pago:</b>\n" .
                   "• ☀️ Solana (SPL) - Sin comisión\n" .
                   "• 💎 TON Wallet - 1% comisión\n" .
                   "• 📱 Exodus Wallet - 1.5% comisión\n" .
                   "• 👻 Phantom Wallet - 0.5% comisión\n" .
                   "• ⚡ NOW Wallet - 1% comisión\n" .
                   "• ₿ Bitcoin, Ξ Ethereum, 💵 USDT\n" .
                   "• 🏦 Transferencia bancaria\n" .
                   "• 💵 Efectivo en clínica\n\n" .
                   "🚀 <b>¡Compra ahora y obtén descuentos!</b>\n" .
                   "📞 <b>Contacto:</b> +591 69674560 | +591 77122210\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Send pricing updates
     */
    public function send_pricing_updates() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $current_price = $this->get_current_token_price();
        $price_change = $this->get_price_change();

        $message = "📊 <b>Actualización de Precios VASER Token</b>\n\n" .
                   "💰 <b>Precio Actual:</b> \${$current_price} USD\n" .
                   "📈 <b>Cambio 24h:</b> {$price_change}%\n\n" .
                   "🎯 <b>Mejores Ofertas:</b>\n" .
                   "• Paquete Premium (1000 tokens): \$80 USD\n" .
                   "• Paquete Profesional (2500 tokens): \$180 USD\n" .
                   "• Paquete Enterprise (5000 tokens): \$320 USD\n\n" .
                   "💡 <b>Tip:</b> Compra más tokens para mayor descuento\n" .
                   "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n" .
                   "📞 <b>Compra:</b> +591 69674560";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Send payment reminders
     */
    public function send_payment_reminders() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "⏰ <b>Recordatorio de Pago VASER Tokens</b>\n\n" .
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
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Send special offers
     */
    public function send_special_offers() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $offers = array(
            "🎉 <b>OFERTA ESPECIAL - VASER TOKENS</b>\n\n" .
            "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
            "🔥 <b>Oferta Limitada:</b>\n" .
            "• 1000 VASER Tokens por solo \$70 USD (antes \$80)\n" .
            "• 2500 VASER Tokens por solo \$150 USD (antes \$180)\n" .
            "• 5000 VASER Tokens por solo \$250 USD (antes \$320)\n\n" .
            "⏰ <b>Válido por 24 horas</b>\n" .
            "📞 <b>Compra ahora:</b> +591 69674560\n" .
            "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com",

            "🎁 <b>BONUS VASER TOKENS</b>\n\n" .
            "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
            "🎯 <b>Oferta Especial:</b>\n" .
            "• Compra 1000 tokens y recibe 100 tokens BONUS\n" .
            "• Compra 2500 tokens y recibe 300 tokens BONUS\n" .
            "• Compra 5000 tokens y recibe 750 tokens BONUS\n\n" .
            "💡 <b>¡Más tokens, más beneficios!</b>\n" .
            "📞 <b>Compra:</b> +591 69674560\n" .
            "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com",

            "🏆 <b>PACK FAMILIAR VASER TOKENS</b>\n\n" .
            "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
            "👨‍👩‍👧‍👦 <b>Pack Familiar:</b>\n" .
            "• 4 paquetes de 1000 tokens cada uno\n" .
            "• Precio especial: \$280 USD (antes \$320)\n" .
            "• Ideal para familias que visitan la clínica\n" .
            "• Incluye alojamiento en bomgo.club\n\n" .
            "📞 <b>Reserva:</b> +591 69674560\n" .
            "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com"
        );

        $offer = $offers[array_rand($offers)];

        $vaser_channel->send_to_channel($offer);
        $panas_channel->send_daily_content();
    }

    /**
     * Handle token purchase request
     *
     * @param array $message_data Message data
     * @return string Response message
     */
    public function handle_purchase_request($message_data) {
        $user_id = $message_data['from']['id'];
        $text = $message_data['text'] ?? '';
        $chat_id = $message_data['chat']['id'];

        // Extract purchase information
        $purchase_info = $this->parse_purchase_request($text);

        if (!$purchase_info) {
            return $this->get_purchase_help_message();
        }

        // Generate purchase response
        return $this->generate_purchase_response($purchase_info, $user_id, $chat_id);
    }

    /**
     * Parse purchase request
     *
     * @param string $text Message text
     * @return array|false Purchase information
     */
    private function parse_purchase_request($text) {
        $text = strtolower($text);

        // Check for purchase keywords
        if (strpos($text, 'comprar') === false && strpos($text, 'buy') === false) {
            return false;
        }

        $purchase_info = array(
            'tier' => 'starter',
            'quantity' => 1,
            'payment_method' => 'algorand',
            'total_tokens' => 100,
            'total_price_usd' => 10,
            'total_price_bs' => 70
        );

        // Parse tier
        foreach ($this->pricing_tiers as $tier => $data) {
            if (strpos($text, $tier) !== false || strpos($text, (string)$data['tokens']) !== false) {
                $purchase_info['tier'] = $tier;
                $purchase_info['total_tokens'] = $data['tokens'];
                $purchase_info['total_price_usd'] = $data['price_usd'];
                $purchase_info['total_price_bs'] = $data['price_bs'];
                break;
            }
        }

        // Parse quantity
        if (preg_match('/(\d+)\s*(paquetes|packages|packs)/', $text, $matches)) {
            $purchase_info['quantity'] = (int)$matches[1];
            $purchase_info['total_tokens'] *= $purchase_info['quantity'];
            $purchase_info['total_price_usd'] *= $purchase_info['quantity'];
            $purchase_info['total_price_bs'] *= $purchase_info['quantity'];
        }

        // Parse payment method
        foreach ($this->payment_methods as $method => $data) {
            if (strpos($text, $method) !== false || strpos($text, strtolower($data['name'])) !== false) {
                $purchase_info['payment_method'] = $method;
                break;
            }
        }

        return $purchase_info;
    }

    /**
     * Generate purchase response
     *
     * @param array $purchase_info Purchase information
     * @param int $user_id User ID
     * @param int $chat_id Chat ID
     * @return string Response message
     */
    private function generate_purchase_response($purchase_info, $user_id, $chat_id) {
        $tier_data = $this->pricing_tiers[$purchase_info['tier']];
        $payment_data = $this->payment_methods[$purchase_info['payment_method']];

        $message = "💰 <b>Confirmación de Compra VASER Tokens</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "📦 <b>Detalles del Pedido:</b>\n" .
                   "• Paquete: {$tier_data['description']}\n" .
                   "• Cantidad: {$purchase_info['quantity']} paquete(s)\n" .
                   "• Tokens totales: {$purchase_info['total_tokens']} VASER\n" .
                   "• Precio: \${$purchase_info['total_price_usd']} USD ({$purchase_info['total_price_bs']} Bs)\n\n" .
                   "💳 <b>Método de Pago:</b>\n" .
                   "• {$payment_data['icon']} {$payment_data['name']}\n" .
                   "• {$payment_data['description']}\n";

        if ($payment_data['fee'] > 0) {
            $message .= "• Comisión: {$payment_data['fee']}%\n";
        }

        $message .= "\n🎯 <b>Beneficios Incluidos:</b>\n" .
                   "• Descuentos en consultas médicas\n" .
                   "• Acceso a simulaciones quirúrgicas\n" .
                   "• Servicios de alojamiento en bomgo.club\n" .
                   "• Educación médica especializada\n\n" .
                   "📞 <b>Para completar la compra:</b>\n" .
                   "• WhatsApp: +591 69674560\n" .
                   "• Teléfono: +591 77122210\n" .
                   "• Técnico: +591 76123237\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
                   "🏨 <b>Alojamiento:</b> https://bomgo.club";

        return $message;
    }

    /**
     * Get purchase help message
     *
     * @return string Help message
     */
    private function get_purchase_help_message() {
        $message = "💰 <b>¿Cómo Comprar VASER Tokens?</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "🎯 <b>Paquetes Disponibles:</b>\n";

        foreach ($this->pricing_tiers as $tier => $data) {
            $message .= "• {$data['tokens']} tokens - \${$data['price_usd']} USD ({$data['price_bs']} Bs)\n";
        }

        $message .= "\n💳 <b>Métodos de Pago:</b>\n";

        foreach ($this->payment_methods as $method => $data) {
            $message .= "• {$data['icon']} {$data['name']}\n";
        }

        $message .= "\n📝 <b>Para Comprar:</b>\n" .
                   "• Escribe: 'comprar [paquete] [método]'\n" .
                   "• Ejemplo: 'comprar premium bitcoin'\n" .
                   "• Ejemplo: 'comprar 2 basic transferencia'\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        return $message;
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
     * Get pricing tiers
     *
     * @return array Pricing tiers
     */
    public function get_pricing_tiers() {
        return $this->pricing_tiers;
    }

    /**
     * Get payment methods
     *
     * @return array Payment methods
     */
    public function get_payment_methods() {
        return $this->payment_methods;
    }

    /**
     * Get sales channels
     *
     * @return array Sales channels
     */
    public function get_sales_channels() {
        return $this->sales_channels;
    }

    /**
     * Generate sales summary
     *
     * @return string Sales summary
     */
    public function generate_sales_summary() {
        $message = "💰 <b>VASER Token Sales - Resumen</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Paquetes Disponibles:</b>\n";

        foreach ($this->pricing_tiers as $tier => $data) {
            $message .= "• {$data['tokens']} tokens - \${$data['price_usd']} USD ({$data['price_bs']} Bs)\n";
        }

        $message .= "\n💳 <b>Métodos de Pago:</b>\n";

        foreach ($this->payment_methods as $method => $data) {
            $message .= "• {$data['icon']} {$data['name']} - {$data['description']}\n";
        }

        $message .= "\n📞 <b>Canales de Venta:</b>\n" .
                   "• VASER Channel: -1002155388339\n" .
                   "• PANAS Token: @PANAS_TOKEN\n" .
                   "• WhatsApp: +591 69674560\n" .
                   "• Teléfono: +591 77122210\n" .
                   "• Técnico: +591 76123237\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
                   "🏨 <b>Alojamiento:</b> https://bomgo.club";

        return $message;
    }
}
