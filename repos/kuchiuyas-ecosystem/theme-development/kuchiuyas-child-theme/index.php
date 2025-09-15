<?php get_header(); ?>

<div class="kuchiuyas-main-content">
    <div class="container">
        <!-- Hero Section -->
        <div class="kuchiuyas-header">
            <h1>Bienvenido a Kuchiuyas</h1>
            <p>Ecosistema de IA y tecnología avanzada para el futuro</p>
        </div>
        
        <!-- AI Generation Section -->
        <div class="kuchiuyas-ai-section">
            <h2>Generación de Contenido con IA</h2>
            <p>Utiliza nuestras herramientas de inteligencia artificial para crear contenido único y personalizado</p>
            
            <?php echo do_shortcode('[kuchiuyas_ai_generator type="text" model="gpt2" title="Generador de Texto"]'); ?>
        </div>
        
        <!-- AI Projects Section -->
        <div class="kuchiuyas-ai-section">
            <h2>Proyectos de IA</h2>
            <div id="ai-projects-container">
                <?php
                $ai_projects = new WP_Query(array(
                    'post_type' => 'ai_projects',
                    'posts_per_page' => 6,
                    'post_status' => 'publish'
                ));
                
                if ($ai_projects->have_posts()) :
                    while ($ai_projects->have_posts()) : $ai_projects->the_post();
                ?>
                    <div class="ai-project-card">
                        <h3><?php the_title(); ?></h3>
                        <div class="project-excerpt">
                            <?php the_excerpt(); ?>
                        </div>
                        <a href="<?php the_permalink(); ?>" class="kuchiuyas-button">Ver Proyecto</a>
                    </div>
                <?php
                    endwhile;
                    wp_reset_postdata();
                else :
                ?>
                    <p>No hay proyectos de IA disponibles en este momento.</p>
                <?php endif; ?>
            </div>
        </div>
        
        <!-- Services Section -->
        <div class="kuchiuyas-ai-section">
            <h2>Nuestros Servicios</h2>
            <div class="services-grid">
                <?php
                $services = new WP_Query(array(
                    'post_type' => 'kuchiuyas_services',
                    'posts_per_page' => 4,
                    'post_status' => 'publish'
                ));
                
                if ($services->have_posts()) :
                    while ($services->have_posts()) : $services->the_post();
                ?>
                    <div class="service-card">
                        <?php if (has_post_thumbnail()) : ?>
                            <div class="service-image">
                                <?php the_post_thumbnail('medium'); ?>
                            </div>
                        <?php endif; ?>
                        <h3><?php the_title(); ?></h3>
                        <div class="service-excerpt">
                            <?php the_excerpt(); ?>
                        </div>
                        <a href="<?php the_permalink(); ?>" class="kuchiuyas-button">Más Información</a>
                    </div>
                <?php
                    endwhile;
                    wp_reset_postdata();
                else :
                ?>
                    <p>Los servicios estarán disponibles próximamente.</p>
                <?php endif; ?>
            </div>
        </div>
        
        <!-- Blog Section -->
        <div class="kuchiuyas-ai-section">
            <h2>Últimas Noticias</h2>
            <div class="blog-posts">
                <?php
                $blog_posts = new WP_Query(array(
                    'post_type' => 'post',
                    'posts_per_page' => 3,
                    'post_status' => 'publish'
                ));
                
                if ($blog_posts->have_posts()) :
                    while ($blog_posts->have_posts()) : $blog_posts->the_post();
                ?>
                    <article class="blog-post">
                        <?php if (has_post_thumbnail()) : ?>
                            <div class="post-thumbnail">
                                <?php the_post_thumbnail('medium'); ?>
                            </div>
                        <?php endif; ?>
                        <div class="post-content">
                            <h3><a href="<?php the_permalink(); ?>"><?php the_title(); ?></a></h3>
                            <div class="post-meta">
                                <span class="post-date"><?php echo get_the_date(); ?></span>
                                <span class="post-author">por <?php the_author(); ?></span>
                            </div>
                            <div class="post-excerpt">
                                <?php the_excerpt(); ?>
                            </div>
                        </div>
                    </article>
                <?php
                    endwhile;
                    wp_reset_postdata();
                else :
                ?>
                    <p>No hay artículos disponibles en este momento.</p>
                <?php endif; ?>
            </div>
        </div>
    </div>
</div>

<script>
// AI Generation functionality
jQuery(document).ready(function($) {
    $('.generate-btn').on('click', function() {
        var $this = $(this);
        var $generator = $this.closest('.kuchiuyas-ai-generator');
        var $loading = $generator.find('.ai-loading');
        var $result = $generator.find('.ai-result');
        var $input = $generator.find('.ai-prompt-input');
        var prompt = $input.val();
        var type = $generator.data('type');
        var model = $generator.data('model');
        
        if (!prompt.trim()) {
            alert('Por favor, escribe un prompt para generar contenido.');
            return;
        }
        
        // Show loading
        $loading.addClass('show');
        $result.empty();
        
        // Make AJAX request
        $.ajax({
            url: kuchiuyas_ajax.ajax_url,
            type: 'POST',
            data: {
                action: 'generate_' + type,
                prompt: prompt,
                model: model,
                nonce: kuchiuyas_ajax.nonce
            },
            success: function(response) {
                $loading.removeClass('show');
                if (response.success) {
                    $result.html('<div class="ai-generated-content">' + response.data + '</div>');
                } else {
                    $result.html('<div class="ai-error">Error: ' + response.data + '</div>');
                }
            },
            error: function() {
                $loading.removeClass('show');
                $result.html('<div class="ai-error">Error al conectar con el servidor de IA.</div>');
            }
        });
    });
});
</script>

<?php get_footer(); ?>
