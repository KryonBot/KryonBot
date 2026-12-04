local QBCore = exports['qb-core']:GetCoreObject()
local chatOpen = false
local suggestions = {}

-- Inicializar el chat
CreateThread(function()
    Wait(1000)
    SendNUIMessage({
        type = "init",
        config = {
            enableEmojis = Config.EnableEmojis,
            enableTimestamps = Config.EnableTimestamps,
            maxMessages = Config.MaxMessages,
            enableSuggestions = Config.EnableSuggestions
        }
    })
    
    -- Solicitar sugerencias del servidor
    if Config.EnableSuggestions then
        TriggerServerEvent('qb-advancedchat:server:getSuggestions')
    end
end)

-- Recibir mensaje
RegisterNetEvent('qb-advancedchat:client:receiveMessage', function(messageData)
    SendNUIMessage({
        type = "newMessage",
        data = messageData
    })
    
    -- Reproducir sonido de notificación si el chat está cerrado
    if not chatOpen and Config.EnableNotifications then
        PlaySoundFrontend(-1, "Menu_Accept", "Phone_SoundSet_Default", true)
    end
end)

-- Recibir sugerencias
RegisterNetEvent('qb-advancedchat:client:receiveSuggestions', function(suggestionData)
    suggestions = suggestionData
    SendNUIMessage({
        type = "updateSuggestions",
        suggestions = suggestions
    })
end)

-- Limpiar chat
RegisterNetEvent('qb-advancedchat:client:clearChat', function()
    SendNUIMessage({
        type = "clearChat"
    })
end)

-- Abrir/Cerrar chat
RegisterCommand('+openchat', function()
    if not chatOpen then
        chatOpen = true
        SetNuiFocus(true, false)
        SendNUIMessage({
            type = "toggleChat",
            open = true
        })
    end
end, false)

RegisterCommand('-openchat', function()
end, false)

RegisterKeyMapping('+openchat', 'Abrir chat', 'keyboard', 'T')

-- Enviar el chat con ENTER
RegisterCommand('+sendchat', function()
    if chatOpen then
        SendNUIMessage({
            type = "submitMessage"
        })
    end
end, false)

RegisterCommand('-sendchat', function()
end, false)

RegisterKeyMapping('+sendchat', 'Enviar mensaje', 'keyboard', 'RETURN')

-- Cerrar chat con ESC
RegisterCommand('closechat', function()
    if chatOpen then
        chatOpen = false
        SetNuiFocus(false, false)
        SendNUIMessage({
            type = "toggleChat",
            open = false
        })
    end
end, false)

RegisterKeyMapping('closechat', 'Cerrar chat', 'keyboard', 'ESCAPE')

-- Callback desde NUI
RegisterNUICallback('sendMessage', function(data, cb)
    local message = data.message
    
    if message and message ~= "" then
        -- Detectar si es un comando
        if string.sub(message, 1, 1) == "/" then
            local args = {}
            for word in message:gmatch("%S+") do
                table.insert(args, word)
            end
            
            local command = string.sub(args[1], 2) -- Quitar el /
            table.remove(args, 1) -- Remover el comando de args
            
            -- Ejecutar el comando
            ExecuteCommand(command .. " " .. table.concat(args, " "))
        else
            -- Enviar como mensaje normal de proximidad
            ExecuteCommand("chat " .. message)
        end
    end
    
    cb('ok')
end)

-- Callback para cerrar el chat
RegisterNUICallback('closeChat', function(data, cb)
    chatOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

-- Callback para obtener sugerencias
RegisterNUICallback('getSuggestions', function(data, cb)
    cb(suggestions)
end)

-- Sistema de notificaciones sobre la cabeza
RegisterNetEvent('qb-advancedchat:client:showAboveHead', function(playerId, message, color)
    CreateThread(function()
        local displayTime = 5000 -- 5 segundos
        local startTime = GetGameTimer()
        
        while GetGameTimer() - startTime < displayTime do
            local playerPed = GetPlayerPed(GetPlayerFromServerId(playerId))
            local playerCoords = GetEntityCoords(playerPed)
            local onScreen, x, y = World3dToScreen2d(playerCoords.x, playerCoords.y, playerCoords.z + 1.0)
            
            if onScreen then
                SetTextScale(0.35, 0.35)
                SetTextFont(4)
                SetTextProportional(true)
                SetTextColour(255, 255, 255, 255)
                SetTextEntry("STRING")
                SetTextCentre(true)
                AddTextComponentString(message)
                DrawText(x, y)
            end
            
            Wait(0)
        end
    end)
end)

-- Desactivar el chat por defecto de GTA
CreateThread(function()
    SetTextChatEnabled(false)
end)

-- Eventos de conexión/desconexión
AddEventHandler('playerSpawned', function()
    SendNUIMessage({
        type = "newMessage",
        data = {
            type = "system",
            message = "Bienvenido al servidor. Usa /comandos para ver la lista de comandos disponibles.",
            author = "Sistema",
            color = Config.Colors.system,
            icon = "⚙️",
            timestamp = os.date("%H:%M")
        }
    })
end)

-- Comando para ver todos los comandos disponibles
RegisterCommand('comandos', function()
    TriggerServerEvent('qb-advancedchat:server:getSuggestions')
    
    SendNUIMessage({
        type = "newMessage",
        data = {
            type = "system",
            message = "Lista de comandos disponibles mostrada en el chat. Escribe / para ver sugerencias.",
            author = "Sistema",
            color = Config.Colors.info,
            icon = "ℹ️",
            timestamp = os.date("%H:%M")
        }
    })
end, false)
