local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = {}
local isChatOpen = false
local chatHistory = {}
local mutedPlayers = {}
local currentChannel = 'local'
local isTyping = false

-- Inicialización
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    PlayerData = {}
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerData.job = JobInfo
end)

-- Comandos básicos del chat
for channel, config in pairs(Config.Channels) do
    RegisterCommand(config.command, function(source, args, rawCommand)
        if #args == 0 then return end
        
        local message = table.concat(args, ' ')
        if string.len(message) > Config.MaxMessageLength then
            TriggerEvent('chat:addMessage', {
                color = {255, 0, 0},
                multiline = true,
                args = {"Sistema", "El mensaje es demasiado largo. Máximo " .. Config.MaxMessageLength .. " caracteres."}
            })
            return
        end
        
        -- Verificar permisos
        if config.permission and not HasPermission(config.permission) then
            TriggerEvent('chat:addMessage', {
                color = {255, 0, 0},
                multiline = true,
                args = {"Sistema", "No tienes permisos para usar este canal."}
            })
            return
        end
        
        -- Enviar mensaje al servidor
        TriggerServerEvent('chat:sendMessage', {
            channel = channel,
            message = message,
            playerId = GetPlayerServerId(PlayerId())
        })
        
        -- Animación de escribir
        if Config.EnableAnimations and channel == 'local' then
            PlayTypingAnimation()
        end
        
    end, false)
end

-- Comando para abrir/cerrar chat
RegisterCommand('chat', function()
    ToggleChat()
end, false)

-- Comando para limpiar chat
RegisterCommand('clear', function()
    ClearChat()
end, false)

-- Eventos del servidor
RegisterNetEvent('chat:receiveMessage', function(data)
    AddMessageToChat(data)
end)

RegisterNetEvent('chat:playerMuted', function(playerId, time)
    mutedPlayers[playerId] = time
    TriggerEvent('chat:addMessage', {
        color = {255, 165, 0},
        multiline = true,
        args = {"Sistema", "Has sido silenciado por " .. time .. " minutos."}
    })
end)

RegisterNetEvent('chat:playerUnmuted', function(playerId)
    mutedPlayers[playerId] = nil
    TriggerEvent('chat:addMessage', {
        color = {0, 255, 0},
        multiline = true,
        args = {"Sistema", "Has sido desilenciado."}
    })
end)

-- Funciones principales
function ToggleChat()
    isChatOpen = not isChatOpen
    if isChatOpen then
        SetNuiFocus(true, true)
        SendNUIMessage({
            type = 'openChat',
            history = chatHistory,
            currentChannel = currentChannel,
            playerData = PlayerData
        })
    else
        SetNuiFocus(false, false)
        SendNUIMessage({
            type = 'closeChat'
        })
    end
end

function AddMessageToChat(data)
    local message = {
        id = #chatHistory + 1,
        channel = data.channel,
        playerId = data.playerId,
        playerName = data.playerName,
        message = data.message,
        timestamp = GetGameTimer(),
        color = GetChannelColor(data.channel),
        rank = data.rank or 'user'
    }
    
    table.insert(chatHistory, message)
    
    -- Limitar historial
    if #chatHistory > Config.MaxHistoryMessages then
        table.remove(chatHistory, 1)
    end
    
    -- Mostrar mensaje en el chat nativo
    TriggerEvent('chat:addMessage', {
        color = message.color,
        multiline = true,
        args = {"[" .. Config.Channels[data.channel].name .. "] " .. data.playerName, data.message}
    })
    
    -- Reproducir sonido
    if Config.EnableSounds then
        PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", 1)
    end
    
    -- Actualizar UI si está abierta
    if isChatOpen then
        SendNUIMessage({
            type = 'addMessage',
            message = message
        })
    end
end

function ClearChat()
    chatHistory = {}
    TriggerEvent('chat:clear')
    if isChatOpen then
        SendNUIMessage({
            type = 'clearChat'
        })
    end
end

function GetChannelColor(channel)
    return Config.Channels[channel] and Config.Channels[channel].color or '#ffffff'
end

function HasPermission(permission)
    if not PlayerData.job then return false end
    
    local permissions = {
        ['admin'] = function() return PlayerData.job.name == 'admin' or QBCore.Functions.HasPermission('admin') end,
        ['police'] = function() return PlayerData.job.name == 'police' end,
        ['ems'] = function() return PlayerData.job.name == 'ambulance' end,
        ['mechanic'] = function() return PlayerData.job.name == 'mechanic' end
    }
    
    return permissions[permission] and permissions[permission]() or false
end

function PlayTypingAnimation()
    if isTyping then return end
    
    isTyping = true
    local ped = PlayerPedId()
    local anim = Config.Animations.typing
    
    RequestAnimDict(anim.dict)
    while not HasAnimDictLoaded(anim.dict) do
        Citizen.Wait(100)
    end
    
    TaskPlayAnim(ped, anim.dict, anim.anim, 8.0, -8.0, -1, anim.flag, 0, false, false, false)
    
    Citizen.SetTimeout(2000, function()
        ClearPedTasks(ped)
        isTyping = false
    end)
end

-- Callbacks NUI
RegisterNUICallback('sendMessage', function(data, cb)
    local channel = data.channel or currentChannel
    local message = data.message
    
    if string.len(message) > Config.MaxMessageLength then
        cb({success = false, error = "Mensaje demasiado largo"})
        return
    end
    
    -- Verificar permisos
    local config = Config.Channels[channel]
    if config and config.permission and not HasPermission(config.permission) then
        cb({success = false, error = "Sin permisos para este canal"})
        return
    end
    
    -- Enviar al servidor
    TriggerServerEvent('chat:sendMessage', {
        channel = channel,
        message = message,
        playerId = GetPlayerServerId(PlayerId())
    })
    
    cb({success = true})
end)

RegisterNUICallback('changeChannel', function(data, cb)
    currentChannel = data.channel
    cb({success = true})
end)

RegisterNUICallback('closeChat', function(data, cb)
    isChatOpen = false
    SetNuiFocus(false, false)
    cb({success = true})
end)

-- Teclas de acceso rápido
RegisterKeyMapping('chat', 'Abrir/Cerrar Chat', 'keyboard', 'T')
RegisterKeyMapping('local', 'Chat Local', 'keyboard', 'Y')
RegisterKeyMapping('ooc', 'Chat OOC', 'keyboard', 'U')

-- Inicialización
Citizen.CreateThread(function()
    while QBCore == nil do
        Citizen.Wait(10)
    end
    
    PlayerData = QBCore.Functions.GetPlayerData()
end)