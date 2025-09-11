<?php
/**
 * Social Media Integration Class
 *
 * Handles integration with all social media platforms
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class SocialMediaIntegration {

    /**
     * Social media platforms
     *
     * @var array
     */
    private $social_platforms = array(
        'facebook' => array(
            'kuchiuya' => 'https://www.facebook.com/kuchiuya/',
            'drtapiavargas' => 'https://www.facebook.com/drtapiavargas/',
            'vaserlipobolivia' => 'https://www.facebook.com/vaserlipobolivia/'
        ),
        'instagram' => array(
            'dr_ignacio_tapia' => 'https://www.instagram.com/dr_ignacio_tapia/'
        ),
        'tiktok' => array(
            'dr_ignacio_tapia' => 'https://www.tiktok.com/@dr_ignacio_tapia'
        ),
        'youtube' => array(
            'dr_ignacio_tapia' => 'https://www.youtube.com/@dr_ignacio_tapia'
        ),
        'telegram' => array(
            'vaser_channel' => '-1002155388339',
            'panas_token' => '@PANAS_TOKEN'
        )
    );

    /**
     * Growth strategies
     *
     * @var array
     */
    private $growth_strategies = array(
        'cross_promotion' => true,
        'content_syndication' => true,
        'social_media_campaigns' => true,
        'influencer_collaboration' => true,
        'community_engagement' => true,
        'viral_marketing' => true
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
        add_action('vaser_social_media_automation', array($this, 'run_social_automation'));
        add_action('vaser_cross_promotion', array($this, 'run_cross_promotion'));
    }

    /**
     * Initialize social media integration
     */
    public function init() {
        // Schedule social media automation
        if (!wp_next_scheduled('vaser_social_media_automation')) {
            wp_schedule_event(time(), 'hourly', 'vaser_social_media_automation');
        }

        if (!wp_next_scheduled('vaser_cross_promotion')) {
            wp_schedule_event(time(), 'daily', 'vaser_cross_promotion');
        }
    }

    /**
     * Run social media automation
     */
    public function run_social_media_automation() {
        $this->execute_facebook_campaigns();
        $this->execute_instagram_campaigns();
        $this->execute_tiktok_campaigns();
        $this->execute_youtube_campaigns();
        $this->execute_telegram_campaigns();
    }

    /**
     * Execute Facebook campaigns
     */
    public function execute_facebook_campaigns() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "📘 <b>¡Síguenos en Facebook!</b>\n\n" .
                   "👨‍💼 <b>Kuchiuya:</b> <a href='https://www.facebook.com/kuchiuya/'>@kuchiuya</a>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas:</b> <a href='https://www.facebook.com/drtapiavargas/'>@drtapiavargas</a>\n" .
                   "🏥 <b>Vaser Lipo Bolivia:</b> <a href='https://www.facebook.com/vaserlipobolivia/'>@vaserlipobolivia</a>\n\n" .
                   "🎯 <b>Contenido Exclusivo:</b>\n" .
                   "• Cirugías en vivo\n" .
                   "• Testimonios de pacientes\n" .
                   "• Tips de cirugía plástica\n" .
                   "• Novedades de VASER Token\n\n" .
                   "🏆 <b>Recompensas por Seguir:</b>\n" .
                   "• 50 PANAS tokens por seguir todas las páginas\n" .
                   "• 25 PANAS tokens por compartir contenido\n" .
                   "• 100 PANAS tokens por etiquetar amigos\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Execute Instagram campaigns
     */
    public function execute_instagram_campaigns() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "📸 <b>¡Síguenos en Instagram!</b>\n\n" .
                   "👨‍⚕️ <b>Dr. Ignacio Tapia:</b> <a href='https://www.instagram.com/dr_ignacio_tapia/'>@dr_ignacio_tapia</a>\n\n" .
                   "📱 <b>Contenido Exclusivo:</b>\n" .
                   "• Stories de cirugías\n" .
                   "• Reels educativos\n" .
                   "• IGTV con procedimientos\n" .
                   "• Lives de consultas\n\n" .
                   "🎯 <b>Hashtags Oficiales:</b>\n" .
                   "#VASERToken #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #Medicina #NFT #Blockchain\n\n" .
                   "🏆 <b>Recompensas por Seguir:</b>\n" .
                   "• 75 PANAS tokens por seguir\n" .
                   "• 50 PANAS tokens por like\n" .
                   "• 100 PANAS tokens por comentar\n" .
                   "• 200 PANAS tokens por compartir en stories\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Execute TikTok campaigns
     */
    public function execute_tiktok_campaigns() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🎵 <b>¡Síguenos en TikTok!</b>\n\n" .
                   "👨‍⚕️ <b>Dr. Ignacio Tapia:</b> <a href='https://www.tiktok.com/@dr_ignacio_tapia'>@dr_ignacio_tapia</a>\n\n" .
                   "🎬 <b>Contenido Viral:</b>\n" .
                   "• Videos de cirugías\n" .
                   "• Tips de belleza\n" .
                   "• Transformaciones\n" .
                   "• Preguntas y respuestas\n\n" .
                   "🎯 <b>Desafíos TikTok:</b>\n" .
                   "• #VASERTokenChallenge\n" .
                   "• #CirugiaPlasticaBolivia\n" .
                   "• #DrTapiaVargas\n" .
                   "• #ClinicVaser\n\n" .
                   "🏆 <b>Recompensas por Participar:</b>\n" .
                   "• 100 PANAS tokens por seguir\n" .
                   "• 75 PANAS tokens por like\n" .
                   "• 150 PANAS tokens por comentar\n" .
                   "• 300 PANAS tokens por crear video\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Execute YouTube campaigns
     */
    public function execute_youtube_campaigns() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "📺 <b>¡Suscríbete a YouTube!</b>\n\n" .
                   "👨‍⚕️ <b>Dr. Ignacio Tapia:</b> <a href='https://www.youtube.com/@dr_ignacio_tapia'>@dr_ignacio_tapia</a>\n\n" .
                   "🎥 <b>Contenido Educativo:</b>\n" .
                   "• Cirugías completas\n" .
                   "• Tutoriales médicos\n" .
                   "• Casos de estudio\n" .
                   "• Webinars en vivo\n\n" .
                   "🎯 <b>Series Populares:</b>\n" .
                   "• \"Cirugía Plástica Paso a Paso\"\n" .
                   "• \"VASER Token y Medicina\"\n" .
                   "• \"Testimonios de Pacientes\"\n" .
                   "• \"Tecnología Médica Avanzada\"\n\n" .
                   "🏆 <b>Recompensas por Suscribirse:</b>\n" .
                   "• 125 PANAS tokens por suscribirse\n" .
                   "• 75 PANAS tokens por like\n" .
                   "• 100 PANAS tokens por comentar\n" .
                   "• 250 PANAS tokens por compartir\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Execute Telegram campaigns
     */
    public function execute_telegram_campaigns() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "📱 <b>¡Únete a Nuestros Canales!</b>\n\n" .
                   "🏥 <b>VASER Channel:</b> <a href='https://t.me/VASERChannel'>@VASERChannel</a>\n" .
                   "💰 <b>PANAS Token:</b> <a href='https://t.me/PANAS_TOKEN'>@PANAS_TOKEN</a>\n\n" .
                   "🎯 <b>Contenido Exclusivo:</b>\n" .
                   "• Noticias médicas\n" .
                   "• Actualizaciones de tokens\n" .
                   "• Simulaciones quirúrgicas\n" .
                   "• Airdrops y recompensas\n\n" .
                   "🏆 <b>Recompensas por Unirse:</b>\n" .
                   "• 100 PANAS tokens por unirse a ambos canales\n" .
                   "• 50 PANAS tokens por invitar amigos\n" .
                   "• 75 PANAS tokens por participar en debates\n" .
                   "• 150 PANAS tokens por crear contenido\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Run cross promotion
     */
    public function run_cross_promotion() {
        $this->promote_telegram_on_social();
        $this->promote_social_on_telegram();
        $this->promote_tokens_on_social();
        $this->promote_clinic_on_social();
    }

    /**
     * Promote Telegram on social media
     */
    public function promote_telegram_on_social() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "📱 <b>Cross-Promotion: Telegram</b>\n\n" .
                   "🎯 <b>Promociona nuestros canales en:</b>\n" .
                   "• Facebook: @kuchiuya, @drtapiavargas, @vaserlipobolivia\n" .
                   "• Instagram: @dr_ignacio_tapia\n" .
                   "• TikTok: @dr_ignacio_tapia\n" .
                   "• YouTube: @dr_ignacio_tapia\n\n" .
                   "📝 <b>Mensaje sugerido:</b>\n" .
                   "\"¡Únete a nuestros canales de Telegram para contenido exclusivo de cirugía plástica y VASER Token! 🏥💰\"\n\n" .
                   "🏆 <b>Recompensas por Cross-Promotion:</b>\n" .
                   "• 200 PANAS tokens por post en Facebook\n" .
                   "• 150 PANAS tokens por story en Instagram\n" .
                   "• 100 PANAS tokens por video en TikTok\n" .
                   "• 300 PANAS tokens por video en YouTube\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Promote social media on Telegram
     */
    public function promote_social_on_telegram() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🌐 <b>Cross-Promotion: Redes Sociales</b>\n\n" .
                   "📘 <b>Facebook:</b>\n" .
                   "• <a href='https://www.facebook.com/kuchiuya/'>@kuchiuya</a>\n" .
                   "• <a href='https://www.facebook.com/drtapiavargas/'>@drtapiavargas</a>\n" .
                   "• <a href='https://www.facebook.com/vaserlipobolivia/'>@vaserlipobolivia</a>\n\n" .
                   "📸 <b>Instagram:</b>\n" .
                   "• <a href='https://www.instagram.com/dr_ignacio_tapia/'>@dr_ignacio_tapia</a>\n\n" .
                   "🎵 <b>TikTok:</b>\n" .
                   "• <a href='https://www.tiktok.com/@dr_ignacio_tapia'>@dr_ignacio_tapia</a>\n\n" .
                   "📺 <b>YouTube:</b>\n" .
                   "• <a href='https://www.youtube.com/@dr_ignacio_tapia'>@dr_ignacio_tapia</a>\n\n" .
                   "🏆 <b>Recompensas por Seguir:</b>\n" .
                   "• 500 PANAS tokens por seguir todas las redes\n" .
                   "• 100 PANAS tokens por cada red seguida\n" .
                   "• 200 PANAS tokens por compartir en todas las redes\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Promote tokens on social media
     */
    public function promote_tokens_on_social() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "💰 <b>Cross-Promotion: Tokens</b>\n\n" .
                   "🎯 <b>Promociona VASER Token en:</b>\n" .
                   "• Facebook: Posts sobre utilidad médica\n" .
                   "• Instagram: Stories sobre simulaciones\n" .
                   "• TikTok: Videos sobre tecnología médica\n" .
                   "• YouTube: Videos educativos sobre tokens\n\n" .
                   "📝 <b>Mensaje sugerido:</b>\n" .
                   "\"VASER Token: El primer token médico NFT de Bolivia. Simulaciones quirúrgicas, consultas médicas y educación especializada. ¡Únete a la revolución médica! 🏥💰\"\n\n" .
                   "🏆 <b>Recompensas por Promoción:</b>\n" .
                   "• 300 PANAS tokens por post sobre tokens\n" .
                   "• 200 PANAS tokens por story sobre tokens\n" .
                   "• 150 PANAS tokens por video sobre tokens\n" .
                   "• 500 PANAS tokens por contenido viral\n\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Promote clinic on social media
     */
    public function promote_clinic_on_social() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🏥 <b>Cross-Promotion: Clínica Vaser</b>\n\n" .
                   "🎯 <b>Promociona la clínica en:</b>\n" .
                   "• Facebook: Testimonios de pacientes\n" .
                   "• Instagram: Fotos de cirugías\n" .
                   "• TikTok: Videos de transformaciones\n" .
                   "• YouTube: Cirugías completas\n\n" .
                   "📝 <b>Mensaje sugerido:</b>\n" .
                   "\"Clínica Vaser: Especialistas en cirugía plástica en Sucre, Bolivia. Dr. Tapia Vargas con más de 15 años de experiencia. ¡Transforma tu vida! 🏥✨\"\n\n" .
                   "🏆 <b>Recompensas por Promoción:</b>\n" .
                   "• 250 PANAS tokens por post sobre clínica\n" .
                   "• 150 PANAS tokens por story sobre clínica\n" .
                   "• 100 PANAS tokens por video sobre clínica\n" .
                   "• 400 PANAS tokens por testimonio real\n\n" .
                   "🌐 <b>Clínica:</b> https://drtapiavargas.com\n" .
                   "🏨 <b>Alojamiento:</b> https://bomgo.club";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Generate social media content
     *
     * @param string $platform Platform name
     * @param string $type Content type
     * @return string Generated content
     */
    public function generate_social_content($platform, $type) {
        switch ($platform) {
            case 'facebook':
                return $this->generate_facebook_content($type);
            case 'instagram':
                return $this->generate_instagram_content($type);
            case 'tiktok':
                return $this->generate_tiktok_content($type);
            case 'youtube':
                return $this->generate_youtube_content($type);
            default:
                return $this->generate_facebook_content($type);
        }
    }

    /**
     * Generate Facebook content
     *
     * @param string $type Content type
     * @return string Generated content
     */
    private function generate_facebook_content($type) {
        $content_types = array(
            'clinic_promotion' => "🏥 Clínica Vaser - Calle Colo 526, Sucre, Bolivia\n\n👨‍⚕️ Dr. Tapia Vargas - Especialista en Cirugía Plástica\n\n✨ Servicios:\n• Cirugía plástica\n• Consultas médicas\n• Alojamiento para pacientes\n• Catering médico\n\n💰 VASER Token: Descuentos en servicios médicos\n\n🌐 Web: https://drtapiavargas.com\n🏨 Alojamiento: https://bomgo.club",

            'token_promotion' => "💰 VASER Token - El primer token médico NFT de Bolivia\n\n🏥 Integrado con Clínica Vaser\n🤖 Simulaciones quirúrgicas con IA\n🎓 Educación médica especializada\n\n🎁 Airdrop oficial en Binance a los 10,000 holders\n\n🌐 Plataforma: https://token.drtapiavargas.com\n📱 Telegram: @PANAS_TOKEN",

            'patient_testimonial' => "💬 Testimonio de Paciente\n\n\"Mi experiencia en Clínica Vaser fue increíble. El Dr. Tapia Vargas es un excelente profesional y el equipo es muy atento. Recomiendo totalmente sus servicios.\"\n\n🏥 Clínica Vaser - Calle Colo 526, Sucre, Bolivia\n🌐 Web: https://drtapiavargas.com",

            'educational_content' => "📚 Educación Médica: Cirugía Plástica\n\n💡 Tips importantes:\n• Consulta con especialistas certificados\n• Investiga sobre el procedimiento\n• Sigue las indicaciones post-operatorias\n• Mantén expectativas realistas\n\n🏥 Clínica Vaser - Calle Colo 526, Sucre, Bolivia\n👨‍⚕️ Dr. Tapia Vargas - Especialista en Cirugía Plástica"
        );

        return $content_types[$type] ?? $content_types['clinic_promotion'];
    }

    /**
     * Generate Instagram content
     *
     * @param string $type Content type
     * @return string Generated content
     */
    private function generate_instagram_content($type) {
        $content_types = array(
            'clinic_promotion' => "🏥 Clínica Vaser - Sucre, Bolivia\n\n👨‍⚕️ Dr. Tapia Vargas\n✨ Cirugía Plástica Especializada\n\n💰 VASER Token: Descuentos médicos\n\n🌐 drtapiavargas.com\n🏨 bomgo.club\n\n#CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken #Medicina #NFT #Blockchain",

            'token_promotion' => "💰 VASER Token - Token Médico NFT\n\n🏥 Clínica Vaser\n🤖 Simulaciones IA\n🎓 Educación Médica\n\n🎁 Airdrop Binance 10K holders\n\n🌐 token.drtapiavargas.com\n📱 @PANAS_TOKEN\n\n#VASERToken #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #Medicina #NFT #Blockchain #AI",

            'patient_testimonial' => "💬 Testimonio Real\n\n\"Experiencia increíble en Clínica Vaser. Dr. Tapia Vargas es excelente profesional.\"\n\n🏥 Clínica Vaser - Sucre, Bolivia\n🌐 drtapiavargas.com\n\n#Testimonio #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken",

            'educational_content' => "📚 Educación Médica\n\n💡 Tips Cirugía Plástica:\n• Consulta especialistas\n• Investiga procedimiento\n• Sigue indicaciones\n• Expectativas realistas\n\n🏥 Clínica Vaser - Sucre, Bolivia\n👨‍⚕️ Dr. Tapia Vargas\n\n#EducacionMedica #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken"
        );

        return $content_types[$type] ?? $content_types['clinic_promotion'];
    }

    /**
     * Generate TikTok content
     *
     * @param string $type Content type
     * @return string Generated content
     */
    private function generate_tiktok_content($type) {
        $content_types = array(
            'clinic_promotion' => "🏥 Clínica Vaser - Sucre, Bolivia\n👨‍⚕️ Dr. Tapia Vargas\n✨ Cirugía Plástica\n💰 VASER Token descuentos\n🌐 drtapiavargas.com\n\n#CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken #Medicina #NFT",

            'token_promotion' => "💰 VASER Token - Token Médico NFT\n🏥 Clínica Vaser\n🤖 Simulaciones IA\n🎓 Educación Médica\n🎁 Airdrop Binance\n🌐 token.drtapiavargas.com\n\n#VASERToken #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #Medicina #NFT #Blockchain #AI",

            'patient_testimonial' => "💬 Testimonio Real\n\"Experiencia increíble en Clínica Vaser\"\n🏥 Dr. Tapia Vargas\n🌐 drtapiavargas.com\n\n#Testimonio #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken",

            'educational_content' => "📚 Tips Cirugía Plástica\n• Consulta especialistas\n• Investiga procedimiento\n• Sigue indicaciones\n• Expectativas realistas\n🏥 Clínica Vaser\n👨‍⚕️ Dr. Tapia Vargas\n\n#EducacionMedica #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken"
        );

        return $content_types[$type] ?? $content_types['clinic_promotion'];
    }

    /**
     * Generate YouTube content
     *
     * @param string $type Content type
     * @return string Generated content
     */
    private function generate_youtube_content($type) {
        $content_types = array(
            'clinic_promotion' => "🏥 Clínica Vaser - Calle Colo 526, Sucre, Bolivia\n\n👨‍⚕️ Dr. Tapia Vargas - Especialista en Cirugía Plástica\n\n✨ Servicios Especializados:\n• Cirugía plástica\n• Consultas médicas\n• Alojamiento para pacientes\n• Catering médico\n\n💰 VASER Token: Descuentos en servicios médicos\n\n🌐 Web: https://drtapiavargas.com\n🏨 Alojamiento: https://bomgo.club\n\n#CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken #Medicina #NFT #Blockchain",

            'token_promotion' => "💰 VASER Token - El primer token médico NFT de Bolivia\n\n🏥 Integrado con Clínica Vaser\n🤖 Simulaciones quirúrgicas con IA\n🎓 Educación médica especializada\n\n🎁 Airdrop oficial en Binance a los 10,000 holders\n\n🌐 Plataforma: https://token.drtapiavargas.com\n📱 Telegram: @PANAS_TOKEN\n\n#VASERToken #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #Medicina #NFT #Blockchain #AI",

            'patient_testimonial' => "💬 Testimonio de Paciente - Clínica Vaser\n\n\"Mi experiencia en Clínica Vaser fue increíble. El Dr. Tapia Vargas es un excelente profesional y el equipo es muy atento. Recomiendo totalmente sus servicios.\"\n\n🏥 Clínica Vaser - Calle Colo 526, Sucre, Bolivia\n🌐 Web: https://drtapiavargas.com\n\n#Testimonio #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken",

            'educational_content' => "📚 Educación Médica: Cirugía Plástica\n\n💡 Tips importantes para pacientes:\n• Consulta con especialistas certificados\n• Investiga sobre el procedimiento\n• Sigue las indicaciones post-operatorias\n• Mantén expectativas realistas\n\n🏥 Clínica Vaser - Calle Colo 526, Sucre, Bolivia\n👨‍⚕️ Dr. Tapia Vargas - Especialista en Cirugía Plástica\n\n#EducacionMedica #CirugiaPlastica #DrTapiaVargas #ClinicVaser #Bolivia #VASERToken"
        );

        return $content_types[$type] ?? $content_types['clinic_promotion'];
    }

    /**
     * Get social media platforms
     *
     * @return array Social media platforms
     */
    public function get_social_platforms() {
        return $this->social_platforms;
    }

    /**
     * Get growth strategies
     *
     * @return array Growth strategies
     */
    public function get_growth_strategies() {
        return $this->growth_strategies;
    }

    /**
     * Generate social media summary
     *
     * @return string Summary
     */
    public function generate_social_summary() {
        return "🌐 <b>Integración de Redes Sociales</b>\n\n" .
               "📘 <b>Facebook:</b>\n" .
               "• <a href='https://www.facebook.com/kuchiuya/'>@kuchiuya</a>\n" .
               "• <a href='https://www.facebook.com/drtapiavargas/'>@drtapiavargas</a>\n" .
               "• <a href='https://www.facebook.com/vaserlipobolivia/'>@vaserlipobolivia</a>\n\n" .
               "📸 <b>Instagram:</b>\n" .
               "• <a href='https://www.instagram.com/dr_ignacio_tapia/'>@dr_ignacio_tapia</a>\n\n" .
               "🎵 <b>TikTok:</b>\n" .
               "• <a href='https://www.tiktok.com/@dr_ignacio_tapia'>@dr_ignacio_tapia</a>\n\n" .
               "📺 <b>YouTube:</b>\n" .
               "• <a href='https://www.youtube.com/@dr_ignacio_tapia'>@dr_ignacio_tapia</a>\n\n" .
               "📱 <b>Telegram:</b>\n" .
               "• VASER Channel: -1002155388339\n" .
               "• PANAS Token: @PANAS_TOKEN\n\n" .
               "🏆 <b>Recompensas por Seguir:</b>\n" .
               "• 500 PANAS tokens por seguir todas las redes\n" .
               "• 100 PANAS tokens por cada red seguida\n" .
               "• 200 PANAS tokens por compartir contenido\n\n" .
               "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";
    }
}
