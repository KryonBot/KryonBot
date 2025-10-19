-- Sistema de UI para el chat
local isUIOpen = false
local currentChannel = 'local'
local messageHistory = {}
local historyIndex = 0

-- Función para procesar emojis
function ProcessEmojis(text)
    for emoji, unicode in pairs(Config.Emojis) do
        text = string.gsub(text, emoji, unicode)
    end
    return text
end

-- Función para detectar menciones
function ProcessMentions(text, playerName)
    local mentionPattern = "@([%w_]+)"
    local processedText = string.gsub(text, mentionPattern, function(mentioned)
        if mentioned:lower() == playerName:lower() then
            return "<span class='mention'>@" .. mentioned .. "</span>"
        end
        return "@" .. mentioned
    end)
    return processedText
end

-- Función para formatear mensaje
function FormatMessage(data)
    local timestamp = os.date("%H:%M", data.timestamp / 1000)
    local playerName = data.playerName
    local message = ProcessEmojis(data.message)
    local channel = Config.Channels[data.channel]
    local channelName = channel and channel.name or data.channel
    
    -- Aplicar color según el rango
    local rankColor = Config.RankColors[data.rank] or '#ffffff'
    
    return {
        id = data.id,
        timestamp = timestamp,
        channel = channelName,
        playerName = playerName,
        message = message,
        color = data.color,
        rankColor = rankColor,
        rank = data.rank
    }
end

-- Función para obtener sugerencias de comandos
function GetCommandSuggestions(input)
    local suggestions = {}
    local inputLower = input:lower()
    
    for channel, config in pairs(Config.Channels) do
        if string.find(config.command:lower(), inputLower) then
            table.insert(suggestions, {
                command = config.command,
                description = config.description,
                usage = "/" .. config.command .. " [mensaje]"
            })
        end
    end
    
    for command, config in pairs(Config.Commands) do
        if string.find(command:lower(), inputLower) then
            table.insert(suggestions, {
                command = command,
                description = config.description,
                usage = config.usage
            })
        end
    end
    
    return suggestions
end

-- Función para obtener jugadores cercanos
function GetNearbyPlayers()
    local players = {}
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= PlayerId() then
            local targetPed = GetPlayerPed(player)
            local targetCoords = GetEntityCoords(targetPed)
            local distance = #(playerCoords - targetCoords)
            
            if distance <= 15.0 then
                table.insert(players, {
                    id = GetPlayerServerId(player),
                    name = GetPlayerName(player),
                    distance = math.floor(distance)
                })
            end
        end
    end
    
    return players
end

-- Función para mostrar notificación
function ShowNotification(message, type)
    type = type or 'info'
    
    SendNUIMessage({
        type = 'showNotification',
        message = message,
        notificationType = type
    })
end

-- Función para actualizar información del jugador
function UpdatePlayerInfo()
    local playerData = QBCore.Functions.GetPlayerData()
    if not playerData then return end
    
    SendNUIMessage({
        type = 'updatePlayerInfo',
        playerData = {
            name = playerData.charinfo.firstname .. ' ' .. playerData.charinfo.lastname,
            job = playerData.job.label,
            rank = playerData.job.grade.name,
            id = playerData.source
        }
    })
end

-- Función para manejar autocompletado
function HandleAutoComplete(input)
    if not input or input == '' then return {} end
    
    local suggestions = {}
    
    -- Sugerencias de comandos
    local commandSuggestions = GetCommandSuggestions(input)
    for _, suggestion in ipairs(commandSuggestions) do
        table.insert(suggestions, suggestion)
    end
    
    -- Sugerencias de jugadores (si empieza con @)
    if string.sub(input, 1, 1) == '@' then
        local nearbyPlayers = GetNearbyPlayers()
        local searchTerm = string.sub(input, 2):lower()
        
        for _, player in ipairs(nearbyPlayers) do
            if string.find(player.name:lower(), searchTerm) then
                table.insert(suggestions, {
                    command = '@' .. player.name,
                    description = 'Mencionar a ' .. player.name,
                    usage = '@' .. player.name .. ' [mensaje]'
                })
            end
        end
    end
    
    return suggestions
end

-- Función para guardar mensaje en historial
function SaveToHistory(message)
    if message and message ~= '' then
        table.insert(messageHistory, message)
        if #messageHistory > 50 then
            table.remove(messageHistory, 1)
        end
        historyIndex = #messageHistory + 1
    end
end

-- Función para navegar por el historial
function NavigateHistory(direction)
    if direction == 'up' then
        if historyIndex > 1 then
            historyIndex = historyIndex - 1
            return messageHistory[historyIndex] or ''
        end
    elseif direction == 'down' then
        if historyIndex < #messageHistory then
            historyIndex = historyIndex + 1
            return messageHistory[historyIndex] or ''
        else
            historyIndex = #messageHistory + 1
            return ''
        end
    end
    return nil
end

-- Eventos
RegisterNetEvent('chat:updatePlayerInfo', function()
    UpdatePlayerInfo()
end)

RegisterNetEvent('chat:showNotification', function(message, type)
    ShowNotification(message, type)
end)

-- Callbacks NUI adicionales
RegisterNUICallback('getSuggestions', function(data, cb)
    local suggestions = HandleAutoComplete(data.input)
    cb({suggestions = suggestions})
end)

RegisterNUICallback('navigateHistory', function(data, cb)
    local message = NavigateHistory(data.direction)
    cb({message = message})
end)

RegisterNUICallback('saveMessage', function(data, cb)
    SaveToHistory(data.message)
    cb({success = true})
end)

RegisterNUICallback('getNearbyPlayers', function(data, cb)
    local players = GetNearbyPlayers()
    cb({players = players})
end)

-- Inicialización de la UI
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if isUIOpen then
            UpdatePlayerInfo()
        end
    end
end)