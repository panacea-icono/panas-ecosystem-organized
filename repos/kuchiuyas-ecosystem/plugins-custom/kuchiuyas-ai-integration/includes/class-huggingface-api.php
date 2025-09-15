<?php
class Kuchiuyas_HuggingFace_API {
    
    private $api_key;
    private $api_url = 'https://api-inference.huggingface.co/models/';
    
    public function __construct() {
        $this->api_key = get_option('kuchiuyas_ai_huggingface_api_key', '');
    }
    
    public function generate_text($prompt, $model = 'gpt2') {
        if (empty($this->api_key)) {
            return false;
        }
        
        $url = $this->api_url . $model;
        
        $data = array(
            'inputs' => $prompt,
            'parameters' => array(
                'max_length' => 200,
                'temperature' => 0.7,
                'do_sample' => true
            )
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
        
        if (isset($data[0]['generated_text'])) {
            return $data[0]['generated_text'];
        }
        
        return false;
    }
    
    public function generate_image($prompt, $model = 'stabilityai/stable-diffusion-2-1') {
        if (empty($this->api_key)) {
            return false;
        }
        
        $url = $this->api_url . $model;
        
        $data = array(
            'inputs' => $prompt,
            'parameters' => array(
                'num_inference_steps' => 20,
                'guidance_scale' => 7.5
            )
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
        
        // For image generation, we get binary data
        if (wp_remote_retrieve_response_code($response) === 200) {
            // Save image to uploads directory
            $upload_dir = wp_upload_dir();
            $filename = 'kuchiuyas-ai-' . time() . '.png';
            $file_path = $upload_dir['path'] . '/' . $filename;
            
            if (file_put_contents($file_path, $body)) {
                $attachment = array(
                    'post_mime_type' => 'image/png',
                    'post_title' => 'AI Generated Image: ' . $prompt,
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
        
        return false;
    }
    
    public function get_available_models() {
        return array(
            'text' => array(
                'gpt2' => 'GPT-2',
                'distilgpt2' => 'DistilGPT-2',
                'microsoft/DialoGPT-medium' => 'DialoGPT Medium',
                'facebook/blenderbot-400M-distill' => 'BlenderBot 400M'
            ),
            'image' => array(
                'stabilityai/stable-diffusion-2-1' => 'Stable Diffusion 2.1',
                'runwayml/stable-diffusion-v1-5' => 'Stable Diffusion 1.5',
                'CompVis/stable-diffusion-v1-4' => 'Stable Diffusion 1.4'
            )
        );
    }
    
    public function test_connection() {
        if (empty($this->api_key)) {
            return array('success' => false, 'message' => 'API key not configured');
        }
        
        $response = wp_remote_get('https://huggingface.co/api/whoami-v2', array(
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
        
        if (isset($data['name'])) {
            return array('success' => true, 'message' => 'Connected as ' . $data['name']);
        }
        
        return array('success' => false, 'message' => 'Invalid API key');
    }
}
