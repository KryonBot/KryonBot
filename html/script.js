// Variables globales
let chatConfig = {};
let messages = [];
let isInputActive = false;
let isMinimized = false;
let currentSettings = {
    enableSounds: true,
    enableTimestamps: true,
    enableAnimations: true,
    opacity: 0.9,
    fontSize: 14
};

// Comandos disponibles para autocompletado
const availableCommands = [
    { command: '/me', description: 'Acción en tercera persona' },
    { command: '/do', description: 'Descripción del entorno' },
    { command: '/try', description: 'Intento de acción (éxito/fallo aleatorio)' },
    { command: '/ooc', description: 'Mensaje fuera de personaje' },
    { command: '/whisper', description: 'Susurrar a alguien cercano' },
    { command: '/shout', description: 'Gritar' },
    { command: '/a', description: 'Chat de administradores' },
    { command: '/announce', description: 'Anuncio global' },
    { command: '/clearchat', description: 'Limpiar tu chat' },
    { command: '/togglechat', description: 'Mostrar/ocultar chat' },
    { command: '/chathelp', description: 'Mostrar ayuda del chat' },
    { command: '/mute', description: 'Silenciar jugador (Admin)' },
    { command: '/unmute', description: 'Quitar silencio (Admin)' }
];

// Elementos del DOM
const chatContainer = document.getElementById('chat-container');
const messagesContainer = document.getElementById('messages');
const chatInput = document.getElementById('chat-input');
const chatInputContainer = document.getElementById('chat-input-container');
const sendBtn = document.getElementById('send-btn');
const clearBtn = document.getElementById('clear-btn');
const settingsBtn = document.getElementById('settings-btn');
const minimizeBtn = document.getElementById('minimize-btn');
const emojiBtn = document.getElementById('emoji-btn');
const settingsPanel = document.getElementById('settings-panel');
const emojiPanel = document.getElementById('emoji-panel');
const suggestionsContainer = document.getElementById('suggestions');
const overlay = document.getElementById('overlay');
const notificationsContainer = document.getElementById('notifications');

// Inicialización
document.addEventListener('DOMContentLoaded', function() {
    initializeEventListeners();
    loadSettings();
    hideChat();
});

// Event Listeners
function initializeEventListeners() {
    // Input del chat
    chatInput.addEventListener('input', handleInputChange);
    chatInput.addEventListener('keydown', handleKeyDown);
    chatInput.addEventListener('focus', handleInputFocus);
    chatInput.addEventListener('blur', handleInputBlur);

    // Botones del header
    sendBtn.addEventListener('click', sendMessage);
    clearBtn.addEventListener('click', clearMessages);
    settingsBtn.addEventListener('click', toggleSettings);
    minimizeBtn.addEventListener('click', toggleMinimize);
    emojiBtn.addEventListener('click', toggleEmojiPanel);

    // Configuración
    document.getElementById('close-settings').addEventListener('click', closeSettings);
    document.getElementById('close-emoji').addEventListener('click', closeEmojiPanel);
    
    // Settings controls
    document.getElementById('enable-sounds').addEventListener('change', updateSettings);
    document.getElementById('enable-timestamps').addEventListener('change', updateSettings);
    document.getElementById('enable-animations').addEventListener('change', updateSettings);
    document.getElementById('chat-opacity').addEventListener('input', updateOpacity);
    document.getElementById('font-size').addEventListener('input', updateFontSize);

    // Emojis
    document.querySelectorAll('.emoji').forEach(emoji => {
        emoji.addEventListener('click', insertEmoji);
    });

    // Overlay
    overlay.addEventListener('click', closeAllPanels);

    // Scroll del chat
    messagesContainer.addEventListener('wheel', handleScroll);
}

// Manejo de mensajes desde FiveM
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.type) {
        case 'initialize':
            initializeChat(data.config);
            break;
        case 'addMessage':
            addMessage(data.message);
            break;
        case 'clearMessages':
            clearMessages();
            break;
        case 'openInput':
            openInput();
            break;
        case 'closeInput':
            closeInput();
            break;
        case 'toggleVisibility':
            toggleVisibility(data.visible);
            break;
        case 'scrollChat':
            scrollChat(data.direction);
            break;
        case 'showNotification':
            showNotification(data.notification);
            break;
    }
});

// Inicializar chat
function initializeChat(config) {
    chatConfig = config;
    currentSettings.enableSounds = config.enableSounds;
    currentSettings.enableTimestamps = config.enableTimestamps;
    
    // Aplicar configuración inicial
    updateChatOpacity(currentSettings.opacity);
    updateChatFontSize(currentSettings.fontSize);
    
    showChat();
}

