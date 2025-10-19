local QBCore = exports['qb-core']:GetCoreObject()
local nuiOpen = false

RegisterKeyMapping('openchat', 'Open Advanced Chat', 'keyboard', Config.Keybind or 'T')
RegisterCommand('openchat', function()
    if not nuiOpen then
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'open' })
        nuiOpen = true
    end
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    nuiOpen = false
    cb(true)
end)

RegisterNUICallback('sendMessage', function(data, cb)
    if not data or type(data) ~= 'table' then cb(false) return end
    if data.text and #data.text > (Config.MaxMessageLength or 500) then
        data.text = string.sub(data.text, 1, Config.MaxMessageLength)
    end
    TriggerServerEvent('qb-advanced-chat:sendMessage', data)
    cb(true)
end)

RegisterNetEvent('qb-advanced-chat:receiveMessage', function(payload)
    SendNUIMessage({ action = 'message', data = payload })
end)

-- Close chat when player is dead or paused
CreateThread(function()
    while true do
        Wait(500)
        if nuiOpen then
            if IsPauseMenuActive() then
                SetNuiFocus(false, false)
                nuiOpen = false
                SendNUIMessage({ action = 'open', forceClose = true })
            end
        end
    end
end)

RegisterCommand('ic', function(_, args)
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'ic', text = text })
    end
end)

RegisterCommand('me', function(_, args)
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'me', text = text })
    end
end)

RegisterCommand('do', function(_, args)
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'do', text = text })
    end
end)

RegisterCommand('ooc', function(_, args)
    if not Config.EnableOOC then return end
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'ooc', text = text })
    end
end)

RegisterCommand('pm', function(_, args)
    if not Config.EnablePM then return end
    local id = tonumber(args[1] or '')
    table.remove(args, 1)
    local text = table.concat(args, ' ')
    if id and text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'pm', target = id, text = text })
    end
end)

-- Quick reply to last PM
local lastPmFrom = nil
RegisterNetEvent('qb-advanced-chat:receiveMessage', function(payload)
    if payload and payload.channel == 'pm' and payload.author then
        local id = string.match(payload.author, '%[(%d+)%]')
        if id then lastPmFrom = tonumber(id) end
    end
    SendNUIMessage({ action = 'message', data = payload })
end)

RegisterCommand('r', function(_, args)
    if not Config.EnablePM or not lastPmFrom then return end
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'pm', target = lastPmFrom, text = text })
    end
end)

RegisterCommand('staff', function(_, args)
    if not Config.EnableStaff then return end
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'staff', text = text })
    end
end)

RegisterCommand('job', function(_, args)
    if not Config.EnableJob then return end
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'job', text = text })
    end
end)

RegisterCommand('w', function(_, args) ExecuteCommand('whisper ' .. table.concat(args, ' ')) end)
RegisterCommand('s', function(_, args) ExecuteCommand('shout ' .. table.concat(args, ' ')) end)

RegisterCommand('whisper', function(_, args)
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'ic', text = text, proximity = 'whisper' })
    end
end)

RegisterCommand('normal', function(_, args)
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'ic', text = text, proximity = 'normal' })
    end
end)

RegisterCommand('shout', function(_, args)
    local text = table.concat(args, ' ')
    if text ~= '' then
        TriggerServerEvent('qb-advanced-chat:sendMessage', { channel = 'ic', text = text, proximity = 'shout' })
    end
end)

-- suggestions
Citizen.CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/ic', 'Hablar en chat local (IC)')
    TriggerEvent('chat:addSuggestion', '/me', 'Acción personal')
    TriggerEvent('chat:addSuggestion', '/do', 'Descripción de entorno')
    if Config.EnableOOC then TriggerEvent('chat:addSuggestion', '/ooc', 'Fuera de personaje (OOC)') end
    if Config.EnablePM then TriggerEvent('chat:addSuggestion', '/pm', 'Mensaje privado: /pm id mensaje') end
    if Config.EnableStaff then TriggerEvent('chat:addSuggestion', '/staff', 'Canal de staff') end
    if Config.EnableJob then TriggerEvent('chat:addSuggestion', '/job', 'Canal del trabajo actual') end
    TriggerEvent('chat:addSuggestion', '/whisper', 'Susurro cercano')
    TriggerEvent('chat:addSuggestion', '/normal', 'Hablar normal')
    TriggerEvent('chat:addSuggestion', '/shout', 'Gritar')
end)
