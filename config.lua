Config = {}

-- Configuración general del chat
Config.MaxMessages = 100 -- Máximo número de mensajes en pantalla
Config.MessageTimeout = 10000 -- Tiempo en ms que permanece el mensaje (10 segundos)
Config.EnableSounds = true -- Habilitar sonidos del chat
Config.EnableTimestamps = true -- Mostrar timestamps en mensajes
Config.Enable24HourFormat = false -- Formato de 12 o 24 horas

-- Configuración de comandos
Config.Commands = {
    -- Comandos básicos
    ['ooc'] = {
        description = 'Mensaje fuera de personaje',
        color = '#B0BEC5',
        prefix = '[OOC]',
        range = 0, -- 0 = global
        permission = 'user'
    },
    ['me'] = {
        description = 'Acción en tercera persona',
        color = '#E1BEE7',
        prefix = '*',
        range = 20.0,
        permission = 'user'
    },
    ['do'] = {
        description = 'Descripción del entorno',
        color = '#81C784',
        prefix = '*',
        range = 20.0,
        permission = 'user'
    },
    ['try'] = {
        description = 'Intento de acción (éxito/fallo aleatorio)',
        color = '#FFB74D',
        prefix = '*',
        range = 20.0,
        permission = 'user'
    },
    ['whisper'] = {
        description = 'Susurrar a alguien cercano',
        color = '#90A4AE',
        prefix = '[Susurro]',
        range = 3.0,
        permission = 'user'
    },
    ['shout'] = {
        description = 'Gritar',
        color = '#F44336',
        prefix = '[Grito]',
        range = 50.0,
        permission = 'user'
    },
    -- Comandos de administración
    ['a'] = {
        description = 'Chat de administradores',
        color = '#F44336',
        prefix = '[ADMIN]',
        range = 0,
        permission = 'admin'
    },
    ['announce'] = {
        description = 'Anuncio global',
        color = '#2196F3',
        prefix = '[ANUNCIO]',
        range = 0,
        permission = 'admin'
    }
}

-- Configuración de permisos
Config.Permissions = {
    ['user'] = 0,
    ['mod'] = 1,
    ['admin'] = 2,
    ['god'] = 3
}

-- Configuración de rangos de QBCore
Config.QBRanks = {
    ['user'] = 0,
    ['helper'] = 1,
    ['moderator'] = 2,
    ['admin'] = 3,
    ['god'] = 4
}

-- Colores predefinidos
Config.Colors = {
    ['default'] = '#FFFFFF',
    ['system'] = '#FFD700',
    ['error'] = '#FF6B6B',
    ['success'] = '#4ECDC4',
    ['info'] = '#45B7D1',
    ['warning'] = '#FFA07A'
}

-- Configuración de filtros
Config.EnableProfanityFilter = false -- Filtro de palabras ofensivas
Config.ProfanityWords = {
    -- Agrega palabras que quieras filtrar
}

-- Configuración de spam
Config.AntiSpam = {
    enabled = true,
    maxMessages = 5, -- Máximo mensajes por intervalo
    interval = 10000, -- Intervalo en ms (10 segundos)
    punishment = 'mute' -- 'mute', 'kick', 'ban'
}