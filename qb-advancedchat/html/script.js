$(document).ready(function() {
    let config = {};
    let suggestions = [];
    let isOpen = false;

    // Escuchar mensajes desde el cliente de FiveM
    window.addEventListener('message', function(event) {
        const data = event.data;

        switch(data.type) {
            case 'init':
                config = data.config;
                break;

            case 'toggleChat':
                if (data.open) {
                    openChat();
                } else {
                    closeChat();
                }
                break;

            case 'newMessage':
                addMessage(data.data);
                break;

            case 'clearChat':
                clearMessages();
                break;

            case 'updateSuggestions':
                suggestions = data.suggestions;
                break;

            case 'submitMessage':
                submitMessage();
                break;
        }
    });

    // Abrir el chat
    function openChat() {
        isOpen = true;
        $('#chatContainer').addClass('open');
        $('.welcome-message').fadeOut(300);
        $('#chatInput').focus();
    }

    // Cerrar el chat
    function closeChat() {
        isOpen = false;
        $('#chatContainer').removeClass('open');
        $('#chatInput').val('');
        $('#suggestions').removeClass('active').empty();
        updateCharCounter();
    }

    // Añadir mensaje
    function addMessage(messageData) {
        const messagesContainer = $('#messagesContainer');
        
        // Crear elemento del mensaje
        const messageDiv = $('<div>')
            .addClass('message')
            .attr('data-type', messageData.type);

        // Header del mensaje
        const messageHeader = $('<div>').addClass('message-header');
        
        if (messageData.icon) {
            messageHeader.append(
                $('<span>').addClass('message-icon').text(messageData.icon)
            );
        }

        messageHeader.append(
            $('<span>').addClass('message-author').text(messageData.author)
        );

        if (messageData.type !== 'normal') {
            messageHeader.append(
                $('<span>').addClass('message-type').text(messageData.type.toUpperCase())
            );
        }

        if (config.enableTimestamps && messageData.timestamp) {
            messageHeader.append(
                $('<span>').addClass('message-timestamp').text(messageData.timestamp)
            );
        }

        messageDiv.append(messageHeader);

        // Contenido del mensaje
        const messageContent = $('<div>')
            .addClass('message-content')
            .html(formatMessage(messageData.message));

        messageDiv.append(messageContent);

        // Añadir al contenedor
        messagesContainer.append(messageDiv);

        // Mantener límite de mensajes
        if (config.maxMessages) {
            const messages = messagesContainer.find('.message');
            if (messages.length > config.maxMessages) {
                messages.first().fadeOut(300, function() {
                    $(this).remove();
                });
            }
        }

        // Scroll al último mensaje
        scrollToBottom();
    }

    // Formatear mensaje (emojis, menciones, etc.)
    function formatMessage(message) {
        // Escapar HTML
        message = $('<div>').text(message).html();
        
        // Detectar URLs
        message = message.replace(
            /(https?:\/\/[^\s]+)/g,
            '<a href="$1" target="_blank" style="color: #818cf8; text-decoration: underline;">$1</a>'
        );

        // Detectar menciones @usuario
        message = message.replace(
            /@(\w+)/g,
            '<span style="color: #a855f7; font-weight: 600;">@$1</span>'
        );

        return message;
    }

    // Limpiar mensajes
    function clearMessages() {
        $('#messagesContainer .message').fadeOut(300, function() {
            $(this).remove();
        });
        
        addMessage({
            type: 'system',
            message: 'El chat ha sido limpiado.',
            author: 'Sistema',
            icon: '🗑️',
            timestamp: getCurrentTime()
        });
    }

    // Scroll al final
    function scrollToBottom() {
        const container = $('#messagesContainer');
        container.animate({
            scrollTop: container[0].scrollHeight
        }, 300);
    }

    // Enviar mensaje
    function submitMessage() {
        const message = $('#chatInput').val().trim();
        
        if (message) {
            $.post('https://qb-advancedchat/sendMessage', JSON.stringify({
                message: message
            }));

            $('#chatInput').val('');
            updateCharCounter();
        }

        closeChat();
        $.post('https://qb-advancedchat/closeChat', JSON.stringify({}));
    }

    // Actualizar contador de caracteres
    function updateCharCounter() {
        const length = $('#chatInput').val().length;
        $('#charCounter').text(length + '/500');
        
        if (length > 450) {
            $('#charCounter').css('color', '#ef4444');
        } else if (length > 400) {
            $('#charCounter').css('color', '#f59e0b');
        } else {
            $('#charCounter').css('color', 'rgba(255, 255, 255, 0.4)');
        }
    }

    // Mostrar sugerencias
    function showSuggestions(input) {
        if (!config.enableSuggestions) return;

        const suggestionsDiv = $('#suggestions');
        suggestionsDiv.empty();

        if (input.startsWith('/')) {
            const command = input.substring(1).toLowerCase();
            const filtered = suggestions.filter(s => 
                s.name.toLowerCase().includes(command)
            );

            if (filtered.length > 0) {
                filtered.forEach(suggestion => {
                    const item = $('<div>')
                        .addClass('suggestion-item')
                        .click(function() {
                            $('#chatInput').val(suggestion.name + ' ');
                            $('#chatInput').focus();
                            suggestionsDiv.removeClass('active').empty();
                        });

                    if (suggestion.icon) {
                        item.append(
                            $('<span>').addClass('suggestion-icon').text(suggestion.icon)
                        );
                    }

                    item.append(
                        $('<span>').addClass('suggestion-name').text(suggestion.name)
                    );

                    item.append(
                        $('<span>').addClass('suggestion-help').text(suggestion.help)
                    );

                    suggestionsDiv.append(item);
                });

                suggestionsDiv.addClass('active');
            } else {
                suggestionsDiv.removeClass('active');
            }
        } else {
            suggestionsDiv.removeClass('active');
        }
    }

    // Obtener hora actual
    function getCurrentTime() {
        const now = new Date();
        const hours = String(now.getHours()).padStart(2, '0');
        const minutes = String(now.getMinutes()).padStart(2, '0');
        return hours + ':' + minutes;
    }

    // Event listeners
    $('#chatInput').on('input', function() {
        updateCharCounter();
        showSuggestions($(this).val());
    });

    $('#chatInput').on('keydown', function(e) {
        // Prevenir que ESC cierre si hay texto
        if (e.key === 'Escape' && $(this).val()) {
            e.preventDefault();
            $(this).val('');
            updateCharCounter();
            $('#suggestions').removeClass('active').empty();
        }
    });

    // Prevenir que el chat se cierre al hacer click dentro
    $('#chatContainer').on('click', function(e) {
        e.stopPropagation();
    });

    // Cerrar sugerencias al hacer click fuera
    $(document).on('click', function() {
        if (isOpen) {
            $('#suggestions').removeClass('active').empty();
        }
    });

    // Solicitar sugerencias al iniciar
    setTimeout(function() {
        $.post('https://qb-advancedchat/getSuggestions', JSON.stringify({}), function(data) {
            if (data) {
                suggestions = data;
            }
        });
    }, 1000);
});
