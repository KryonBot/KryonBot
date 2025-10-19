local QBCore = exports['qb-core']:GetCoreObject()

local uiOpen = false
local messageBuffer = {}

local function pushMessage(payload)
    SendNUIMessage({ action = 'push', payload = payload })
end

local function openChat(defaultChannel)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', channel = defaultChannel or 'ooc' })
    uiOpen = true
end

local function closeChat()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    uiOpen = false
end

RegisterNetEvent('qb-advanced-chat:client:pushMessage', function(payload)
    pushMessage(payload)
end)

RegisterNetEvent('qb-advanced-chat:client:me', function(src, text)
    local myPed = PlayerPedId()
    local targetPed = GetPlayerPed(GetPlayerFromServerId(src))
    local myCoords = GetEntityCoords(myPed)
    local targetCoords = GetEntityCoords(targetPed)
    if #(myCoords - targetCoords) < 20.0 then
        pushMessage({ channel = 'me', author = GetPlayerName(GetPlayerFromServerId(src)), message = text, color = Config.Colors.me })
    end
end)

RegisterNetEvent('qb-advanced-chat:client:do', function(src, text)
    local myPed = PlayerPedId()
    local targetPed = GetPlayerPed(GetPlayerFromServerId(src))
    local myCoords = GetEntityCoords(myPed)
    local targetCoords = GetEntityCoords(targetPed)
    if #(myCoords - targetCoords) < 20.0 then
        pushMessage({ channel = 'do', author = GetPlayerName(GetPlayerFromServerId(src)), message = text, color = Config.Colors.do })
    end
end)

RegisterNUICallback('send', function(data, cb)
    cb(1)
    if not data or not data.text then return end
    TriggerServerEvent('qb-advanced-chat:server:send', { channel = data.channel or 'ooc', text = data.text })
end)

RegisterNUICallback('close', function(_, cb)
    cb(1)
    closeChat()
end)

RegisterNetEvent('qb-advanced-chat:client:notify', function(msg)
    SendNUIMessage({ action = 'notify', message = msg })
end)

RegisterNetEvent('qb-advanced-chat:client:clear', function()
    SendNUIMessage({ action = 'clear' })
end)

CreateThread(function()
    while true do
        Wait(0)
        if IsControlJustPressed(0, 245) then -- T
            openChat('ooc')
        end
        if uiOpen and IsControlJustPressed(0, 177) then -- BACKSPACE
            closeChat()
        end
    end
end)
