Config = {}

-- Configuración general
Config.Debug = false
Config.MaxMessageLength = 200
Config.MaxHistoryMessages = 100
Config.ChatFadeTime = 300000 -- 5 minutos
Config.EnableSounds = true
Config.EnableAnimations = true

-- Configuración de canales
Config.Channels = {
    ['local'] = {
        name = 'Local',
        color = '#ffffff',
        range = 15.0,
        command = 'local',
        description = 'Chat local (15m de rango)'
    },
    ['global'] = {
        name = 'Global',
        color = '#00ff00',
        range = 0.0,
        command = 'global',
        description = 'Chat global (todo el servidor)'
    },
    ['ooc'] = {
        name = 'OOC',
        color = '#ffaa00',
        range = 0.0,
        command = 'ooc',
        description = 'Out of Character (OOC)'
    },
    ['me'] = {
        name = 'Acción',
        color = '#ff69b4',
        range = 15.0,
        command = 'me',
        description = 'Acción de personaje (/me)'
    },
    ['do'] = {
        name = 'Descripción',
        color = '#87ceeb',
        range = 15.0,
        command = 'do',
        description = 'Descripción de entorno (/do)'
    },
    ['admin'] = {
        name = 'Admin',
        color = '#ff0000',
        range = 0.0,
        command = 'admin',
        description = 'Chat de administradores',
        permission = 'admin'
    },
    ['police'] = {
        name = 'Policía',
        color = '#0066cc',
        range = 0.0,
        command = 'police',
        description = 'Chat de policía',
        permission = 'police'
    },
    ['ems'] = {
        name = 'EMS',
        color = '#ff4444',
        range = 0.0,
        command = 'ems',
        description = 'Chat de EMS',
        permission = 'ems'
    },
    ['mechanic'] = {
        name = 'Mecánico',
        color = '#ffa500',
        range = 0.0,
        command = 'mechanic',
        description = 'Chat de mecánicos',
        permission = 'mechanic'
    }
}

-- Configuración de comandos
Config.Commands = {
    ['chat'] = {
        description = 'Abrir/cerrar el chat',
        usage = '/chat'
    },
    ['clear'] = {
        description = 'Limpiar el historial del chat',
        usage = '/clear'
    },
    ['mute'] = {
        description = 'Silenciar a un jugador',
        usage = '/mute [id] [tiempo]',
        permission = 'admin'
    },
    ['unmute'] = {
        description = 'Desilenciar a un jugador',
        usage = '/unmute [id]',
        permission = 'admin'
    }
}

-- Configuración de sonidos
Config.Sounds = {
    message = 'message.ogg',
    mention = 'mention.ogg',
    error = 'error.ogg'
}

-- Configuración de animaciones
Config.Animations = {
    typing = {
        dict = 'anim@mp_player_intcelebrationmale@type_it_up',
        anim = 'type_it_up',
        flag = 49
    }
}

-- Configuración de colores por rango
Config.RankColors = {
    ['user'] = '#ffffff',
    ['mod'] = '#00ff00',
    ['admin'] = '#ff0000',
    ['owner'] = '#ff00ff'
}

-- Configuración de emojis
Config.Emojis = {
    [':)'] = '😊',
    [':('] = '😢',
    [':D'] = '😃',
    [':P'] = '😛',
    [':o'] = '😮',
    [':|'] = '😐',
    [':/'] = '😕',
    [':*'] = '😘',
    ['<3'] = '❤️',
    [':thumbsup:'] = '👍',
    [':thumbsdown:'] = '👎',
    [':fire:'] = '🔥',
    [':100:'] = '💯',
    [':ok:'] = '👌',
    [':clap:'] = '👏'
}