// Mostrar/ocultar chat
function showChat() {
    chatContainer.classList.remove('hidden');
}

function hideChat() {
    chatContainer.classList.add('hidden');
}

function toggleVisibility(visible) {
    if (visible) {
        showChat();
    } else {
        hideChat();
    }
}

// Manejo del input
function openInput() {
    isInputActive = true;
    chatInputContainer.style.display = 'block';
    chatInput.focus();
    chatContainer.classList.add('focused');
    
    if (currentSettings.enableAnimations) {
        chatInputContainer.style.animation = 'fadeInUp 0.3s ease-out';
    }
}

function closeInput() {
    isInputActive = false;
    chatInput.value = '';
    chatInput.blur();
    chatContainer.classList.remove('focused');
    closeSuggestions();
    
    // Enviar callback a FiveM
    fetch(`https://${GetParentResourceName()}/closeInput`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({})
    });
}

function handleInputChange() {
    const value = chatInput.value;
    
    if (value.startsWith('/')) {
        showSuggestions(value);
    } else {
        closeSuggestions();
    }
}

function handleKeyDown(event) {
    switch(event.key) {
        case 'Enter':
            event.preventDefault();
            sendMessage();
            break;
        case 'Escape':
            event.preventDefault();
            closeInput();
            break;
        case 'Tab':
            event.preventDefault();
            handleTabCompletion();
            break;
        case 'ArrowUp':
            if (suggestionsContainer.classList.contains('active')) {
                event.preventDefault();
                navigateSuggestions('up');
            }
            break;
        case 'ArrowDown':
            if (suggestionsContainer.classList.contains('active')) {
                event.preventDefault();
                navigateSuggestions('down');
            }
            break;
    }
}

function handleInputFocus() {
    chatContainer.classList.add('focused');
}

function handleInputBlur() {
    setTimeout(() => {
        if (!isInputActive) {
            chatContainer.classList.remove('focused');
        }
    }, 100);
}

// Enviar mensaje
function sendMessage() {
    const message = chatInput.value.trim();
    if (!message) return;
    
    // Enviar mensaje a FiveM
    fetch(`https://${GetParentResourceName()}/sendMessage`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            message: message
        })
    });
    
    // Limpiar input
    chatInput.value = '';
    closeSuggestions();
    
    // Reproducir sonido
    if (currentSettings.enableSounds) {
        playSound('message_sent');
    }
}

// Agregar mensaje
function addMessage(messageData) {
    const messageElement = createMessageElement(messageData);
    messagesContainer.appendChild(messageElement);
    
    // Mantener límite de mensajes
    while (messagesContainer.children.length > chatConfig.maxMessages) {
        messagesContainer.removeChild(messagesContainer.firstChild);
    }
    
    // Scroll automático
    scrollToBottom();
    
    // Reproducir sonido
    if (currentSettings.enableSounds && messageData.source !== 'self') {
        playSound('message_received');
    }
    
    // Auto-hide mensaje después del timeout
    if (chatConfig.messageTimeout > 0) {
        setTimeout(() => {
            if (messageElement.parentNode) {
                messageElement.style.opacity = '0.5';
            }
        }, chatConfig.messageTimeout);
    }
}

// Crear elemento de mensaje
function createMessageElement(messageData) {
    const messageDiv = document.createElement('div');
    messageDiv.className = `message ${messageData.command ? 'command-' + messageData.command : ''}`;
    
    // Aplicar color personalizado
    if (messageData.color) {
        messageDiv.style.borderLeftColor = messageData.color;
    }
    
    // Header del mensaje
    const headerDiv = document.createElement('div');
    headerDiv.className = 'message-header';
    
    const authorSpan = document.createElement('span');
    authorSpan.className = 'message-author';
    authorSpan.textContent = messageData.author;
    headerDiv.appendChild(authorSpan);
    
    if (currentSettings.enableTimestamps && messageData.timestamp) {
        const timestampSpan = document.createElement('span');
        timestampSpan.className = 'message-timestamp';
        timestampSpan.textContent = messageData.timestamp;
        headerDiv.appendChild(timestampSpan);
    }
    
    messageDiv.appendChild(headerDiv);
    
    // Contenido del mensaje
    const contentDiv = document.createElement('div');
    contentDiv.className = 'message-content';
    
    let messageText = '';
    if (messageData.prefix) {
        const prefixSpan = document.createElement('span');
        prefixSpan.className = 'message-prefix';
        prefixSpan.textContent = messageData.prefix;
        prefixSpan.style.color = messageData.color || '#ffffff';
        contentDiv.appendChild(prefixSpan);
    }
    
    const textSpan = document.createElement('span');
    textSpan.textContent = messageData.message;
    contentDiv.appendChild(textSpan);
    
    messageDiv.appendChild(contentDiv);
    
    // ID del jugador (si está disponible)
    if (messageData.playerId) {
        const idSpan = document.createElement('span');
        idSpan.className = 'message-id';
        idSpan.textContent = `#${messageData.playerId}`;
        messageDiv.appendChild(idSpan);
    }
    
    return messageDiv;
}

