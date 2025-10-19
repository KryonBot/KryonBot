Config = {}

-- Configuración General
Config.EnableEmojis = true
Config.EnableTimestamps = true
Config.MaxMessages = 50
Config.EnableSuggestions = true
Config.EnableNotifications = true

-- Distancias de proximidad (en unidades del juego)
Config.Distances = {
    whisper = 3.0,      -- /w o /whisper
    normal = 15.0,      -- Chat normal
    shout = 30.0,       -- /s o /shout
    me = 15.0,          -- /me
    do = 15.0,          -- /do
}

-- Configuración de comandos
Config.Commands = {
    -- Comandos de proximidad
    {
        name = "me",
        help = "Acción en primera persona (cercano)",
        color = "#C98FFF",
        icon = "👤",
        proximity = true,
        distance = 15.0
    },
    {
        name = "do",
        help = "Descripción de acción (cercano)",
        color = "#8FCFFF",
        icon = "📝",
        proximity = true,
        distance = 15.0
    },
    {
        name = "ooc",
        help = "Chat fuera de rol (local)",
        color = "#FFAA5A",
        icon = "💭",
        proximity = true,
        distance = 15.0
    },
    {
        name = "w",
        help = "Susurrar (muy cercano)",
        color = "#B8B8B8",
        icon = "🤫",
        proximity = true,
        distance = 3.0
    },
    {
        name = "s",
        help = "Gritar (distancia mayor)",
        color = "#FF5A5A",
        icon = "📢",
        proximity = true,
        distance = 30.0
    },
    
    -- Comandos globales
    {
        name = "tw",
        help = "Enviar un tweet (Twitter)",
        color = "#1DA1F2",
        icon = "🐦",
        global = true
    },
    {
        name = "anuncio",
        help = "Anuncio gubernamental",
        color = "#FFD700",
        icon = "📣",
        global = true,
        permission = "admin"
    },
    {
        name = "ad",
        help = "Anuncio publicitario",
        color = "#32CD32",
        icon = "📰",
        global = true,
        cost = 500
    },
    {
        name = "911",
        help = "Llamada de emergencia (Policía/EMS)",
        color = "#FF0000",
        icon = "🚨",
        job = {"police", "ambulance"}
    },
    {
        name = "311",
        help = "Llamada no-emergencia (Servicios)",
        color = "#4169E1",
        icon = "📞",
        job = {"police", "ambulance", "mechanic"}
    },
    {
        name = "darkweb",
        help = "Chat de la dark web",
        color = "#8B008B",
        icon = "🕸️",
        global = true,
        anonymous = true
    },
    {
        name = "dep",
        help = "Chat del departamento",
        color = "#FFA500",
        icon = "💼",
        job = true
    },
    
    -- Comandos administrativos
    {
        name = "clear",
        help = "Limpiar el chat",
        permission = "user"
    },
    {
        name = "clearall",
        help = "Limpiar el chat de todos",
        color = "#FF6B6B",
        icon = "🗑️",
        permission = "admin"
    }
}

-- Sistema de permisos
Config.Permissions = {
    user = {
        clearOwnChat = true
    },
    mod = {
        clearOwnChat = true,
        seeAllMessages = true
    },
    admin = {
        clearOwnChat = true,
        clearAllChat = true,
        seeAllMessages = true,
        useAnnouncements = true
    }
}

-- Emojis personalizados
Config.Emojis = {
    [":D"] = "😀",
    [":)"] = "🙂",
    [":("] = "☹️",
    [";)"] = "😉",
    ["<3"] = "❤️",
    [":P"] = "😛",
    ["XD"] = "😆",
    [":O"] = "😮",
    [":|"] = "😐",
    [":*"] = "😘"
}

-- Colores predefinidos
Config.Colors = {
    default = "#FFFFFF",
    system = "#FFD700",
    error = "#FF5A5A",
    success = "#5AFF5A",
    info = "#5ACFFF"
}

-- Trabajos con acceso a comandos especiales
Config.Jobs = {
    police = "Policía",
    ambulance = "EMS",
    mechanic = "Mecánico",
    taxi = "Taxista"
}
