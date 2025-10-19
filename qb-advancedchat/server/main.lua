local QBCore = exports['qb-core']:GetCoreObject()

-- Sistema de permisos
local function HasPermission(source, permission)
    if permission == "user" then
        return true
    end
    
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
    
    if permission == "admin" then
        return QBCore.Functions.HasPermission(source, "admin") or QBCore.Functions.HasPermission(source, "god")
    elseif permission == "mod" then
        return QBCore.Functions.HasPermission(source, "mod") or QBCore.Functions.HasPermission(source, "admin") or QBCore.Functions.HasPermission(source, "god")
    end
    
    return false
end

-- Función para obtener jugadores cercanos
local function GetPlayersInRange(source, distance)
    local players = {}
    local sourceCoords = GetEntityCoords(GetPlayerPed(source))
    
    for _, playerId in ipairs(GetPlayers()) do
        local targetPed = GetPlayerPed(playerId)
        local targetCoords = GetEntityCoords(targetPed)
        local dist = #(sourceCoords - targetCoords)
        
        if dist <= distance then
            table.insert(players, tonumber(playerId))
        end
    end
    
    return players
end

-- Función para procesar emojis
local function ProcessEmojis(message)
    if not Config.EnableEmojis then return message end
    
    for emoji, unicode in pairs(Config.Emojis) do
        message = string.gsub(message, emoji, unicode)
    end
    
    return message
end

-- Registrar comandos dinámicamente desde la configuración
for _, cmd in ipairs(Config.Commands) do
    QBCore.Commands.Add(cmd.name, cmd.help, {{name = "mensaje", help = "El mensaje a enviar"}}, false, function(source, args)
        local Player = QBCore.Functions.GetPlayer(source)
        if not Player then return end
        
        -- Verificar permisos
        if cmd.permission and not HasPermission(source, cmd.permission) then
            TriggerClientEvent('QBCore:Notify', source, 'No tienes permiso para usar este comando', 'error')
            return
        end
        
        -- Verificar trabajo
        if cmd.job then
            if type(cmd.job) == "table" then
                local hasJob = false
                for _, job in ipairs(cmd.job) do
                    if Player.PlayerData.job.name == job then
                        hasJob = true
                        break
                    end
                end
                if not hasJob then
                    TriggerClientEvent('QBCore:Notify', source, 'No tienes el trabajo necesario', 'error')
                    return
                end
            elseif cmd.job == true then
                -- Chat departamental
                local jobName = Player.PlayerData.job.name
                local message = table.concat(args, " ")
                message = ProcessEmojis(message)
                
                local jobPlayers = {}
                for _, playerId in ipairs(GetPlayers()) do
                    local targetPlayer = QBCore.Functions.GetPlayer(tonumber(playerId))
                    if targetPlayer and targetPlayer.PlayerData.job.name == jobName then
                        table.insert(jobPlayers, tonumber(playerId))
                    end
                end
                
                for _, playerId in ipairs(jobPlayers) do
                    TriggerClientEvent('qb-advancedchat:client:receiveMessage', playerId, {
                        type = cmd.name,
                        message = message,
                        author = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
                        job = Config.Jobs[jobName] or jobName,
                        color = cmd.color,
                        icon = cmd.icon,
                        timestamp = os.date("%H:%M")
                    })
                end
                return
            end
        end
        
        local message = table.concat(args, " ")
        
        if message == "" or message == " " then
            TriggerClientEvent('QBCore:Notify', source, 'Debes escribir un mensaje', 'error')
            return
        end
        
        -- Verificar costo
        if cmd.cost then
            if Player.Functions.RemoveMoney('cash', cmd.cost, "chat-ad") then
                TriggerClientEvent('QBCore:Notify', source, 'Has pagado $' .. cmd.cost .. ' por el anuncio', 'success')
            elseif Player.Functions.RemoveMoney('bank', cmd.cost, "chat-ad") then
                TriggerClientEvent('QBCore:Notify', source, 'Has pagado $' .. cmd.cost .. ' por el anuncio desde tu banco', 'success')
            else
                TriggerClientEvent('QBCore:Notify', source, 'No tienes suficiente dinero ($' .. cmd.cost .. ')', 'error')
                return
            end
        end
        
        message = ProcessEmojis(message)
        
        local messageData = {
            type = cmd.name,
            message = message,
            author = cmd.anonymous and "Anónimo" or Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
            color = cmd.color,
            icon = cmd.icon,
            timestamp = os.date("%H:%M"),
            citizenid = Player.PlayerData.citizenid
        }
        
        -- Comandos especiales
        if cmd.name == "clear" then
            TriggerClientEvent('qb-advancedchat:client:clearChat', source)
            return
        elseif cmd.name == "clearall" then
            TriggerClientEvent('qb-advancedchat:client:clearChat', -1)
            TriggerClientEvent('QBCore:Notify', -1, 'El chat ha sido limpiado por un administrador', 'info')
            return
        end
        
        -- Enviar mensaje según tipo
        if cmd.proximity then
            -- Mensaje de proximidad
            local players = GetPlayersInRange(source, cmd.distance or Config.Distances.normal)
            for _, playerId in ipairs(players) do
                TriggerClientEvent('qb-advancedchat:client:receiveMessage', playerId, messageData)
            end
        elseif cmd.global then
            -- Mensaje global
            TriggerClientEvent('qb-advancedchat:client:receiveMessage', -1, messageData)
        else
            -- Mensaje a jugadores con el mismo trabajo
            local targetPlayers = {}
            for _, playerId in ipairs(GetPlayers()) do
                local targetPlayer = QBCore.Functions.GetPlayer(tonumber(playerId))
                if targetPlayer then
                    for _, job in ipairs(cmd.job) do
                        if targetPlayer.PlayerData.job.name == job then
                            table.insert(targetPlayers, tonumber(playerId))
                            break
                        end
                    end
                end
            end
            
            for _, playerId in ipairs(targetPlayers) do
                TriggerClientEvent('qb-advancedchat:client:receiveMessage', playerId, messageData)
            end
        end
        
        -- Log del mensaje
        print(string.format("[CHAT] [%s] %s: %s", cmd.name, messageData.author, message))
    end)