// Sugerencias de comandos
function showSuggestions(input) {
    const query = input.toLowerCase();
    const matchingCommands = availableCommands.filter(cmd => 
        cmd.command.toLowerCase().startsWith(query)
    );
    
    if (matchingCommands.length === 0) {
        closeSuggestions();
        return;
    }
    
    suggestionsContainer.innerHTML = '';
    
    matchingCommands.forEach(cmd => {
        const suggestionDiv = document.createElement('div');
        suggestionDiv.className = 'suggestion';
        suggestionDiv.addEventListener('click', () => selectSuggestion(cmd.command));
        
        const commandSpan = document.createElement('div');
        commandSpan.className = 'suggestion-command';
        commandSpan.textContent = cmd.command;
        
        const descSpan = document.createElement('div');
        descSpan.className = 'suggestion-description';
        descSpan.textContent = cmd.description;
        
        suggestionDiv.appendChild(commandSpan);
        suggestionDiv.appendChild(descSpan);
        suggestionsContainer.appendChild(suggestionDiv);
    });
    
    suggestionsContainer.classList.add('active');
}

function closeSuggestions() {
    suggestionsContainer.classList.remove('active');
}

function selectSuggestion(command) {
    chatInput.value = command + ' ';
    chatInput.focus();
    closeSuggestions();
}

function handleTabCompletion() {
    const value = chatInput.value;
    if (!value.startsWith('/')) return;
    
    const matchingCommand = availableCommands.find(cmd => 
        cmd.command.toLowerCase().startsWith(value.toLowerCase())
    );
    
    if (matchingCommand) {
        chatInput.value = matchingCommand.command + ' ';
    }
}

// Navegación de sugerencias
let selectedSuggestionIndex = -1;

function navigateSuggestions(direction) {
    const suggestions = suggestionsContainer.querySelectorAll('.suggestion');
    if (suggestions.length === 0) return;
    
    // Remover selección anterior
    if (selectedSuggestionIndex >= 0) {
        suggestions[selectedSuggestionIndex].classList.remove('selected');
    }
    
    // Calcular nuevo índice
    if (direction === 'up') {
        selectedSuggestionIndex = selectedSuggestionIndex <= 0 ? 
            suggestions.length - 1 : selectedSuggestionIndex - 1;
    } else {
        selectedSuggestionIndex = selectedSuggestionIndex >= suggestions.length - 1 ? 
            0 : selectedSuggestionIndex + 1;
    }
    
    // Aplicar nueva selección
    suggestions[selectedSuggestionIndex].classList.add('selected');
    
    // Auto-completar
    const selectedCommand = suggestions[selectedSuggestionIndex]
        .querySelector('.suggestion-command').textContent;
    chatInput.value = selectedCommand + ' ';
}

// Funciones de utilidad
function clearMessages() {
    messagesContainer.innerHTML = '';
    messages = [];
}

function scrollToBottom() {
    messagesContainer.scrollTop = messagesContainer.scrollHeight;
}

function scrollChat(direction) {
    const scrollAmount = 50;
    if (direction === 'up') {
        messagesContainer.scrollTop -= scrollAmount;
    } else {
        messagesContainer.scrollTop += scrollAmount;
    }
}

function handleScroll(event) {
    event.preventDefault();
    const direction = event.deltaY > 0 ? 'down' : 'up';
    scrollChat(direction);
}

// Configuración
function toggleSettings() {
    settingsPanel.classList.toggle('active');
    overlay.classList.toggle('active');
}

function closeSettings() {
    settingsPanel.classList.remove('active');
    overlay.classList.remove('active');
}

function toggleMinimize() {
    isMinimized = !isMinimized;
    chatContainer.classList.toggle('minimized');
    
    const icon = minimizeBtn.querySelector('i');
    icon.className = isMinimized ? 'fas fa-plus' : 'fas fa-minus';
}

