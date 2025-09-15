<?php
class Kuchiuyas_OpenAI_API {
    
    private $api_key;
    private $api_url = 'https://api.openai.com/v1/';
    
    public function __construct() {
        $this->api_key = get_option('kuchiuyas_ai_openai_api_key', '');
    }
    
    public function generate_text($prompt, $model = 'gpt-3.5-turbo') {
        if (empty($this->api_key)) {
            return false;
        }
        
        $url = $this->api_url . 'chat/completions';
        
        $data = array(
            'model' => $model,
            'messages' => array(
                array(
                    'role' => 'user',
                    'content' => $prompt
                )
            ),
            'max_tokens' => 500,
            'temperature' => 0.7
        );
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Authorization' => 'Bearer ' . $this->api_key,
                'Content-Type' => 'application/json'
            ),
            'body' => json_encode($data),
            'timeout' => 30
        ));
        
        if (is_wp_error($response)) {
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        $data = json_decode($body, true);
        
        if (isset($data['choices'][0]['message']['content'])) {
            return $data['choices'][0]['message']['content'];
        }
        
        return false;
    }
    
    public function generate_image($prompt, $model = 'dall-e-2') {
        if (empty($this->api_key)) {
            return false;
        }
        
        $url = $this->api_url . 'images/generations';
        
        $data = array(
            'prompt' => $prompt,
            'n' => 1,
            'size' => '512x512',
            'response_format' => 'url'
        );
        
        $response = wp_remote_post($url, array(
            'headers' => array(
                'Authorization' => 'Bearer ' . $this->api_key,
                'Content-Type' => 'application/json'
            ),
            'body' => json_encode($data),
            'timeout' => 60
        ));
        
        if (is_wp_error($response)) {
            return false;
        }
        
        $body = wp_remote_retrieve_body($response);
        $data = json_decode($body, true);
        
        if (isset($data['data'][0]['url'])) {
            // Download and save the image
            $image_url = $data['data'][0]['url'];
            $image_data = wp_remote_get($image_url);
            
            if (!is_wp_error($image_data)) {
                $upload_dir = wp_upload_dir();
                $filename = 'kuchiuyas-openai-' . time() . '.png';
                $file_path = $upload_dir['path'] . '/' . $filename;
                
                if (file_put_contents($file_path, wp_remote_retrieve_body($image_data))) {
                    $attachment = array(
                        'post_mime_type' => 'image/png',
                        'post_title' => 'OpenAI Generated Image: ' . $prompt,
                        'post_content' => '',
                        'post_status' => 'inherit'
                    );
                    
                    $attach_id = wp_insert_attachment($attachment, $file_path);
                    
                    if ($attach_id) {
                        require_once(ABSPATH . 'wp-admin/includes/image.php');
                        $attach_data = wp_generate_attachment_metadata($attach_id, $file_path);
                        wp_update_attachment_metadata($attach_id, $attach_data);
                        
                        return wp_get_attachment_url($attach_id);
                    }
                }
            }
        }
        
        return false;
    }
    
    public function get_available_models() {
        return array(
            'text' => array(
                'gpt-4' => 'GPT-4',
                'gpt-3.5-turbo' => 'GPT-3.5 Turbo',
                'gpt-3.5-turbo-16k' => 'GPT-3.5 Turbo 16K',
                'text-davinci-003' => 'Text Davinci 003'
            ),
            'image' => array(
                'dall-e-2' => 'DALL-E 2',
                'dall-e-3' => 'DALL-E 3'
            )
        );
    }
    
    public function test_connection() {
        if (empty($this->api_key)) {
            return array('success' => false, 'message' => 'API key not configured');
        }
        
        $url = $this->api_url . 'models';
        
        $response = wp_remote_get($url, array(
            'headers' => array(
                'Authorization' => 'Bearer ' . $this->api_key
            ),
            'timeout' => 10
        ));
        
        if (is_wp_error($response)) {
            return array('success' => false, 'message' => 'Connection failed');
        }
        
        $body = wp_remote_retrieve_body($response);
        $data = json_decode($body, true);
        
        if (isset($data['data'])) {
            return array('success' => true, 'message' => 'Connected successfully');
        }
        
        return array('success' => false, 'message' => 'Invalid API key');
    }
}
