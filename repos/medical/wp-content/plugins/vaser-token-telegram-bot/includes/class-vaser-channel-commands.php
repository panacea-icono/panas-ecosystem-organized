<?php
/**
 * Vaser Channel Commands Class
 *
 * Handles specialized commands for channel integration
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserChannelCommands {

    /**
     * Channel integration instance
     *
     * @var VaserChannelIntegration
     */
    private $channel_integration;

    /**
     * Constructor
     */
    public function __construct() {
        $this->channel_integration = new VaserChannelIntegration();
        add_action('init', array($this, 'init'));
    }

    /**
     * Initialize channel commands
     */
    public function init() {
        // Initialize any required components
    }

    /**
     * Handle channel-specific commands
     *
     * @param string $command Command received
     * @param array $message_data Message data
     * @return string Response message
     */
    public function handle_channel_command($command, $message_data) {
        $chat_id = $message_data['chat']['id'];
        $user_id = $message_data['from']['id'];
        $language = $this->detect_language($message_data['text'] ?? '');

        switch ($command) {
            case '/clinic_info':
                return $this->get_clinic_info($language);

            case '/accommodation':
                return $this->get_accommodation_info($language);

            case '/token_status':
                return $this->get_ecosystem_status($language);

            case '/medical_tip':
                return $this->get_medical_tip($language);

            case '/surgery_guide':
                return $this->get_surgery_guide($language);

            case '/book_consultation':
                return $this->book_consultation($language);

            case '/bot_status':
                return $this->get_bot_status($language);

            case '/help_channel':
                return $this->get_channel_help($language);

            // VASER Token commands
            case '/comprar_vaser':
            case '/buy_vaser':
                return $this->get_vaser_sales_info($language);

            case '/precios_vaser':
            case '/prices_vaser':
                return $this->get_vaser_prices($language);

            // Kuchi Coin commands
            case '/comprar_kuchi':
            case '/buy_kuchi':
                return $this->get_kuchi_sales_info($language);

            case '/precios_kuchi':
            case '/prices_kuchi':
                return $this->get_kuchi_prices($language);

            // PANAS Token commands
            case '/comprar_panas':
            case '/buy_panas':
                return $this->get_panas_sales_info($language);

            case '/precios_panas':
            case '/prices_panas':
                return $this->get_panas_prices($language);

            // NFT Kuchiuya commands
            case '/comprar_nft':
            case '/buy_nft':
                return $this->get_nft_sales_info($language);

            case '/precios_nft':
            case '/prices_nft':
                return $this->get_nft_prices($language);

            // General commands
            case '/comprar':
            case '/buy':
                return $this->get_ecosystem_sales_info($language);

            case '/precios':
            case '/prices':
                return $this->get_ecosystem_prices($language);

            case '/metodos_pago':
            case '/payment_methods':
                return $this->get_payment_methods($language);

            case '/registrar_compra':
            case '/register_purchase':
                return $this->get_purchase_registration_help($language);

            case '/verificar_compra':
            case '/verify_purchase':
                return $this->get_verification_help($language);

            case '/holders':
            case '/portadores':
                return $this->get_holders_info($language);

            // World Cup Sweepstakes
            case '/sorteo_mundial':
            case '/worldcup_sweepstakes':
                return $this->get_worldcup_sweepstakes_info($language);

            case '/registrar_sorteo':
            case '/register_sweepstakes':
                return $this->get_sweepstakes_registration_help($language);

            case '/mi_boleto':
            case '/my_ticket':
                return $this->get_my_ticket_info($language);

            case '/dr_ignacio':
            case '/doctor':
                return $this->get_dr_ignacio_info($language);

            case '/gs_wallet':
            case '/ecosystem_wallet':
                return $this->get_gs_wallet_info($language);

            default:
                return $this->get_unknown_command_response($language);
        }
    }

    /**
     * Get clinic information
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_clinic_info($language) {
        if ($language === 'es') {
            return "🏥 <b>Clínica Vaser</b>\n\n" .
                   "📍 <b>Dirección:</b> Calle Colo 526, Sucre, Bolivia\n" .
                   "🌐 <b>Web:</b> https://drtapiavargas.com\n" .
                   "🏨 <b>Alojamiento:</b> https://bomgo.club\n\n" .
                   "👨‍⚕️ <b>Dr. Ignacio Tapia Vargas</b>\n" .
                   "• Especialista en Cirugía Plástica\n" .
                   "• Wallet: FrsW6JC2Em2iEjNyKtEmFpw5jRdjcuZ1Gbx4kAK4xX1S\n" .
                   "• Instagram: @dr_ignacio_tapia\n" .
                   "• TikTok: @dr_ignacio_tapia\n" .
                   "• YouTube: @dr_ignacio_tapia\n\n" .
                   "<b>Servicios:</b>\n" .
                   "• Cirugía Plástica\n" .
                   "• Consultas Médicas\n" .
                   "• Alojamiento para Pacientes\n" .
                   "• Servicio de Catering Médico\n\n" .
                   "💡 <i>Usa /accommodation para reservar alojamiento</i>";
        }

        return "🏥 <b>Clínica Vaser</b>\n\n" .
               "📍 <b>Address:</b> Calle Colo 526, Sucre, Bolivia\n" .
               "🌐 <b>Website:</b> https://drtapiavargas.com\n" .
               "🏨 <b>Accommodation:</b> https://bomgo.club\n\n" .
               "👨‍⚕️ <b>Dr. Ignacio Tapia Vargas</b>\n" .
               "• Plastic Surgery Specialist\n" .
               "• Wallet: FrsW6JC2Em2iEjNyKtEmFpw5jRdjcuZ1Gbx4kAK4xX1S\n" .
               "• Instagram: @dr_ignacio_tapia\n" .
               "• TikTok: @dr_ignacio_tapia\n" .
               "• YouTube: @dr_ignacio_tapia\n\n" .
               "<b>Services:</b>\n" .
               "• Plastic Surgery\n" .
               "• Medical Consultations\n" .
               "• Patient Accommodation\n" .
               "• Medical Catering Service\n\n" .
               "💡 <i>Use /accommodation to book accommodation</i>";
    }

    /**
     * Get accommodation information
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_accommodation_info($language) {
        if ($language === 'es') {
            return "🏨 <b>Alojamiento y Catering</b>\n\n" .
                   "📍 <b>Ubicación:</b> Cerca de Clínica Vaser\n" .
                   "🌐 <b>Reservas:</b> https://bomgo.club\n\n" .
                   "<b>Servicios Incluidos:</b>\n" .
                   "• Habitaciones cómodas para pacientes\n" .
                   "• Servicio de catering médico especializado\n" .
                   "• Transporte desde/hacia el aeropuerto\n" .
                   "• Asistencia 24/7 para pacientes\n\n" .
                   "<b>Tarifas:</b>\n" .
                   "• Estándar: $80 USD - Habitación con catering médico\n" .
                   "• Premium: $120 USD - Habitación con soporte médico completo\n\n" .
                   "💡 <i>Contacta directamente para reservas</i>";
        }

        return "🏨 <b>Accommodation & Catering</b>\n\n" .
               "📍 <b>Location:</b> Near Clínica Vaser\n" .
               "🌐 <b>Bookings:</b> https://bomgo.club\n\n" .
               "<b>Services Included:</b>\n" .
               "• Comfortable patient rooms\n" .
               "• Specialized medical catering service\n" .
               "• Airport transportation\n" .
               "• 24/7 patient assistance\n\n" .
               "<b>Rates:</b>\n" .
               "• Standard: $80 USD - Room with medical catering\n" .
               "• Premium: $120 USD - Room with full medical support\n\n" .
               "💡 <i>Contact directly for bookings</i>";
    }

    /**
     * Get ecosystem status
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_ecosystem_status($language) {
        if ($language === 'es') {
            return "🏥 <b>Ecosistema Panacea Icono S.A.</b>\n\n" .
                   "💎 <b>Tokens Disponibles:</b>\n" .
                   "• VASER Token - \$0.000001 USD (Solana SPL)\n" .
                   "• Kuchi Coin - \$21.43 USD (150 Bs) - Token Premium\n" .
                   "• PANAS Token - \$0.00001 USD (Solana SPL)\n" .
                   "• NFT Kuchiuya - 150 Bs (Solana NFT)\n\n" .
                   "🏥 <b>Clínica Vaser:</b> Calle Colo 526, Sucre, Bolivia\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
                   "🏨 <b>Alojamiento:</b> https://bomgo.club\n\n" .
                   "🎯 <b>Usos:</b>\n" .
                   "• Consultas médicas\n" .
                   "• Simulaciones de cirugía\n" .
                   "• Educación médica\n" .
                   "• Servicios de la clínica\n" .
                   "• Sorteo Mundial Bolivia 2026\n\n" .
                   "💡 <i>Usa /comprar para ver opciones de compra</i>";
        }

        return "🏥 <b>Panacea Icono S.A. Ecosystem</b>\n\n" .
               "💎 <b>Available Tokens:</b>\n" .
               "• VASER Token - \$0.000001 USD (Solana SPL)\n" .
               "• Kuchi Coin - \$21.43 USD (150 Bs) - Premium Token\n" .
               "• PANAS Token - \$0.00001 USD (Solana SPL)\n" .
               "• NFT Kuchiuya - 150 Bs (Solana NFT)\n\n" .
               "🏥 <b>Clínica Vaser:</b> Calle Colo 526, Sucre, Bolivia\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com\n" .
               "🏨 <b>Accommodation:</b> https://bomgo.club\n\n" .
               "🎯 <b>Uses:</b>\n" .
               "• Medical consultations\n" .
               "• Surgery simulations\n" .
               "• Medical education\n" .
               "• Clinic services\n" .
               "• World Cup Bolivia 2026 Sweepstakes\n\n" .
               "💡 <i>Use /buy to see purchase options</i>";
    }

    /**
     * Get medical tip
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_medical_tip($language) {
        $tips = array(
            'es' => array(
                "💡 <b>Consejo Médico del Día</b>\n\n" .
                "🏥 <b>Preparación para Cirugía Plástica:</b>\n" .
                "• Evita fumar 4 semanas antes\n" .
                "• Mantén una dieta saludable\n" .
                "• Hidrátate bien\n" .
                "• Sigue las instrucciones del médico\n\n" .
                "📍 <i>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</i>",

                "💡 <b>Consejo Médico del Día</b>\n\n" .
                "🩺 <b>Cuidados Post-Operatorios:</b>\n" .
                "• Mantén la zona limpia y seca\n" .
                "• Toma medicamentos según prescripción\n" .
                "• Evita actividades extenuantes\n" .
                "• Asiste a todas las citas de seguimiento\n\n" .
                "📍 <i>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</i>"
            ),
            'en' => array(
                "💡 <b>Daily Medical Tip</b>\n\n" .
                "🏥 <b>Plastic Surgery Preparation:</b>\n" .
                "• Avoid smoking 4 weeks before\n" .
                "• Maintain a healthy diet\n" .
                "• Stay well hydrated\n" .
                "• Follow doctor's instructions\n\n" .
                "📍 <i>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</i>",

                "💡 <b>Daily Medical Tip</b>\n\n" .
                "🩺 <b>Post-Operative Care:</b>\n" .
                "• Keep area clean and dry\n" .
                "• Take medications as prescribed\n" .
                "• Avoid strenuous activities\n" .
                "• Attend all follow-up appointments\n\n" .
                "📍 <i>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</i>"
            )
        );

        $tip_list = $tips[$language] ?? $tips['en'];
        return $tip_list[array_rand($tip_list)];
    }

    /**
     * Get surgery guide
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_surgery_guide($language) {
        if ($language === 'es') {
            return "🏥 <b>Guía de Cirugía Plástica</b>\n\n" .
                   "<b>Procedimientos Disponibles:</b>\n" .
                   "• Rinoplastia\n" .
                   "• Aumento de senos\n" .
                   "• Liposucción\n" .
                   "• Lifting facial\n" .
                   "• Blefaroplastia\n" .
                   "• Contorneado corporal\n\n" .
                   "<b>Proceso:</b>\n" .
                   "1. Consulta inicial\n" .
                   "2. Evaluación médica\n" .
                   "3. Planificación quirúrgica\n" .
                   "4. Procedimiento\n" .
                   "5. Seguimiento post-operatorio\n\n" .
                   "🌐 <b>Más info:</b> https://drtapiavargas.com\n" .
                   "💡 <i>Usa /book_consultation para agendar</i>";
        }

        return "🏥 <b>Plastic Surgery Guide</b>\n\n" .
               "<b>Available Procedures:</b>\n" .
               "• Rhinoplasty\n" .
               "• Breast Augmentation\n" .
               "• Liposuction\n" .
               "• Facelift\n" .
               "• Blepharoplasty\n" .
               "• Body Contouring\n\n" .
               "<b>Process:</b>\n" .
               "1. Initial consultation\n" .
               "2. Medical evaluation\n" .
               "3. Surgical planning\n" .
               "4. Procedure\n" .
               "5. Post-operative follow-up\n\n" .
               "🌐 <b>More info:</b> https://drtapiavargas.com\n" .
               "💡 <i>Use /book_consultation to schedule</i>";
    }

    /**
     * Book consultation
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function book_consultation($language) {
        if ($language === 'es') {
            return "📅 <b>Agendar Consulta Médica</b>\n\n" .
                   "🏥 <b>Clínica Vaser</b>\n" .
                   "📍 Calle Colo 526, Sucre, Bolivia\n\n" .
                   "<b>Para agendar tu consulta:</b>\n" .
                   "1. Contacta directamente: https://drtapiavargas.com\n" .
                   "2. Reserva alojamiento: https://bomgo.club\n" .
                   "3. Usa tokens VASER para descuentos\n\n" .
                   "<b>Servicios Incluidos:</b>\n" .
                   "• Evaluación médica completa\n" .
                   "• Planificación quirúrgica\n" .
                   "• Alojamiento y catering\n" .
                   "• Seguimiento post-operatorio\n\n" .
                   "💡 <i>Consulta /token_status para información de tokens</i>";
        }

        return "📅 <b>Book Medical Consultation</b>\n\n" .
               "🏥 <b>Clínica Vaser</b>\n" .
               "📍 Calle Colo 526, Sucre, Bolivia\n\n" .
               "<b>To schedule your consultation:</b>\n" .
               "1. Contact directly: https://drtapiavargas.com\n" .
               "2. Book accommodation: https://bomgo.club\n" .
               "3. Use VASER tokens for discounts\n\n" .
               "<b>Services Included:</b>\n" .
               "• Complete medical evaluation\n" .
               "• Surgical planning\n" .
               "• Accommodation and catering\n" .
               "• Post-operative follow-up\n\n" .
               "💡 <i>Check /token_status for token information</i>";
    }

    /**
     * Get bot status
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_bot_status($language) {
        $user_manager = new VaserUserManager();
        $consultation_manager = new VaserMedicalConsultation();
        $token_manager = new VaserTokenManager();

        $user_stats = $user_manager->get_user_statistics();
        $consultation_stats = $consultation_manager->get_consultation_statistics();
        $token_stats = $token_manager->get_token_statistics();

        if ($language === 'es') {
            return "🤖 <b>Estado del Bot VASER</b>\n\n" .
                   "📊 <b>Estadísticas:</b>\n" .
                   "• Usuarios Activos: {$user_stats['active_users']}\n" .
                   "• Consultas Totales: {$consultation_stats['total_consultations']}\n" .
                   "• Tokens Utilizados: {$token_stats['total_circulation']}\n\n" .
                   "🏥 <b>Integración Clínica:</b> Activa\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
                   "🏨 <b>Alojamiento:</b> https://bomgo.club\n\n" .
                   "💡 <i>Usa /help_channel para ver todos los comandos</i>";
        }

        return "🤖 <b>VASER Bot Status</b>\n\n" .
               "📊 <b>Statistics:</b>\n" .
               "• Active Users: {$user_stats['active_users']}\n" .
               "• Total Consultations: {$consultation_stats['total_consultations']}\n" .
               "• Tokens Used: {$token_stats['total_circulation']}\n\n" .
               "🏥 <b>Clinic Integration:</b> Active\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com\n" .
               "🏨 <b>Accommodation:</b> https://bomgo.club\n\n" .
               "💡 <i>Use /help_channel to see all commands</i>";
    }

    /**
     * Get channel help
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_channel_help($language) {
        if ($language === 'es') {
            return "❓ <b>Comandos del Canal Panacea</b>\n\n" .
                   "<b>Información:</b>\n" .
                   "/clinic_info - Información de la clínica\n" .
                   "/accommodation - Alojamiento y catering\n" .
                   "/token_status - Estado del ecosistema\n" .
                   "/bot_status - Estado del bot\n\n" .
                   "<b>Servicios Médicos:</b>\n" .
                   "/medical_tip - Consejo médico del día\n" .
                   "/surgery_guide - Guía de cirugía plástica\n" .
                   "/book_consultation - Agendar consulta\n\n" .
                   "<b>Compras de Tokens:</b>\n" .
                   "/comprar - Ver opciones de compra\n" .
                   "/comprar_vaser - Comprar VASER Token\n" .
                   "/comprar_kuchi - Comprar Kuchi Coin\n" .
                   "/comprar_panas - Comprar PANAS Token\n" .
                   "/comprar_nft - Comprar NFTs Kuchiuya\n\n" .
                   "<b>Precios:</b>\n" .
                   "/precios - Ver precios del ecosistema\n" .
                   "/precios_vaser - Precios VASER Token\n" .
                   "/precios_kuchi - Precios Kuchi Coin\n" .
                   "/precios_panas - Precios PANAS Token\n" .
                   "/precios_nft - Precios NFTs Kuchiuya\n\n" .
                   "<b>Sorteo Mundial:</b>\n" .
                   "/sorteo_mundial - Información del sorteo\n" .
                   "/registrar_sorteo - Registrar para el sorteo\n" .
                   "/mi_boleto - Ver mi boleto\n\n" .
                   "<b>Información del Doctor:</b>\n" .
                   "/dr_ignacio - Información del Dr. Ignacio Tapia Vargas\n\n" .
                   "<b>Wallets del Ecosistema:</b>\n" .
                   "/gs_wallet - Wallet principal del ecosistema\n\n" .
                   "<b>Ayuda:</b>\n" .
                   "/help_channel - Mostrar esta ayuda\n\n" .
                   "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n" .
                   "🌐 <b>Web:</b> https://drtapiavargas.com\n" .
                   "🏨 <b>Alojamiento:</b> https://bomgo.club";
        }

        return "❓ <b>Panacea Channel Commands</b>\n\n" .
               "<b>Information:</b>\n" .
               "/clinic_info - Clinic information\n" .
               "/accommodation - Accommodation and catering\n" .
               "/token_status - Ecosystem status\n" .
               "/bot_status - Bot status\n\n" .
               "<b>Medical Services:</b>\n" .
               "/medical_tip - Daily medical tip\n" .
               "/surgery_guide - Plastic surgery guide\n" .
               "/book_consultation - Book consultation\n\n" .
               "<b>Token Purchases:</b>\n" .
               "/buy - View purchase options\n" .
               "/buy_vaser - Buy VASER Token\n" .
               "/buy_kuchi - Buy Kuchi Coin\n" .
               "/buy_panas - Buy PANAS Token\n" .
               "/buy_nft - Buy NFTs Kuchiuya\n\n" .
               "<b>Prices:</b>\n" .
               "/prices - View ecosystem prices\n" .
               "/prices_vaser - VASER Token prices\n" .
               "/prices_kuchi - Kuchi Coin prices\n" .
               "/prices_panas - PANAS Token prices\n" .
               "/prices_nft - NFTs Kuchiuya prices\n\n" .
               "<b>World Cup Sweepstakes:</b>\n" .
               "/worldcup_sweepstakes - Sweepstakes information\n" .
               "/register_sweepstakes - Register for sweepstakes\n" .
               "/my_ticket - View my ticket\n\n" .
               "<b>Doctor Information:</b>\n" .
               "/dr_ignacio - Dr. Ignacio Tapia Vargas information\n\n" .
               "<b>Ecosystem Wallets:</b>\n" .
               "/gs_wallet - Primary ecosystem wallet\n\n" .
               "<b>Help:</b>\n" .
               "/help_channel - Show this help\n\n" .
               "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n" .
               "🌐 <b>Website:</b> https://drtapiavargas.com\n" .
               "🏨 <b>Accommodation:</b> https://bomgo.club";
    }

    /**
     * Get unknown command response
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_unknown_command_response($language) {
        if ($language === 'es') {
            return "❓ <b>Comando desconocido</b>\n\n" .
                   "Usa /help_channel para ver todos los comandos disponibles.\n\n" .
                   "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia";
        }

        return "❓ <b>Unknown command</b>\n\n" .
               "Use /help_channel to see all available commands.\n\n" .
               "🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia";
    }

    /**
     * Get token sales information
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_token_sales_info($language) {
        $token_sales = new VaserTokenSales();

        if ($language === 'es') {
            return "💰 <b>VASER Tokens - Información de Venta</b>\n\n" .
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
                   "📝 <b>Para Comprar:</b>\n" .
                   "• Escribe: 'comprar [paquete] [método]'\n" .
                   "• Ejemplo: 'comprar premium bitcoin'\n" .
                   "• Ejemplo: 'comprar 2 basic transferencia'\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560 | +591 77122210\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }

        return "💰 <b>VASER Tokens - Sales Information</b>\n\n" .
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
               "📝 <b>To Buy:</b>\n" .
               "• Write: 'buy [package] [method]'\n" .
               "• Example: 'buy premium bitcoin'\n" .
               "• Example: 'buy 2 basic transfer'\n\n" .
               "📞 <b>Contact:</b> +591 69674560 | +591 77122210\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get token prices
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_token_prices($language) {
        if ($language === 'es') {
            return "💰 <b>Precios VASER Tokens</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "📊 <b>Precios Actuales:</b>\n" .
                   "• 1M tokens - \$1.00 USD (7 Bs)\n" .
                   "• 5M tokens - \$4.50 USD (31.50 Bs) - 10% descuento\n" .
                   "• 10M tokens - \$8.00 USD (56 Bs) - 20% descuento\n" .
                   "• 25M tokens - \$18.00 USD (126 Bs) - 28% descuento\n" .
                   "• 50M tokens - \$32.00 USD (224 Bs) - 36% descuento\n" .
                   "• 100M tokens - \$56.00 USD (392 Bs) - 44% descuento\n" .
                   "• 250M tokens - \$120.00 USD (840 Bs) - 52% descuento\n" .
                   "• 1B tokens - \$400.00 USD (2800 Bs) - 60% descuento\n\n" .
                   "💡 <b>Tip:</b> Compra más tokens para mayor descuento\n" .
                   "📞 <b>Compra:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }

        return "💰 <b>VASER Token Prices</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
               "📊 <b>Current Prices:</b>\n" .
               "• 100 tokens - \$10 USD (70 Bs)\n" .
               "• 500 tokens - \$45 USD (315 Bs) - 10% discount\n" .
               "• 1000 tokens - \$80 USD (560 Bs) - 20% discount\n" .
               "• 2500 tokens - \$180 USD (1260 Bs) - 28% discount\n" .
               "• 5000 tokens - \$320 USD (2240 Bs) - 36% discount\n\n" .
               "💡 <b>Tip:</b> Buy more tokens for bigger discount\n" .
               "📞 <b>Buy:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get payment methods
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_payment_methods($language) {
        if ($language === 'es') {
            return "💳 <b>Métodos de Pago VASER Tokens</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "☀️ <b>Solana (SPL):</b> Pago directo con VASER Token - Sin comisión\n" .
                   "💎 <b>TON Wallet:</b> Comisión 1.0%\n" .
                   "📱 <b>Exodus Wallet:</b> Comisión 1.5%\n" .
                   "👻 <b>Phantom Wallet:</b> Comisión 0.5%\n" .
                   "⚡ <b>NOW Wallet:</b> Comisión 1.0%\n" .
                   "₿ <b>Bitcoin:</b> Comisión 2.5%\n" .
                   "Ξ <b>Ethereum:</b> Comisión 3.0%\n" .
                   "💵 <b>USDT:</b> Comisión 1.0%\n" .
                   "🏦 <b>Transferencia Bancaria:</b> Sin comisión\n" .
                   "💵 <b>Efectivo:</b> Pago en Clínica Vaser - Sin comisión\n\n" .
                   "📞 <b>Para comprar:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }

        return "💳 <b>VASER Token Payment Methods</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
               "🔗 <b>Algorand (ASA):</b> Direct payment with VASER Token - No fee\n" .
               "₿ <b>Bitcoin:</b> 2.5% fee\n" .
               "Ξ <b>Ethereum:</b> 3.0% fee\n" .
               "💵 <b>USDT:</b> 1.0% fee\n" .
               "🏦 <b>Bank Transfer:</b> No fee\n" .
               "💵 <b>Cash:</b> Payment at Clínica Vaser - No fee\n\n" .
               "📞 <b>To buy:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get purchase registration help
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_purchase_registration_help($language) {
        if ($language === 'es') {
            return "📝 <b>Registrar Compra VASER Token</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🛒 <b>¿Dónde Comprar?</b>\n" .
                   "• 🪐 Jupiter: https://jup.ag\n" .
                   "• 🧪 DexLab: https://dexlab.space\n" .
                   "• ☀️ Raydium: https://raydium.io\n\n" .
                   "💳 <b>Wallets Soportados:</b>\n" .
                   "• 👻 Phantom Wallet (Solana)\n" .
                   "• 📱 Exodus Wallet\n" .
                   "• 💎 TON Wallet\n" .
                   "• ⚡ NOW Wallet\n\n" .
                   "📋 <b>Para Registrar tu Compra:</b>\n" .
                   "• Compra VASER tokens en Jupiter/DexLab\n" .
                   "• Mínimo: 100 Bs (14.3M tokens)\n" .
                   "• Copia el hash de transacción\n" .
                   "• Usa: /registrar_compra [hash] [wallet] [cantidad]\n\n" .
                   "📞 <b>Soporte:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }

        return "📝 <b>Register VASER Token Purchase</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "🛒 <b>Where to Buy:</b>\n" .
               "• 🪐 Jupiter: https://jup.ag\n" .
               "• 🧪 DexLab: https://dexlab.space\n" .
               "• ☀️ Raydium: https://raydium.io\n\n" .
               "💳 <b>Supported Wallets:</b>\n" .
               "• 👻 Phantom Wallet (Solana)\n" .
               "• 📱 Exodus Wallet\n" .
               "• 💎 TON Wallet\n" .
               "• ⚡ NOW Wallet\n\n" .
               "📋 <b>To Register Your Purchase:</b>\n" .
               "• Buy VASER tokens on Jupiter/DexLab\n" .
               "• Minimum: 100 Bs (14.3M tokens)\n" .
               "• Copy transaction hash\n" .
               "• Use: /register_purchase [hash] [wallet] [amount]\n\n" .
               "📞 <b>Support:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get verification help
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_verification_help($language) {
        if ($language === 'es') {
            return "🔍 <b>Verificación de Compra VASER Token</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "⚡ <b>Proceso de Verificación:</b>\n" .
                   "• 1. Compra en Jupiter/DexLab\n" .
                   "• 2. Registra con hash de transacción\n" .
                   "• 3. Verificación automática (5-10 min)\n" .
                   "• 4. Activación de beneficios\n\n" .
                   "✅ <b>Requisitos:</b>\n" .
                   "• Hash válido de Solana\n" .
                   "• Cantidad mínima: 100 Bs\n" .
                   "• Compra en DEX oficial\n" .
                   "• Wallet verificable\n\n" .
                   "🎁 <b>Beneficios al Verificar:</b>\n" .
                   "• Descuentos médicos\n" .
                   "• Simulaciones quirúrgicas\n" .
                   "• Servicios de alojamiento\n" .
                   "• Sorteos exclusivos\n\n" .
                   "📞 <b>Soporte:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }

        return "🔍 <b>VASER Token Purchase Verification</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
               "⚡ <b>Verification Process:</b>\n" .
               "• 1. Buy on Jupiter/DexLab\n" .
               "• 2. Register with transaction hash\n" .
               "• 3. Automatic verification (5-10 min)\n" .
               "• 4. Benefits activation\n\n" .
               "✅ <b>Requirements:</b>\n" .
               "• Valid Solana hash\n" .
               "• Minimum amount: 100 Bs\n" .
               "• Purchase on official DEX\n" .
               "• Verifiable wallet\n\n" .
               "🎁 <b>Benefits After Verification:</b>\n" .
               "• Medical discounts\n" .
               "• Surgical simulations\n" .
               "• Accommodation services\n" .
               "• Exclusive sweepstakes\n\n" .
               "📞 <b>Support:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get holders information
     *
     * @param string $language Language code
     * @return string Response message
     */
    private function get_holders_info($language) {
        $web3_payments = new VaserWeb3Payments();
        $stats = $web3_payments->get_holders_statistics();

        if ($language === 'es') {
            return "👥 <b>Información de Holders VASER Token</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "📊 <b>Estadísticas:</b>\n" .
                   "• Holders actuales: {$stats['total_holders']}/89\n" .
                   "• Espacios restantes: {$stats['remaining_slots']}\n" .
                   "• Verificaciones totales: {$stats['total_verifications']}\n" .
                   "• Verificadas: {$stats['verified_verifications']}\n" .
                   "• Pendientes: {$stats['pending_verifications']}\n" .
                   "• Fallidas: {$stats['failed_verifications']}\n\n" .
                   "🎯 <b>Token VASER:</b>\n" .
                   "• Precio: \$0.000001 USD\n" .
                   "• Red: Solana (SPL)\n" .
                   "• Suministro total: 1B tokens\n" .
                   "• En circulación: 89M tokens\n" .
                   "• Máximo holders: 89\n\n" .
                   "🛒 <b>Dónde Comprar:</b>\n" .
                   "• 🪐 Jupiter: https://jup.ag\n" .
                   "• 🧪 DexLab: https://dexlab.space\n" .
                   "• ☀️ Raydium: https://raydium.io\n\n" .
                   "📞 <b>Registro:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }

        return "👥 <b>VASER Token Holders Information</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "📊 <b>Statistics:</b>\n" .
               "• Current holders: {$stats['total_holders']}/89\n" .
               "• Remaining slots: {$stats['remaining_slots']}\n" .
               "• Total verifications: {$stats['total_verifications']}\n" .
               "• Verified: {$stats['verified_verifications']}\n" .
               "• Pending: {$stats['pending_verifications']}\n" .
               "• Failed: {$stats['failed_verifications']}\n\n" .
               "🎯 <b>VASER Token:</b>\n" .
               "• Price: \$0.000001 USD\n" .
               "• Network: Solana (SPL)\n" .
               "• Total supply: 1B tokens\n" .
               "• In circulation: 89M tokens\n" .
               "• Max holders: 89\n\n" .
               "🛒 <b>Where to Buy:</b>\n" .
               "• 🪐 Jupiter: https://jup.ag\n" .
               "• 🧪 DexLab: https://dexlab.space\n" .
               "• ☀️ Raydium: https://raydium.io\n\n" .
               "📞 <b>Registration:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get VASER token sales information
     */
    private function get_vaser_sales_info($language) {
        if ($language === 'es') {
            return "💰 <b>VASER Token - Información de Venta</b>\n\n" .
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
                   "• ⚡ NOW Wallet - 1% comisión\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "💰 <b>VASER Token - Sales Information</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "🎯 <b>Available Packages:</b>\n" .
               "• 1M tokens - \$1.00 USD (7 Bs)\n" .
               "• 5M tokens - \$4.50 USD (31.50 Bs) - 10% discount\n" .
               "• 10M tokens - \$8.00 USD (56 Bs) - 20% discount\n" .
               "• 25M tokens - \$18.00 USD (126 Bs) - 28% discount\n" .
               "• 50M tokens - \$32.00 USD (224 Bs) - 36% discount\n" .
               "• 100M tokens - \$56.00 USD (392 Bs) - 44% discount\n" .
               "• 250M tokens - \$120.00 USD (840 Bs) - 52% discount\n" .
               "• 1B tokens - \$400.00 USD (2800 Bs) - 60% discount\n\n" .
               "💳 <b>Payment Methods:</b>\n" .
               "• ☀️ Solana (SPL) - No fee\n" .
               "• 💎 TON Wallet - 1% fee\n" .
               "• 📱 Exodus Wallet - 1.5% fee\n" .
               "• 👻 Phantom Wallet - 0.5% fee\n" .
               "• ⚡ NOW Wallet - 1% fee\n\n" .
               "📞 <b>Contact:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get Kuchi Coin sales information
     */
    private function get_kuchi_sales_info($language) {
        if ($language === 'es') {
            return "🪙 <b>Kuchi Coin - Información de Venta</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Paquetes Disponibles:</b>\n" .
                   "• 1 Kuchi Coin - \$21.43 USD (150 Bs)\n" .
                   "• Pack 3 Kuchi Coin - \$60.00 USD (420 Bs) - 7% descuento\n" .
                   "• Pack 5 Kuchi Coin - \$90.00 USD (630 Bs) - 16% descuento\n" .
                   "• Pack 10 Kuchi Coin - \$160.00 USD (1120 Bs) - 25% descuento\n\n" .
                   "🛒 <b>¿Dónde Comprar?</b>\n" .
                   "• 🥞 PancakeSwap: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
                   "• ☀️ Solana DEX (próximamente)\n\n" .
                   "💳 <b>Wallets Soportados:</b>\n" .
                   "• 🦊 MetaMask (BSC) - 0.5% comisión\n" .
                   "• 📱 Exodus Wallet - 1.5% comisión\n" .
                   "• 💎 TON Wallet - 1% comisión\n" .
                   "• ⚡ NOW Wallet - 1% comisión\n\n" .
                   "📋 <b>Para Comprar en PancakeSwap:</b>\n" .
                   "• Conecta MetaMask a BSC\n" .
                   "• Ve a PancakeSwap\n" .
                   "• Busca: 0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
                   "• O usa el enlace directo arriba\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🪙 <b>Kuchi Coin - Sales Information</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "🎯 <b>Available Packages:</b>\n" .
               "• 1 Kuchi Coin - \$21.43 USD (150 Bs)\n" .
               "• Pack 3 Kuchi Coin - \$60.00 USD (420 Bs) - 7% discount\n" .
               "• Pack 5 Kuchi Coin - \$90.00 USD (630 Bs) - 16% discount\n" .
               "• Pack 10 Kuchi Coin - \$160.00 USD (1120 Bs) - 25% discount\n\n" .
               "🛒 <b>Where to Buy:</b>\n" .
               "• 🥞 PancakeSwap: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
               "• ☀️ Solana DEX (coming soon)\n\n" .
               "💳 <b>Supported Wallets:</b>\n" .
               "• 🦊 MetaMask (BSC) - 0.5% fee\n" .
               "• 📱 Exodus Wallet - 1.5% fee\n" .
               "• 💎 TON Wallet - 1% fee\n" .
               "• ⚡ NOW Wallet - 1% fee\n\n" .
               "📋 <b>To Buy on PancakeSwap:</b>\n" .
               "• Connect MetaMask to BSC\n" .
               "• Go to PancakeSwap\n" .
               "• Search: 0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
               "• Or use the direct link above\n\n" .
               "📞 <b>Contact:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get PANAS Token sales information
     */
    private function get_panas_sales_info($language) {
        if ($language === 'es') {
            return "🔥 <b>PANAS Token - Información de Venta</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Paquetes Disponibles:</b>\n" .
                   "• 1M tokens - \$0.01 USD (0.07 Bs)\n" .
                   "• 5M tokens - \$0.045 USD (0.315 Bs) - 10% descuento\n" .
                   "• 10M tokens - \$0.08 USD (0.56 Bs) - 20% descuento\n\n" .
                   "💳 <b>Métodos de Pago:</b>\n" .
                   "• ☀️ Solana (SPL) - Sin comisión\n" .
                   "• 💎 TON Wallet - 1% comisión\n" .
                   "• 📱 Exodus Wallet - 1.5% comisión\n" .
                   "• 👻 Phantom Wallet - 0.5% comisión\n" .
                   "• ⚡ NOW Wallet - 1% comisión\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🔥 <b>PANAS Token - Sales Information</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "🎯 <b>Available Packages:</b>\n" .
               "• 1M tokens - \$0.01 USD (0.07 Bs)\n" .
               "• 5M tokens - \$0.045 USD (0.315 Bs) - 10% discount\n" .
               "• 10M tokens - \$0.08 USD (0.56 Bs) - 20% discount\n\n" .
               "💳 <b>Payment Methods:</b>\n" .
               "• ☀️ Solana (SPL) - No fee\n" .
               "• 💎 TON Wallet - 1% fee\n" .
               "• 📱 Exodus Wallet - 1.5% fee\n" .
               "• 👻 Phantom Wallet - 0.5% fee\n" .
               "• ⚡ NOW Wallet - 1% fee\n\n" .
               "📞 <b>Contact:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get NFT Kuchiuya sales information
     */
    private function get_nft_sales_info($language) {
        if ($language === 'es') {
            return "🎨 <b>NFTs Kuchiuya - Información de Venta</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Paquetes Disponibles:</b>\n" .
                   "• 1 NFT - 150 Bs (21.43 USD)\n" .
                   "• Pack 3 NFTs - 400 Bs (57.14 USD) - 11% descuento\n" .
                   "• Pack 5 NFTs - 600 Bs (85.71 USD) - 20% descuento\n" .
                   "• Pack 10 NFTs - 1100 Bs (157.14 USD) - 27% descuento\n\n" .
                   "💳 <b>Métodos de Pago:</b>\n" .
                   "• ☀️ Solana (SPL) - Sin comisión\n" .
                   "• 💎 TON Wallet - 1% comisión\n" .
                   "• 📱 Exodus Wallet - 1.5% comisión\n" .
                   "• 👻 Phantom Wallet - 0.5% comisión\n" .
                   "• ⚡ NOW Wallet - 1% comisión\n" .
                   "• 🏦 Transferencia bancaria\n" .
                   "• 💵 Efectivo en clínica\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🎨 <b>NFTs Kuchiuya - Sales Information</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "🎯 <b>Available Packages:</b>\n" .
               "• 1 NFT - 150 Bs (21.43 USD)\n" .
               "• Pack 3 NFTs - 400 Bs (57.14 USD) - 11% discount\n" .
               "• Pack 5 NFTs - 600 Bs (85.71 USD) - 20% discount\n" .
               "• Pack 10 NFTs - 1100 Bs (157.14 USD) - 27% discount\n\n" .
               "💳 <b>Payment Methods:</b>\n" .
               "• ☀️ Solana (SPL) - No fee\n" .
               "• 💎 TON Wallet - 1% fee\n" .
               "• 📱 Exodus Wallet - 1.5% fee\n" .
               "• 👻 Phantom Wallet - 0.5% fee\n" .
               "• ⚡ NOW Wallet - 1% fee\n" .
               "• 🏦 Bank transfer\n" .
               "• 💵 Cash at clinic\n\n" .
               "📞 <b>Contact:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get ecosystem sales information
     */
    private function get_ecosystem_sales_info($language) {
        if ($language === 'es') {
            return "🏥 <b>Ecosistema Panacea - Información de Venta</b>\n\n" .
                   "💎 <b>Tokens Disponibles:</b>\n" .
                   "• VASER Token - \$0.000001 USD (Solana SPL)\n" .
                   "• Kuchi Coin - \$21.43 USD (150 Bs) - Token Premium\n" .
                   "• PANAS Token - \$0.00001 USD (Solana SPL)\n" .
                   "• NFT Kuchiuya - 150 Bs (Solana NFT)\n\n" .
                   "🛒 <b>Dónde Comprar:</b>\n" .
                   "• VASER: Jupiter, DexLab, Raydium (Solana)\n" .
                   "• Kuchi: PancakeSwap (BSC) - 0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
                   "• PANAS: Jupiter, DexLab, Raydium (Solana)\n" .
                   "• NFTs: Solana NFT marketplaces\n\n" .
                   "🎯 <b>Comandos de Compra:</b>\n" .
                   "/comprar_vaser - Comprar VASER Token\n" .
                   "/comprar_kuchi - Comprar Kuchi Coin\n" .
                   "/comprar_panas - Comprar PANAS Token\n" .
                   "/comprar_nft - Comprar NFTs Kuchiuya\n\n" .
                   "🏥 <b>Clínica Vaser:</b> Calle Colo 526, Sucre, Bolivia\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🏥 <b>Panacea Ecosystem - Sales Information</b>\n\n" .
               "💎 <b>Available Tokens:</b>\n" .
               "• VASER Token - \$0.000001 USD (Solana SPL)\n" .
               "• Kuchi Coin - \$21.43 USD (150 Bs) - Premium Token\n" .
               "• PANAS Token - \$0.00001 USD (Solana SPL)\n" .
               "• NFT Kuchiuya - 150 Bs (Solana NFT)\n\n" .
               "🛒 <b>Where to Buy:</b>\n" .
               "• VASER: Jupiter, DexLab, Raydium (Solana)\n" .
               "• Kuchi: PancakeSwap (BSC) - 0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
               "• PANAS: Jupiter, DexLab, Raydium (Solana)\n" .
               "• NFTs: Solana NFT marketplaces\n\n" .
               "🎯 <b>Purchase Commands:</b>\n" .
               "/buy_vaser - Buy VASER Token\n" .
               "/buy_kuchi - Buy Kuchi Coin\n" .
               "/buy_panas - Buy PANAS Token\n" .
               "/buy_nft - Buy NFTs Kuchiuya\n\n" .
               "🏥 <b>Clínica Vaser:</b> Calle Colo 526, Sucre, Bolivia\n" .
               "📞 <b>Contact:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get VASER token prices
     */
    private function get_vaser_prices($language) {
        if ($language === 'es') {
            return "💰 <b>Precios VASER Token</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "📊 <b>Precios Actuales:</b>\n" .
                   "• 1M tokens - \$1.00 USD (7 Bs)\n" .
                   "• 5M tokens - \$4.50 USD (31.50 Bs) - 10% descuento\n" .
                   "• 10M tokens - \$8.00 USD (56 Bs) - 20% descuento\n" .
                   "• 25M tokens - \$18.00 USD (126 Bs) - 28% descuento\n" .
                   "• 50M tokens - \$32.00 USD (224 Bs) - 36% descuento\n" .
                   "• 100M tokens - \$56.00 USD (392 Bs) - 44% descuento\n" .
                   "• 250M tokens - \$120.00 USD (840 Bs) - 52% descuento\n" .
                   "• 1B tokens - \$400.00 USD (2800 Bs) - 60% descuento\n\n" .
                   "💡 <b>Tip:</b> Compra más tokens para mayor descuento\n" .
                   "📞 <b>Compra:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "💰 <b>VASER Token Prices</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
               "📊 <b>Current Prices:</b>\n" .
               "• 1M tokens - \$1.00 USD (7 Bs)\n" .
               "• 5M tokens - \$4.50 USD (31.50 Bs) - 10% discount\n" .
               "• 10M tokens - \$8.00 USD (56 Bs) - 20% discount\n" .
               "• 25M tokens - \$18.00 USD (126 Bs) - 28% discount\n" .
               "• 50M tokens - \$32.00 USD (224 Bs) - 36% discount\n" .
               "• 100M tokens - \$56.00 USD (392 Bs) - 44% discount\n" .
               "• 250M tokens - \$120.00 USD (840 Bs) - 52% discount\n" .
               "• 1B tokens - \$400.00 USD (2800 Bs) - 60% discount\n\n" .
               "💡 <b>Tip:</b> Buy more tokens for bigger discount\n" .
               "📞 <b>Buy:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get Kuchi Coin prices
     */
    private function get_kuchi_prices($language) {
        if ($language === 'es') {
            return "🪙 <b>Precios Kuchi Coin</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "📊 <b>Precios Actuales:</b>\n" .
                   "• 1 Kuchi Coin - \$21.43 USD (150 Bs)\n" .
                   "• Pack 3 Kuchi Coin - \$60.00 USD (420 Bs) - 7% descuento\n" .
                   "• Pack 5 Kuchi Coin - \$90.00 USD (630 Bs) - 16% descuento\n" .
                   "• Pack 10 Kuchi Coin - \$160.00 USD (1120 Bs) - 25% descuento\n\n" .
                   "🛒 <b>Comprar en PancakeSwap:</b>\n" .
                   "• 🥞 Enlace directo: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
                   "• 📋 Contrato: 0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
                   "• 💰 Comisión: 0.25%\n\n" .
                   "💡 <b>Tip:</b> Compra packs para mayor descuento\n" .
                   "📞 <b>Compra:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🪙 <b>Kuchi Coin Prices</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
               "📊 <b>Current Prices:</b>\n" .
               "• 1 Kuchi Coin - \$21.43 USD (150 Bs)\n" .
               "• Pack 3 Kuchi Coin - \$60.00 USD (420 Bs) - 7% discount\n" .
               "• Pack 5 Kuchi Coin - \$90.00 USD (630 Bs) - 16% discount\n" .
               "• Pack 10 Kuchi Coin - \$160.00 USD (1120 Bs) - 25% discount\n\n" .
               "🛒 <b>Buy on PancakeSwap:</b>\n" .
               "• 🥞 Direct link: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
               "• 📋 Contract: 0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n" .
               "• 💰 Fee: 0.25%\n\n" .
               "💡 <b>Tip:</b> Buy packs for bigger discount\n" .
               "📞 <b>Buy:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get PANAS Token prices
     */
    private function get_panas_prices($language) {
        if ($language === 'es') {
            return "🔥 <b>Precios PANAS Token</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "📊 <b>Precios Actuales:</b>\n" .
                   "• 1M tokens - \$0.01 USD (0.07 Bs)\n" .
                   "• 5M tokens - \$0.045 USD (0.315 Bs) - 10% descuento\n" .
                   "• 10M tokens - \$0.08 USD (0.56 Bs) - 20% descuento\n\n" .
                   "💡 <b>Tip:</b> Compra más tokens para mayor descuento\n" .
                   "📞 <b>Compra:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🔥 <b>PANAS Token Prices</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
               "📊 <b>Current Prices:</b>\n" .
               "• 1M tokens - \$0.01 USD (0.07 Bs)\n" .
               "• 5M tokens - \$0.045 USD (0.315 Bs) - 10% discount\n" .
               "• 10M tokens - \$0.08 USD (0.56 Bs) - 20% discount\n\n" .
               "💡 <b>Tip:</b> Buy more tokens for bigger discount\n" .
               "📞 <b>Buy:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get NFT Kuchiuya prices
     */
    private function get_nft_prices($language) {
        if ($language === 'es') {
            return "🎨 <b>Precios NFTs Kuchiuya</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "📊 <b>Precios Actuales:</b>\n" .
                   "• 1 NFT - 150 Bs (21.43 USD)\n" .
                   "• Pack 3 NFTs - 400 Bs (57.14 USD) - 11% descuento\n" .
                   "• Pack 5 NFTs - 600 Bs (85.71 USD) - 20% descuento\n" .
                   "• Pack 10 NFTs - 1100 Bs (157.14 USD) - 27% descuento\n\n" .
                   "💡 <b>Tip:</b> Compra packs para mayor descuento\n" .
                   "📞 <b>Compra:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🎨 <b>NFTs Kuchiuya Prices</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
               "📊 <b>Current Prices:</b>\n" .
               "• 1 NFT - 150 Bs (21.43 USD)\n" .
               "• Pack 3 NFTs - 400 Bs (57.14 USD) - 11% discount\n" .
               "• Pack 5 NFTs - 600 Bs (85.71 USD) - 20% discount\n" .
               "• Pack 10 NFTs - 1100 Bs (157.14 USD) - 27% discount\n\n" .
               "💡 <b>Tip:</b> Buy packs for bigger discount\n" .
               "📞 <b>Buy:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get ecosystem prices
     */
    private function get_ecosystem_prices($language) {
        if ($language === 'es') {
            return "🏥 <b>Ecosistema Panacea - Precios</b>\n\n" .
                   "💎 <b>Precios de Tokens:</b>\n" .
                   "• VASER Token - \$0.000001 USD (Solana SPL)\n" .
                   "• Kuchi Coin - \$21.43 USD (150 Bs) - Token Premium\n" .
                   "• PANAS Token - \$0.00001 USD (Solana SPL)\n" .
                   "• NFT Kuchiuya - 150 Bs (Solana NFT)\n\n" .
                   "🎯 <b>Comandos de Precios:</b>\n" .
                   "/precios_vaser - Precios VASER Token\n" .
                   "/precios_kuchi - Precios Kuchi Coin\n" .
                   "/precios_panas - Precios PANAS Token\n" .
                   "/precios_nft - Precios NFTs Kuchiuya\n\n" .
                   "🏥 <b>Clínica Vaser:</b> Calle Colo 526, Sucre, Bolivia\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🏥 <b>Panacea Ecosystem - Prices</b>\n\n" .
               "💎 <b>Token Prices:</b>\n" .
               "• VASER Token - \$0.000001 USD (Solana SPL)\n" .
               "• Kuchi Coin - \$21.43 USD (150 Bs) - Premium Token\n" .
               "• PANAS Token - \$0.00001 USD (Solana SPL)\n" .
               "• NFT Kuchiuya - 150 Bs (Solana NFT)\n\n" .
               "🎯 <b>Price Commands:</b>\n" .
               "/prices_vaser - VASER Token Prices\n" .
               "/prices_kuchi - Kuchi Coin Prices\n" .
               "/prices_panas - PANAS Token Prices\n" .
               "/prices_nft - NFTs Kuchiuya Prices\n\n" .
               "🏥 <b>Clínica Vaser:</b> Calle Colo 526, Sucre, Bolivia\n" .
               "📞 <b>Contact:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get sweepstakes registration help
     */
    private function get_sweepstakes_registration_help($language) {
        if ($language === 'es') {
            return "📝 <b>Registrar para el Sorteo Mundial</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "✅ <b>Requisitos para Participar:</b>\n" .
                   "• Hold 1000+ VASER tokens\n" .
                   "• Hold 10000+ Kuchi Coin\n" .
                   "• Hold 1000+ PANAS tokens\n" .
                   "• Comprar NFT Kuchiuya (150 Bs)\n" .
                   "• Consulta médica en Clínica Vaser (100+ Bs)\n" .
                   "• Cirugía en Clínica Vaser (cualquier monto)\n\n" .
                   "📋 <b>Para Registrar:</b>\n" .
                   "• Cumple al menos UN requisito\n" .
                   "• Usa: /registrar_sorteo [método] [cantidad]\n" .
                   "• Ejemplo: /registrar_sorteo vaser 1000\n" .
                   "• Ejemplo: /registrar_sorteo nft 1\n" .
                   "• Ejemplo: /registrar_sorteo consulta 150\n\n" .
                   "🎫 <b>Tu Boleto Incluye:</b>\n" .
                   "• Vuelo ida y vuelta\n" .
                   "• Alojamiento\n" .
                   "• Entradas al partido\n" .
                   "• Transporte\n\n" .
                   "📞 <b>Soporte:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "📝 <b>Register for World Cup Sweepstakes</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "✅ <b>Requirements to Participate:</b>\n" .
               "• Hold 1000+ VASER tokens\n" .
               "• Hold 10000+ Kuchi Coin\n" .
               "• Hold 1000+ PANAS tokens\n" .
               "• Buy NFT Kuchiuya (150 Bs)\n" .
               "• Medical consultation at Clínica Vaser (100+ Bs)\n" .
               "• Surgery at Clínica Vaser (any amount)\n\n" .
               "📋 <b>To Register:</b>\n" .
               "• Meet at least ONE requirement\n" .
               "• Use: /register_sweepstakes [method] [amount]\n" .
               "• Example: /register_sweepstakes vaser 1000\n" .
               "• Example: /register_sweepstakes nft 1\n" .
               "• Example: /register_sweepstakes consultation 150\n\n" .
               "🎫 <b>Your Ticket Includes:</b>\n" .
               "• Round-trip flight\n" .
               "• Accommodation\n" .
               "• Match tickets\n" .
               "• Transportation\n\n" .
               "📞 <b>Support:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get my ticket information
     */
    private function get_my_ticket_info($language) {
        if ($language === 'es') {
            return "🎫 <b>Mi Boleto del Sorteo Mundial</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Estado del Boleto:</b>\n" .
                   "• Número de boleto: #WC2026-001\n" .
                   "• Fecha de registro: 19/12/2024\n" .
                   "• Método de calificación: VASER Token (1000+)\n" .
                   "• Estado: ✅ Activo\n" .
                   "• Fecha de sorteo: Marzo 2025\n\n" .
                   "🏆 <b>Premio:</b> Viaje al Mundial 2026 (si Bolivia clasifica)\n" .
                   "💰 <b>Valor:</b> \$5,000 USD (35,000 Bs)\n\n" .
                   "🎫 <b>Tu Boleto Incluye:</b>\n" .
                   "• Vuelo ida y vuelta\n" .
                   "• Alojamiento\n" .
                   "• Entradas al partido\n" .
                   "• Transporte\n\n" .
                   "📞 <b>Soporte:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🎫 <b>My World Cup Sweepstakes Ticket</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "🎯 <b>Ticket Status:</b>\n" .
               "• Ticket number: #WC2026-001\n" .
               "• Registration date: 12/19/2024\n" .
               "• Qualification method: VASER Token (1000+)\n" .
               "• Status: ✅ Active\n" .
               "• Draw date: March 2025\n\n" .
               "🏆 <b>Prize:</b> Trip to World Cup 2026 (if Bolivia qualifies)\n" .
               "💰 <b>Value:</b> \$5,000 USD (35,000 Bs)\n\n" .
               "🎫 <b>Your Ticket Includes:</b>\n" .
               "• Round-trip flight\n" .
               "• Accommodation\n" .
               "• Match tickets\n" .
               "• Transportation\n\n" .
               "📞 <b>Support:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get World Cup Sweepstakes information
     */
    private function get_worldcup_sweepstakes_info($language) {
        if ($language === 'es') {
            return "🏆 <b>Sorteo Mundial Bolivia 2026</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎯 <b>Premio:</b> Viaje al Mundial 2026 (si Bolivia clasifica)\n" .
                   "💰 <b>Valor:</b> \$5,000 USD (35,000 Bs)\n" .
                   "📅 <b>Anuncio:</b> Diciembre 2024\n" .
                   "🎲 <b>Sorteo:</b> Marzo 2025\n\n" .
                   "✅ <b>Requisitos para Participar:</b>\n" .
                   "• Hold 1000+ VASER tokens\n" .
                   "• Hold 10000+ Kuchi Coin\n" .
                   "• Hold 1000+ PANAS tokens\n" .
                   "• Comprar NFT Kuchiuya (150 Bs)\n" .
                   "• Consulta médica en Clínica Vaser (100+ Bs)\n" .
                   "• Cirugía en Clínica Vaser (cualquier monto)\n\n" .
                   "🎫 <b>Tu Boleto Incluye:</b>\n" .
                   "• Vuelo ida y vuelta\n" .
                   "• Alojamiento\n" .
                   "• Entradas al partido\n" .
                   "• Transporte\n\n" .
                   "📝 <b>Registro:</b> /registrar_sorteo\n" .
                   "🎫 <b>Mi Boleto:</b> /mi_boleto\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🏆 <b>World Cup Bolivia 2026 Sweepstakes</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "🎯 <b>Prize:</b> Trip to World Cup 2026 (if Bolivia qualifies)\n" .
               "💰 <b>Value:</b> \$5,000 USD (35,000 Bs)\n" .
               "📅 <b>Announcement:</b> December 2024\n" .
               "🎲 <b>Draw:</b> March 2025\n\n" .
               "✅ <b>Requirements to Participate:</b>\n" .
               "• Hold 1000+ VASER tokens\n" .
               "• Hold 10000+ Kuchi Coin\n" .
               "• Hold 1000+ PANAS tokens\n" .
               "• Buy NFT Kuchiuya (150 Bs)\n" .
               "• Medical consultation at Clínica Vaser (100+ Bs)\n" .
               "• Surgery at Clínica Vaser (any amount)\n\n" .
               "🎫 <b>Your Ticket Includes:</b>\n" .
               "• Round-trip flight\n" .
               "• Accommodation\n" .
               "• Match tickets\n" .
               "• Transportation\n\n" .
               "📝 <b>Register:</b> /register_sweepstakes\n" .
               "🎫 <b>My Ticket:</b> /my_ticket\n" .
               "📞 <b>Contact:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Get Dr. Ignacio information
     */
    private function get_dr_ignacio_info($language) {
        if ($language === 'es') {
            return "👨‍⚕️ <b>Dr. Ignacio Tapia Vargas</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "🎯 <b>Especialidad:</b> Cirugía Plástica\n\n" .
                   "💼 <b>Información Profesional:</b>\n" .
                   "• Especialista en Cirugía Plástica\n" .
                   "• Fundador de Clínica Vaser\n" .
                   "• Integrado con Panacea Icono S.A.\n" .
                   "• Servicios de alojamiento en bomgo.club\n\n" .
                   "🔗 <b>Wallet de Recepción:</b>\n" .
                   "FrsW6JC2Em2iEjNyKtEmFpw5jRdjcuZ1Gbx4kAK4xX1S\n\n" .
                   "📱 <b>Redes Sociales:</b>\n" .
                   "• Instagram: @dr_ignacio_tapia\n" .
                   "• TikTok: @dr_ignacio_tapia\n" .
                   "• YouTube: @dr_ignacio_tapia\n" .
                   "• Facebook: @drtapiavargas, @vaserlipobolivia\n\n" .
                   "🌐 <b>Plataformas:</b>\n" .
                   "• Web: https://drtapiavargas.com\n" .
                   "• Tokens: https://token.drtapiavargas.com\n" .
                   "• Alojamiento: https://bomgo.club\n\n" .
                   "📞 <b>Contacto:</b>\n" .
                   "• WhatsApp: +591 69674560\n" .
                   "• Teléfono: +591 77122210\n" .
                   "• Email: repositorios.panacea@gmail.com";
        }
        return "👨‍⚕️ <b>Dr. Ignacio Tapia Vargas</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "🎯 <b>Specialty:</b> Plastic Surgery\n\n" .
               "💼 <b>Professional Information:</b>\n" .
               "• Plastic Surgery Specialist\n" .
               "• Founder of Clínica Vaser\n" .
               "• Integrated with Panacea Icono S.A.\n" .
               "• Accommodation services at bomgo.club\n\n" .
               "🔗 <b>Receiving Wallet:</b>\n" .
               "FrsW6JC2Em2iEjNyKtEmFpw5jRdjcuZ1Gbx4kAK4xX1S\n\n" .
               "📱 <b>Social Media:</b>\n" .
               "• Instagram: @dr_ignacio_tapia\n" .
               "• TikTok: @dr_ignacio_tapia\n" .
               "• YouTube: @dr_ignacio_tapia\n" .
               "• Facebook: @drtapiavargas, @vaserlipobolivia\n\n" .
               "🌐 <b>Platforms:</b>\n" .
               "• Web: https://drtapiavargas.com\n" .
               "• Tokens: https://token.drtapiavargas.com\n" .
               "• Accommodation: https://bomgo.club\n\n" .
               "📞 <b>Contact:</b>\n" .
               "• WhatsApp: +591 69674560\n" .
               "• Phone: +591 77122210\n" .
               "• Email: repositorios.panacea@gmail.com";
    }

    /**
     * Get GS Wallet information
     */
    private function get_gs_wallet_info($language) {
        if ($language === 'es') {
            return "🔗 <b>GS Wallet - Ecosistema Panacea</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "💼 <b>Información de la Wallet:</b>\n" .
                   "• Nombre: GS Wallet\n" .
                   "• Red: Solana (SPL)\n" .
                   "• Dirección: A1keUDicm5qfjipjjwhabK5eQtvBKkcdWGvDXMqvbZ3w\n" .
                   "• Rol: Wallet principal del ecosistema\n" .
                   "• Comisión: 0% (Sin comisión)\n\n" .
                   "💎 <b>Tokens Soportados:</b>\n" .
                   "• VASER Token (Solana SPL)\n" .
                   "• Kuchi Coin (Solana SPL)\n" .
                   "• PANAS Token (Solana SPL)\n" .
                   "• NFTs Kuchiuya (Solana NFT)\n\n" .
                   "🎯 <b>Usos Principales:</b>\n" .
                   "• Recepción de pagos del ecosistema\n" .
                   "• Distribución de recompensas\n" .
                   "• Gestión de liquidez\n" .
                   "• Operaciones DeFi\n\n" .
                   "🔍 <b>Verificar en Solana Explorer:</b>\n" .
                   "https://explorer.solana.com/address/A1keUDicm5qfjipjjwhabK5eQtvBKkcdWGvDXMqvbZ3w\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
        }
        return "🔗 <b>GS Wallet - Panacea Ecosystem</b>\n\n" .
               "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
               "👨‍⚕️ <b>Dr. Tapia Vargas - Plastic Surgery Specialist</b>\n\n" .
               "💼 <b>Wallet Information:</b>\n" .
               "• Name: GS Wallet\n" .
               "• Network: Solana (SPL)\n" .
               "• Address: A1keUDicm5qfjipjjwhabK5eQtvBKkcdWGvDXMqvbZ3w\n" .
               "• Role: Primary ecosystem wallet\n" .
               "• Fee: 0% (No fee)\n\n" .
               "💎 <b>Supported Tokens:</b>\n" .
               "• VASER Token (Solana SPL)\n" .
               "• Kuchi Coin (Solana SPL)\n" .
               "• PANAS Token (Solana SPL)\n" .
               "• NFTs Kuchiuya (Solana NFT)\n\n" .
               "🎯 <b>Main Uses:</b>\n" .
               "• Ecosystem payment reception\n" .
               "• Reward distribution\n" .
               "• Liquidity management\n" .
               "• DeFi operations\n\n" .
               "🔍 <b>Verify on Solana Explorer:</b>\n" .
               "https://explorer.solana.com/address/A1keUDicm5qfjipjjwhabK5eQtvBKkcdWGvDXMqvbZ3w\n\n" .
               "📞 <b>Contact:</b> +591 69674560\n" .
               "🌐 <b>Platform:</b> https://token.drtapiavargas.com";
    }

    /**
     * Detect language from text
     *
     * @param string $text Text to analyze
     * @return string Language code
     */
    private function detect_language($text) {
        $spanish_words = array('hola', 'gracias', 'por favor', 'sí', 'no', 'clínica', 'consulta', 'cirugía');
        $english_words = array('hello', 'thank you', 'please', 'yes', 'no', 'clinic', 'consultation', 'surgery');

        $text_lower = strtolower($text);

        foreach ($spanish_words as $word) {
            if (strpos($text_lower, $word) !== false) {
                return 'es';
            }
        }

        foreach ($english_words as $word) {
            if (strpos($text_lower, $word) !== false) {
                return 'en';
            }
        }

        return 'en'; // Default to English
    }
}
