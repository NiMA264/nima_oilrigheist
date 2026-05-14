-- NiMa OilRigheist
-- Author: NɪMᴀ
-- Discord: nima_61161

RegisterServerEvent('oilrig:server:policeAlert')
AddEventHandler('oilrig:server:policeAlert', function(coords)
    local src = source
    local guard = OilRigValidation
    if not guard then return end

    local allowed = guard.consumeRateLimit(src, 'policeAlert', guard.rateLimits.policeAlert)
    if not allowed then
        guard.blockAction(src, 'police_alert', 'rate_limited')
        return
    end
    if not guard.isValidCoords(coords) then
        guard.blockAction(src, 'police_alert', 'invalid_coords')
        return
    end
    if not guard.isPlayerNearCoords(src, Config['OilRigSetup']['middleArea'], 150.0) then
        guard.blockAction(src, 'police_alert', 'too_far_from_oilrig')
        return
    end
    guard.logEvent('police_alert', src, 'dispatch_triggered', '', 'police_alert')

    local players = GetPlayers()
    for i = 1, #players do
        local playerSrc = tonumber(players[i])
        local jobName = guard.getPlayerJob(playerSrc)
        if jobName then
            for _, v in pairs(Config['OilRigHeist']['dispatchJobs']) do
                if jobName == v then
                    TriggerClientEvent('oilrig:client:policeAlert', playerSrc, coords)
                    break
                end
            end
        end
    end
end)

discord = {
    ['webhook'] = GetConvar('nima_oilrig_webhook', ''),
    ['name'] = 'NiMa OilRigheist',
    ['image'] = (Config['Branding'] and Config['Branding']['AvatarUrl']) or ''
}

local function valueOrNA(value)
    if value == nil then return 'N/A' end
    local s = tostring(value)
    if s == '' then return 'N/A' end
    return s
end

local function truncateString(input, maxLen)
    local s = valueOrNA(input)
    if #s <= maxLen then
        return s
    end
    return s:sub(1, maxLen - 3) .. '...'
end

local function safeEncode(input)
    if input == nil then
        return 'N/A'
    end
    if type(input) == 'string' then
        return input
    end
    local ok, encoded = pcall(json.encode, input)
    if not ok then
        return tostring(input)
    end
    return encoded or 'N/A'
end

local function normalizeLevel(eventName, level)
    local normalized = type(level) == 'string' and string.lower(level) or nil
    if normalized and normalized ~= '' then
        return normalized
    end

    local eventKey = string.lower(valueOrNA(eventName))
    if string.find(eventKey, 'blocked', 1, true)
        or string.find(eventKey, 'exploit', 1, true)
        or string.find(eventKey, 'config_error', 1, true)
        or string.find(eventKey, 'error', 1, true) then
        return 'security'
    end
    if string.find(eventKey, 'warn', 1, true)
        or string.find(eventKey, 'config_warn', 1, true)
        or string.find(eventKey, 'update_available', 1, true) then
        return 'warning'
    end
    if string.find(eventKey, 'success', 1, true)
        or string.find(eventKey, 'reward_given', 1, true)
        or string.find(eventKey, 'hack_success', 1, true)
        or string.find(eventKey, 'session_start', 1, true)
        or string.find(eventKey, 'finish', 1, true) then
        return 'success'
    end
    return 'info'
end

local function levelColor(level)
    if level == 'success' then return 5763719 end
    if level == 'warning' then return 16776960 end
    if level == 'security' or level == 'blocked' then return 15548997 end
    if level == 'error' then return 15158332 end
    return 3447003
end

function discordLog(name, message, meta)
    if discord['webhook'] == nil or discord['webhook'] == '' then return end

    meta = type(meta) == 'table' and meta or {}
    local eventName = meta.eventName or name or 'unknown_event'
    local level = normalizeLevel(eventName, meta.level)
    local extraData = safeEncode(meta.extraData or message)
    local description = meta.description
    if type(description) ~= 'string' or description == '' then
        description = valueOrNA(message)
    end

    local embed = {
        color = levelColor(level),
        title = ('Heist Event: %s'):format(valueOrNA(eventName)),
        description = truncateString(description, 350),
        fields = {
            { name = 'Resource', value = truncateString((Config['Branding'] and Config['Branding']['Name']) or 'NiMa OilRigheist', 1024), inline = true },
            { name = 'Version', value = truncateString((Config['UpdateCheck'] and Config['UpdateCheck']['CurrentVersion']) or 'N/A', 1024), inline = true },
            { name = 'Event', value = truncateString(eventName, 1024), inline = true },
            { name = 'Level', value = truncateString(level, 1024), inline = true },
            { name = 'State', value = truncateString(meta.state, 1024), inline = true },
            { name = 'Session ID', value = truncateString(meta.sessionId, 1024), inline = true },
            { name = 'Player', value = truncateString(meta.player, 1024), inline = true },
            { name = 'Identifier', value = truncateString(meta.identifier, 1024), inline = true },
            { name = 'Reason', value = truncateString(meta.reason, 1024), inline = false },
            { name = 'Extra Data', value = truncateString(extraData, 1024), inline = false }
        },
        footer = {
            text = 'NiMa OilRigheist • NɪMᴀ • Discord: nima_61161'
        },
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
    }

    local payload = {
        username = 'NiMa OilRigheist',
        avatar_url = discord['image'],
        embeds = { embed }
    }
    PerformHttpRequest(discord['webhook'], function(err, text, headers) end, 'POST', json.encode(payload), { ['Content-Type'] = 'application/json' })
end
