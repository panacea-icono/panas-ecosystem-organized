<?php if (!defined('ABSPATH')) { exit; } ?><!doctype html>
<html <?php language_attributes(); ?>>
<head>
  <meta charset="<?php bloginfo('charset'); ?>" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <?php
    // Open Graph / Twitter Card metadata for rich embeds (Discord, etc.)
    global $post;
    $is_front = is_front_page() || is_home();
    $title = wp_get_document_title();
    $site_name = get_bloginfo('name');
    $desc = '';
    if ($is_front) {
        $desc = get_bloginfo('description');
    } else {
        $raw = has_excerpt() ? get_the_excerpt() : wp_strip_all_tags(get_the_content(null, false, $post));
        $desc = wp_trim_words($raw, 32, '…');
    }
    $type = $is_front ? 'website' : 'article';
    $url = $is_front ? home_url('/') : get_permalink();
    $img = '';
    if (function_exists('has_post_thumbnail') && has_post_thumbnail()) {
        $img = get_the_post_thumbnail_url(null, 'full');
    }
    if (!$img && function_exists('get_site_icon_url')) {
        $icon = get_site_icon_url(512);
        if ($icon) { $img = $icon; }
    }
  ?>
  <?php if (!empty($title)) : ?>
    <meta property="og:title" content="<?php echo esc_attr($title); ?>" />
    <meta name="twitter:title" content="<?php echo esc_attr($title); ?>" />
  <?php endif; ?>
  <?php if (!empty($site_name)) : ?>
    <meta property="og:site_name" content="<?php echo esc_attr($site_name); ?>" />
  <?php endif; ?>
  <?php if (!empty($desc)) : ?>
    <meta property="og:description" content="<?php echo esc_attr($desc); ?>" />
    <meta name="twitter:description" content="<?php echo esc_attr($desc); ?>" />
  <?php endif; ?>
  <meta property="og:type" content="<?php echo esc_attr($type); ?>" />
  <meta property="og:url" content="<?php echo esc_url($url); ?>" />
  <?php if (!empty($img)) : ?>
    <meta property="og:image" content="<?php echo esc_url($img); ?>" />
    <meta name="twitter:image" content="<?php echo esc_url($img); ?>" />
  <?php endif; ?>
  <meta property="og:locale" content="<?php echo esc_attr( get_locale() ); ?>" />
  <meta name="twitter:card" content="summary_large_image" />
  <?php wp_head(); ?>
</head>
<body <?php body_class(); ?>>
<header style="border-bottom:1px solid #e2e8f0;background:#ffffff;">
  <div class="ku-container" style="display:flex;align-items:center;justify-content:space-between;padding:14px 0;">
    <a href="<?php echo esc_url(home_url('/')); ?>" style="font-weight:800;text-decoration:none;color:#0f172a;">Kuchiuyas</a>
    <nav>
      <?php wp_nav_menu(['theme_location' => 'primary','container' => false,'fallback_cb' => false]); ?>
    </nav>
  </div>
</header>
