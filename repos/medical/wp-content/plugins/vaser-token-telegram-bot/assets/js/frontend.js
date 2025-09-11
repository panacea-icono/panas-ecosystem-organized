/**
 * Vaser Token Telegram Bot - Frontend JavaScript
 * 
 * @package VaserTokenTelegramBot
 * @since 1.0.0
 */

(function($) {
    'use strict';

    // Vaser Bot Widget
    var VaserBot = {
        
        /**
         * Widget state
         */
        isOpen: false,
        isMinimized: false,
        messages: [],
        currentUser: null,
        
        /**
         * Initialize the bot widget
         */
        init: function() {
            this.createWidget();
            this.bindEvents();
            this.loadWelcomeMessage();
        },
        
        /**
         * Create the bot widget HTML
         */
        createWidget: function() {
            var widgetHTML = 
                '<div class="vaser-bot-widget minimized" id="vaser-bot-widget">' +
                    '<div class="vaser-bot-header">' +
                        '<h3>Vaser Token Medical Bot</h3>' +
                        '<div class="vaser-bot-status">Online</div>' +
                        '<button class="vaser-bot-close" type="button">&times;</button>' +
                    '</div>' +
                    '<div class="vaser-bot-content">' +
                        '<div class="vaser-bot-messages" id="vaser-bot-messages"></div>' +
                        '<div class="vaser-bot-input">' +
                            '<input type="text" id="vaser-bot-input" placeholder="Type your message..." maxlength="1000">' +
                            '<button class="vaser-bot-send" type="button" id="vaser-bot-send">' +
                                '<svg viewBox="0 0 24 24"><path d="M2.01 21L23 12 2.01 3 2 10l15 2-15 2z"/></svg>' +
                            '</button>' +
                        '</div>' +
                    '</div>' +
                '</div>' +
                '<button class="vaser-bot-toggle" id="vaser-bot-toggle" type="button">' +
                    '<svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg>' +
                '</button>';
            
            $('body').append(widgetHTML);
        },
        
        /**
         * Bind event handlers
         */
        bindEvents: function() {
            var self = this;
            
            // Toggle widget
            $('#vaser-bot-toggle').on('click', function() {
                self.toggleWidget();
            });
            
            // Close widget
            $('.vaser-bot-close').on('click', function() {
                self.closeWidget();
            });
            
            // Send message
            $('#vaser-bot-send').on('click', function() {
                self.sendMessage();
            });
            
            // Send message on Enter key
            $('#vaser-bot-input').on('keypress', function(e) {
                if (e.which === 13) {
                    e.preventDefault();
                    self.sendMessage();
                }
            });
            
            // Auto-resize input
            $('#vaser-bot-input').on('input', function() {
                this.style.height = 'auto';
                this.style.height = (this.scrollHeight) + 'px';
            });
        },
        
        /**
         * Toggle widget visibility
         */
        toggleWidget: function() {
            var $widget = $('#vaser-bot-widget');
            var $toggle = $('#vaser-bot-toggle');
            
            if (this.isOpen) {
                this.closeWidget();
            } else {
                this.openWidget();
            }
        },
        
        /**
         * Open widget
         */
        openWidget: function() {
            var $widget = $('#vaser-bot-widget');
            var $toggle = $('#vaser-bot-toggle');
            
            $widget.removeClass('minimized').addClass('maximized fade-in');
            $toggle.addClass('maximized');
            
            this.isOpen = true;
            this.isMinimized = false;
            
            // Focus input
            setTimeout(function() {
                $('#vaser-bot-input').focus();
            }, 300);
            
            // Track event
            this.trackEvent('widget_opened');
        },
        
        /**
         * Close widget
         */
        closeWidget: function() {
            var $widget = $('#vaser-bot-widget');
            var $toggle = $('#vaser-bot-toggle');
            
            $widget.removeClass('maximized').addClass('minimized fade-out');
            $toggle.removeClass('maximized');
            
            this.isOpen = false;
            this.isMinimized = true;
            
            // Track event
            this.trackEvent('widget_closed');
        },
        
        /**
         * Load welcome message
         */
        loadWelcomeMessage: function() {
            var welcomeHTML = 
                '<div class="vaser-bot-welcome">' +
                    '<div class="vaser-bot-welcome-icon">' +
                        '<svg viewBox="0 0 24 24"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg>' +
                    '</div>' +
                    '<h3>Welcome to Vaser Token Medical Bot</h3>' +
                    '<p>I\'m your AI-powered medical assistant. How can I help you today?</p>' +
                    '<div class="vaser-bot-welcome-buttons">' +
                        '<button class="vaser-bot-welcome-button primary" data-action="consultation">' +
                            '<svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg>' +
                            'Start Medical Consultation' +
                        '</button>' +
                        '<button class="vaser-bot-welcome-button" data-action="balance">' +
                            '<svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg>' +
                            'Check Token Balance' +
                        '</button>' +
                        '<button class="vaser-bot-welcome-button" data-action="help">' +
                            '<svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg>' +
                            'Get Help' +
                        '</button>' +
                    '</div>' +
                '</div>';
            
            this.addMessage('bot', welcomeHTML, true);
            
            // Bind welcome button events
            $('.vaser-bot-welcome-button').on('click', function() {
                var action = $(this).data('action');
                VaserBot.handleWelcomeAction(action);
            });
        },
        
        /**
         * Handle welcome button actions
         */
        handleWelcomeAction: function(action) {
            switch (action) {
                case 'consultation':
                    this.sendMessage('I want to start a medical consultation');
                    break;
                case 'balance':
                    this.sendMessage('Check my token balance');
                    break;
                case 'help':
                    this.sendMessage('Help me understand how to use this bot');
                    break;
            }
        },
        
        /**
         * Send message
         */
        sendMessage: function(message) {
            var input = $('#vaser-bot-input');
            var messageText = message || input.val().trim();
            
            if (!messageText) {
                return;
            }
            
            // Clear input
            input.val('');
            input.css('height', 'auto');
            
            // Add user message
            this.addMessage('user', messageText);
            
            // Show loading
            this.showLoading();
            
            // Send to server
            this.sendToServer(messageText);
            
            // Track event
            this.trackEvent('message_sent', { message: messageText });
        },
        
        /**
         * Send message to server
         */
        sendToServer: function(message) {
            var self = this;
            
            $.ajax({
                url: vaserTelegramBot.ajaxUrl,
                type: 'POST',
                data: {
                    action: 'vaser_bot_message',
                    message: message,
                    nonce: vaserTelegramBot.nonce
                },
                success: function(response) {
                    self.hideLoading();
                    
                    if (response.success) {
                        self.addMessage('bot', response.data.message);
                    } else {
                        self.addMessage('bot', 'Sorry, I encountered an error. Please try again.');
                    }
                },
                error: function() {
                    self.hideLoading();
                    self.addMessage('bot', 'Sorry, I\'m having trouble connecting. Please try again later.');
                }
            });
        },
        
        /**
         * Add message to chat
         */
        addMessage: function(type, content, isHTML) {
            var $messages = $('#vaser-bot-messages');
            var messageClass = 'vaser-bot-message ' + type;
            var messageContent = isHTML ? content : this.escapeHtml(content);
            var timestamp = new Date().toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
            
            var messageHTML = 
                '<div class="' + messageClass + ' slide-in">' +
                    '<div class="vaser-bot-message-content">' +
                        (isHTML ? content : messageContent) +
                    '</div>' +
                    '<div class="vaser-bot-message-time">' + timestamp + '</div>' +
                '</div>';
            
            $messages.append(messageHTML);
            this.scrollToBottom();
            
            // Store message
            this.messages.push({
                type: type,
                content: content,
                timestamp: new Date(),
                isHTML: isHTML
            });
        },
        
        /**
         * Show loading indicator
         */
        showLoading: function() {
            var loadingHTML = 
                '<div class="vaser-bot-message bot slide-in">' +
                    '<div class="vaser-bot-loading">' +
                        '<div class="vaser-bot-loading-dots">' +
                            '<div class="vaser-bot-loading-dot"></div>' +
                            '<div class="vaser-bot-loading-dot"></div>' +
                            '<div class="vaser-bot-loading-dot"></div>' +
                        '</div>' +
                    '</div>' +
                '</div>';
            
            $('#vaser-bot-messages').append(loadingHTML);
            this.scrollToBottom();
        },
        
        /**
         * Hide loading indicator
         */
        hideLoading: function() {
            $('.vaser-bot-loading').parent().remove();
        },
        
        /**
         * Scroll to bottom of messages
         */
        scrollToBottom: function() {
            var $messages = $('#vaser-bot-messages');
            $messages.scrollTop($messages[0].scrollHeight);
        },
        
        /**
         * Escape HTML
         */
        escapeHtml: function(text) {
            var map = {
                '&': '&amp;',
                '<': '&lt;',
                '>': '&gt;',
                '"': '&quot;',
                "'": '&#039;'
            };
            
            return text.replace(/[&<>"']/g, function(m) { return map[m]; });
        },
        
        /**
         * Track events
         */
        trackEvent: function(event, data) {
            if (typeof gtag !== 'undefined') {
                gtag('event', event, {
                    event_category: 'vaser_bot',
                    event_label: data ? JSON.stringify(data) : '',
                    value: 1
                });
            }
            
            // Send to server for analytics
            $.ajax({
                url: vaserTelegramBot.ajaxUrl,
                type: 'POST',
                data: {
                    action: 'vaser_track_event',
                    event: event,
                    data: data,
                    nonce: vaserTelegramBot.nonce
                }
            });
        },
        
        /**
         * Show error message
         */
        showError: function(message) {
            var errorHTML = 
                '<div class="vaser-bot-error">' +
                    '<strong>Error:</strong> ' + this.escapeHtml(message) +
                '</div>';
            
            $('#vaser-bot-messages').append(errorHTML);
            this.scrollToBottom();
        },
        
        /**
         * Show success message
         */
        showSuccess: function(message) {
            var successHTML = 
                '<div class="vaser-bot-success">' +
                    '<strong>Success:</strong> ' + this.escapeHtml(message) +
                '</div>';
            
            $('#vaser-bot-messages').append(successHTML);
            this.scrollToBottom();
        },
        
        /**
         * Get user information
         */
        getUserInfo: function() {
            return {
                userAgent: navigator.userAgent,
                language: navigator.language,
                timezone: Intl.DateTimeFormat().resolvedOptions().timeZone,
                screen: {
                    width: screen.width,
                    height: screen.height
                },
                viewport: {
                    width: window.innerWidth,
                    height: window.innerHeight
                }
            };
        },
        
        /**
         * Initialize user session
         */
        initUserSession: function() {
            var userInfo = this.getUserInfo();
            
            $.ajax({
                url: vaserTelegramBot.ajaxUrl,
                type: 'POST',
                data: {
                    action: 'vaser_init_session',
                    user_info: userInfo,
                    nonce: vaserTelegramBot.nonce
                },
                success: function(response) {
                    if (response.success) {
                        VaserBot.currentUser = response.data.user;
                    }
                }
            });
        }
    };

    // Initialize when document is ready
    $(document).ready(function() {
        VaserBot.init();
        VaserBot.initUserSession();
    });

    // Export to global scope
    window.VaserBot = VaserBot;

})(jQuery);
