jQuery(document).ready(function($) {
    'use strict';
    
    // AI Generation functionality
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
        
        // Disable button and show loading
        $this.prop('disabled', true);
        $loading.addClass('show');
        $result.empty();
        
        // Make AJAX request
        $.ajax({
            url: kuchiuyas_ai_ajax.ajax_url,
            type: 'POST',
            data: {
                action: 'generate_' + type,
                prompt: prompt,
                model: model,
                nonce: kuchiuyas_ai_ajax.nonce
            },
            success: function(response) {
                $loading.removeClass('show');
                $this.prop('disabled', false);
                
                if (response.success) {
                    if (type === 'image' && response.data) {
                        // Handle image response
                        $result.html('<div class="ai-generated-image"><img src="' + response.data + '" alt="AI Generated Image" style="max-width: 100%; height: auto; border-radius: 8px;"></div>');
                    } else {
                        // Handle text response
                        $result.html('<div class="ai-generated-content">' + response.data + '</div>');
                    }
                } else {
                    $result.html('<div class="ai-error">Error: ' + response.data + '</div>');
                }
            },
            error: function(xhr, status, error) {
                $loading.removeClass('show');
                $this.prop('disabled', false);
                $result.html('<div class="ai-error">Error al conectar con el servidor de IA. Inténtalo de nuevo.</div>');
                console.error('AI Generation Error:', error);
            }
        });
    });
    
    // Auto-resize textarea
    $('.ai-prompt-input').on('input', function() {
        this.style.height = 'auto';
        this.style.height = (this.scrollHeight) + 'px';
    });
    
    // Clear result on new input
    $('.ai-prompt-input').on('input', function() {
        var $generator = $(this).closest('.kuchiuyas-ai-generator');
        var $result = $generator.find('.ai-result');
        if ($result.find('.ai-generated-content, .ai-generated-image, .ai-error').length > 0) {
            $result.empty();
        }
    });
    
    // Keyboard shortcuts
    $('.ai-prompt-input').on('keydown', function(e) {
        if (e.ctrlKey && e.keyCode === 13) { // Ctrl+Enter
            e.preventDefault();
            $(this).closest('.kuchiuyas-ai-generator').find('.generate-btn').click();
        }
    });
    
    // Copy to clipboard functionality
    $(document).on('click', '.copy-result', function() {
        var $result = $(this).closest('.ai-result');
        var text = $result.find('.ai-generated-content').text();
        
        if (navigator.clipboard) {
            navigator.clipboard.writeText(text).then(function() {
                alert('Contenido copiado al portapapeles');
            });
        } else {
            // Fallback for older browsers
            var textArea = document.createElement('textarea');
            textArea.value = text;
            document.body.appendChild(textArea);
            textArea.select();
            document.execCommand('copy');
            document.body.removeChild(textArea);
            alert('Contenido copiado al portapapeles');
        }
    });
    
    // Add copy button to results
    $(document).on('DOMNodeInserted', '.ai-generated-content', function() {
        var $content = $(this);
        if (!$content.find('.copy-result').length) {
            $content.append('<button class="copy-result kuchiuyas-button" style="margin-top: 10px; font-size: 0.9em;">Copiar</button>');
        }
    });
    
    // Smooth scrolling for results
    $('.generate-btn').on('click', function() {
        var $generator = $(this).closest('.kuchiuyas-ai-generator');
        var $result = $generator.find('.ai-result');
        
        setTimeout(function() {
            if ($result.find('.ai-generated-content, .ai-generated-image').length > 0) {
                $('html, body').animate({
                    scrollTop: $result.offset().top - 100
                }, 500);
            }
        }, 1000);
    });
    
    // Character counter for textarea
    $('.ai-prompt-input').on('input', function() {
        var $this = $(this);
        var $generator = $this.closest('.kuchiuyas-ai-generator');
        var $counter = $generator.find('.char-counter');
        
        if ($counter.length === 0) {
            $generator.find('.ai-input-section').append('<div class="char-counter" style="text-align: right; font-size: 0.8em; color: #666; margin-top: 5px;"></div>');
            $counter = $generator.find('.char-counter');
        }
        
        var length = $this.val().length;
        var maxLength = 1000; // Maximum prompt length
        
        $counter.text(length + '/' + maxLength + ' caracteres');
        
        if (length > maxLength) {
            $counter.css('color', '#ff6b35');
        } else if (length > maxLength * 0.8) {
            $counter.css('color', '#ffa500');
        } else {
            $counter.css('color', '#666');
        }
    });
    
    // Model selection functionality
    $('.model-selector').on('change', function() {
        var $generator = $(this).closest('.kuchiuyas-ai-generator');
        var selectedModel = $(this).val();
        $generator.data('model', selectedModel);
    });
    
    // Preset prompts
    $('.preset-prompt').on('click', function() {
        var $this = $(this);
        var $generator = $this.closest('.kuchiuyas-ai-generator');
        var $input = $generator.find('.ai-prompt-input');
        var preset = $this.data('preset');
        
        var presets = {
            'story': 'Escribe una historia corta sobre un robot que descubre emociones.',
            'poem': 'Crea un poema sobre la inteligencia artificial y el futuro.',
            'article': 'Escribe un artículo sobre los beneficios de la IA en la medicina.',
            'code': 'Genera código Python para una función que calcule el factorial de un número.',
            'email': 'Escribe un email profesional para solicitar una reunión de trabajo.',
            'social': 'Crea un post para redes sociales sobre tecnología e innovación.'
        };
        
        if (presets[preset]) {
            $input.val(presets[preset]);
            $input.trigger('input'); // Trigger auto-resize
        }
    });
});
