local QBCore = exports['qb-core']:GetCoreObject()
local mutedPlayers = {}
local chatHistory = {}

-- Función para obtener información del jugador
function GetPlayerInfo(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return nil end
    
    local playerData = Player.PlayerData
    return {
        source = source,
        name = playerData.charinfo.firstname .. ' ' .. playerData.charinfo.lastname,
        citizenid = playerData.citizenid,
        job = playerData.job.name,
        jobLabel = playerData.job.label,
        rank = GetPlayerRank(source),
        coords = GetEntityCoords(GetPlayerPed(source))
    }
end

-- Función para obtener el rango del jugador
function GetPlayerRank(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return 'user' end
    
    local playerData = Player.PlayerData
    
    -- Verificar permisos de QBCore
    if QBCore.Functions.HasPermission(source, 'admin') then
        return 'admin'
    elseif QBCore.Functions.HasPermission(source, 'mod') then
        return 'mod'
    else
        return 'user'
    end
end

-- Función para verificar permisos de canal
function HasChannelPermission(source, channel)
    local config = Config.Channels[channel]
    if not config or not config.permission then
        return true
    end
    
    local playerInfo = GetPlayerInfo(source)
    if not playerInfo then return false end
    
    local permissions = {
        ['admin'] = function() return playerInfo.rank == 'admin' or playerInfo.rank == 'owner' end,
        ['police'] = function() return playerInfo.job == 'police' end,
        ['ems'] = function() return playerInfo.job == 'ambulance' end,
        ['mechanic'] = function() return playerInfo.job == 'mechanic' end
    }
    
    return permissions[config.permission] and permissions[config.permission]() or false
end

-- Función para obtener jugadores en rango
function GetPlayersInRange(source, range)
    local playerInfo = GetPlayerInfo(source)
    if not playerInfo then return {} end
    
    local players = {}
    local sourceCoords = playerInfo.coords
    
    for _, player in pairs(QBCore.Functions.GetPlayers()) do
        if player ~= source then
            local targetInfo = GetPlayerInfo(player)
            if targetInfo then
                local distance = #(sourceCoords - targetInfo.coords)
                if distance <= range then
                    table.insert(players, player)
                end
            end
        end
    end
    
    return players
end

-- Función para procesar emojis
function ProcessEmojis(text)
    for emoji, unicode in pairs(Config.Emojis) do
        text = string.gsub(text, emoji, unicode)
    end
    return text
end

-- Función para detectar menciones
function ProcessMentions(text, source)
    local mentionPattern = "@([%w_]+)"
    local processedText = string.gsub(text, mentionPattern, function(mentioned)
        -- Buscar jugador por nombre
        for _, player in pairs(QBCore.Functions.GetPlayers()) do
            local playerInfo = GetPlayerInfo(player)
            if playerInfo and string.find(playerInfo.name:lower(), mentioned:lower()) then
                -- Notificar al jugador mencionado
                TriggerClientEvent('chat:showNotification', player, 'Has sido mencionado en el chat', 'info')
                return "<span class='mention'>@" .. mentioned .. "</span>"
            end
        end
        return "@" .. mentioned
    end)
    return processedText
end

-- Función para formatear mensaje
function FormatMessage(data)
    local playerInfo = GetPlayerInfo(data.source)
    if not playerInfo then return nil end
    
    local config = Config.Channels[data.channel]
    if not config then return nil end
    
    -- Procesar mensaje
    local message = ProcessEmojis(data.message)
    message = ProcessMentions(message, data.source)
    
    return {
        channel = data.channel,
        playerId = data.source,
        playerName = playerInfo.name,
        message = message,
        timestamp = os.time() * 1000,
        color = config.color,
        rank = playerInfo.rank,
        job = playerInfo.jobLabel
    }
end

-- Función para enviar mensaje a jugadores
function SendMessageToPlayers(messageData, targets)
    for _, targetId in ipairs(targets) do
        TriggerClientEvent('chat:receiveMessage', targetId, messageData)
    end
end

-- Función para guardar en historial
function SaveToHistory(messageData)
    table.insert(chatHistory, messageData)
    
    -- Limitar historial
    if #chatHistory > Config.MaxHistoryMessages then
        table.remove(chatHistory, 1)
    end
end

-- Función para verificar si el jugador está silenciado
function IsPlayerMuted(source)
    local muteData = mutedPlayers[source]
    if not muteData then return false end
    
    if os.time() > muteData.expires then
        mutedPlayers[source] = nil
        return false
    end
    
    return true
end

-- Evento principal para enviar mensajes
RegisterNetEvent('chat:sendMessage', function(data)
    local source = source
    local playerInfo = GetPlayerInfo(source)
    
    if not playerInfo then return end
    
    -- Verificar si está silenciado
    if IsPlayerMuted(source) then
        TriggerClientEvent('chat:showNotification', source, 'Estás silenciado y no puedes enviar mensajes', 'error')
        return
    end
    
    -- Verificar permisos del canal
    if not HasChannelPermission(source, data.channel) then
        TriggerClientEvent('chat:showNotification', source, 'No tienes permisos para usar este canal', 'error')
        return
    end
    
    -- Verificar longitud del mensaje
    if string.len(data.message) > Config.MaxMessageLength then
        TriggerClientEvent('chat:showNotification', source, 'El mensaje es demasiado largo', 'error')
        return
    end
    
    -- Formatear mensaje
    local messageData = FormatMessage({
        source = source,
        channel = data.channel,
        message = data.message
    })
    
    if not messageData then return end
    
    -- Determinar destinatarios según el canal
    local targets = {}
    local config = Config.Channels[data.channel]
    
    if config.range > 0 then
        -- Canal de rango (local, me, do)
        targets = GetPlayersInRange(source, config.range)
        table.insert(targets, source) -- Incluir al remitente
    else
        -- Canal global
        if data.channel == 'admin' then
            -- Solo administradores
            for _, player in pairs(QBCore.Functions.GetPlayers()) do
                if HasChannelPermission(player, 'admin') then
                    table.insert(targets, player)
                end
            end
        elseif data.channel == 'police' or data.channel == 'ems' or data.channel == 'mechanic' then
            -- Solo jugadores con el trabajo correspondiente
            for _, player in pairs(QBCore.Functions.GetPlayers()) do
                if HasChannelPermission(player, data.channel) then
                    table.insert(targets, player)
                end
            end
        else
            -- Canal global (todos los jugadores)
            targets = QBCore.Functions.GetPlayers()
        end
    end
    
    -- Enviar mensaje
    SendMessageToPlayers(messageData, targets)
    
    -- Guardar en historial
    SaveToHistory(messageData)
    
    -- Log del mensaje
    if Config.Debug then
        print(string.format("[CHAT] %s (%s): %s", messageData.playerName, data.channel, data.message))
    end
end)

-- Evento para obtener historial
RegisterNetEvent('chat:getHistory', function()
    local source = source
    TriggerClientEvent('chat:receiveHistory', source, chatHistory)
end)

-- Evento para limpiar historial
RegisterNetEvent('chat:clearHistory', function()
    local source = source
    local playerInfo = GetPlayerInfo(source)
    
    if not playerInfo or playerInfo.rank ~= 'admin' then
        TriggerClientEvent('chat:showNotification', source, 'No tienes permisos para limpiar el historial', 'error')
        return
    end
    
    chatHistory = {}
    TriggerClientEvent('chat:showNotification', source, 'Historial del chat limpiado', 'success')
end)

-- Evento para silenciar jugador
RegisterNetEvent('chat:mutePlayer', function(targetId, duration)
    local source = source
    local playerInfo = GetPlayerInfo(source)
    
    if not playerInfo or playerInfo.rank ~= 'admin' then
        TriggerClientEvent('chat:showNotification', source, 'No tienes permisos para silenciar jugadores', 'error')
        return
    end
    
    local targetInfo = GetPlayerInfo(targetId)
    if not targetInfo then
        TriggerClientEvent('chat:showNotification', source, 'Jugador no encontrado', 'error')
        return
    end
    
    local muteTime = duration * 60 -- Convertir minutos a segundos
    mutedPlayers[targetId] = {
        expires = os.time() + muteTime,
        mutedBy = source,
        reason = 'Silenciado por administrador'
    }
    
    TriggerClientEvent('chat:playerMuted', targetId, duration)
    TriggerClientEvent('chat:showNotification', source, string.format('Jugador %s silenciado por %d minutos', targetInfo.name, duration), 'success')
end)

-- Evento para desilenciar jugador
RegisterNetEvent('chat:unmutePlayer', function(targetId)
    local source = source
    local playerInfo = GetPlayerInfo(source)
    
    if not playerInfo or playerInfo.rank ~= 'admin' then
        TriggerClientEvent('chat:showNotification', source, 'No tienes permisos para desilenciar jugadores', 'error')
        return
    end
    
    local targetInfo = GetPlayerInfo(targetId)
    if not targetInfo then
        TriggerClientEvent('chat:showNotification', source, 'Jugador no encontrado', 'error')
        return
    end
    
    mutedPlayers[targetId] = nil
    TriggerClientEvent('chat:playerUnmuted', targetId)
    TriggerClientEvent('chat:showNotification', source, string.format('Jugador %s desilenciado', targetInfo.name), 'success')
end)

-- Evento para obtener información del jugador
RegisterNetEvent('chat:getPlayerInfo', function()
    local source = source
    local playerInfo = GetPlayerInfo(source)
    if playerInfo then
        TriggerClientEvent('chat:updatePlayerInfo', source, playerInfo)
    end
end)

-- Comando para obtener información del chat
QBCore.Commands.Add('chatinfo', 'Información del chat', {}, false, function(source, args)
    local playerInfo = GetPlayerInfo(source)
    if not playerInfo then return end
    
    local info = {
        '=== INFORMACIÓN DEL CHAT ===',
        'Canales disponibles:',
        '• /local - Chat local (15m)',
        '• /global - Chat global',
        '• /ooc - Out of Character',
        '• /me - Acción de personaje',
        '• /do - Descripción de entorno',
        '• /clear - Limpiar chat',
        '• /chat - Abrir/cerrar chat'
    }
    
    if playerInfo.rank == 'admin' then
        table.insert(info, '• /mute [id] [tiempo] - Silenciar jugador')
        table.insert(info, '• /unmute [id] - Desilenciar jugador')
    end
    
    if playerInfo.job == 'police' then
        table.insert(info, '• /police - Chat de policía')
    end
    
    if playerInfo.job == 'ambulance' then
        table.insert(info, '• /ems - Chat de EMS')
    end
    
    if playerInfo.job == 'mechanic' then
        table.insert(info, '• /mechanic - Chat de mecánicos')
    end
    
    for _, line in ipairs(info) do
        TriggerClientEvent('chat:addMessage', source, {
            color = {0, 255, 255},
            multiline = true,
            args = {"Sistema", line}
        })
    end
end)

-- Limpiar jugadores silenciados expirados
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(60000) -- Cada minuto
        
        local currentTime = os.time()
        for playerId, muteData in pairs(mutedPlayers) do
            if currentTime > muteData.expires then
                mutedPlayers[playerId] = nil
                TriggerClientEvent('chat:playerUnmuted', playerId)
            end
        end
    end
end)

-- Evento cuando un jugador se conecta
RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    local source = source
    local playerInfo = GetPlayerInfo(source)
    if playerInfo then
        TriggerClientEvent('chat:updatePlayerInfo', source, playerInfo)
    end
end)

-- Evento cuando un jugador se desconecta
RegisterNetEvent('QBCore:Server:OnPlayerUnload', function()
    local source = source
    mutedPlayers[source] = nil
end)