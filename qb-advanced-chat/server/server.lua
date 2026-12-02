local QBCore = exports['qb-core']:GetCoreObject()

local function isStaff(src)
    local player = QBCore.Functions.GetPlayer(src)
    if not player then return false end
    local group = player.PlayerData.group or 'user'
    for _, g in ipairs(Config.StaffGroups) do
        if g == group then return true end
    end
    return false
end

local function getName(src)
    local player = QBCore.Functions.GetPlayer(src)
    if not player then return ('[%d] Desconocido'):format(src) end
    local char = player.PlayerData.charinfo or {}
    local name = (char.firstname or 'N') .. ' ' .. (char.lastname or 'N')
    return ('[%d] %s'):format(src, name)
end

local function routeProximityMessage(src, text, proximity)
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    local range = Config.ProximityRanges[proximity or 'normal'] or Config.ProximityRanges.normal
    for _, target in pairs(QBCore.Functions.GetPlayers()) do
        local tPed = GetPlayerPed(target)
        local tCoords = GetEntityCoords(tPed)
        if #(coords - tCoords) <= range then
            TriggerClientEvent('qb-advanced-chat:receiveMessage', target, {
                channel = 'ic',
                author = getName(src),
                text = text,
                proximity = proximity
            })
        end
    end
end

RegisterNetEvent('qb-advanced-chat:sendMessage', function(data)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)
    if not player or not data or type(data) ~= 'table' then return end

    local channel = data.channel or Config.DefaultChannel
    local text = (data.text or ''):sub(1, Config.MaxMessageLength or 500)
    if text == '' then return end

    if channel == 'ic' then
        routeProximityMessage(src, text, data.proximity)

    elseif channel == 'me' then
        routeProximityMessage(src, ('* %s'):format(text), 'normal')

    elseif channel == 'do' then
        routeProximityMessage(src, ('[Entorno] %s'):format(text), 'normal')

    elseif channel == 'ooc' and Config.EnableOOC then
        local name = getName(src)
        TriggerClientEvent('qb-advanced-chat:receiveMessage', -1, { channel = 'ooc', author = name, text = text })

    elseif channel == 'pm' and Config.EnablePM then
        local target = tonumber(data.target or 0)
        if target and GetPlayerPing(target) > 0 then
            local nameSrc = getName(src)
            local nameTgt = getName(target)
            TriggerClientEvent('qb-advanced-chat:receiveMessage', target, { channel = 'pm', author = nameSrc, text = text })
            TriggerClientEvent('qb-advanced-chat:receiveMessage', src, { channel = 'pm', author = 'A ' .. nameTgt, text = text })
        else
            TriggerClientEvent('qb-advanced-chat:receiveMessage', src, { channel = 'pm', author = '[Sistema]', text = 'ID no válido o jugador desconectado' })
        end

    elseif channel == 'staff' and Config.EnableStaff then
        if not isStaff(src) then return end
        local name = getName(src)
        for _, target in pairs(QBCore.Functions.GetPlayers()) do
            if isStaff(target) then
                TriggerClientEvent('qb-advanced-chat:receiveMessage', target, { channel = 'staff', author = name, text = text })
            end
        end

    elseif channel == 'job' and Config.EnableJob then
        local job = player.PlayerData.job and player.PlayerData.job.name
        if not job then return end
        local name = getName(src)
        for _, target in pairs(QBCore.Functions.GetPlayers()) do
            local t = QBCore.Functions.GetPlayer(target)
            if t and t.PlayerData.job and t.PlayerData.job.name == job then
                TriggerClientEvent('qb-advanced-chat:receiveMessage', target, { channel = 'job', author = name, text = text })
            end
        end
    end
end)

-- Register suggestions for default FiveM chat (optional)
CreateThread(function()
    TriggerClientEvent('chat:addSuggestion', -1, '/ic', 'Hablar en chat local (IC)')
    TriggerClientEvent('chat:addSuggestion', -1, '/me', 'Acción personal')
    TriggerClientEvent('chat:addSuggestion', -1, '/do', 'Descripción de entorno')
    if Config.EnableOOC then TriggerClientEvent('chat:addSuggestion', -1, '/ooc', 'Fuera de personaje (OOC)') end
    if Config.EnablePM then TriggerClientEvent('chat:addSuggestion', -1, '/pm', 'Mensaje privado: /pm id mensaje') end
    if Config.EnableStaff then TriggerClientEvent('chat:addSuggestion', -1, '/staff', 'Canal de staff') end
    if Config.EnableJob then TriggerClientEvent('chat:addSuggestion', -1, '/job', 'Canal del trabajo actual') end
    TriggerClientEvent('chat:addSuggestion', -1, '/whisper', 'Susurro cercano')
    TriggerClientEvent('chat:addSuggestion', -1, '/normal', 'Hablar normal')
    TriggerClientEvent('chat:addSuggestion', -1, '/shout', 'Gritar')
end)
