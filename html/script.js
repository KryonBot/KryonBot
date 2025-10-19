// Variables globales
let isOpen = false;
let currentChannel = 'local';
let messageHistory = [];
let historyIndex = 0;
let selectedSuggestion = -1;
let playerData = {};
let settings = {
    soundEnabled: true,
    animationsEnabled: true,
    notificationsEnabled: true,
    theme: 'dark'
};

// Elementos DOM
const chatContainer = document.getElementById('chat-container');
const messagesList = document.getElementById('messages-list');
const messageInput = document.getElementById('message-input');
const sendBtn = document.getElementById('send-btn');
const currentChannelSpan = document.getElementById('current-channel');
const suggestionsDiv = document.getElementById('suggestions');
const playerNameSpan = document.getElementById('player-name');
const playerJobSpan = document.getElementById('player-job');
const messageCountSpan = document.getElementById('message-count');
const notificationsDiv = document.getElementById('notifications');

// Inicialización
document.addEventListener('DOMContentLoaded', function() {
    initializeChat();
    loadSettings();
    setupEventListeners();
});

// Función de inicialización
function initializeChat() {
    // Cargar configuración guardada
    loadSettings();
    
    // Aplicar tema
    applyTheme(settings.theme);
    
    // Configurar canales disponibles
    updateAvailableChannels();
    
    // Configurar contador de caracteres
    updateCharacterCount();
}

// Configurar event listeners
function setupEventListeners() {
    // Botones de control
    document.getElementById('minimize-btn').addEventListener('click', toggleMinimize);
    document.getElementById('close-btn').addEventListener('click', closeChat);
    
    // Tabs de canales
    document.querySelectorAll('.tab').forEach(tab => {
        tab.addEventListener('click', () => changeChannel(tab.dataset.channel));
    });
    
    // Input de mensaje
    messageInput.addEventListener('keydown', handleKeyDown);
    messageInput.addEventListener('input', handleInput);
    messageInput.addEventListener('focus', showSuggestions);
    messageInput.addEventListener('blur', hideSuggestions);
    
    // Botón de envío
    sendBtn.addEventListener('click', sendMessage);
    
    // Configuración
    document.getElementById('save-settings').addEventListener('click', saveSettings);
    document.getElementById('cancel-settings').addEventListener('click', closeSettings);
    document.getElementById('close-settings').addEventListener('click', closeSettings);
}

// Manejar teclas
function handleKeyDown(e) {
    switch(e.key) {
        case 'Enter':
            e.preventDefault();
            if (selectedSuggestion >= 0) {
                selectSuggestion(selectedSuggestion);
            } else {
                sendMessage();
            }
            break;
        case 'Escape':
            hideSuggestions();
            break;
        case 'ArrowUp':
            e.preventDefault();
            navigateHistory('up');
            break;
        case 'ArrowDown':
            e.preventDefault();
            navigateHistory('down');
            break;
        case 'Tab':
            e.preventDefault();
            if (suggestionsDiv.children.length > 0) {
                navigateSuggestions(e.shiftKey ? 'up' : 'down');
            }
            break;
    }
}

// Manejar input
function handleInput() {
    updateCharacterCount();
    if (messageInput.value.length > 0) {
        showSuggestions();
    } else {
        hideSuggestions();
    }
}

// Actualizar contador de caracteres
function updateCharacterCount() {
    const count = messageInput.value.length;
    messageCountSpan.textContent = `${count}/200`;
    
    if (count > 180) {
        messageCountSpan.style.color = 'var(--warning-color)';
    } else if (count > 200) {
        messageCountSpan.style.color = 'var(--error-color)';
    } else {
        messageCountSpan.style.color = 'var(--text-muted)';
    }
}

// Cambiar canal
function changeChannel(channel) {
    if (!isChannelAvailable(channel)) return;
    
    currentChannel = channel;
    currentChannelSpan.textContent = getChannelName(channel);
    
    // Actualizar tabs
    document.querySelectorAll('.tab').forEach(tab => {
        tab.classList.toggle('active', tab.dataset.channel === channel);
    });
    
    // Limpiar input
    messageInput.value = '';
    hideSuggestions();
    updateCharacterCount();
    
    // Enfocar input
    messageInput.focus();
}

// Verificar si un canal está disponible
function isChannelAvailable(channel) {
    const tab = document.querySelector(`[data-channel="${channel}"]`);
    return !tab.classList.contains('admin-only') && !tab.classList.contains('job-only') || 
           tab.classList.contains('available');
}

// Obtener nombre del canal
function getChannelName(channel) {
    const channelNames = {
        'local': 'Local',
        'global': 'Global',
        'ooc': 'OOC',
        'me': 'Acción',
        'do': 'Descripción',
        'admin': 'Admin',
        'police': 'Policía',
        'ems': 'EMS',
        'mechanic': 'Mecánico'
    };
    return channelNames[channel] || channel;
}

