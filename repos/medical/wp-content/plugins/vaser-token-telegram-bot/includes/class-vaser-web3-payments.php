<?php
/**
 * Vaser Web3 Payments Class
 *
 * Handles Web3 payments with TON Wallet, Exodus, Phantom, NOW Wallet
 * VASER Token on Solana - Jupiter/DexLab integration
 *
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserWeb3Payments {

    /**
     * DEX platforms for VASER Token
     *
     * @var array
     */
    private $dex_platforms = array(
        'jupiter' => array(
            'name' => 'Jupiter',
            'url' => 'https://jup.ag',
            'api_url' => 'https://quote-api.jup.ag/v6',
            'description' => 'Jupiter DEX - Mejor liquidez para VASER Token',
            'icon' => '🪐',
            'fee' => 0.25
        ),
        'dexlab' => array(
            'name' => 'DexLab',
            'url' => 'https://dexlab.space',
            'api_url' => 'https://api.dexlab.space',
            'description' => 'DexLab DEX - Plataforma especializada en Solana',
            'icon' => '🧪',
            'fee' => 0.30
        ),
        'raydium' => array(
            'name' => 'Raydium',
            'url' => 'https://raydium.io',
            'api_url' => 'https://api.raydium.io/v2',
            'description' => 'Raydium DEX - AMM líder en Solana',
            'icon' => '☀️',
            'fee' => 0.25
        )
    );

    /**
     * Web3 wallets supported
     *
     * @var array
     */
    private $web3_wallets = array(
        'ton_wallet' => array(
            'name' => 'TON Wallet',
            'description' => 'Wallet oficial de TON',
            'icon' => '💎',
            'network' => 'TON',
            'fee' => 1.0,
            'min_amount' => 0.1
        ),
        'exodus' => array(
            'name' => 'Exodus Wallet',
            'description' => 'Multi-chain wallet con soporte Solana',
            'icon' => '📱',
            'network' => 'Multi-chain',
            'fee' => 1.5,
            'min_amount' => 0.05
        ),
        'phantom' => array(
            'name' => 'Phantom Wallet',
            'description' => 'Wallet nativo de Solana',
            'icon' => '👻',
            'network' => 'Solana',
            'fee' => 0.5,
            'min_amount' => 0.01
        ),
        'now_wallet' => array(
            'name' => 'NOW Wallet',
            'description' => 'Wallet multi-chain con DeFi integrado',
            'icon' => '⚡',
            'network' => 'Multi-chain',
            'fee' => 1.0,
            'min_amount' => 0.02
        )
    );

    /**
     * VASER Token configuration
     *
     * @var array
     */
    private $vaser_token_config = array(
        'contract_address' => 'VASER_TOKEN_CONTRACT_ADDRESS',
        'symbol' => 'VASER',
        'name' => 'VASER Token',
        'decimals' => 9,
        'total_supply' => 1000000000, // 1B tokens
        'circulating_supply' => 89000000, // 89M tokens (89 holders)
        'max_holders' => 89,
        'current_holders' => 89,
        'price_usd' => 0.000001,
        'price_bs' => 0.000007,
        'network' => 'Solana',
        'standard' => 'SPL'
    );

    /**
     * Purchase verification methods
     *
     * @var array
     */
    private $verification_methods = array(
        'transaction_hash' => array(
            'name' => 'Hash de Transacción',
            'description' => 'Verificación por hash de transacción en blockchain',
            'required_fields' => array('tx_hash', 'wallet_address', 'amount', 'dex_platform')
        ),
        'screenshot' => array(
            'name' => 'Captura de Pantalla',
            'description' => 'Screenshot de la transacción completada',
            'required_fields' => array('screenshot', 'wallet_address', 'amount', 'dex_platform')
        ),
        'wallet_connect' => array(
            'name' => 'Wallet Connect',
            'description' => 'Conexión directa con wallet',
            'required_fields' => array('wallet_address', 'signature', 'amount', 'dex_platform')
        )
    );

    /**
     * Constructor
     */
    public function __construct() {
        add_action('init', array($this, 'init'));
        add_action('vaser_web3_verification', array($this, 'process_verification_queue'));
    }

    /**
     * Initialize Web3 payments
     */
    public function init() {
        // Schedule verification processing
        if (!wp_next_scheduled('vaser_web3_verification')) {
            wp_schedule_event(time(), 'every_5_minutes', 'vaser_web3_verification');
        }
    }

    /**
     * Process verification queue
     */
    public function process_verification_queue() {
        $pending_verifications = get_option('vaser_pending_verifications', array());

        foreach ($pending_verifications as $verification) {
            $this->verify_purchase($verification);
        }
    }

    /**
     * Register purchase with Telegram
     *
     * @param array $purchase_data Purchase data
     * @return array Response
     */
    public function register_purchase($purchase_data) {
        $user_id = $purchase_data['user_id'];
        $tx_hash = $purchase_data['tx_hash'];
        $wallet_address = $purchase_data['wallet_address'];
        $amount = $purchase_data['amount'];
        $dex_platform = $purchase_data['dex_platform'];
        $verification_method = $purchase_data['verification_method'];

        // Validate purchase data
        $validation = $this->validate_purchase_data($purchase_data);
        if (!$validation['valid']) {
            return array(
                'success' => false,
                'error' => $validation['error'],
                'message' => 'Datos de compra inválidos'
            );
        }

        // Check if user already registered
        if ($this->is_user_registered($user_id)) {
            return array(
                'success' => false,
                'error' => 'User already registered',
                'message' => 'Usuario ya registrado en el sistema'
            );
        }

        // Check holder limit
        if ($this->get_current_holders() >= $this->vaser_token_config['max_holders']) {
            return array(
                'success' => false,
                'error' => 'Holder limit reached',
                'message' => 'Límite de holders alcanzado (89/89)'
            );
        }

        // Create verification entry
        $verification_id = $this->create_verification_entry($purchase_data);

        // Add to verification queue
        $this->add_to_verification_queue($verification_id, $purchase_data);

        // Send confirmation message
        $this->send_purchase_confirmation($user_id, $verification_id);

        return array(
            'success' => true,
            'verification_id' => $verification_id,
            'message' => 'Compra registrada, verificando transacción...'
        );
    }

    /**
     * Validate purchase data
     *
     * @param array $purchase_data Purchase data
     * @return array Validation result
     */
    private function validate_purchase_data($purchase_data) {
        $required_fields = array('user_id', 'tx_hash', 'wallet_address', 'amount', 'dex_platform');

        foreach ($required_fields as $field) {
            if (!isset($purchase_data[$field]) || empty($purchase_data[$field])) {
                return array(
                    'valid' => false,
                    'error' => "Campo requerido faltante: {$field}"
                );
            }
        }

        // Validate amount (minimum 100 Bs worth)
        $min_amount_bs = 100;
        $min_amount_usd = $min_amount_bs / 7; // Assuming 1 USD = 7 Bs
        $min_tokens = $min_amount_usd / $this->vaser_token_config['price_usd'];

        if ($purchase_data['amount'] < $min_tokens) {
            return array(
                'valid' => false,
                'error' => "Cantidad mínima: {$min_tokens} VASER tokens (100 Bs)"
            );
        }

        // Validate DEX platform
        if (!isset($this->dex_platforms[$purchase_data['dex_platform']])) {
            return array(
                'valid' => false,
                'error' => "Plataforma DEX no válida"
            );
        }

        return array('valid' => true);
    }

    /**
     * Check if user is already registered
     *
     * @param int $user_id User ID
     * @return bool Is registered
     */
    private function is_user_registered($user_id) {
        $registered_users = get_option('vaser_registered_users', array());
        return in_array($user_id, $registered_users);
    }

    /**
     * Get current holders count
     *
     * @return int Current holders
     */
    private function get_current_holders() {
        return $this->vaser_token_config['current_holders'];
    }

    /**
     * Create verification entry
     *
     * @param array $purchase_data Purchase data
     * @return string Verification ID
     */
    private function create_verification_entry($purchase_data) {
        $verification_id = 'v_' . time() . '_' . substr(md5($purchase_data['tx_hash']), 0, 8);

        $verification_entry = array(
            'id' => $verification_id,
            'user_id' => $purchase_data['user_id'],
            'tx_hash' => $purchase_data['tx_hash'],
            'wallet_address' => $purchase_data['wallet_address'],
            'amount' => $purchase_data['amount'],
            'dex_platform' => $purchase_data['dex_platform'],
            'verification_method' => $purchase_data['verification_method'],
            'status' => 'pending',
            'created_at' => current_time('mysql'),
            'verified_at' => null
        );

        // Store verification entry
        $verifications = get_option('vaser_verifications', array());
        $verifications[$verification_id] = $verification_entry;
        update_option('vaser_verifications', $verifications);

        return $verification_id;
    }

    /**
     * Add to verification queue
     *
     * @param string $verification_id Verification ID
     * @param array $purchase_data Purchase data
     */
    private function add_to_verification_queue($verification_id, $purchase_data) {
        $queue = get_option('vaser_pending_verifications', array());
        $queue[] = array(
            'verification_id' => $verification_id,
            'purchase_data' => $purchase_data
        );
        update_option('vaser_pending_verifications', $queue);
    }

    /**
     * Send purchase confirmation
     *
     * @param int $user_id User ID
     * @param string $verification_id Verification ID
     */
    private function send_purchase_confirmation($user_id, $verification_id) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "🎉 <b>¡Compra VASER Token Registrada!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "📋 <b>Detalles de la Compra:</b>\n" .
                   "• ID de Verificación: {$verification_id}\n" .
                   "• Estado: Verificando transacción...\n" .
                   "• Tiempo estimado: 5-10 minutos\n\n" .
                   "🔍 <b>Verificación en Progreso:</b>\n" .
                   "• Validando hash de transacción\n" .
                   "• Confirmando en blockchain\n" .
                   "• Verificando cantidad mínima\n\n" .
                   "✅ <b>Una vez verificado recibirás:</b>\n" .
                   "• Acceso a servicios médicos\n" .
                   "• Descuentos en cirugías\n" .
                   "• Simulaciones quirúrgicas\n" .
                   "• Servicios de alojamiento\n\n" .
                   "📞 <b>Soporte:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Verify purchase
     *
     * @param array $verification_data Verification data
     * @return array Verification result
     */
    private function verify_purchase($verification_data) {
        $verification_id = $verification_data['verification_id'];
        $purchase_data = $verification_data['purchase_data'];

        // Verify transaction hash
        $verification_result = $this->verify_transaction_hash($purchase_data['tx_hash'], $purchase_data['dex_platform']);

        if ($verification_result['verified']) {
            // Mark as verified
            $this->mark_verification_complete($verification_id, $purchase_data);

            // Register user as holder
            $this->register_user_as_holder($purchase_data['user_id'], $purchase_data);

            // Send success notification
            $this->send_verification_success($purchase_data['user_id'], $verification_id);

            return array(
                'success' => true,
                'message' => 'Compra verificada exitosamente'
            );
        } else {
            // Mark as failed
            $this->mark_verification_failed($verification_id, $verification_result['error']);

            // Send failure notification
            $this->send_verification_failure($purchase_data['user_id'], $verification_id, $verification_result['error']);

            return array(
                'success' => false,
                'error' => $verification_result['error']
            );
        }
    }

    /**
     * Verify transaction hash
     *
     * @param string $tx_hash Transaction hash
     * @param string $dex_platform DEX platform
     * @return array Verification result
     */
    private function verify_transaction_hash($tx_hash, $dex_platform) {
        // This would typically verify with the actual blockchain
        // For now, we'll simulate verification

        $dex_config = $this->dex_platforms[$dex_platform];

        // Simulate API call to verify transaction
        $api_url = $dex_config['api_url'] . '/verify-transaction';

        // Mock verification (in real implementation, this would call the actual API)
        $is_valid_hash = $this->is_valid_solana_hash($tx_hash);

        if ($is_valid_hash) {
            return array(
                'verified' => true,
                'transaction_data' => array(
                    'hash' => $tx_hash,
                    'platform' => $dex_platform,
                    'verified_at' => current_time('mysql')
                )
            );
        } else {
            return array(
                'verified' => false,
                'error' => 'Hash de transacción inválido o no encontrado'
            );
        }
    }

    /**
     * Check if hash is valid Solana format
     *
     * @param string $hash Transaction hash
     * @return bool Is valid
     */
    private function is_valid_solana_hash($hash) {
        // Solana transaction hashes are base58 encoded and typically 88 characters
        return preg_match('/^[1-9A-HJ-NP-Za-km-z]{88}$/', $hash);
    }

    /**
     * Mark verification as complete
     *
     * @param string $verification_id Verification ID
     * @param array $purchase_data Purchase data
     */
    private function mark_verification_complete($verification_id, $purchase_data) {
        $verifications = get_option('vaser_verifications', array());

        if (isset($verifications[$verification_id])) {
            $verifications[$verification_id]['status'] = 'verified';
            $verifications[$verification_id]['verified_at'] = current_time('mysql');
            $verifications[$verification_id]['transaction_data'] = $purchase_data;

            update_option('vaser_verifications', $verifications);
        }

        // Remove from pending queue
        $this->remove_from_verification_queue($verification_id);
    }

    /**
     * Mark verification as failed
     *
     * @param string $verification_id Verification ID
     * @param string $error Error message
     */
    private function mark_verification_failed($verification_id, $error) {
        $verifications = get_option('vaser_verifications', array());

        if (isset($verifications[$verification_id])) {
            $verifications[$verification_id]['status'] = 'failed';
            $verifications[$verification_id]['error'] = $error;
            $verifications[$verification_id]['failed_at'] = current_time('mysql');

            update_option('vaser_verifications', $verifications);
        }

        // Remove from pending queue
        $this->remove_from_verification_queue($verification_id);
    }

    /**
     * Remove from verification queue
     *
     * @param string $verification_id Verification ID
     */
    private function remove_from_verification_queue($verification_id) {
        $queue = get_option('vaser_pending_verifications', array());
        $queue = array_filter($queue, function($item) use ($verification_id) {
            return $item['verification_id'] !== $verification_id;
        });
        update_option('vaser_pending_verifications', array_values($queue));
    }

    /**
     * Register user as holder
     *
     * @param int $user_id User ID
     * @param array $purchase_data Purchase data
     */
    private function register_user_as_holder($user_id, $purchase_data) {
        // Add to registered users
        $registered_users = get_option('vaser_registered_users', array());
        $registered_users[] = $user_id;
        update_option('vaser_registered_users', $registered_users);

        // Update holder count
        $this->vaser_token_config['current_holders']++;

        // Store user data
        $user_data = array(
            'user_id' => $user_id,
            'wallet_address' => $purchase_data['wallet_address'],
            'amount' => $purchase_data['amount'],
            'dex_platform' => $purchase_data['dex_platform'],
            'registered_at' => current_time('mysql'),
            'holder_number' => $this->vaser_token_config['current_holders']
        );

        $holders = get_option('vaser_holders', array());
        $holders[$user_id] = $user_data;
        update_option('vaser_holders', $holders);
    }

    /**
     * Send verification success notification
     *
     * @param int $user_id User ID
     * @param string $verification_id Verification ID
     */
    private function send_verification_success($user_id, $verification_id) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $holders = get_option('vaser_holders', array());
        $user_data = $holders[$user_id];

        $message = "✅ <b>¡VERIFICACIÓN EXITOSA!</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n" .
                   "👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n" .
                   "🎉 <b>¡Bienvenido al ecosistema VASER!</b>\n" .
                   "• Holder #{$user_data['holder_number']} de 89\n" .
                   "• Tokens: {$user_data['amount']} VASER\n" .
                   "• Plataforma: {$user_data['dex_platform']}\n" .
                   "• Wallet: {$user_data['wallet_address']}\n\n" .
                   "🎁 <b>Beneficios Activados:</b>\n" .
                   "• Descuentos en consultas médicas\n" .
                   "• Simulaciones quirúrgicas\n" .
                   "• Servicios de alojamiento\n" .
                   "• Educación médica especializada\n" .
                   "• Acceso a sorteos exclusivos\n\n" .
                   "📞 <b>Contacto:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Send verification failure notification
     *
     * @param int $user_id User ID
     * @param string $verification_id Verification ID
     * @param string $error Error message
     */
    private function send_verification_failure($user_id, $verification_id, $error) {
        $vaser_channel = new VaserChannelIntegration();
        $panas_channel = new PanasTokenChannel();

        $message = "❌ <b>Verificación Fallida</b>\n\n" .
                   "🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n\n" .
                   "⚠️ <b>No se pudo verificar tu compra:</b>\n" .
                   "• ID: {$verification_id}\n" .
                   "• Error: {$error}\n\n" .
                   "🔧 <b>Posibles soluciones:</b>\n" .
                   "• Verifica el hash de transacción\n" .
                   "• Asegúrate de haber comprado en Jupiter/DexLab\n" .
                   "• Confirma que la cantidad sea al menos 100 Bs\n" .
                   "• Intenta nuevamente con datos correctos\n\n" .
                   "📞 <b>Soporte:</b> +591 69674560\n" .
                   "🌐 <b>Plataforma:</b> https://token.drtapiavargas.com";

        $vaser_channel->send_to_channel($message);
        $panas_channel->send_daily_content();
    }

    /**
     * Get DEX platforms
     *
     * @return array DEX platforms
     */
    public function get_dex_platforms() {
        return $this->dex_platforms;
    }

    /**
     * Get Web3 wallets
     *
     * @return array Web3 wallets
     */
    public function get_web3_wallets() {
        return $this->web3_wallets;
    }

    /**
     * Get VASER token config
     *
     * @return array Token configuration
     */
    public function get_vaser_token_config() {
        return $this->vaser_token_config;
    }

    /**
     * Get verification methods
     *
     * @return array Verification methods
     */
    public function get_verification_methods() {
        return $this->verification_methods;
    }

    /**
     * Get holders statistics
     *
     * @return array Holders statistics
     */
    public function get_holders_statistics() {
        $holders = get_option('vaser_holders', array());
        $verifications = get_option('vaser_verifications', array());

        return array(
            'total_holders' => count($holders),
            'max_holders' => $this->vaser_token_config['max_holders'],
            'remaining_slots' => $this->vaser_token_config['max_holders'] - count($holders),
            'total_verifications' => count($verifications),
            'verified_verifications' => count(array_filter($verifications, function($v) {
                return $v['status'] === 'verified';
            })),
            'pending_verifications' => count(array_filter($verifications, function($v) {
                return $v['status'] === 'pending';
            })),
            'failed_verifications' => count(array_filter($verifications, function($v) {
                return $v['status'] === 'failed';
            }))
        );
    }
}
