local QBCore = exports['qb-core']:GetCoreObject()

-- Variables globales
local playerSpamData = {}
local mutedPlayers = {}

-- Función para obtener el rango del jugador
local function GetPlayerRank(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return 0 end
    
    local permission = QBCore.Functions.GetPermission(source)
    return Config.QBRanks[permission] or 0
end

-- Función para verificar permisos
local function HasPermission(source, requiredPermission)
    local playerRank = GetPlayerRank(source)
    local requiredRank = Config.Permissions[requiredPermission] or 0
    return playerRank >= requiredRank
end

-- Sistema anti-spam
local function CheckSpam(source)
    if not Config.AntiSpam.enabled then return false end
    
    local currentTime = GetGameTimer()
    local playerId = tostring(source)
    
    if not playerSpamData[playerId] then
        playerSpamData[playerId] = {
            messages = {},
            lastMessage = 0
        }
    end
    
    local playerData = playerSpamData[playerId]
    
    -- Limpiar mensajes antiguos
    for i = #playerData.messages, 1, -1 do
        if currentTime - playerData.messages[i] > Config.AntiSpam.interval then
            table.remove(playerData.messages, i)
        end
    end
    
    -- Verificar si excede el límite
    if #playerData.messages >= Config.AntiSpam.maxMessages then
        return true
    end
    
    -- Agregar mensaje actual
    table.insert(playerData.messages, currentTime)
    return false
end

-- Función para aplicar castigo por spam
local function PunishSpammer(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    if Config.AntiSpam.punishment == 'mute' then
        mutedPlayers[source] = true
        TriggerClientEvent('chat:addMessage', source, {
            color = Config.Colors.error,
            multiline = false,
            args = {'[SISTEMA]', 'Has sido silenciado por spam. Contacta a un administrador.'}
        })
        
        -- Unmute después de 5 minutos
        SetTimeout(300000, function()
            mutedPlayers[source] = nil
            TriggerClientEvent('chat:addMessage', source, {
                color = Config.Colors.success,
                multiline = false,
                args = {'[SISTEMA]', 'Tu silencio ha sido levantado.'}
            })
        end)
    elseif Config.AntiSpam.punishment == 'kick' then
        DropPlayer(source, 'Expulsado por spam en el chat')
    end
end

-- Función para enviar mensaje
local function SendMessage(source, command, message, targetPlayers)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local commandConfig = Config.Commands[command]
    if not commandConfig then return end
    
    local playerName = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
    local playerId = Player.PlayerData.source
    
    local messageData = {
        source = source,
        author = playerName,
        message = message,
        command = command,
        color = commandConfig.color,
        prefix = commandConfig.prefix,
        timestamp = os.date(Config.Enable24HourFormat and '%H:%M' or '%I:%M %p'),
        playerId = playerId
    }
    
    if targetPlayers then
        for _, target in ipairs(targetPlayers) do
            TriggerClientEvent('qb-chat:receiveMessage', target, messageData)
        end
    else
        TriggerClientEvent('qb-chat:receiveMessage', -1, messageData)
    end
end

-- Función para obtener jugadores en rango
local function GetPlayersInRange(source, range)
    if range == 0 then return nil end -- Global
    
    local players = {}
    local sourceCoords = GetEntityCoords(GetPlayerPed(source))
    
    for _, playerId in ipairs(GetPlayers()) do
        local targetCoords = GetEntityCoords(GetPlayerPed(playerId))
        local distance = #(sourceCoords - targetCoords)
        
        if distance <= range then
            table.insert(players, tonumber(playerId))
        end
    end
    
    return players
end

-- Registrar comandos dinámicamente
for command, config in pairs(Config.Commands) do
    QBCore.Commands.Add(command, config.description, {{name = 'message', help = 'Mensaje'}}, false, function(source, args)
        -- Verificar si el jugador está silenciado
        if mutedPlayers[source] then
            TriggerClientEvent('QBCore:Notify', source, 'Estás silenciado y no puedes escribir en el chat', 'error')
            return
        end
        
        -- Verificar permisos
        if not HasPermission(source, config.permission) then
            TriggerClientEvent('QBCore:Notify', source, 'No tienes permisos para usar este comando', 'error')
            return
        end
        
        -- Verificar spam
        if CheckSpam(source) then
            PunishSpammer(source)
            return
        end
        
        local message = table.concat(args, ' ')
        if message == '' then
            TriggerClientEvent('QBCore:Notify', source, 'Debes escribir un mensaje', 'error')
            return
        end
        
        -- Comando especial try (éxito/fallo aleatorio)
        if command == 'try' then
            local success = math.random(1, 2) == 1
            local result = success and '(Éxito)' or '(Fallo)'
            message = message .. ' ' .. result
        end
        
        -- Obtener jugadores objetivo
        local targetPlayers = GetPlayersInRange(source, config.range)
        
        -- Enviar mensaje
        SendMessage(source, command, message, targetPlayers)
        
        -- Log para administradores
        print(string.format('[CHAT] %s (%d) - /%s: %s', GetPlayerName(source), source, command, message))
    end, config.permission)
end

-- Comando para silenciar jugadores (solo admins)
QBCore.Commands.Add('mute', 'Silenciar a un jugador', {{name = 'id', help = 'ID del jugador'}, {name = 'tiempo', help = 'Tiempo en minutos (opcional)'}}, true, function(source, args)
    local targetId = tonumber(args[1])
    local time = tonumber(args[2]) or 0
    
    if not targetId then
        TriggerClientEvent('QBCore:Notify', source, 'ID de jugador inválido', 'error')
        return
    end
    
    local targetPlayer = QBCore.Functions.GetPlayer(targetId)
    if not targetPlayer then
        TriggerClientEvent('QBCore:Notify', source, 'Jugador no encontrado', 'error')
        return
    end
    
    mutedPlayers[targetId] = true
    
    TriggerClientEvent('QBCore:Notify', source, string.format('Has silenciado a %s', GetPlayerName(targetId)), 'success')
    TriggerClientEvent('QBCore:Notify', targetId, 'Has sido silenciado por un administrador', 'error')
    
    if time > 0 then
        SetTimeout(time * 60000, function()
            mutedPlayers[targetId] = nil
            TriggerClientEvent('QBCore:Notify', targetId, 'Tu silencio ha sido levantado', 'success')
        end)
    end
end, 'admin')

-- Comando para quitar silencio
QBCore.Commands.Add('unmute', 'Quitar silencio a un jugador', {{name = 'id', help = 'ID del jugador'}}, true, function(source, args)
    local targetId = tonumber(args[1])
    
    if not targetId then
        TriggerClientEvent('QBCore:Notify', source, 'ID de jugador inválido', 'error')
        return
    end
    
    if not mutedPlayers[targetId] then
        TriggerClientEvent('QBCore:Notify', source, 'Este jugador no está silenciado', 'error')
        return
    end
    
    mutedPlayers[targetId] = nil
    
    TriggerClientEvent('QBCore:Notify', source, string.format('Has quitado el silencio a %s', GetPlayerName(targetId)), 'success')
    TriggerClientEvent('QBCore:Notify', targetId, 'Tu silencio ha sido levantado', 'success')
end, 'admin')

-- Comando para limpiar chat
QBCore.Commands.Add('clearchat', 'Limpiar el chat', {}, false, function(source, args)
    TriggerClientEvent('qb-chat:clearChat', source)
    TriggerClientEvent('QBCore:Notify', source, 'Chat limpiado', 'success')
end, 'user')

-- Comando para toggle del chat
QBCore.Commands.Add('togglechat', 'Mostrar/ocultar chat', {}, false, function(source, args)
    TriggerClientEvent('qb-chat:toggleChat', source)
end, 'user')

-- Evento cuando un jugador se desconecta
AddEventHandler('playerDropped', function()
    local source = source
    playerSpamData[tostring(source)] = nil
    mutedPlayers[source] = nil
end)

-- Comando de ayuda
QBCore.Commands.Add('chathelp', 'Mostrar ayuda del chat', {}, false, function(source, args)
    local helpText = '^3=== COMANDOS DE CHAT DISPONIBLES ===^7\n'
    
    for command, config in pairs(Config.Commands) do
        if HasPermission(source, config.permission) then
            helpText = helpText .. string.format('^2/%s^7 - %s\n', command, config.description)
        end
    end
    
    helpText = helpText .. '\n^3=== COMANDOS ADICIONALES ===^7\n'
    helpText = helpText .. '^2/clearchat^7 - Limpiar tu chat\n'
    helpText = helpText .. '^2/togglechat^7 - Mostrar/ocultar chat\n'
    
    if HasPermission(source, 'admin') then
        helpText = helpText .. '^2/mute [id]^7 - Silenciar jugador\n'
        helpText = helpText .. '^2/unmute [id]^7 - Quitar silencio\n'
    end
    
    TriggerClientEvent('chat:addMessage', source, {
        color = Config.Colors.info,
        multiline = true,
        args = {'[AYUDA]', helpText}
    })
end, 'user')

-- Evento para chat local
RegisterNetEvent('qb-chat:sendLocalMessage', function(message)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    -- Verificar si el jugador está silenciado
    if mutedPlayers[source] then
        TriggerClientEvent('QBCore:Notify', source, 'Estás silenciado y no puedes escribir en el chat', 'error')
        return
    end
    
    -- Verificar spam
    if CheckSpam(source) then
        PunishSpammer(source)
        return
    end
    
    local playerName = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
    local playerCoords = GetEntityCoords(GetPlayerPed(source))
    
    -- Obtener jugadores cercanos (20 metros para chat local)
    local nearbyPlayers = {}
    for _, playerId in ipairs(GetPlayers()) do
        local targetCoords = GetEntityCoords(GetPlayerPed(playerId))
        local distance = #(playerCoords - targetCoords)
        
        if distance <= 20.0 then
            table.insert(nearbyPlayers, tonumber(playerId))
        end
    end
    
    local messageData = {
        source = source,
        author = playerName,
        message = message,
        command = 'say',
        color = '#FFFFFF',
        prefix = '',
        timestamp = os.date(Config.Enable24HourFormat and '%H:%M' or '%I:%M %p'),
        playerId = Player.PlayerData.source
    }
    
    for _, target in ipairs(nearbyPlayers) do
        TriggerClientEvent('qb-chat:receiveMessage', target, messageData)
    end
    
    -- Log para administradores
    print(string.format('[CHAT] %s (%d) - Local: %s', GetPlayerName(source), source, message))
end)