// Enviar mensaje
function sendMessage() {
    const message = messageInput.value.trim();
    if (!message) return;
    
    // Guardar en historial
    saveToHistory(message);
    
    // Enviar al cliente
    if (window.invokeNative) {
        window.invokeNative('sendNUICallback', JSON.stringify({
            type: 'sendMessage',
            data: {
                channel: currentChannel,
                message: message
            }
        }));
    }
    
    // Limpiar input
    messageInput.value = '';
    hideSuggestions();
    updateCharacterCount();
}

// Mostrar sugerencias
function showSuggestions() {
    const input = messageInput.value;
    if (!input || input.length < 1) {
        hideSuggestions();
        return;
    }
    
    // Simular sugerencias (en el juego real vendrían del cliente)
    const suggestions = getSuggestions(input);
    displaySuggestions(suggestions);
}

// Obtener sugerencias
function getSuggestions(input) {
    const suggestions = [];
    const inputLower = input.toLowerCase();
    
    // Comandos
    const commands = [
        { command: 'local', description: 'Chat local (15m de rango)', usage: '/local [mensaje]' },
        { command: 'global', description: 'Chat global', usage: '/global [mensaje]' },
        { command: 'ooc', description: 'Out of Character', usage: '/ooc [mensaje]' },
        { command: 'me', description: 'Acción de personaje', usage: '/me [acción]' },
        { command: 'do', description: 'Descripción de entorno', usage: '/do [descripción]' },
        { command: 'clear', description: 'Limpiar chat', usage: '/clear' },
        { command: 'chat', description: 'Abrir/cerrar chat', usage: '/chat' }
    ];
    
    commands.forEach(cmd => {
        if (cmd.command.toLowerCase().includes(inputLower)) {
            suggestions.push({
                type: 'command',
                command: cmd.command,
                description: cmd.description,
                usage: cmd.usage
            });
        }
    });
    
    // Menciones (simuladas)
    if (input.startsWith('@')) {
        const players = [
            { name: 'John_Doe', id: 1 },
            { name: 'Jane_Smith', id: 2 },
            { name: 'Mike_Johnson', id: 3 }
        ];
        
        players.forEach(player => {
            if (player.name.toLowerCase().includes(input.substring(1).toLowerCase())) {
                suggestions.push({
                    type: 'mention',
                    command: '@' + player.name,
                    description: `Mencionar a ${player.name}`,
                    usage: '@' + player.name + ' [mensaje]'
                });
            }
        });
    }
    
    return suggestions.slice(0, 5); // Máximo 5 sugerencias
}

// Mostrar sugerencias en UI
function displaySuggestions(suggestions) {
    if (suggestions.length === 0) {
        hideSuggestions();
        return;
    }
    
    suggestionsDiv.innerHTML = '';
    suggestions.forEach((suggestion, index) => {
        const item = document.createElement('div');
        item.className = 'suggestion-item';
        item.innerHTML = `
            <div class="suggestion-command">${suggestion.command}</div>
            <div class="suggestion-description">${suggestion.description}</div>
        `;
        item.addEventListener('click', () => selectSuggestion(index));
        suggestionsDiv.appendChild(item);
    });
    
    suggestionsDiv.classList.remove('hidden');
    selectedSuggestion = -1;
}

// Seleccionar sugerencia
function selectSuggestion(index) {
    const suggestions = suggestionsDiv.querySelectorAll('.suggestion-item');
    if (suggestions[index]) {
        const command = suggestions[index].querySelector('.suggestion-command').textContent;
        messageInput.value = command + ' ';
        messageInput.focus();
        hideSuggestions();
    }
}

// Navegar sugerencias
function navigateSuggestions(direction) {
    const suggestions = suggestionsDiv.querySelectorAll('.suggestion-item');
    if (suggestions.length === 0) return;
    
    // Remover selección anterior
    suggestions.forEach(s => s.classList.remove('selected'));
    
    if (direction === 'down') {
        selectedSuggestion = (selectedSuggestion + 1) % suggestions.length;
    } else {
        selectedSuggestion = selectedSuggestion <= 0 ? suggestions.length - 1 : selectedSuggestion - 1;
    }
    
    suggestions[selectedSuggestion].classList.add('selected');
}

// Ocultar sugerencias
function hideSuggestions() {
    suggestionsDiv.classList.add('hidden');
    selectedSuggestion = -1;
}

// Navegar historial
function navigateHistory(direction) {
    if (messageHistory.length === 0) return;
    
    if (direction === 'up' && historyIndex > 0) {
        historyIndex--;
        messageInput.value = messageHistory[historyIndex];
    } else if (direction === 'down' && historyIndex < messageHistory.length) {
        historyIndex++;
        messageInput.value = historyIndex < messageHistory.length ? messageHistory[historyIndex] : '';
    }
    
    updateCharacterCount();
}

// Guardar en historial
function saveToHistory(message) {
    if (message && message !== messageHistory[messageHistory.length - 1]) {
        messageHistory.push(message);
        if (messageHistory.length > 50) {
            messageHistory.shift();
        }
    }
    historyIndex = messageHistory.length;
}

