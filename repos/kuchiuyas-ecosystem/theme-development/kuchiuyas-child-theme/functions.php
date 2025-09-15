<?php
// Kuchiuyas Child Theme Functions

// Enqueue parent theme styles
function kuchiuyas_enqueue_styles() {
    wp_enqueue_style('parent-style', get_template_directory_uri() . '/style.css');
    wp_enqueue_style('kuchiuyas-style', get_stylesheet_uri());
}
add_action('wp_enqueue_scripts', 'kuchiuyas_enqueue_styles');

// Add Kuchiuyas custom functionality
function kuchiuyas_ai_integration() {
    // Add AI integration scripts
    wp_enqueue_script('kuchiuyas-ai', get_stylesheet_directory_uri() . '/js/ai-integration.js', array('jquery'), '1.0.0', true);
    
    // Localize script for AJAX
    wp_localize_script('kuchiuyas-ai', 'kuchiuyas_ajax', array(
        'ajax_url' => admin_url('admin-ajax.php'),
        'nonce' => wp_create_nonce('kuchiuyas_ai_nonce')
    ));
}
add_action('wp_enqueue_scripts', 'kuchiuyas_ai_integration');

// Add custom post types for Kuchiuyas
function kuchiuyas_custom_post_types() {
    // AI Projects post type
    register_post_type('ai_projects', array(
        'labels' => array(
            'name' => 'AI Projects',
            'singular_name' => 'AI Project',
            'add_new' => 'Add New Project',
            'add_new_item' => 'Add New AI Project',
            'edit_item' => 'Edit AI Project',
            'new_item' => 'New AI Project',
            'view_item' => 'View AI Project',
            'search_items' => 'Search AI Projects',
            'not_found' => 'No AI Projects found',
            'not_found_in_trash' => 'No AI Projects found in Trash'
        ),
        'public' => true,
        'has_archive' => true,
        'supports' => array('title', 'editor', 'thumbnail', 'excerpt', 'custom-fields'),
        'menu_icon' => 'dashicons-robot',
        'show_in_rest' => true
    ));
    
    // Kuchiuyas Services post type
    register_post_type('kuchiuyas_services', array(
        'labels' => array(
            'name' => 'Kuchiuyas Services',
            'singular_name' => 'Service',
            'add_new' => 'Add New Service',
            'add_new_item' => 'Add New Service',
            'edit_item' => 'Edit Service',
            'new_item' => 'New Service',
            'view_item' => 'View Service',
            'search_items' => 'Search Services',
            'not_found' => 'No Services found',
            'not_found_in_trash' => 'No Services found in Trash'
        ),
        'public' => true,
        'has_archive' => true,
        'supports' => array('title', 'editor', 'thumbnail', 'excerpt'),
        'menu_icon' => 'dashicons-admin-tools',
        'show_in_rest' => true
    ));
}
add_action('init', 'kuchiuyas_custom_post_types');

// Add custom taxonomies
function kuchiuyas_custom_taxonomies() {
    // AI Categories
    register_taxonomy('ai_category', 'ai_projects', array(
        'labels' => array(
            'name' => 'AI Categories',
            'singular_name' => 'AI Category',
            'search_items' => 'Search AI Categories',
            'all_items' => 'All AI Categories',
            'edit_item' => 'Edit AI Category',
            'update_item' => 'Update AI Category',
            'add_new_item' => 'Add New AI Category',
            'new_item_name' => 'New AI Category Name',
            'menu_name' => 'AI Categories'
        ),
        'hierarchical' => true,
        'show_ui' => true,
        'show_admin_column' => true,
        'query_var' => true,
        'rewrite' => array('slug' => 'ai-category'),
        'show_in_rest' => true
    ));
}
add_action('init', 'kuchiuyas_custom_taxonomies');

// Add custom menu locations
function kuchiuyas_menu_locations() {
    register_nav_menus(array(
        'kuchiuyas-primary' => 'Kuchiuyas Primary Menu',
        'kuchiuyas-footer' => 'Kuchiuyas Footer Menu',
        'kuchiuyas-ai' => 'AI Tools Menu'
    ));
}
add_action('init', 'kuchiuyas_menu_locations');

// Add custom widgets
function kuchiuyas_widgets_init() {
    register_sidebar(array(
        'name' => 'Kuchiuyas AI Sidebar',
        'id' => 'kuchiuyas-ai-sidebar',
        'description' => 'Sidebar for AI tools and widgets',
        'before_widget' => '<div id="%1$s" class="widget %2$s">',
        'after_widget' => '</div>',
        'before_title' => '<h3 class="widget-title">',
        'after_title' => '</h3>'
    ));
    
    register_sidebar(array(
        'name' => 'Kuchiuyas Footer Widgets',
        'id' => 'kuchiuyas-footer-widgets',
        'description' => 'Footer widget area',
        'before_widget' => '<div id="%1$s" class="footer-widget %2$s">',
        'after_widget' => '</div>',
        'before_title' => '<h4 class="footer-widget-title">',
        'after_title' => '</h4>'
    ));
}
add_action('widgets_init', 'kuchiuyas_widgets_init');

// Add custom shortcodes
function kuchiuyas_ai_generator_shortcode($atts) {
    $atts = shortcode_atts(array(
        'type' => 'text',
        'model' => 'gpt2',
        'title' => 'AI Generator'
    ), $atts);
    
    ob_start();
    ?>
    <div class="kuchiuyas-ai-generator" data-type="<?php echo esc_attr($atts['type']); ?>" data-model="<?php echo esc_attr($atts['model']); ?>">
        <h3><?php echo esc_html($atts['title']); ?></h3>
        <div class="ai-input-section">
            <textarea placeholder="Escribe tu prompt aquí..." class="ai-prompt-input"></textarea>
            <button class="kuchiuyas-button generate-btn">Generar</button>
        </div>
        <div class="ai-loading">
            <div class="spinner"></div>
            <p>Generando contenido con IA...</p>
        </div>
        <div class="ai-output-section">
            <div class="ai-result"></div>
        </div>
    </div>
    <?php
    return ob_get_clean();
}
add_shortcode('kuchiuyas_ai_generator', 'kuchiuyas_ai_generator_shortcode');

// Add custom body classes
function kuchiuyas_body_classes($classes) {
    if (is_page_template('page-ai-tools.php')) {
        $classes[] = 'kuchiuyas-ai-page';
    }
    return $classes;
}
add_filter('body_class', 'kuchiuyas_body_classes');

// Add custom excerpt length
function kuchiuyas_excerpt_length($length) {
    return 30;
}
add_filter('excerpt_length', 'kuchiuyas_excerpt_length');

// Add custom excerpt more
function kuchiuyas_excerpt_more($more) {
    return '...';
}
add_filter('excerpt_more', 'kuchiuyas_excerpt_more');

// Add theme support
function kuchiuyas_theme_support() {
    add_theme_support('post-thumbnails');
    add_theme_support('custom-logo');
    add_theme_support('html5', array('search-form', 'comment-form', 'comment-list', 'gallery', 'caption'));
    add_theme_support('customize-selective-refresh-widgets');
}
add_action('after_setup_theme', 'kuchiuyas_theme_support');