end

-- Chat normal con proximidad
RegisterCommand('chat', function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local message = table.concat(args, " ")
    if message == "" or message == " " then return end
    
    message = ProcessEmojis(message)
    
    local messageData = {
        type = "normal",
        message = message,
        author = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
        color = "#FFFFFF",
        icon = "💬",
        timestamp = os.date("%H:%M"),
        citizenid = Player.PlayerData.citizenid
    }
    
    local players = GetPlayersInRange(source, Config.Distances.normal)
    for _, playerId in ipairs(players) do
        TriggerClientEvent('qb-advancedchat:client:receiveMessage', playerId, messageData)
    end
end, false)

-- Mensaje del sistema
RegisterNetEvent('qb-advancedchat:server:sendSystemMessage', function(message, target)
    local src = source
    if HasPermission(src, "admin") then
        TriggerClientEvent('qb-advancedchat:client:receiveMessage', target or -1, {
            type = "system",
            message = message,
            author = "Sistema",
            color = Config.Colors.system,
            icon = "⚙️",
            timestamp = os.date("%H:%M")
        })
    end
end)

-- Evento para manejar sugerencias
RegisterNetEvent('qb-advancedchat:server:getSuggestions', function()
    local src = source
    local suggestions = {}
    
    for _, cmd in ipairs(Config.Commands) do
        local canUse = true
        
        if cmd.permission then
            canUse = HasPermission(src, cmd.permission)
        end
        
        if canUse and cmd.job then
            local Player = QBCore.Functions.GetPlayer(src)
            if Player then
                if type(cmd.job) == "table" then
                    canUse = false
                    for _, job in ipairs(cmd.job) do
                        if Player.PlayerData.job.name == job then
                            canUse = true
                            break
                        end
                    end
                end
            else
                canUse = false
            end
        end
        
        if canUse then
            table.insert(suggestions, {
                name = "/" .. cmd.name,
                help = cmd.help,
                color = cmd.color,
                icon = cmd.icon
            })
        end
    end
    
    TriggerClientEvent('qb-advancedchat:client:receiveSuggestions', src, suggestions)
end)

print("^2[QB-AdvancedChat]^7 Sistema de chat cargado correctamente")