// Agregar mensaje al chat
function addMessage(messageData) {
    const messageElement = createMessageElement(messageData);
    messagesList.appendChild(messageElement);
    
    // Scroll al final
    messagesList.scrollTop = messagesList.scrollHeight;
    
    // Efecto de sonido
    if (settings.soundEnabled) {
        playSound('message');
    }
    
    // Animación
    if (settings.animationsEnabled) {
        messageElement.classList.add('fade-in');
    }
}

// Crear elemento de mensaje
function createMessageElement(data) {
    const messageDiv = document.createElement('div');
    messageDiv.className = 'message';
    
    const channelName = getChannelName(data.channel);
    const timestamp = new Date(data.timestamp).toLocaleTimeString('es-ES', {
        hour: '2-digit',
        minute: '2-digit'
    });
    
    messageDiv.innerHTML = `
        <div class="message-header">
            <span class="message-channel" style="color: ${data.color}">${channelName}</span>
            <span class="message-timestamp">${timestamp}</span>
        </div>
        <div class="message-player rank-${data.rank}" style="color: ${data.rankColor}">
            ${data.playerName}
        </div>
        <div class="message-content">${data.message}</div>
    `;
    
    return messageDiv;
}

// Limpiar chat
function clearChat() {
    messagesList.innerHTML = '';
    messageHistory = [];
    historyIndex = 0;
}

// Toggle minimizar
function toggleMinimize() {
    chatContainer.classList.toggle('minimized');
}

// Cerrar chat
function closeChat() {
    isOpen = false;
    chatContainer.classList.add('hidden');
    
    if (window.invokeNative) {
        window.invokeNative('sendNUICallback', JSON.stringify({
            type: 'closeChat',
            data: {}
        }));
    }
}

// Abrir chat
function openChat() {
    isOpen = true;
    chatContainer.classList.remove('hidden');
    messageInput.focus();
}

// Actualizar información del jugador
function updatePlayerInfo(data) {
    playerData = data;
    playerNameSpan.textContent = data.name || 'Jugador';
    playerJobSpan.textContent = data.job || 'Sin trabajo';
    
    // Actualizar canales disponibles
    updateAvailableChannels();
}

// Actualizar canales disponibles
function updateAvailableChannels() {
    document.querySelectorAll('.tab').forEach(tab => {
        const channel = tab.dataset.channel;
        const isAdmin = playerData.rank === 'admin' || playerData.rank === 'owner';
        const isPolice = playerData.job === 'Policía';
        const isEMS = playerData.job === 'EMS';
        const isMechanic = playerData.job === 'Mecánico';
        
        if (tab.classList.contains('admin-only')) {
            tab.classList.toggle('available', isAdmin);
        } else if (tab.classList.contains('job-only')) {
            const isAvailable = (channel === 'police' && isPolice) ||
                              (channel === 'ems' && isEMS) ||
                              (channel === 'mechanic' && isMechanic);
            tab.classList.toggle('available', isAvailable);
        }
    });
}

// Mostrar notificación
function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    notification.textContent = message;
    
    notificationsDiv.appendChild(notification);
    
    // Auto-remover después de 5 segundos
    setTimeout(() => {
        notification.remove();
    }, 5000);
}

// Reproducir sonido
function playSound(type) {
    // En el juego real, esto se manejaría a través del cliente
    console.log(`Playing sound: ${type}`);
}

// Cargar configuración
function loadSettings() {
    const saved = localStorage.getItem('chatSettings');
    if (saved) {
        settings = { ...settings, ...JSON.parse(saved) };
    }
}

// Guardar configuración
function saveSettings() {
    localStorage.setItem('chatSettings', JSON.stringify(settings));
    closeSettings();
    showNotification('Configuración guardada', 'success');
}

// Cerrar configuración
function closeSettings() {
    document.getElementById('settings-modal').classList.add('hidden');
}

// Aplicar tema
function applyTheme(theme) {
    document.body.className = theme;
}

// Event listeners para comunicación con el cliente
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.type) {
        case 'openChat':
            openChat();
            if (data.history) {
                data.history.forEach(msg => addMessage(msg));
            }
            if (data.playerData) {
                updatePlayerInfo(data.playerData);
            }
            break;
            
        case 'closeChat':
            closeChat();
            break;
            
        case 'addMessage':
            addMessage(data.message);
            break;
            
        case 'clearChat':
            clearChat();
            break;
            
        case 'updatePlayerInfo':
            updatePlayerInfo(data.playerData);
            break;
            
        case 'showNotification':
            showNotification(data.message, data.notificationType);
            break;
    }
});

// Prevenir que el chat se cierre al hacer clic en él
chatContainer.addEventListener('click', function(e) {
    e.stopPropagation();
});

// Cerrar sugerencias al hacer clic fuera
document.addEventListener('click', function(e) {
    if (!e.target.closest('.input-container')) {
        hideSuggestions();
    }
});