function updateSettings() {
    currentSettings.enableSounds = document.getElementById('enable-sounds').checked;
    currentSettings.enableTimestamps = document.getElementById('enable-timestamps').checked;
    currentSettings.enableAnimations = document.getElementById('enable-animations').checked;
    
    saveSettings();
}

function updateOpacity() {
    const opacity = document.getElementById('chat-opacity').value;
    currentSettings.opacity = parseFloat(opacity);
    updateChatOpacity(currentSettings.opacity);
    document.getElementById('opacity-value').textContent = Math.round(opacity * 100) + '%';
    saveSettings();
}

function updateFontSize() {
    const fontSize = document.getElementById('font-size').value;
    currentSettings.fontSize = parseInt(fontSize);
    updateChatFontSize(currentSettings.fontSize);
    document.getElementById('font-size-value').textContent = fontSize + 'px';
    saveSettings();
}

function updateChatOpacity(opacity) {
    chatContainer.style.opacity = opacity;
}

function updateChatFontSize(fontSize) {
    messagesContainer.style.fontSize = fontSize + 'px';
}

function saveSettings() {
    localStorage.setItem('qb-chat-settings', JSON.stringify(currentSettings));
}

function loadSettings() {
    const saved = localStorage.getItem('qb-chat-settings');
    if (saved) {
        currentSettings = { ...currentSettings, ...JSON.parse(saved) };
    }
    
    // Aplicar configuración
    document.getElementById('enable-sounds').checked = currentSettings.enableSounds;
    document.getElementById('enable-timestamps').checked = currentSettings.enableTimestamps;
    document.getElementById('enable-animations').checked = currentSettings.enableAnimations;
    document.getElementById('chat-opacity').value = currentSettings.opacity;
    document.getElementById('font-size').value = currentSettings.fontSize;
    document.getElementById('opacity-value').textContent = Math.round(currentSettings.opacity * 100) + '%';
    document.getElementById('font-size-value').textContent = currentSettings.fontSize + 'px';
    
    updateChatOpacity(currentSettings.opacity);
    updateChatFontSize(currentSettings.fontSize);
}

// Emojis
function toggleEmojiPanel() {
    emojiPanel.classList.toggle('active');
}

function closeEmojiPanel() {
    emojiPanel.classList.remove('active');
}

function insertEmoji(event) {
    const emoji = event.target.dataset.emoji;
    chatInput.value += emoji;
    chatInput.focus();
    closeEmojiPanel();
}

// Cerrar todos los paneles
function closeAllPanels() {
    closeSettings();
    closeEmojiPanel();
    closeSuggestions();
}

// Notificaciones
function showNotification(notification) {
    const notifDiv = document.createElement('div');
    notifDiv.className = `notification ${notification.type || 'info'}`;
    
    if (notification.title) {
        const titleDiv = document.createElement('div');
        titleDiv.className = 'notification-title';
        titleDiv.textContent = notification.title;
        notifDiv.appendChild(titleDiv);
    }
    
    const messageDiv = document.createElement('div');
    messageDiv.className = 'notification-message';
    messageDiv.textContent = notification.message;
    notifDiv.appendChild(messageDiv);
    
    notificationsContainer.appendChild(notifDiv);
    
    // Auto-remove después de 5 segundos
    setTimeout(() => {
        if (notifDiv.parentNode) {
            notifDiv.style.animation = 'slideOutRight 0.3s ease-out';
            setTimeout(() => {
                notificationsContainer.removeChild(notifDiv);
            }, 300);
        }
    }, 5000);
}

// Sonidos
function playSound(soundName) {
    if (!currentSettings.enableSounds) return;
    
    fetch(`https://${GetParentResourceName()}/playSound`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            sound: soundName,
            soundSet: 'HUD_FRONTEND_DEFAULT_SOUNDSET'
        })
    });
}

// Utilidad para obtener el nombre del recurso
function GetParentResourceName() {
    return window.location.hostname === '' ? 'qb-advancedchat' : window.location.hostname;
}

// Efectos especiales
function shakeChat() {
    chatContainer.classList.add('shake');
    setTimeout(() => {
        chatContainer.classList.remove('shake');
    }, 500);
}

// Exportar funciones globales para debugging
window.chatDebug = {
    addTestMessage: () => {
        addMessage({
            author: 'Test User',
            message: 'Este es un mensaje de prueba',
            command: 'say',
            color: '#ffffff',
            timestamp: new Date().toLocaleTimeString(),
            playerId: 1
        });
    },
    clearMessages,
    showNotification: (msg) => showNotification({ message: msg, type: 'info' }),
    shakeChat
};