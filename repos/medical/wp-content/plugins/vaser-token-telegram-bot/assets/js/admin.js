/**
 * Vaser Token Telegram Bot - Admin JavaScript
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

(function($) {
    'use strict';

    // Admin object
    var VaserAdmin = {
        
        /**
         * Initialize admin functionality
         */
        init: function() {
            this.initTabs();
            this.initSettings();
            this.initValidation();
            this.initModals();
            this.initAjax();
        },
        
        /**
         * Initialize tab functionality
         */
        initTabs: function() {
            $('.nav-tab').on('click', function(e) {
                e.preventDefault();
                
                var target = $(this).attr('href');
                
                // Update active tab
                $('.nav-tab').removeClass('nav-tab-active');
                $(this).addClass('nav-tab-active');
                
                // Show target content
                $('.tab-content').removeClass('active');
                $(target).addClass('active');
            });
        },
        
        /**
         * Initialize settings functionality
         */
        initSettings: function() {
            // Auto-save settings
            $('.vaser-settings-tabs input, .vaser-settings-tabs select').on('change', function() {
                var $this = $(this);
                var field = $this.attr('name');
                var value = $this.val();
                
                // Show saving indicator
                $this.addClass('vaser-loading');
                
                // Save setting via AJAX
                $.ajax({
                    url: ajaxurl,
                    type: 'POST',
                    data: {
                        action: 'vaser_save_setting',
                        field: field,
                        value: value,
                        nonce: vaserTelegramBot.nonce
                    },
                    success: function(response) {
                        if (response.success) {
                            VaserAdmin.showMessage('success', 'Setting saved successfully!');
                        } else {
                            VaserAdmin.showMessage('error', 'Failed to save setting.');
                        }
                    },
                    error: function() {
                        VaserAdmin.showMessage('error', 'Network error occurred.');
                    },
                    complete: function() {
                        $this.removeClass('vaser-loading');
                    }
                });
            });
            
            // Test bot connection
            $('#test-bot-connection').on('click', function(e) {
                e.preventDefault();
                
                var $button = $(this);
                $button.prop('disabled', true).text('Testing...');
                
                $.ajax({
                    url: ajaxurl,
                    type: 'POST',
                    data: {
                        action: 'vaser_test_bot_connection',
                        nonce: vaserTelegramBot.nonce
                    },
                    success: function(response) {
                        if (response.success) {
                            VaserAdmin.showMessage('success', 'Bot connection successful!');
                        } else {
                            VaserAdmin.showMessage('error', response.data || 'Bot connection failed.');
                        }
                    },
                    error: function() {
                        VaserAdmin.showMessage('error', 'Network error occurred.');
                    },
                    complete: function() {
                        $button.prop('disabled', false).text('Test Connection');
                    }
                });
            });
            
            // Test AI connection
            $('#test-ai-connection').on('click', function(e) {
                e.preventDefault();
                
                var $button = $(this);
                $button.prop('disabled', true).text('Testing...');
                
                $.ajax({
                    url: ajaxurl,
                    type: 'POST',
                    data: {
                        action: 'vaser_test_ai_connection',
                        nonce: vaserTelegramBot.nonce
                    },
                    success: function(response) {
                        if (response.success) {
                            VaserAdmin.showMessage('success', 'AI connection successful!');
                        } else {
                            VaserAdmin.showMessage('error', response.data || 'AI connection failed.');
                        }
                    },
                    error: function() {
                        VaserAdmin.showMessage('error', 'Network error occurred.');
                    },
                    complete: function() {
                        $button.prop('disabled', false).text('Test AI Connection');
                    }
                });
            });
        },
        
        /**
         * Initialize form validation
         */
        initValidation: function() {
            // Validate bot token format
            $('input[name="vaser_telegram_bot_token"]').on('blur', function() {
                var token = $(this).val();
                if (token && !token.match(/^\d+:[A-Za-z0-9_-]+$/)) {
                    VaserAdmin.showFieldError($(this), 'Invalid bot token format');
                } else {
                    VaserAdmin.clearFieldError($(this));
                }
            });
            
            // Validate API key format
            $('input[name="vaser_openai_api_key"]').on('blur', function() {
                var key = $(this).val();
                if (key && !key.match(/^sk-[A-Za-z0-9]{48}$/)) {
                    VaserAdmin.showFieldError($(this), 'Invalid OpenAI API key format');
                } else {
                    VaserAdmin.clearFieldError($(this));
                }
            });
            
            // Validate asset ID
            $('input[name="vaser_asset_id"]').on('blur', function() {
                var assetId = $(this).val();
                if (assetId && !assetId.match(/^\d+$/)) {
                    VaserAdmin.showFieldError($(this), 'Asset ID must be a number');
                } else {
                    VaserAdmin.clearFieldError($(this));
                }
            });
        },
        
        /**
         * Initialize modals
         */
        initModals: function() {
            // Close modal on close button click
            $('.vaser-modal-close').on('click', function() {
                $(this).closest('.vaser-modal').hide();
            });
            
            // Close modal on outside click
            $('.vaser-modal').on('click', function(e) {
                if (e.target === this) {
                    $(this).hide();
                }
            });
            
            // Close modal on escape key
            $(document).on('keydown', function(e) {
                if (e.keyCode === 27) { // Escape key
                    $('.vaser-modal').hide();
                }
            });
        },
        
        /**
         * Initialize AJAX functionality
         */
        initAjax: function() {
            // Set up AJAX error handling
            $(document).ajaxError(function(event, xhr, settings, thrownError) {
                if (xhr.status === 403) {
                    VaserAdmin.showMessage('error', 'Security check failed. Please refresh the page.');
                } else if (xhr.status === 500) {
                    VaserAdmin.showMessage('error', 'Server error occurred. Please try again.');
                }
            });
        },
        
        /**
         * Show field error
         */
        showFieldError: function($field, message) {
            VaserAdmin.clearFieldError($field);
            $field.addClass('error');
            $field.after('<div class="field-error">' + message + '</div>');
        },
        
        /**
         * Clear field error
         */
        clearFieldError: function($field) {
            $field.removeClass('error');
            $field.siblings('.field-error').remove();
        },
        
        /**
         * Show message
         */
        showMessage: function(type, message) {
            var $message = $('<div class="vaser-message ' + type + '">' + message + '</div>');
            
            // Remove existing messages
            $('.vaser-message').remove();
            
            // Add new message
            $('.wrap h1').after($message);
            
            // Auto-hide after 5 seconds
            setTimeout(function() {
                $message.fadeOut(function() {
                    $(this).remove();
                });
            }, 5000);
        },
        
        /**
         * Show modal
         */
        showModal: function(title, content) {
            var $modal = $('<div class="vaser-modal">' +
                '<div class="vaser-modal-content">' +
                    '<div class="vaser-modal-header">' +
                        '<h2>' + title + '</h2>' +
                        '<span class="vaser-modal-close">&times;</span>' +
                    '</div>' +
                    '<div class="vaser-modal-body">' + content + '</div>' +
                '</div>' +
            '</div>');
            
            $('body').append($modal);
            $modal.show();
        },
        
        /**
         * Load statistics
         */
        loadStatistics: function() {
            $.ajax({
                url: ajaxurl,
                type: 'POST',
                data: {
                    action: 'vaser_load_statistics',
                    nonce: vaserTelegramBot.nonce
                },
                success: function(response) {
                    if (response.success) {
                        VaserAdmin.updateStatistics(response.data);
                    }
                }
            });
        },
        
        /**
         * Update statistics display
         */
        updateStatistics: function(data) {
            if (data.users) {
                $('.stat-total-users').text(data.users.total_users);
                $('.stat-active-users').text(data.users.active_users);
                $('.stat-recent-users').text(data.users.recent_registrations);
            }
            
            if (data.consultations) {
                $('.stat-total-consultations').text(data.consultations.total_consultations);
                $('.stat-active-consultations').text(data.consultations.active_consultations);
                $('.stat-completed-consultations').text(data.consultations.completed_consultations);
            }
            
            if (data.tokens) {
                $('.stat-total-tokens').text(data.tokens.total_circulation);
                $('.stat-token-transactions').text(data.tokens.total_transactions);
            }
        },
        
        /**
         * Export data
         */
        exportData: function(type) {
            var $button = $('.export-' + type);
            $button.prop('disabled', true).text('Exporting...');
            
            $.ajax({
                url: ajaxurl,
                type: 'POST',
                data: {
                    action: 'vaser_export_data',
                    type: type,
                    nonce: vaserTelegramBot.nonce
                },
                success: function(response) {
                    if (response.success && response.data.download_url) {
                        // Create download link
                        var $link = $('<a>', {
                            href: response.data.download_url,
                            download: response.data.filename
                        });
                        $link[0].click();
                    } else {
                        VaserAdmin.showMessage('error', 'Export failed');
                    }
                },
                error: function() {
                    VaserAdmin.showMessage('error', 'Export failed');
                },
                complete: function() {
                    $button.prop('disabled', false).text('Export ' + type.charAt(0).toUpperCase() + type.slice(1));
                }
            });
        },
        
        /**
         * Clean up expired consultations
         */
        cleanupConsultations: function() {
            if (!confirm('Are you sure you want to clean up expired consultations?')) {
                return;
            }
            
            var $button = $('.cleanup-consultations');
            $button.prop('disabled', true).text('Cleaning...');
            
            $.ajax({
                url: ajaxurl,
                type: 'POST',
                data: {
                    action: 'vaser_cleanup_consultations',
                    nonce: vaserTelegramBot.nonce
                },
                success: function(response) {
                    if (response.success) {
                        VaserAdmin.showMessage('success', 'Cleaned up ' + response.data.count + ' expired consultations');
                        VaserAdmin.loadStatistics();
                    } else {
                        VaserAdmin.showMessage('error', 'Cleanup failed');
                    }
                },
                error: function() {
                    VaserAdmin.showMessage('error', 'Cleanup failed');
                },
                complete: function() {
                    $button.prop('disabled', false).text('Cleanup Expired');
                }
            });
        }
    };

    // Initialize when document is ready
    $(document).ready(function() {
        VaserAdmin.init();
        
        // Auto-refresh statistics every 30 seconds
        setInterval(function() {
            VaserAdmin.loadStatistics();
        }, 30000);
    });

    // Export functions to global scope
    window.VaserAdmin = VaserAdmin;

})(jQuery);
