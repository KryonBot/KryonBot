local QBCore = exports['qb-core']:GetCoreObject()

-- Comando para silenciar jugador
QBCore.Commands.Add('mute', 'Silenciar a un jugador', {
    {name = 'id', help = 'ID del jugador'},
    {name = 'tiempo', help = 'Tiempo en minutos'}
}, true, function(source, args)
    local targetId = tonumber(args[1])
    local duration = tonumber(args[2]) or 10
    
    if not targetId then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "ID de jugador inválido"}
        })
        return
    end
    
    if duration < 1 or duration > 1440 then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "Tiempo inválido (1-1440 minutos)"}
        })
        return
    end
    
    TriggerEvent('chat:mutePlayer', targetId, duration)
end, 'admin')

-- Comando para desilenciar jugador
QBCore.Commands.Add('unmute', 'Desilenciar a un jugador', {
    {name = 'id', help = 'ID del jugador'}
}, true, function(source, args)
    local targetId = tonumber(args[1])
    
    if not targetId then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "ID de jugador inválido"}
        })
        return
    end
    
    TriggerEvent('chat:unmutePlayer', targetId)
end, 'admin')

-- Comando para limpiar chat global
QBCore.Commands.Add('clearchat', 'Limpiar el chat de todos los jugadores', {}, false, function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    if not QBCore.Functions.HasPermission(source, 'admin') then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "No tienes permisos para usar este comando"}
        })
        return
    end
    
    TriggerClientEvent('chat:clear', -1)
    TriggerClientEvent('chat:addMessage', -1, {
        color = {255, 165, 0},
        multiline = true,
        args = {"Sistema", "El chat ha sido limpiado por un administrador"}
    })
end, 'admin')

-- Comando para enviar anuncio
QBCore.Commands.Add('announce', 'Enviar anuncio a todos los jugadores', {
    {name = 'mensaje', help = 'Mensaje del anuncio'}
}, true, function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    if not QBCore.Functions.HasPermission(source, 'admin') then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "No tienes permisos para usar este comando"}
        })
        return
    end
    
    local message = table.concat(args, ' ')
    if message == '' then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "Debes especificar un mensaje"}
        })
        return
    end
    
    TriggerClientEvent('chat:addMessage', -1, {
        color = {255, 215, 0},
        multiline = true,
        args = {"ANUNCIO", message}
    })
end, 'admin')

-- Comando para enviar mensaje privado
QBCore.Commands.Add('pm', 'Enviar mensaje privado', {
    {name = 'id', help = 'ID del jugador'},
    {name = 'mensaje', help = 'Mensaje privado'}
}, true, function(source, args)
    local targetId = tonumber(args[1])
    local message = table.concat(args, ' ', 2)
    
    if not targetId then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "ID de jugador inválido"}
        })
        return
    end
    
    if message == '' then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "Debes especificar un mensaje"}
        })
        return
    end
    
    local Player = QBCore.Functions.GetPlayer(source)
    local TargetPlayer = QBCore.Functions.GetPlayer(targetId)
    
    if not Player or not TargetPlayer then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "Jugador no encontrado"}
        })
        return
    end
    
    local playerName = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
    local targetName = TargetPlayer.PlayerData.charinfo.firstname .. ' ' .. TargetPlayer.PlayerData.charinfo.lastname
    
    -- Enviar al destinatario
    TriggerClientEvent('chat:addMessage', targetId, {
        color = {0, 255, 255},
        multiline = true,
        args = {"[PM] " .. playerName, message}
    })
    
    -- Confirmar al remitente
    TriggerClientEvent('chat:addMessage', source, {
        color = {0, 255, 255},
        multiline = true,
        args = {"[PM] → " .. targetName, message}
    })
end)

-- Comando para reportar jugador
QBCore.Commands.Add('report', 'Reportar a un jugador', {
    {name = 'id', help = 'ID del jugador'},
    {name = 'razón', help = 'Razón del reporte'}
}, true, function(source, args)
    local targetId = tonumber(args[1])
    local reason = table.concat(args, ' ', 2)
    
    if not targetId then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "ID de jugador inválido"}
        })
        return
    end
    
    if reason == '' then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "Debes especificar una razón"}
        })
        return
    end
    
    local Player = QBCore.Functions.GetPlayer(source)
    local TargetPlayer = QBCore.Functions.GetPlayer(targetId)
    
    if not Player or not TargetPlayer then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "Jugador no encontrado"}
        })
        return
    end
    
    local playerName = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
    local targetName = TargetPlayer.PlayerData.charinfo.firstname .. ' ' .. TargetPlayer.PlayerData.charinfo.lastname
    
    -- Notificar a administradores
    for _, adminId in pairs(QBCore.Functions.GetPlayers()) do
        if QBCore.Functions.HasPermission(adminId, 'admin') then
            TriggerClientEvent('chat:addMessage', adminId, {
                color = {255, 0, 0},
                multiline = true,
                args = {"[REPORTE]", string.format("%s reportó a %s: %s", playerName, targetName, reason)}
            })
        end
    end
    
    -- Confirmar al remitente
    TriggerClientEvent('chat:addMessage', source, {
        color = {0, 255, 0},
        multiline = true,
        args = {"Sistema", "Reporte enviado a los administradores"}
    })
