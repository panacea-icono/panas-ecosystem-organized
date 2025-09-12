<?php
// Exit if accessed directly
if (!defined('ABSPATH')) { exit; }

// Theme setup
add_action('after_setup_theme', function () {
    add_theme_support('title-tag');
    add_theme_support('post-thumbnails');
    add_theme_support('editor-styles');
    register_nav_menus([
        'primary' => __('Primary Menu', 'kuchiuyas'),
    ]);
});

// Enqueue styles
add_action('wp_enqueue_scripts', function () {
    wp_enqueue_style('kuchiuyas-style', get_stylesheet_uri(), [], '1.0.0');
});

// Allow a static front page template when theme is active
add_filter('template_include', function ($template) {
    if (is_front_page()) {
        $front = get_stylesheet_directory() . '/front-page.php';
        if (file_exists($front)) {
            return $front;
        }
    }
    return $template;
}, 20);

// Simple helper to render shortcode safely in templates
function ku_do_shortcode($shortcode) {
    if (!is_string($shortcode) || $shortcode === '') { return ''; }
    return do_shortcode($shortcode);
}

