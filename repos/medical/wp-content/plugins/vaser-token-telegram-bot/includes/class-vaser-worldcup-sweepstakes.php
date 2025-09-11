<?php
/**
 * Vaser World Cup Sweepstakes Class
 *
 * Handles World Cup sweepstakes for VASER Token holders
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserWorldCupSweepstakes {

    /**
     * Sweepstakes information
     *
     * @var array
     */
    private $sweepstakes_info = array(
        'name' => 'VASER Token World Cup Sweepstakes',
        'description' => 'Sorteo de pasaje al Mundial para holders de VASER Token',
        'event' => 'Repechaje Bolivia al Mundial',
        'announcement_date' => '2024-12-01',
        'sweepstakes_date' => '2025-03-15',
        'minimum_tokens' => 1000,
        'prize' => 'Pasaje al Mundial con partido de Bolivia'
    );

    /**
     * Eligibility criteria
     *
     * @var array
     */
    private $eligibility_criteria = array(
        'minimum_tokens' => 1000,
        'token_holding_period' => '30 days',
        'clinic_patients' => true,
        'consultation_patients' => true,
        'surgery_patients' => true,
        'active_community_member' => true
    );

    /**
     * Prize information
     *
     * @var array
     */
    private $prize_info = array(
        'main_prize' => 'Pasaje al Mundial con partido de Bolivia',
        'secondary_prizes' => array(
            'VASER Token merchandise',
            'Consultas médicas gratuitas',
            'Descuentos en cirugías',
            'Accommodation en bomgo.club'
        ),
        'total_prizes' => 1,
        'value_estimate' => '$5,000 USD'
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
        add_action('vaser_worldcup_announcement', array($this, 'send_announcement'));
        add_action('vaser_worldcup_reminder', array($this, 'send_reminder'));
        add_action('vaser_worldcup_sweepstakes', array($this, 'conduct_sweepstakes'));
    }

    /**
     * Initialize World Cup sweepstakes
     */
    public function init() {
        // Schedule World Cup events
        $this->schedule_worldcup_events();
    }

    /**
     * Schedule World Cup events
     */
    private function schedule_worldcup_events() {
        // Announcement in December
        if (!wp_next_scheduled('vaser_worldcup_announcement')) {
            wp_schedule_event(strtotime('2024-12-01 00:00:00'), 'daily', 'vaser_worldcup_announcement');
        }

        // Reminders leading up to sweepstakes
        if (!wp_next_scheduled('vaser_worldcup_reminder')) {
            wp_schedule_event(strtotime('2025-03-01 00:00:00'), 'daily', 'vaser_worldcup_reminder');
        }

        // Sweepstakes on match day
        if (!wp_next_scheduled('vaser_worldcup_sweepstakes')) {
            wp_schedule_event(strtotime('2025-03-15 18:00:00'), 'once', 'vaser_worldcup_sweepstakes');
        }
    }

    /**
     * Send World Cup announcement
     */
    public function send_announcement() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "⚽ <b>¡VASER TOKEN WORLD CUP SWEEPSTAKES! ⚽</b>\n\n" .
                   "🇧🇴 <b>Repechaje Bolivia al Mundial</b>\n" .
                   "📅 <b>Anuncio:</b> Diciembre 2024\n" .
                   "🎯 <b>Sorteo:</b> Día del partido (Marzo 2025)\n\n" .
                   "🏆 <b>PREMIO PRINCIPAL:</b>\n" .
                   "✈️ Pasaje al Mundial con partido de Bolivia\n" .
                   "💰 Valor estimado: \$5,000 USD\n\n" .
                   "🎫 <b>REQUISITOS PARA PARTICIPAR:</b>\n" .
                   "• Tener 1,000+ VASER tokens\n" .
                   "• Mantener tokens por 30 días\n" .
                   "• Ser paciente de Clínica Vaser\n" .
                   "• Tener consultas o cirugías\n" .
                   "• Ser miembro activo de la comunidad\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
                   "📞 <b>Contacto:</b> +591 69674560 | +591 77122210 | +591 76123237";

        // Send to both channels
        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Send World Cup reminder
     */
    public function send_reminder() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $days_until_sweepstakes = $this->get_days_until_sweepstakes();

        $message = "⚽ <b>Recordatorio World Cup Sweepstakes</b>\n\n" .
                   "🇧🇴 <b>Repechaje Bolivia al Mundial</b>\n" .
                   "⏰ <b>Faltan:</b> {$days_until_sweepstakes} días para el sorteo\n\n" .
                   "🏆 <b>PREMIO:</b> Pasaje al Mundial con partido de Bolivia\n" .
                   "💰 <b>Valor:</b> \$5,000 USD\n\n" .
                   "🎫 <b>¿Cumples los requisitos?</b>\n" .
                   "• ✅ 1,000+ VASER tokens\n" .
                   "• ✅ Paciente de Clínica Vaser\n" .
                   "• ✅ Consultas o cirugías realizadas\n" .
                   "• ✅ Miembro activo de la comunidad\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com\n" .
                   "📞 <b>Contacto:</b> +591 69674560";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Conduct World Cup sweepstakes
     */
    public function conduct_sweepstakes() {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        // Get eligible participants
        $eligible_participants = $this->get_eligible_participants();

        if (empty($eligible_participants)) {
            $message = "⚽ <b>World Cup Sweepstakes - Sin Participantes</b>\n\n" .
                       "🇧🇴 <b>Repechaje Bolivia al Mundial</b>\n" .
                       "❌ <b>No hay participantes elegibles</b>\n\n" .
                       "💡 <b>Para participar en futuros sorteos:</b>\n" .
                       "• Obtén 1,000+ VASER tokens\n" .
                       "• Sé paciente de Clínica Vaser\n" .
                       "• Realiza consultas o cirugías\n" .
                       "• Mantén tokens por 30 días\n\n" .
                       "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>";
        } else {
            // Select winner
            $winner = $this->select_winner($eligible_participants);

            $message = "⚽ <b>¡GANADOR DEL WORLD CUP SWEEPSTAKES! ⚽</b>\n\n" .
                       "🇧🇴 <b>Repechaje Bolivia al Mundial</b>\n" .
                       "🏆 <b>GANADOR:</b> {$winner['name']}\n" .
                       "💰 <b>Tokens:</b> {$winner['tokens']} VASER\n" .
                       "🏥 <b>Paciente:</b> {$winner['patient_type']}\n\n" .
                       "🎁 <b>PREMIO:</b>\n" .
                       "✈️ Pasaje al Mundial con partido de Bolivia\n" .
                       "💰 Valor: \$5,000 USD\n\n" .
                       "🎉 <b>¡Felicidades al ganador!</b>\n" .
                       "📞 <b>Contacto:</b> +591 69674560\n" .
                       "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>";
        }

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();

        // Log sweepstakes results
        $this->log_sweepstakes_results($eligible_participants, $winner ?? null);
    }

    /**
     * Get eligible participants
     *
     * @return array Eligible participants
     */
    private function get_eligible_participants() {
        $token_manager = new VaserTokenManager();
        $user_manager = new VaserUserManager();
        $medical_consultation = new VaserMedicalConsultation();

        $eligible_participants = array();

        // Get all users with 1000+ tokens
        $users = $user_manager->get_all_users();

        foreach ($users as $user) {
            $user_tokens = $token_manager->get_user_token_balance($user['id']);

            if ($user_tokens >= $this->eligibility_criteria['minimum_tokens']) {
                // Check if user is clinic patient
                $is_clinic_patient = $this->is_clinic_patient($user['id']);

                if ($is_clinic_patient) {
                    $patient_type = $this->get_patient_type($user['id']);

                    $eligible_participants[] = array(
                        'id' => $user['id'],
                        'name' => $user['name'],
                        'tokens' => $user_tokens,
                        'patient_type' => $patient_type,
                        'clinic_visits' => $this->get_clinic_visits($user['id']),
                        'consultations' => $this->get_consultations($user['id']),
                        'surgeries' => $this->get_surgeries($user['id'])
                    );
                }
            }
        }

        return $eligible_participants;
    }

    /**
     * Check if user is clinic patient
     *
     * @param int $user_id User ID
     * @return bool Is clinic patient
     */
    private function is_clinic_patient($user_id) {
        $medical_consultation = new VaserMedicalConsultation();

        // Check if user has consultations or surgeries
        $consultations = $medical_consultation->get_user_consultations($user_id);
        $surgeries = $medical_consultation->get_user_surgeries($user_id);

        return !empty($consultations) || !empty($surgeries);
    }

    /**
     * Get patient type
     *
     * @param int $user_id User ID
     * @return string Patient type
     */
    private function get_patient_type($user_id) {
        $medical_consultation = new VaserMedicalConsultation();

        $consultations = $medical_consultation->get_user_consultations($user_id);
        $surgeries = $medical_consultation->get_user_surgeries($user_id);

        if (!empty($surgeries)) {
            return 'Cirugía Plástica';
        } elseif (!empty($consultations)) {
            return 'Consulta Médica';
        } else {
            return 'Paciente General';
        }
    }

    /**
     * Get clinic visits count
     *
     * @param int $user_id User ID
     * @return int Visit count
     */
    private function get_clinic_visits($user_id) {
        $medical_consultation = new VaserMedicalConsultation();

        $consultations = $medical_consultation->get_user_consultations($user_id);
        $surgeries = $medical_consultation->get_user_surgeries($user_id);

        return count($consultations) + count($surgeries);
    }

    /**
     * Get consultations count
     *
     * @param int $user_id User ID
     * @return int Consultation count
     */
    private function get_consultations($user_id) {
        $medical_consultation = new VaserMedicalConsultation();
        $consultations = $medical_consultation->get_user_consultations($user_id);

        return count($consultations);
    }

    /**
     * Get surgeries count
     *
     * @param int $user_id User ID
     * @return int Surgery count
     */
    private function get_surgeries($user_id) {
        $medical_consultation = new VaserMedicalConsultation();
        $surgeries = $medical_consultation->get_user_surgeries($user_id);

        return count($surgeries);
    }

    /**
     * Select winner from eligible participants
     *
     * @param array $participants Eligible participants
     * @return array Winner information
     */
    private function select_winner($participants) {
        if (empty($participants)) {
            return null;
        }

        // Random selection
        $winner_index = array_rand($participants);
        $winner = $participants[$winner_index];

        return $winner;
    }

    /**
     * Get days until sweepstakes
     *
     * @return int Days until sweepstakes
     */
    private function get_days_until_sweepstakes() {
        $sweepstakes_date = strtotime($this->sweepstakes_info['sweepstakes_date']);
        $current_date = time();

        $days = ($sweepstakes_date - $current_date) / (24 * 60 * 60);

        return max(0, floor($days));
    }

    /**
     * Log sweepstakes results
     *
     * @param array $participants Eligible participants
     * @param array $winner Winner information
     */
    private function log_sweepstakes_results($participants, $winner) {
        $log_data = array(
            'timestamp' => current_time('mysql'),
            'participants_count' => count($participants),
            'participants' => $participants,
            'winner' => $winner,
            'sweepstakes_info' => $this->sweepstakes_info
        );

        update_option('vaser_worldcup_sweepstakes_log', $log_data);
    }

    /**
     * Get sweepstakes information
     *
     * @return array Sweepstakes information
     */
    public function get_sweepstakes_info() {
        return $this->sweepstakes_info;
    }

    /**
     * Get eligibility criteria
     *
     * @return array Eligibility criteria
     */
    public function get_eligibility_criteria() {
        return $this->eligibility_criteria;
    }

    /**
     * Get prize information
     *
     * @return array Prize information
     */
    public function get_prize_info() {
        return $this->prize_info;
    }

    /**
     * Generate sweepstakes announcement for landing page
     *
     * @return string HTML content
     */
    public function generate_landing_announcement() {
        $days_until = $this->get_days_until_sweepstakes();

        return "
        <div class='vaser-worldcup-sweepstakes'>
            <div class='sweepstakes-header'>
                <h2>⚽ VASER TOKEN WORLD CUP SWEEPSTAKES ⚽</h2>
                <p class='sweepstakes-subtitle'>Repechaje Bolivia al Mundial</p>
            </div>

            <div class='sweepstakes-prize'>
                <h3>🏆 PREMIO PRINCIPAL</h3>
                <p>✈️ Pasaje al Mundial con partido de Bolivia</p>
                <p class='prize-value'>Valor estimado: \$5,000 USD</p>
            </div>

            <div class='sweepstakes-timeline'>
                <div class='timeline-item'>
                    <span class='date'>Diciembre 2024</span>
                    <span class='event'>Anuncio oficial</span>
                </div>
                <div class='timeline-item'>
                    <span class='date'>Marzo 2025</span>
                    <span class='event'>Sorteo el día del partido</span>
                </div>
            </div>

            <div class='sweepstakes-requirements'>
                <h3>🎫 REQUISITOS PARA PARTICIPAR</h3>
                <ul>
                    <li>✅ Tener 1,000+ VASER tokens</li>
                    <li>✅ Mantener tokens por 30 días</li>
                    <li>✅ Ser paciente de Clínica Vaser</li>
                    <li>✅ Tener consultas o cirugías</li>
                    <li>✅ Ser miembro activo de la comunidad</li>
                </ul>
            </div>

            <div class='sweepstakes-countdown'>
                <h3>⏰ Faltan {$days_until} días para el sorteo</h3>
            </div>

            <div class='sweepstakes-clinic'>
                <p>🏥 <strong>Clínica Vaser</strong> - Calle Colo 526, Sucre, Bolivia</p>
                <p>📞 <strong>Contacto:</strong> +591 69674560 | +591 77122210 | +591 76123237</p>
            </div>
        </div>
        ";
    }
}
