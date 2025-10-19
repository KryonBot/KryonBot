local QBCore = exports['qb-core']:GetCoreObject()

local mutedPlayers = {}
local lastPrivateFrom = {}

local function isStaff(src)
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return false end
    local group = Player.PlayerData.group or 'user'
    return group == Config.Perms.staff or group == 'god'
end

local function sanitize(text)
    if type(text) ~= 'string' then return '' end
    text = text:gsub('[\r\n]', ' ')
    for _, w in ipairs(Config.BlockedWords or {}) do
        text = text:gsub(w, '***')
    end
    return text
end

local function sendUINotifyAll(payload)
    TriggerClientEvent('qb-advanced-chat:client:pushMessage', -1, payload)
end

local function sendUINotify(src, payload)
    TriggerClientEvent('qb-advanced-chat:client:pushMessage', src, payload)
end

local function buildPayload(channel, author, message, extra)
    return {
        channel = channel,
        author = author,
        message = message,
        color = Config.Colors[channel] or '#ffffff',
        time = os.time(),
        extra = extra or {}
    }
end

RegisterNetEvent('qb-advanced-chat:server:send', function(data)
    local src = source
    if mutedPlayers[src] then
        sendUINotify(src, buildPayload('system', 'Sistema', Lang:t('info.muted')))
        return
    end
    local channel = data.channel
    local text = sanitize(data.text or '')
    if text == '' then return end

    if channel == 'ooc' then
        sendUINotifyAll(buildPayload('ooc', GetPlayerName(src), text))
    elseif channel == 'me' then
        TriggerClientEvent('qb-advanced-chat:client:me', -1, src, text)
    elseif channel == 'do' then
        TriggerClientEvent('qb-advanced-chat:client:do', -1, src, text)
    elseif channel == 'tw' then
        sendUINotifyAll(buildPayload('tw', ('@%s'):format(GetPlayerName(src)), text))
    elseif channel == 'ad' then
        sendUINotifyAll(buildPayload('ad', 'Anuncio', text))
    elseif channel == '911' then
        for _, pid in pairs(QBCore.Functions.GetPlayers()) do
            local p = QBCore.Functions.GetPlayer(pid)
            if p and p.PlayerData.job and p.PlayerData.job.name == 'police' then
                sendUINotify(pid, buildPayload('police', ('911 | %s'):format(GetPlayerName(src)), text))
            end
        end
    elseif channel == '311' then
        for _, pid in pairs(QBCore.Functions.GetPlayers()) do
            local p = QBCore.Functions.GetPlayer(pid)
            if p and p.PlayerData.job and (p.PlayerData.job.name == 'ambulance' or p.PlayerData.job.name == 'doctor') then
                sendUINotify(pid, buildPayload('ems', ('311 | %s'):format(GetPlayerName(src)), text))
            end
        end
    elseif channel == 'staff' then
        if not isStaff(src) then
            sendUINotify(src, buildPayload('system', 'Sistema', Lang:t('error.no_permission')))
            return
        end
        for _, pid in pairs(QBCore.Functions.GetPlayers()) do
            if isStaff(pid) then
                sendUINotify(pid, buildPayload('staff', ('STAFF | %s'):format(GetPlayerName(src)), text))
            end
        end
    elseif channel == 'job' then
        local Player = QBCore.Functions.GetPlayer(src)
        if not Player then return end
        local jobName = Player.PlayerData.job and Player.PlayerData.job.name
        if not jobName then return end
        for _, pid in pairs(QBCore.Functions.GetPlayers()) do
            local p = QBCore.Functions.GetPlayer(pid)
            if p and p.PlayerData.job and p.PlayerData.job.name == jobName then
                sendUINotify(pid, buildPayload('job', ('%s | %s'):format(jobName, GetPlayerName(src)), text, { job = jobName }))
            end
        end
    end
end)

