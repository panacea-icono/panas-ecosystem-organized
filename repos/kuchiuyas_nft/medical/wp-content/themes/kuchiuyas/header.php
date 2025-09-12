<?php if (!defined('ABSPATH')) { exit; } ?><!doctype html>
<html <?php language_attributes(); ?>>
<head>
  <meta charset="<?php bloginfo('charset'); ?>" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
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

