<?php
// Fallback template
if (!defined('ABSPATH')) { exit; }
get_header();
?>
<main class="ku-container" style="padding:40px 0;">
  <h1><?php the_title(); ?></h1>
  <div><?php while (have_posts()) : the_post(); the_content(); endwhile; ?></div>
</main>
<?php get_footer(); ?>

