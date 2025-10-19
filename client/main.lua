local QBCore = exports['qb-core']:GetCoreObject()

-- Variables locales
local chatVisible = true
local chatActive = false
local messages = {}

-- Función para inicializar el chat
local function InitializeChat()
    SetNuiFocus(false, false)
    SendNUIMessage({
        type = 'initialize',
        config = {
            maxMessages = Config.MaxMessages,
            messageTimeout = Config.MessageTimeout,
            enableSounds = Config.EnableSounds,
            enableTimestamps = Config.EnableTimestamps,
            colors = Config.Colors
        }
    })
end

-- Función para mostrar/ocultar el chat
local function ToggleChat()
    chatVisible = not chatVisible
    SendNUIMessage({
        type = 'toggleVisibility',
        visible = chatVisible
    })
end

-- Función para limpiar el chat
local function ClearChat()
    messages = {}
    SendNUIMessage({
        type = 'clearMessages'
    })
end

-- Función para abrir el input del chat
local function OpenChatInput()
    if not chatVisible then return end
    
    chatActive = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'openInput'
    })
end

-- Función para cerrar el input del chat
local function CloseChatInput()
    chatActive = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        type = 'closeInput'
    })
end

-- Función para agregar mensaje al chat
local function AddMessage(messageData)
    if #messages >= Config.MaxMessages then
        table.remove(messages, 1)
    end
    
    table.insert(messages, messageData)
    
    SendNUIMessage({
        type = 'addMessage',
        message = messageData
    })
end

-- Eventos del servidor
RegisterNetEvent('qb-chat:receiveMessage', function(messageData)
    AddMessage(messageData)
end)

RegisterNetEvent('qb-chat:clearChat', function()
    ClearChat()
end)

RegisterNetEvent('qb-chat:toggleChat', function()
    ToggleChat()
end)

-- Callbacks de NUI
RegisterNUICallback('sendMessage', function(data, cb)
    local message = data.message
    if message and message ~= '' then
        -- Verificar si es un comando
        if string.sub(message, 1, 1) == '/' then
            -- Ejecutar comando
            ExecuteCommand(string.sub(message, 2))
        else
            -- Mensaje normal (chat local)
            TriggerServerEvent('QBCore:Server:CallbackEvent', 'qb-chat:sendLocalMessage', message)
        end
    end
    
    CloseChatInput()
    cb('ok')
end)

RegisterNUICallback('closeInput', function(data, cb)
    CloseChatInput()
    cb('ok')
end)

RegisterNUICallback('playSound', function(data, cb)
    if Config.EnableSounds then
        PlaySoundFrontend(-1, data.sound, data.soundSet, true)
    end
    cb('ok')
end)

-- Controles
CreateThread(function()
    while true do
        Wait(0)
        
        -- Abrir chat con T
        if IsControlJustPressed(0, 245) and not chatActive then -- T key
            OpenChatInput()
        end
        
        -- Cerrar chat con ESC
        if IsControlJustPressed(0, 322) and chatActive then -- ESC key
            CloseChatInput()
        end
        
        -- Scroll del chat
        if chatVisible and not chatActive then
            if IsControlPressed(0, 15) then -- Mouse wheel up
                SendNUIMessage({
                    type = 'scrollChat',
                    direction = 'up'
                })
            elseif IsControlPressed(0, 14) then -- Mouse wheel down
                SendNUIMessage({
                    type = 'scrollChat',
                    direction = 'down'
                })
            end
        end
    end
end)

-- Inicializar cuando el jugador spawne
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Wait(1000)
    InitializeChat()
end)

-- Inicializar al cargar el recurso
CreateThread(function()
    Wait(1000)
    InitializeChat()
end)

-- Comando para mensaje local (chat normal)
RegisterCommand('say', function(source, args)
    local message = table.concat(args, ' ')
    if message ~= '' then
        TriggerServerEvent('qb-chat:sendLocalMessage', message)
    end
end, false)

-- Comando para mensaje local (chat normal) - Evento del servidor
RegisterNetEvent('qb-chat:sendLocalMessage', function(message)
    TriggerServerEvent('qb-chat:sendLocalMessage', message)
end)

-- Función para obtener información del jugador para el chat
local function GetPlayerChatInfo()
    local PlayerData = QBCore.Functions.GetPlayerData()
    if not PlayerData then return nil end
    
    return {
        name = PlayerData.charinfo.firstname .. ' ' .. PlayerData.charinfo.lastname,
        job = PlayerData.job.label,
        grade = PlayerData.job.grade.name,
        id = PlayerData.source
    }
end

-- Exportar funciones para otros recursos
exports('AddMessage', AddMessage)
exports('ClearChat', ClearChat)
exports('ToggleChat', ToggleChat)
exports('GetPlayerChatInfo', GetPlayerChatInfo)