end)

-- Comando para obtener lista de jugadores
QBCore.Commands.Add('players', 'Lista de jugadores conectados', {}, false, function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local players = QBCore.Functions.GetPlayers()
    local playerList = {}
    
    for _, playerId in pairs(players) do
        local targetPlayer = QBCore.Functions.GetPlayer(playerId)
        if targetPlayer then
            local playerName = targetPlayer.PlayerData.charinfo.firstname .. ' ' .. targetPlayer.PlayerData.charinfo.lastname
            local job = targetPlayer.PlayerData.job.label
            table.insert(playerList, string.format("[%d] %s (%s)", playerId, playerName, job))
        end
    end
    
    TriggerClientEvent('chat:addMessage', source, {
        color = {0, 255, 255},
        multiline = true,
        args = {"Sistema", "Jugadores conectados (" .. #playerList .. "):"}
    })
    
    for _, player in ipairs(playerList) do
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 255, 255},
            multiline = true,
            args = {"", player}
        })
    end
end)

-- Comando para obtener información del servidor
QBCore.Commands.Add('serverinfo', 'Información del servidor', {}, false, function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local players = QBCore.Functions.GetPlayers()
    local uptime = GetGameTimer()
    
    local info = {
        "=== INFORMACIÓN DEL SERVIDOR ===",
        "Jugadores conectados: " .. #players,
        "Tiempo de actividad: " .. math.floor(uptime / 1000 / 60) .. " minutos",
        "Versión del chat: 1.0.0",
        "Estado: Online"
    }
    
    for _, line in ipairs(info) do
        TriggerClientEvent('chat:addMessage', source, {
            color = {0, 255, 255},
            multiline = true,
            args = {"Sistema", line}
        })
    end
end)

-- Comando para cambiar tema del chat
QBCore.Commands.Add('chattema', 'Cambiar tema del chat', {
    {name = 'tema', help = 'Tema (dark/light/auto)'}
}, false, function(source, args)
    local theme = args[1] or 'dark'
    
    if theme ~= 'dark' and theme ~= 'light' and theme ~= 'auto' then
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"Sistema", "Tema inválido. Usa: dark, light o auto"}
        })
        return
    end
    
    TriggerClientEvent('chat:changeTheme', source, theme)
    TriggerClientEvent('chat:addMessage', source, {
        color = {0, 255, 0},
        multiline = true,
        args = {"Sistema", "Tema cambiado a: " .. theme}
    })
end)

-- Comando para obtener ayuda del chat
QBCore.Commands.Add('chathelp', 'Ayuda del sistema de chat', {}, false, function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local help = {
        "=== AYUDA DEL CHAT ===",
        "Comandos básicos:",
        "• /local [mensaje] - Chat local (15m)",
        "• /global [mensaje] - Chat global",
        "• /ooc [mensaje] - Out of Character",
        "• /me [acción] - Acción de personaje",
        "• /do [descripción] - Descripción de entorno",
        "• /pm [id] [mensaje] - Mensaje privado",
        "• /report [id] [razón] - Reportar jugador",
        "• /players - Lista de jugadores",
        "• /serverinfo - Información del servidor",
        "• /chattema [tema] - Cambiar tema",
        "• /chathelp - Mostrar esta ayuda"
    }
    
    if QBCore.Functions.HasPermission(source, 'admin') then
        table.insert(help, "Comandos de administrador:")
        table.insert(help, "• /mute [id] [tiempo] - Silenciar jugador")
        table.insert(help, "• /unmute [id] - Desilenciar jugador")
        table.insert(help, "• /clearchat - Limpiar chat global")
        table.insert(help, "• /announce [mensaje] - Anuncio global")
    end
    
    for _, line in ipairs(help) do
        TriggerClientEvent('chat:addMessage', source, {
            color = {0, 255, 255},
            multiline = true,
            args = {"Sistema", line}
        })
    end
end)