<?php
/**
 * Vaser Clinic Integration Class
 *
 * Handles integration with Clínica Vaser and bomgo.club services
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserClinicIntegration {

    /**
     * Clinic information
     *
     * @var array
     */
    private $clinic_info = array(
        'name' => 'Clínica Vaser',
        'address' => 'Calle Colo 526, Sucre, Bolivia',
        'website' => 'https://drtapiavargas.com',
        'accommodation_partner' => 'https://bomgo.club',
        'services' => array(
            'Plastic Surgery',
            'Medical Consultations',
            'Accommodation',
            'Catering'
        )
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
        add_shortcode('vaser_clinic_info', array($this, 'render_clinic_info'));
        add_shortcode('vaser_accommodation', array($this, 'render_accommodation_info'));
    }

    /**
     * Initialize clinic integration
     */
    public function init() {
        // Initialize any required components
    }

    /**
     * Render clinic information
     *
     * @param array $atts Shortcode attributes
     * @return string HTML output
     */
    public function render_clinic_info($atts = array()) {
        $atts = shortcode_atts(array(
            'show_services' => 'true',
            'show_accommodation' => 'true',
            'language' => 'en'
        ), $atts);

        $clinic = $this->clinic_info;
        $language = $atts['language'];

        ob_start();
        ?>
        <div class="vaser-clinic-info" style="max-width: 800px; margin: 20px auto; padding: 20px; border: 1px solid #e5e7eb; border-radius: 12px; background: #fff;">
            <div class="clinic-header" style="text-align: center; margin-bottom: 20px;">
                <h2 style="color: #1f2937; margin-bottom: 8px;"><?php echo esc_html($clinic['name']); ?></h2>
                <p style="color: #6b7280; margin: 0;"><?php echo esc_html($clinic['address']); ?></p>
                <a href="<?php echo esc_url($clinic['website']); ?>" target="_blank" style="color: #3b82f6; text-decoration: none;">
                    <?php echo esc_html($clinic['website']); ?>
                </a>
            </div>

            <?php if ($atts['show_services'] === 'true'): ?>
            <div class="clinic-services" style="margin-bottom: 20px;">
                <h3 style="color: #374151; margin-bottom: 12px;">
                    <?php echo $language === 'es' ? 'Servicios Médicos' : 'Medical Services'; ?>
                </h3>
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 12px;">
                    <?php foreach ($clinic['services'] as $service): ?>
                    <div style="padding: 12px; background: #f8fafc; border-radius: 8px; text-align: center;">
                        <span style="color: #1f2937; font-weight: 500;"><?php echo esc_html($service); ?></span>
                    </div>
                    <?php endforeach; ?>
                </div>
            </div>
            <?php endif; ?>

            <?php if ($atts['show_accommodation'] === 'true'): ?>
            <div class="accommodation-info" style="padding: 16px; background: #f0f9ff; border-radius: 8px; border-left: 4px solid #3b82f6;">
                <h4 style="color: #1e40af; margin: 0 0 8px;">
                    <?php echo $language === 'es' ? 'Alojamiento y Catering' : 'Accommodation & Catering'; ?>
                </h4>
                <p style="margin: 0 0 8px; color: #1e40af;">
                    <?php echo $language === 'es' ? 'Servicios de alojamiento y catering disponibles a través de nuestro socio:' : 'Accommodation and catering services available through our partner:'; ?>
                </p>
                <a href="<?php echo esc_url($clinic['accommodation_partner']); ?>" target="_blank"
                   style="display: inline-block; padding: 8px 16px; background: #3b82f6; color: white; text-decoration: none; border-radius: 6px; font-weight: 500;">
                    <?php echo esc_html($clinic['accommodation_partner']); ?>
                </a>
            </div>
            <?php endif; ?>

            <div class="clinic-contact" style="margin-top: 20px; padding-top: 20px; border-top: 1px solid #e5e7eb; text-align: center;">
                <p style="color: #6b7280; margin: 0;">
                    <?php echo $language === 'es' ? 'Para consultas médicas y reservas, contacte directamente con la clínica.' : 'For medical consultations and bookings, please contact the clinic directly.'; ?>
                </p>
            </div>
        </div>
        <?php
        return ob_get_clean();
    }

    /**
     * Render accommodation information
     *
     * @param array $atts Shortcode attributes
     * @return string HTML output
     */
    public function render_accommodation_info($atts = array()) {
        $atts = shortcode_atts(array(
            'language' => 'en',
            'show_booking' => 'true'
        ), $atts);

        $language = $atts['language'];

        ob_start();
        ?>
        <div class="vaser-accommodation" style="max-width: 600px; margin: 20px auto; padding: 20px; border: 1px solid #e5e7eb; border-radius: 12px; background: #fff;">
            <div style="text-align: center; margin-bottom: 20px;">
                <h3 style="color: #1f2937; margin-bottom: 8px;">
                    <?php echo $language === 'es' ? 'Alojamiento y Catering' : 'Accommodation & Catering'; ?>
                </h3>
                <p style="color: #6b7280; margin: 0;">
                    <?php echo $language === 'es' ? 'Para pacientes de Clínica Vaser' : 'For Clínica Vaser patients'; ?>
                </p>
            </div>

            <div style="background: #f8fafc; padding: 16px; border-radius: 8px; margin-bottom: 16px;">
                <h4 style="color: #374151; margin: 0 0 8px;">
                    <?php echo $language === 'es' ? 'Servicios Incluidos:' : 'Services Included:'; ?>
                </h4>
                <ul style="margin: 0; padding-left: 20px; color: #4b5563;">
                    <li><?php echo $language === 'es' ? 'Alojamiento cómodo cerca de la clínica' : 'Comfortable accommodation near the clinic'; ?></li>
                    <li><?php echo $language === 'es' ? 'Servicio de catering médico especializado' : 'Specialized medical catering service'; ?></li>
                    <li><?php echo $language === 'es' ? 'Transporte desde/hacia el aeropuerto' : 'Transportation from/to airport'; ?></li>
                    <li><?php echo $language === 'es' ? 'Asistencia 24/7 para pacientes' : '24/7 patient assistance'; ?></li>
                </ul>
            </div>

            <?php if ($atts['show_booking'] === 'true'): ?>
            <div style="text-align: center;">
                <a href="<?php echo esc_url($this->clinic_info['accommodation_partner']); ?>" target="_blank"
                   style="display: inline-block; padding: 12px 24px; background: linear-gradient(135deg, #3b82f6, #1d4ed8); color: white; text-decoration: none; border-radius: 8px; font-weight: 600;">
                    <?php echo $language === 'es' ? 'Reservar Alojamiento' : 'Book Accommodation'; ?>
                </a>
            </div>
            <?php endif; ?>
        </div>
        <?php
        return ob_get_clean();
    }

    /**
     * Get clinic information
     *
     * @return array Clinic information
     */
    public function get_clinic_info() {
        return $this->clinic_info;
    }

    /**
     * Check if accommodation booking is available
     *
     * @return bool True if available, false otherwise
     */
    public function is_accommodation_available() {
        // In a real implementation, this would check with bomgo.club API
        return true;
    }

    /**
     * Get accommodation rates
     *
     * @return array|false Rates or false if unavailable
     */
    public function get_accommodation_rates() {
        // In a real implementation, this would fetch from bomgo.club API
        return array(
            'standard' => array(
                'price' => 80,
                'currency' => 'USD',
                'description' => 'Standard room with medical catering'
            ),
            'premium' => array(
                'price' => 120,
                'currency' => 'USD',
                'description' => 'Premium room with full medical support'
            )
        );
    }

    /**
     * Send clinic notification
     *
     * @param string $message Notification message
     * @param string $type Notification type
     * @return bool True if sent, false otherwise
     */
    public function send_clinic_notification($message, $type = 'info') {
        // In a real implementation, this would send notifications to clinic staff
        error_log("Clínica Vaser Notification [$type]: $message");
        return true;
    }

    /**
     * Schedule clinic consultation
     *
     * @param array $consultation_data Consultation data
     * @return array|false Consultation result or false on error
     */
    public function schedule_consultation($consultation_data) {
        // In a real implementation, this would integrate with clinic's scheduling system
        $consultation = array(
            'id' => 'CLN-' . time(),
            'patient_id' => $consultation_data['patient_id'] ?? '',
            'date' => $consultation_data['date'] ?? '',
            'time' => $consultation_data['time'] ?? '',
            'type' => $consultation_data['type'] ?? 'general',
            'status' => 'scheduled',
            'clinic' => $this->clinic_info['name'],
            'address' => $this->clinic_info['address']
        );

        // Send notification to clinic
        $this->send_clinic_notification("New consultation scheduled: {$consultation['id']}", 'booking');

        return $consultation;
    }

    /**
     * Get clinic services by category
     *
     * @param string $category Service category
     * @return array Services in category
     */
    public function get_services_by_category($category) {
        $services = array(
            'plastic_surgery' => array(
                'Rhinoplasty',
                'Breast Augmentation',
                'Liposuction',
                'Facelift',
                'Blepharoplasty',
                'Body Contouring'
            ),
            'medical' => array(
                'General Consultations',
                'Pre-surgical Assessment',
                'Post-operative Care',
                'Medical Imaging',
                'Laboratory Tests'
            ),
            'accommodation' => array(
                'Patient Rooms',
                'Medical Catering',
                'Transportation',
                '24/7 Assistance',
                'Recovery Support'
            )
        );

        return $services[$category] ?? array();
    }
}
