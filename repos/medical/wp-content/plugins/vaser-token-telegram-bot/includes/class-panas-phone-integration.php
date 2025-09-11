<?php
/**
 * Panas Phone Integration Class
 *
 * Handles phone number integration for growth automation
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class PanasPhoneIntegration {

    /**
     * Phone numbers for outreach
     *
     * @var array
     */
    private $phone_numbers = array(
        'primary' => '00.591.69674560',
        'secondary' => '00.591.77122210',
        'tertiary' => '00.591.76123237'
    );

    /**
     * Country information
     *
     * @var array
     */
    private $country_info = array(
        'code' => '+591',
        'name' => 'Bolivia',
        'region' => 'South America'
    );

    /**
     * WhatsApp integration settings
     *
     * @var array
     */
    private $whatsapp_settings = array(
        'enabled' => true,
        'business_api' => true,
        'template_messages' => true,
        'automated_responses' => true
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
    }

    /**
     * Initialize phone integration
     */
    public function init() {
        // Initialize any required components
    }

    /**
     * Get phone numbers for outreach
     *
     * @return array Phone numbers
     */
    public function get_phone_numbers() {
        return $this->phone_numbers;
    }

    /**
     * Get primary phone number
     *
     * @return string Primary phone number
     */
    public function get_primary_phone() {
        return $this->phone_numbers['primary'];
    }

    /**
     * Get secondary phone number
     *
     * @return string Secondary phone number
     */
    public function get_secondary_phone() {
        return $this->phone_numbers['secondary'];
    }

    /**
     * Get tertiary phone number
     *
     * @return string Tertiary phone number
     */
    public function get_tertiary_phone() {
        return $this->phone_numbers['tertiary'];
    }

    /**
     * Get formatted phone numbers for display
     *
     * @return array Formatted phone numbers
     */
    public function get_formatted_phones() {
        return array(
            'primary' => $this->format_phone($this->phone_numbers['primary']),
            'secondary' => $this->format_phone($this->phone_numbers['secondary']),
            'tertiary' => $this->format_phone($this->phone_numbers['tertiary'])
        );
    }

    /**
     * Format phone number for display
     *
     * @param string $phone Phone number
     * @return string Formatted phone number
     */
    private function format_phone($phone) {
        // Remove dots and format
        $formatted = str_replace('.', ' ', $phone);
        return $formatted;
    }

    /**
     * Get WhatsApp links for phone numbers
     *
     * @return array WhatsApp links
     */
    public function get_whatsapp_links() {
        $links = array();

        foreach ($this->phone_numbers as $type => $phone) {
            $clean_phone = str_replace(array('.', ' '), '', $phone);
            $whatsapp_phone = '+' . $clean_phone;
            $links[$type] = "https://wa.me/{$whatsapp_phone}";
        }

        return $links;
    }

    /**
     * Generate WhatsApp message templates
     *
     * @return array Message templates
     */
    public function get_whatsapp_templates() {
        return array(
            'greeting' => "¡Hola! 👋\n\nSoy parte del equipo de PANAS Token, el token médico NFT más innovador de Bolivia.\n\n🏥 Integrado con Clínica Vaser\n🤖 Simulaciones médico-quirúrgicas con IA\n💰 Airdrop oficial en Binance a los 10,000 holders\n\n¿Te interesa conocer más?",

            'airdrop_info' => "🎁 ¡Airdrop Oficial PANAS Token! 🎁\n\n💰 Recompensas:\n• 100 PANAS para primeros 1,000\n• 500 PANAS para primeros 5,000\n• 1,000 PANAS para primeros 10,000\n\n🏥 Servicios médicos tokenizados\n🤖 Simulaciones quirúrgicas\n🎓 Educación médica especializada\n\n🌐 Plataforma: https://token.drtapiavargas.com",

            'referral_program' => "🚀 ¡Programa de Referidos PANAS! 🚀\n\n💰 Gana tokens invitando amigos:\n• 50 PANAS por cada referido\n• 25 PANAS por referido de segundo nivel\n• 10 PANAS por referido de tercer nivel\n\n🏆 Recompensas especiales:\n• 10 referidos = 500 PANAS + 100 bonus\n• 25 referidos = 1,250 PANAS + 500 bonus\n• 50 referidos = 2,500 PANAS + 1,000 bonus\n\n📞 Contacto: +591 69674560",

            'clinic_services' => "🏥 Clínica Vaser - Servicios Especializados\n\n📍 Ubicación: Calle Colo 526, Sucre, Bolivia\n👨‍⚕️ Dr. Tapia Vargas - Especialista en Cirugía Plástica\n\n🛏️ Servicios:\n• Cirugía plástica\n• Consultas médicas\n• Alojamiento para pacientes\n• Catering médico especializado\n\n🏨 Alojamiento: https://bomgo.club\n🌐 Clínica: https://drtapiavargas.com",

            'technical_support' => "🔧 Soporte Técnico PANAS Token\n\n¿Necesitas ayuda con:\n• Registro en la plataforma\n• Uso de tokens\n• Simulaciones médicas\n• Referidos y recompensas\n\n📞 Líneas de soporte:\n• +591 69674560 (Principal)\n• +591 77122210 (Secundaria)\n• +591 76123237 (Técnica)\n\n🌐 Plataforma: https://token.drtapiavargas.com"
        );
    }

    /**
     * Generate phone outreach messages
     *
     * @param string $type Message type
     * @return string Generated message
     */
    public function generate_outreach_message($type = 'general') {
        $templates = $this->get_whatsapp_templates();

        switch ($type) {
            case 'airdrop':
                return $templates['airdrop_info'];
            case 'referral':
                return $templates['referral_program'];
            case 'clinic':
                return $templates['clinic_services'];
            case 'support':
                return $templates['technical_support'];
            default:
                return $templates['greeting'];
        }
    }

    /**
     * Get country information
     *
     * @return array Country information
     */
    public function get_country_info() {
        return $this->country_info;
    }

    /**
     * Get WhatsApp settings
     *
     * @return array WhatsApp settings
     */
    public function get_whatsapp_settings() {
        return $this->whatsapp_settings;
    }

    /**
     * Generate contact information for display
     *
     * @return string Contact information
     */
    public function generate_contact_display() {
        $phones = $this->get_formatted_phones();
        $whatsapp_links = $this->get_whatsapp_links();

        return "📞 <b>Contacto PANAS Token</b>\n\n" .
               "🇧🇴 <b>Bolivia (+591)</b>\n\n" .
               "📱 <b>Líneas de Contacto:</b>\n" .
               "• Principal: {$phones['primary']}\n" .
               "• Secundaria: {$phones['secondary']}\n" .
               "• Técnica: {$phones['tertiary']}\n\n" .
               "💬 <b>WhatsApp:</b>\n" .
               "• <a href='{$whatsapp_links['primary']}'>Chat Principal</a>\n" .
               "• <a href='{$whatsapp_links['secondary']}'>Chat Secundario</a>\n" .
               "• <a href='{$whatsapp_links['tertiary']}'>Chat Técnico</a>\n\n" .
               "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
               "🏥 <b>Clínica:</b> https://drtapiavargas.com";
    }

    /**
     * Generate phone outreach campaign
     *
     * @return string Campaign message
     */
    public function generate_phone_campaign() {
        $phones = $this->get_formatted_phones();
        $whatsapp_links = $this->get_whatsapp_links();

        return "📞 <b>Campaña de Contacto PANAS Token</b>\n\n" .
               "🎯 <b>Objetivo:</b> Crecer a 10,000 holders para airdrop en Binance\n\n" .
               "📱 <b>Líneas de Contacto:</b>\n" .
               "• Principal: {$phones['primary']}\n" .
               "• Secundaria: {$phones['secondary']}\n" .
               "• Técnica: {$phones['tertiary']}\n\n" .
               "💬 <b>WhatsApp Directo:</b>\n" .
               "• <a href='{$whatsapp_links['primary']}'>Chat Principal</a>\n" .
               "• <a href='{$whatsapp_links['secondary']}'>Chat Secundario</a>\n" .
               "• <a href='{$whatsapp_links['tertiary']}'>Chat Técnico</a>\n\n" .
               "🎁 <b>Recompensas por Contacto:</b>\n" .
               "• Consulta inicial: 50 PANAS tokens\n" .
               "• Registro completo: 100 PANAS tokens\n" .
               "• Referido exitoso: 200 PANAS tokens\n\n" .
               "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
    }

    /**
     * Generate automated phone responses
     *
     * @param string $query_type Query type
     * @return string Automated response
     */
    public function generate_automated_response($query_type) {
        $responses = array(
            'airdrop' => "🎁 <b>Información de Airdrop</b>\n\n" .
                        "Meta: 10,000 holders para Binance\n" .
                        "Actual: " . $this->get_current_member_count() . " miembros\n\n" .
                        "Recompensas:\n" .
                        "• 100 PANAS para primeros 1,000\n" .
                        "• 500 PANAS para primeros 5,000\n" .
                        "• 1,000 PANAS para primeros 10,000\n\n" .
                        "📞 Contacto: +591 69674560",

            'referral' => "🚀 <b>Programa de Referidos</b>\n\n" .
                         "Gana tokens invitando amigos:\n" .
                         "• 50 PANAS por cada referido\n" .
                         "• 25 PANAS por referido de segundo nivel\n" .
                         "• 10 PANAS por referido de tercer nivel\n\n" .
                         "Recompensas especiales:\n" .
                         "• 10 referidos = 500 PANAS + 100 bonus\n" .
                         "• 25 referidos = 1,250 PANAS + 500 bonus\n" .
                         "• 50 referidos = 2,500 PANAS + 1,000 bonus\n\n" .
                         "📞 Registro: +591 77122210",

            'clinic' => "🏥 <b>Clínica Vaser</b>\n\n" .
                       "Ubicación: Calle Colo 526, Sucre, Bolivia\n" .
                       "Especialista: Dr. Tapia Vargas\n\n" .
                       "Servicios:\n" .
                       "• Cirugía plástica\n" .
                       "• Consultas médicas\n" .
                       "• Alojamiento para pacientes\n" .
                       "• Catering médico\n\n" .
                       "🌐 Web: https://drtapiavargas.com\n" .
                       "🏨 Alojamiento: https://bomgo.club",

            'technical' => "🔧 <b>Soporte Técnico</b>\n\n" .
                          "¿Necesitas ayuda con:\n" .
                          "• Registro en la plataforma\n" .
                          "• Uso de tokens\n" .
                          "• Simulaciones médicas\n" .
                          "• Referidos y recompensas\n\n" .
                          "Líneas de soporte:\n" .
                          "• +591 69674560 (Principal)\n" .
                          "• +591 77122210 (Secundaria)\n" .
                          "• +591 76123237 (Técnica)\n\n" .
                          "🌐 Plataforma: https://token.drtapiavargas.com"
        );

        return $responses[$query_type] ?? $responses['technical'];
    }

    /**
     * Get current member count
     *
     * @return int Member count
     */
    private function get_current_member_count() {
        $panas_channel = new PanasTokenChannel();
        return $panas_channel->get_current_member_count();
    }

    /**
     * Generate phone integration summary
     *
     * @return string Summary
     */
    public function generate_integration_summary() {
        $phones = $this->get_formatted_phones();
        $whatsapp_links = $this->get_whatsapp_links();

        return "📞 <b>Integración Telefónica PANAS Token</b>\n\n" .
               "🇧🇴 <b>País:</b> Bolivia (+591)\n" .
               "🏥 <b>Clínica:</b> Clínica Vaser, Sucre\n" .
               "🤖 <b>IA:</b> Simulaciones médico-quirúrgicas\n" .
               "💰 <b>Token:</b> PANAS (Algorand ASA)\n\n" .
               "📱 <b>Líneas de Contacto:</b>\n" .
               "• Principal: {$phones['primary']}\n" .
               "• Secundaria: {$phones['secondary']}\n" .
               "• Técnica: {$phones['tertiary']}\n\n" .
               "💬 <b>WhatsApp:</b>\n" .
               "• <a href='{$whatsapp_links['primary']}'>Chat Principal</a>\n" .
               "• <a href='{$whatsapp_links['secondary']}'>Chat Secundario</a>\n" .
               "• <a href='{$whatsapp_links['tertiary']}'>Chat Técnico</a>\n\n" .
               "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
               "🏥 <b>Clínica:</b> https://drtapiavargas.com\n" .
               "🏨 <b>Alojamiento:</b> https://bomgo.club";
    }
}