RegisterCommand('ooc', function(src, args)
    if not Config.Commands.ooc then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = 'ooc', text = text })
end)

RegisterCommand('me', function(src, args)
    if not Config.Commands.me then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = 'me', text = text })
end)

RegisterCommand('do', function(src, args)
    if not Config.Commands.do then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = 'do', text = text })
end)

RegisterCommand('tw', function(src, args)
    if not Config.Commands.tw then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = 'tw', text = text })
end)

RegisterCommand('ad', function(src, args)
    if not Config.Commands.ad then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = 'ad', text = text })
end)

RegisterCommand('911', function(src, args)
    if not Config.Commands['911'] then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = '911', text = text })
end)

RegisterCommand('311', function(src, args)
    if not Config.Commands['311'] then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = '311', text = text })
end)

RegisterCommand('staff', function(src, args)
    if not Config.Commands.staff then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = 'staff', text = text })
end)

RegisterCommand('job', function(src, args)
    if not Config.Commands.job then return end
    local text = table.concat(args, ' ')
    TriggerEvent('qb-advanced-chat:server:send', { channel = 'job', text = text })
end)

RegisterCommand('pm', function(src, args)
    if not Config.Commands.pm then return end
    local targetId = tonumber(args[1] or '')
    if not targetId then
        TriggerClientEvent('qb-advanced-chat:client:notify', src, Lang:t('error.usage', { usage = '/pm [id] [mensaje]' }))
        return
    end
    table.remove(args, 1)
    local text = sanitize(table.concat(args, ' '))
    local Player = QBCore.Functions.GetPlayer(src)
    local Target = QBCore.Functions.GetPlayer(targetId)
    if not Target then
        TriggerClientEvent('qb-advanced-chat:client:notify', src, Lang:t('error.player_not_found'))
        return
    end
    lastPrivateFrom[targetId] = src
    sendUINotify(targetId, buildPayload('pm', ('PM de %s'):format(GetPlayerName(src)), text, { from = src }))
    sendUINotify(src, buildPayload('pm', ('PM a %s'):format(GetPlayerName(targetId)), text, { to = targetId }))
end)

RegisterCommand('r', function(src, args)
    if not Config.Commands.r then return end
    local replyTo = lastPrivateFrom[src]
    if not replyTo then
        TriggerClientEvent('qb-advanced-chat:client:notify', src, 'No hay nadie a quien responder')
        return
    end
    local text = sanitize(table.concat(args, ' '))
    sendUINotify(replyTo, buildPayload('pm', ('PM de %s'):format(GetPlayerName(src)), text, { from = src }))
    sendUINotify(src, buildPayload('pm', ('PM a %s'):format(GetPlayerName(replyTo)), text, { to = replyTo }))
end)

RegisterCommand('clearchat', function(src)
    if not Config.Commands.clear then return end
    TriggerClientEvent('qb-advanced-chat:client:clear', src)
end)

RegisterCommand('mute', function(src, args)
    if not Config.Commands.mute then return end
    if not isStaff(src) then
        sendUINotify(src, buildPayload('system', 'Sistema', Lang:t('error.no_permission')))
        return
    end
    local targetId = tonumber(args[1] or '')
    if not targetId then
        TriggerClientEvent('qb-advanced-chat:client:notify', src, Lang:t('error.usage', { usage = '/mute [id]' }))
        return
    end
    mutedPlayers[targetId] = not mutedPlayers[targetId]
    local state = mutedPlayers[targetId] and 'muted' or 'unmuted'
    sendUINotify(src, buildPayload('staff', 'Moderación', ('Jugador %d %s'):format(targetId, state)))
    if mutedPlayers[targetId] then
        sendUINotify(targetId, buildPayload('system', 'Sistema', Lang:t('info.muted')))
    end
end)

AddEventHandler('playerDropped', function(_, src)
    mutedPlayers[src] = nil
    lastPrivateFrom[src] = nil
end)
