<?php
/**
 * Vaser Token Manager Class
 * 
 * Handles VASER token operations and blockchain integration
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

class VaserTokenManager {
    
    /**
     * Algorand network configuration
     * 
     * @var array
     */
    private $algorand_config;
    
    /**
     * VASER token asset ID
     * 
     * @var int
     */
    private $vaser_asset_id;
    
    /**
     * Constructor
     */
    public function __construct() {
        $this->algorand_config = array(
            'network' => get_option('vaser_algorand_network', 'testnet'),
            'api_url' => get_option('vaser_algorand_api_url', 'https://testnet-api.algonode.cloud'),
            'api_key' => get_option('vaser_algorand_api_key', ''),
        );
        
        $this->vaser_asset_id = get_option('vaser_asset_id', 0);
    }
    
    /**
     * Initialize the Token Manager
     */
    public function init() {
        // Initialize any required components
    }
    
    /**
     * Get user token balance
     * 
     * @param int $user_id User ID
     * @return int Token balance
     */
    public function get_user_balance($user_id) {
        $wallet_address = get_user_meta($user_id, 'vaser_wallet_address', true);
        
        if (empty($wallet_address)) {
            return 0;
        }
        
        return $this->get_wallet_balance($wallet_address);
    }
    
    /**
     * Get wallet balance from Algorand
     * 
     * @param string $wallet_address Wallet address
     * @return int Token balance
     */
    public function get_wallet_balance($wallet_address) {
        if (empty($this->vaser_asset_id)) {
            return 0;
        }
        
        $url = $this->algorand_config['api_url'] . '/v2/accounts/' . $wallet_address;
        
        $headers = array();
        if (!empty($this->algorand_config['api_key'])) {
            $headers['X-API-Key'] = $this->algorand_config['api_key'];
        }
        
        $response = wp_remote_get($url, array(
            'headers' => $headers,
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Token Manager Error: ' . $response->get_error_message());
            return 0;
        }
        
        $body = wp_remote_retrieve_body($response);
        $data = json_decode($body, true);
        
        if (isset($data['assets'])) {
            foreach ($data['assets'] as $asset) {
                if ($asset['asset-id'] == $this->vaser_asset_id) {
                    return $asset['amount'];
                }
            }
        }
        
        return 0;
    }
    
    /**
     * Transfer tokens between users
     * 
     * @param string $from_address From wallet address
     * @param string $to_address To wallet address
     * @param int $amount Amount to transfer
     * @param string $private_key Private key for signing
     * @return array|false Transaction result or false on error
     */
    public function transfer_tokens($from_address, $to_address, $amount, $private_key) {
        if (empty($this->vaser_asset_id)) {
            return false;
        }
        
        // Get current network parameters
        $params = $this->get_network_parameters();
        if (!$params) {
            return false;
        }
        
        // Create asset transfer transaction
        $transaction = array(
            'from' => $from_address,
            'to' => $to_address,
            'assetIndex' => $this->vaser_asset_id,
            'amount' => $amount,
            'fee' => $params['fee'],
            'firstRound' => $params['lastRound'],
            'lastRound' => $params['lastRound'] + 1000,
            'genesisID' => $params['genesisID'],
            'genesisHash' => $params['genesisHash'],
            'type' => 'axfer',
        );
        
        // Sign and send transaction
        return $this->sign_and_send_transaction($transaction, $private_key);
    }
    
    /**
     * Deduct tokens from user (internal operation)
     * 
     * @param int $user_id User ID
     * @param int $amount Amount to deduct
     * @return bool True if successful, false otherwise
     */
    public function deduct_tokens($user_id, $amount) {
        $current_balance = $this->get_user_balance($user_id);
        
        if ($current_balance < $amount) {
            return false;
        }
        
        // Log the deduction
        $this->log_token_transaction($user_id, 'deduct', $amount, 'consultation_fee');
        
        // Update user balance in database (for internal tracking)
        $new_balance = $current_balance - $amount;
        update_user_meta($user_id, 'vaser_internal_balance', $new_balance);
        
        return true;
    }
    
    /**
     * Add tokens to user (internal operation)
     * 
     * @param int $user_id User ID
     * @param int $amount Amount to add
     * @return bool True if successful, false otherwise
     */
    public function add_tokens($user_id, $amount) {
        $current_balance = $this->get_user_balance($user_id);
        
        // Log the addition
        $this->log_token_transaction($user_id, 'add', $amount, 'reward');
        
        // Update user balance in database (for internal tracking)
        $new_balance = $current_balance + $amount;
        update_user_meta($user_id, 'vaser_internal_balance', $new_balance);
        
        return true;
    }
    
    /**
     * Get network parameters
     * 
     * @return array|false Network parameters or false on error
     */
    private function get_network_parameters() {
        $url = $this->algorand_config['api_url'] . '/v2/transactions/params';
        
        $headers = array();
        if (!empty($this->algorand_config['api_key'])) {
            $headers['X-API-Key'] = $this->algorand_config['api_key'];
        }
        
        $response = wp_remote_get($url, array(
            'headers' => $headers,
            'timeout' => 30,
        ));
        
        if (is_wp_error($response)) {
            error_log('Vaser Token Manager Error: ' . $response->get_error_message());
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        return json_decode($body, true);
    }
    
    /**
     * Sign and send transaction
     * 
     * @param array $transaction Transaction data
     * @param string $private_key Private key
     * @return array|false Transaction result or false on error
     */
    private function sign_and_send_transaction($transaction, $private_key) {
        // This would typically use the Algorand SDK
        // For now, we'll simulate the process
        
        $url = $this->algorand_config['api_url'] . '/v2/transactions';
        
        $headers = array(
            'Content-Type' => 'application/x-binary',
        );
        
        if (!empty($this->algorand_config['api_key'])) {
            $headers['X-API-Key'] = $this->algorand_config['api_key'];
        }
        
        // In a real implementation, you would:
        // 1. Create the transaction object
        // 2. Sign it with the private key
        // 3. Send the signed transaction
        
        // For now, return a mock response
        return array(
            'txId' => 'mock_transaction_id_' . time(),
            'confirmed' => true,
        );
    }
    
    /**
     * Log token transaction
     * 
     * @param int $user_id User ID
     * @param string $type Transaction type (add/deduct/transfer)
     * @param int $amount Amount
     * @param string $reason Reason for transaction
     */
    private function log_token_transaction($user_id, $type, $amount, $reason) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_token_transactions';
        
        $wpdb->insert(
            $table_name,
            array(
                'user_id' => $user_id,
                'transaction_type' => $type,
                'amount' => $amount,
                'reason' => $reason,
                'created_at' => current_time('mysql'),
            ),
            array(
                '%d',
                '%s',
                '%d',
                '%s',
                '%s',
            )
        );
    }
    
    /**
     * Get user transaction history
     * 
     * @param int $user_id User ID
     * @param int $limit Number of transactions to retrieve
     * @return array Transaction history
     */
    public function get_user_transaction_history($user_id, $limit = 10) {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_token_transactions';
        
        $results = $wpdb->get_results($wpdb->prepare(
            "SELECT * FROM $table_name WHERE user_id = %d ORDER BY created_at DESC LIMIT %d",
            $user_id,
            $limit
        ));
        
        return $results ? $results : array();
    }
    
    /**
     * Create wallet for user
     * 
     * @param int $user_id User ID
     * @return array|false Wallet data or false on error
     */
    public function create_wallet($user_id) {
        // In a real implementation, you would generate a new Algorand wallet
        // For now, we'll create a mock wallet
        
        $wallet_data = array(
            'address' => 'VASER' . $user_id . '_' . wp_generate_password(32, false),
            'private_key' => wp_generate_password(64, false),
            'created_at' => current_time('mysql'),
        );
        
        // Store wallet data (in production, private keys should be encrypted)
        update_user_meta($user_id, 'vaser_wallet_address', $wallet_data['address']);
        update_user_meta($user_id, 'vaser_wallet_private_key', $wallet_data['private_key']);
        update_user_meta($user_id, 'vaser_wallet_created', $wallet_data['created_at']);
        
        return $wallet_data;
    }
    
    /**
     * Get wallet info for user
     * 
     * @param int $user_id User ID
     * @return array|false Wallet info or false if not found
     */
    public function get_user_wallet($user_id) {
        $address = get_user_meta($user_id, 'vaser_wallet_address', true);
        
        if (empty($address)) {
            return false;
        }
        
        return array(
            'address' => $address,
            'balance' => $this->get_wallet_balance($address),
            'created_at' => get_user_meta($user_id, 'vaser_wallet_created', true),
        );
    }
    
    /**
     * Validate wallet address
     * 
     * @param string $address Wallet address
     * @return bool True if valid, false otherwise
     */
    public function validate_wallet_address($address) {
        // Basic Algorand address validation
        if (strlen($address) !== 58) {
            return false;
        }
        
        // Check if it's a valid base32 string
        return ctype_alnum($address) && !preg_match('/[0OIl]/', $address);
    }
    
    /**
     * Get token statistics
     * 
     * @return array Token statistics
     */
    public function get_token_statistics() {
        global $wpdb;
        
        $table_name = $wpdb->prefix . 'vaser_token_transactions';
        
        $stats = array();
        
        // Total transactions
        $stats['total_transactions'] = $wpdb->get_var("SELECT COUNT(*) FROM $table_name");
        
        // Total tokens in circulation (approximate)
        $stats['total_circulation'] = $wpdb->get_var("SELECT SUM(amount) FROM $table_name WHERE transaction_type = 'add'");
        
        // Active users
        $stats['active_users'] = $wpdb->get_var("SELECT COUNT(DISTINCT user_id) FROM $table_name");
        
        // Recent activity (last 24 hours)
        $stats['recent_activity'] = $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM $table_name WHERE created_at >= %s",
            date('Y-m-d H:i:s', strtotime('-24 hours'))
        ));
        
        return $stats;
    }
    
    /**
     * Get token price (if available from external API)
     * 
     * @return float|false Token price or false if not available
     */
    public function get_token_price() {
        // This would typically fetch from a price API
        // For now, return a mock price
        return 0.01; // $0.01 per VASER token
    }
    
    /**
     * Convert tokens to USD
     * 
     * @param int $token_amount Token amount
     * @return float USD equivalent
     */
    public function convert_tokens_to_usd($token_amount) {
        $price = $this->get_token_price();
        return $token_amount * $price;
    }
    
    /**
     * Convert USD to tokens
     * 
     * @param float $usd_amount USD amount
     * @return int Token equivalent
     */
    public function convert_usd_to_tokens($usd_amount) {
        $price = $this->get_token_price();
        return intval($usd_amount / $price);
    }
}
