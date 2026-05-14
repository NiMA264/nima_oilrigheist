-- NiMa OilRigheist
-- Author: NɪMᴀ
-- Discord: nima_61161

local lastrob = 0
ESX, QBCore = nil
local activeHeist = nil
local HEIST_STATE = {
    IDLE = 'IDLE',
    STARTING = 'STARTING',
    HACKING = 'HACKING',
    LOOTING = 'LOOTING',
    COMPLETED = 'COMPLETED',
    COOLDOWN = 'COOLDOWN',
    RESETTING = 'RESETTING'
}
local allowedSyncTypes = {
    crateSync = true,
    removeCrate = true,
    resetCrates = true,
    hackSync = true,
    removeHack = true
}
local rateLimitStore = {}
local rateLimits = {
    sync = 750,
    rewardItem = 2000,
    hackResult = 2000,
    policeAlert = 15000,
    finish = 3000
}
local configValidation = {
    valid = true,
    errors = {},
    warnings = {}
}
local runtimeValid = true

local function debugLog(eventName, details)
    print(('[%s] %s %s'):format(Config['Branding']['Name'], eventName, details or ''))
end

local function logEvent(eventName, source, reason, extraData, actionName, stateOverride)
    local sourceId = tonumber(source) or 0
    local playerName = 'unknown'
    local identifier = 'unknown'
    if sourceId > 0 then
        playerName = GetPlayerName(sourceId) or 'unknown'
    end
    if _G.getPlayerName then
        playerName = _G.getPlayerName(sourceId)
    end
    if _G.getIdentifier then
        identifier = _G.getIdentifier(sourceId)
    end

    local payload = {
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        sessionId = activeHeist and activeHeist.id or nil,
        source = sourceId,
        identifier = identifier,
        playerName = playerName,
        eventName = eventName,
        action = actionName or nil,
        state = stateOverride or (activeHeist and activeHeist.state or HEIST_STATE.IDLE),
        reason = reason or '',
        extraData = extraData or ''
    }
    local encoded = json.encode(payload)
    print(('[%s] %s %s'):format(Config['Branding']['Name'], eventName, encoded))
    if _G.discordLog then
        _G.discordLog(eventName, reason, {
            eventName = eventName,
            state = payload.state,
            sessionId = payload.sessionId,
            player = payload.playerName,
            identifier = payload.identifier,
            reason = payload.reason,
            extraData = payload.extraData
        })
    end
end

local function validationError(path, message)
    local text = ('%s -> %s'):format(path, message)
    configValidation.errors[#configValidation.errors + 1] = text
    logEvent('config_error', 0, message, path, 'config_error')
end

local function validationWarning(path, message)
    local text = ('%s -> %s'):format(path, message)
    configValidation.warnings[#configValidation.warnings + 1] = text
    logEvent('config_warn', 0, message, path, 'config_warn')
end

local function validateRequiredTable(path, value)
    if type(value) ~= 'table' then
        validationError(path, 'expected table')
        return false
    end
    return true
end

local function validateRequiredNumber(path, value)
    if type(value) ~= 'number' then
        validationError(path, 'expected number')
        return false
    end
    return true
end

local function validateRequiredString(path, value)
    if type(value) ~= 'string' or value == '' then
        validationError(path, 'expected non-empty string')
        return false
    end
    return true
end

local function validateCrates()
    local oilRigSetup = Config['OilRigSetup'] or {}
    local crates = oilRigSetup['crates']
    if not validateRequiredTable("Config['OilRigSetup']['crates']", crates) then
        return
    end
    if #crates == 0 then
        validationError("Config['OilRigSetup']['crates']", 'no crate entries configured')
        return
    end
    for i = 1, #crates do
        local crate = crates[i]
        if not validateRequiredTable(("Config['OilRigSetup']['crates'][%s]"):format(i), crate) then
            goto continue
        end
        if not isValidCoords(crate.coords) then
            validationError(("Config['OilRigSetup']['crates'][%s]['coords']"):format(i), 'invalid coords')
        end
        if type(crate.heading) ~= 'number' then
            validationWarning(("Config['OilRigSetup']['crates'][%s]['heading']"):format(i), 'missing or non-number heading')
        end
        ::continue::
    end
end

local function validateRewards()
    local oilRigHeist = Config['OilRigHeist'] or {}
    local crateSettings = oilRigHeist['crateSettings'] or {}
    local crateItems = crateSettings['crateItems']
    local path = "Config['OilRigHeist']['crateSettings']['crateItems']"
    if not validateRequiredTable(path, crateItems) then
        return
    end
    if #crateItems == 0 then
        validationWarning(path, 'reward list is empty')
        return
    end
    for i = 1, #crateItems do
        local reward = crateItems[i]
        local basePath = ("%s[%s]"):format(path, i)
        if not validateRequiredTable(basePath, reward) then
            goto continue
        end
        validateRequiredString(basePath .. "['itemName']", reward.itemName)
        if type(reward.itemCount) ~= 'function' then
            validationError(basePath .. "['itemCount']", 'expected function')
        end
        if not validateRequiredNumber(basePath .. "['chance']", reward.chance) then
            goto continue
        end
        if reward.chance < 0 or reward.chance > 100 then
            validationWarning(basePath .. "['chance']", 'chance should be between 0 and 100')
        end
        ::continue::
    end
end

local function validateConfig()
    configValidation = { valid = true, errors = {}, warnings = {} }
    local branding = Config['Branding'] or {}
    local oilRigHeist = Config['OilRigHeist'] or {}
    local oilRigSetup = Config['OilRigSetup'] or {}
    local framework = oilRigHeist['framework'] or {}
    local crateSettings = oilRigHeist['crateSettings'] or {}
    local laptop = oilRigSetup['laptop'] or {}

    if Config['Security'] == nil then
        Config['Security'] = { EnableValidation = true, Debug = false }
    end
    if Config['Security']['EnableValidation'] == false then
        print(('[%s] config_validation disabled by Config[\'Security\'][\'EnableValidation\']'):format(branding['Name'] or 'NiMa OilRigheist'))
        return true
    end

    validateRequiredTable("Config['Branding']", Config['Branding'])
    validateRequiredString("Config['Branding']['Name']", branding['Name'])
    validateRequiredTable("Config['OilRigHeist']", Config['OilRigHeist'])
    validateRequiredTable("Config['OilRigSetup']", Config['OilRigSetup'])
    validateRequiredTable("Strings", Strings)

    validateRequiredTable("Config['OilRigHeist']['framework']", framework)
    validateRequiredString("Config['OilRigHeist']['framework']['name']", framework['name'])
    validateRequiredString("Config['OilRigHeist']['framework']['scriptName']", framework['scriptName'])

    validateRequiredNumber("Config['OilRigHeist']['requiredPoliceCount']", oilRigHeist['requiredPoliceCount'])
    validateRequiredNumber("Config['OilRigHeist']['requiredPlayersForHeist']", oilRigHeist['requiredPlayersForHeist'])
    validateRequiredNumber("Config['OilRigHeist']['nextRob']", oilRigHeist['nextRob'])
    validateRequiredTable("Config['OilRigHeist']['requiredItems']", oilRigHeist['requiredItems'])
    validateRequiredTable("Config['OilRigHeist']['crateSettings']", crateSettings)
    validateRequiredNumber("Config['OilRigHeist']['crateSettings']['crateCount']", crateSettings['crateCount'])
    validateRequiredNumber("Config['OilRigHeist']['crateSettings']['lootTime']", crateSettings['lootTime'])

    if not isValidCoords(oilRigSetup['middleArea']) then
        validationError("Config['OilRigSetup']['middleArea']", 'invalid coords')
    end
    if not validateRequiredTable("Config['OilRigSetup']['laptop']", laptop) then
        -- noop
    else
        if not isValidCoords(laptop['coords']) then
            validationError("Config['OilRigSetup']['laptop']['coords']", 'invalid coords')
        end
    end

    validateCrates()
    validateRewards()

    local webhook = GetConvar('nima_oilrig_webhook', '')
    if webhook == nil or webhook == '' then
        validationWarning("Convar['nima_oilrig_webhook']", 'missing webhook; discord logging disabled')
    end
    if type(oilRigHeist['requiredPoliceCount']) == 'number' and (oilRigHeist['requiredPoliceCount'] < 0 or oilRigHeist['requiredPoliceCount'] > 20) then
        validationWarning("Config['OilRigHeist']['requiredPoliceCount']", 'unusual value (expected 0..20)')
    end
    if type(oilRigHeist['nextRob']) == 'number' and (oilRigHeist['nextRob'] < 300 or oilRigHeist['nextRob'] > 86400) then
        validationWarning("Config['OilRigHeist']['nextRob']", 'unusual cooldown (expected 300..86400 seconds)')
    end

    configValidation.valid = (#configValidation.errors == 0)
    print(('[%s] config_validation result valid=%s errors=%s warnings=%s'):format(
        Config['Branding']['Name'],
        tostring(configValidation.valid),
        tostring(#configValidation.errors),
        tostring(#configValidation.warnings)
    ))
    return configValidation.valid
end

local function validateResourceFolderName()
    local expectedName = 'nima_oilrigheist'
    local actualName = GetCurrentResourceName()
    if actualName ~= expectedName then
        runtimeValid = false
        configValidation.valid = false
        print('[NiMa OilRigheist] Resource folder must be named nima_oilrigheist')
        logEvent('config_error', 0, 'invalid_resource_name', ('expected=%s actual=%s'):format(expectedName, tostring(actualName)), 'resource_name_check')
        return false
    end
    runtimeValid = true
    return true
end

local function normalizeVersion(version)
    if type(version) ~= 'string' then
        return {0, 0, 0}
    end
    local major, minor, patch = version:match('^(%d+)%.(%d+)%.(%d+)$')
    return {
        tonumber(major) or 0,
        tonumber(minor) or 0,
        tonumber(patch) or 0
    }
end

local function isVersionNewer(remoteVersion, currentVersion)
    local rv = normalizeVersion(remoteVersion)
    local cv = normalizeVersion(currentVersion)
    for i = 1, 3 do
        if rv[i] > cv[i] then return true end
        if rv[i] < cv[i] then return false end
    end
    return false
end

local function runUpdateCheck()
    local updateCfg = Config['UpdateCheck'] or {}
    if updateCfg.Enabled == false then
        return
    end
    if type(updateCfg.VersionUrl) ~= 'string' or updateCfg.VersionUrl == '' then
        print(('[%s] update_check warning: missing VersionUrl'):format(Config['Branding']['Name']))
        logEvent('config_warn', 0, 'update_check_missing_version_url', '', 'update_check')
        return
    end

    PerformHttpRequest(updateCfg.VersionUrl, function(statusCode, body, headers)
        if statusCode ~= 200 or type(body) ~= 'string' or body == '' then
            print(('[%s] update_check warning: version endpoint unreachable (status=%s)'):format(Config['Branding']['Name'], tostring(statusCode)))
            logEvent('config_warn', 0, 'update_check_unreachable', ('status=%s'):format(tostring(statusCode)), 'update_check')
            return
        end

        local parsed = json.decode(body)
        if type(parsed) ~= 'table' or type(parsed.version) ~= 'string' then
            print(('[%s] update_check warning: invalid version payload'):format(Config['Branding']['Name']))
            logEvent('config_warn', 0, 'update_check_invalid_payload', '', 'update_check')
            return
        end

        local currentVersion = updateCfg.CurrentVersion or '0.0.0'
        local remoteVersion = parsed.version
        if isVersionNewer(remoteVersion, currentVersion) then
            local releaseUrl = updateCfg.ReleaseUrl or parsed.download or 'N/A'
            print(('[%s] update_available current=%s latest=%s release=%s'):format(
                Config['Branding']['Name'],
                tostring(currentVersion),
                tostring(remoteVersion),
                tostring(releaseUrl)
            ))
            logEvent('update_available', 0, 'new_version_detected', ('current=%s latest=%s release=%s'):format(currentVersion, remoteVersion, releaseUrl), 'update_check')
        else
            print(('[%s] update_check ok current=%s latest=%s'):format(
                Config['Branding']['Name'],
                tostring(currentVersion),
                tostring(remoteVersion)
            ))
            logEvent('update_ok', 0, 'version_up_to_date', ('current=%s latest=%s'):format(currentVersion, remoteVersion), 'update_check')
        end
    end, 'GET', '', { ['Accept'] = 'application/json' })
end

function isNumber(value)
    return type(value) == 'number'
end

function isTable(value)
    return type(value) == 'table'
end

function isValidCoords(coords)
    if type(coords) == 'vector3' then
        return true
    end
    if type(coords) ~= 'table' then
        return false
    end
    return isNumber(coords.x) and isNumber(coords.y) and isNumber(coords.z)
end

function isPlayerNearCoords(source, coords, maxDistance)
    if not isValidCoords(coords) or not isNumber(maxDistance) then
        return false
    end
    local sourcePed = GetPlayerPed(source)
    if sourcePed == 0 then
        return false
    end
    local sourceCoords = GetEntityCoords(sourcePed)
    return #(sourceCoords - vector3(coords.x, coords.y, coords.z)) <= maxDistance
end

function blockAction(source, action, reason, extraData)
    local eventName = 'blocked_action'
    if action == 'sync' then
        eventName = 'sync_blocked'
    elseif action == 'reward_item' then
        eventName = 'reward_blocked'
    end
    logEvent(eventName, source, reason or 'unknown', extraData or '', action or 'unknown')
end

local function consumeRateLimit(source, eventName, windowMs)
    local now = GetGameTimer()
    local srcKey = tostring(source)
    if not rateLimitStore[srcKey] then
        rateLimitStore[srcKey] = {}
    end
    local key = eventName
    local threshold = windowMs or rateLimits[eventName] or 500
    local last = rateLimitStore[srcKey][key] or 0
    if (now - last) < threshold then
        return false, (threshold - (now - last))
    end
    rateLimitStore[srcKey][key] = now
    return true, 0
end

local function isESX()
    return Config['OilRigHeist']['framework']['name'] == 'ESX'
end

local function isQB()
    return Config['OilRigHeist']['framework']['name'] == 'QB'
end

local function getPlayer(source)
    if isESX() then
        return ESX and ESX.GetPlayerFromId(source) or nil
    end
    if isQB() then
        return QBCore and QBCore.Functions.GetPlayer(source) or nil
    end
    return nil
end

local function getIdentifier(source)
    local player = getPlayer(source)
    if not player then return 'unknown' end
    if isESX() then
        return player.getIdentifier and player.getIdentifier() or 'unknown'
    end
    return player.PlayerData and player.PlayerData.license or 'unknown'
end
_G.getIdentifier = getIdentifier

local function getPlayerJob(source)
    local player = getPlayer(source)
    if not player then return nil end
    if isESX() then
        return player.job and player.job.name or nil
    end
    return player.PlayerData and player.PlayerData.job and player.PlayerData.job.name or nil
end

local function getPlayerName(source)
    local player = getPlayer(source)
    if player then
        if isESX() then
            return player.getName and player.getName() or (GetPlayerName(source) or 'unknown')
        end
        return player.PlayerData and player.PlayerData.name or (GetPlayerName(source) or 'unknown')
    end
    return GetPlayerName(source) or 'unknown'
end
_G.getPlayerName = getPlayerName

local function addItem(source, item, amount)
    local player = getPlayer(source)
    if not player then return false end
    if isESX() then
        player.addInventoryItem(item, amount)
        return true
    end
    return player.Functions.AddItem(item, amount) and true or false
end

local function removeItem(source, item, amount)
    local player = getPlayer(source)
    if not player then return false end
    if isESX() then
        player.removeInventoryItem(item, amount)
        return true
    end
    return player.Functions.RemoveItem(item, amount) and true or false
end

local function hasItem(source, item, amount)
    local needed = amount or 1
    local player = getPlayer(source)
    if not player then return false, item end
    if isESX() then
        local playerItem = player.getInventoryItem(item)
        if not playerItem then return false, item end
        return (playerItem.count or 0) >= needed, (playerItem.label or item)
    end
    local playerItem = player.Functions.GetItemByName(item)
    if not playerItem then return false, item end
    return (playerItem.amount or 0) >= needed, (playerItem.label or item)
end

local function registerFrameworkCallback(name, fn)
    if isESX() then
        ESX.RegisterServerCallback(name, fn)
    elseif isQB() then
        QBCore.Functions.CreateCallback(name, fn)
    end
end

OilRigValidation = {
    isNumber = function(v) return isNumber(v) end,
    isTable = function(v) return isTable(v) end,
    isValidCrateId = function(v) return isValidCrateId(v) end,
    isValidCoords = function(v) return isValidCoords(v) end,
    isPlayerNearCoords = function(src, coords, dist) return isPlayerNearCoords(src, coords, dist) end,
    blockAction = function(src, action, reason, extra) return blockAction(src, action, reason, extra) end,
    consumeRateLimit = function(src, eventName, windowMs) return consumeRateLimit(src, eventName, windowMs) end,
    logEvent = function(eventName, src, reason, extraData, actionName, stateOverride)
        return logEvent(eventName, src, reason, extraData, actionName, stateOverride)
    end,
    getPlayerJob = getPlayerJob,
    rateLimits = rateLimits
}

local function isState(...)
    if not activeHeist or not activeHeist.state then
        return false
    end
    local state = activeHeist.state
    local candidates = {...}
    for i = 1, #candidates do
        if state == candidates[i] then
            return true
        end
    end
    return false
end

local function setHeistState(newState, reason)
    local oldState = activeHeist and activeHeist.state or HEIST_STATE.IDLE
    if activeHeist then
        activeHeist.state = newState
    end
    logEvent('state_change', activeHeist and activeHeist.owner or 0, reason or 'n/a', ('from=%s to=%s'):format(oldState, newState), 'state_change', newState)
end

local function getNearbyPlayers(source, radius)
    local sourcePed = GetPlayerPed(source)
    if sourcePed == 0 then return {} end
    local sourceCoords = GetEntityCoords(sourcePed)
    local players = GetPlayers()
    local nearby = {}

    for i = 1, #players do
        local playerSrc = tonumber(players[i])
        local areaPlayer = GetPlayerPed(playerSrc)
        if areaPlayer ~= 0 then
            local areaCoords = GetEntityCoords(areaPlayer)
            local dist = #(sourceCoords - areaCoords)
            if dist <= radius then
                nearby[#nearby + 1] = playerSrc
            end
        end
    end
    return nearby
end

local function isSourceNearCoords(source, coords, maxDistance)
    return isPlayerNearCoords(source, coords, maxDistance)
end

local function isSessionOwner(source)
    return activeHeist and activeHeist.owner == source
end

local function isSessionMember(source)
    return activeHeist and activeHeist.crew and activeHeist.crew[source] == true
end

local function canStartHeist(source)
    if not runtimeValid then
        blockAction(source, 'start_heist', 'runtime_invalid')
        return false
    end
    if Config['Security'] and Config['Security']['EnableValidation'] ~= false and not configValidation.valid then
        blockAction(source, 'start_heist', 'config_invalid')
        return false
    end
    if activeHeist and not isState(HEIST_STATE.IDLE, HEIST_STATE.COOLDOWN) then
        blockAction(source, 'start_heist', 'session_active')
        return false
    end
    if (os.time() - lastrob) < Config['OilRigHeist']['nextRob'] and lastrob ~= 0 then
        blockAction(source, 'start_heist', 'cooldown')
        return false
    end
    return true
end

local function getRemainingCooldownSeconds()
    local remaining = Config['OilRigHeist']['nextRob'] - (os.time() - lastrob)
    if remaining < 0 then
        remaining = 0
    end
    return remaining
end

local function canLootCrate(source, crateId)
    if not isValidCrateId(crateId) then
        blockAction(source, 'loot_crate', 'invalid_crate_id', ('crate=%s'):format(tostring(crateId)))
        return false
    end
    if not activeHeist then
        blockAction(source, 'loot_crate', 'no_active_session')
        return false
    end
    if not isSessionMember(source) then
        blockAction(source, 'loot_crate', 'not_session_member')
        return false
    end
    if not isState(HEIST_STATE.LOOTING) or not activeHeist.hacked then
        blockAction(source, 'loot_crate', 'invalid_state')
        return false
    end
    local crateState = activeHeist.crates[crateId]
    if not crateState then
        blockAction(source, 'loot_crate', 'unknown_crate', ('crate=%s'):format(tostring(crateId)))
        return false
    end
    if crateState.looted then
        blockAction(source, 'loot_crate', 'already_looted', ('crate=%s'):format(tostring(crateId)))
        return false
    end
    return true
end

function isValidCrateId(crateId)
    return isNumber(crateId) and Config['OilRigSetup'] and Config['OilRigSetup']['crates'] and Config['OilRigSetup']['crates'][crateId] ~= nil
end

local function resetActiveHeist()
    local owner = activeHeist and activeHeist.owner or 0
    local prevSession = activeHeist and activeHeist.id or ''
    if activeHeist then
        setHeistState(HEIST_STATE.RESETTING, 'reset_active_heist')
    end
    activeHeist = nil
    logEvent('reset', owner, 'session_cleared', ('sessionId=%s'):format(prevSession), 'reset', HEIST_STATE.IDLE)
end

local function initHeistSession(source)
    local crewList = getNearbyPlayers(source, 5.0)
    local crewMap = {}
    for i = 1, #crewList do
        crewMap[crewList[i]] = true
    end
    activeHeist = {
        id = ('%d:%d'):format(os.time(), source),
        owner = source,
        crew = crewMap,
        state = HEIST_STATE.STARTING,
        hacked = false,
        crates = {}
    }
    logEvent('session_start', source, 'session_created', ('sessionId=%s crew=%s'):format(activeHeist.id, tostring(#crewList)), 'session_start', HEIST_STATE.STARTING)
    logEvent('state_change', source, 'session_created', ('from=%s to=%s'):format(HEIST_STATE.IDLE, HEIST_STATE.STARTING), 'state_change', HEIST_STATE.STARTING)
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    validateResourceFolderName()
    validateConfig()
    runUpdateCheck()
end)
Citizen.CreateThread(function()
    if isESX() then
        pcall(function() ESX = exports[Config['OilRigHeist']['framework']['scriptName']]:getSharedObject() end)
        if not ESX then
            TriggerEvent(Config['OilRigHeist']['framework']['eventName'], function(library)
                ESX = library
            end)
        end
    elseif isQB() then
        while not QBCore do
            pcall(function() QBCore = exports[Config['OilRigHeist']['framework']['scriptName']]:GetCoreObject() end)
            if not QBCore then
                pcall(function() QBCore = exports[Config['OilRigHeist']['framework']['scriptName']]:GetSharedObject() end)
            end
            if not QBCore then
                TriggerEvent(Config['OilRigHeist']['framework']['eventName'], function(obj) QBCore = obj end)
            end
            Citizen.Wait(1)
        end
    end

    registerFrameworkCallback('oilrig:server:checkPoliceCount', function(source, cb)
        local src = source
        local players = GetPlayers()
        local policeCount = 0

        for i = 1, #players do
            local jobName = getPlayerJob(tonumber(players[i]))
            if jobName then
                for k, v in pairs(Config['OilRigHeist']['dispatchJobs']) do
                    if jobName == v then
                        policeCount = policeCount + 1
                        break
                    end
                end
            end
        end

        if policeCount >= Config['OilRigHeist']['requiredPoliceCount'] then
            cb({status = true})
        else
            cb({status = false})
            TriggerClientEvent('oilrig:client:showNotification', src, Strings['need_police'])
        end
    end)

    registerFrameworkCallback('oilrig:server:checkTime', function(source, cb, index)
        local src = source
        local player = getPlayer(src)
        if not player then
            cb({status = false})
            return
        end

        if not canStartHeist(src) then
            if Config['Security'] and Config['Security']['EnableValidation'] ~= false and not configValidation.valid then
                TriggerClientEvent('oilrig:client:showNotification', src, 'Heist configuration invalid. Contact server staff.')
            else
                local seconds = getRemainingCooldownSeconds()
                TriggerClientEvent('oilrig:client:showNotification', src, Strings['wait_nextrob'] .. ' ' .. math.floor(seconds / 60) .. ' ' .. Strings['minute'])
            end
            cb({status = false})
        else
            lastrob = os.time()
            initHeistSession(src)
            cb({status = true})
        end
    end)

    registerFrameworkCallback('oilrig:server:hasItem', function(source, cb, data)
        local src = source
        if type(data) ~= 'table' or type(data.itemName) ~= 'string' then
            cb({status = false, label = ''})
            return
        end
        local ok, label = hasItem(src, data.itemName, 1)
        cb({status = ok, label = label or data.itemName})
    end)

    registerFrameworkCallback('oilrig:server:checkPlayersInArea', function(source, cb, data)
        local src = source
        local playersInArea = #getNearbyPlayers(src, 5.0)

        if playersInArea >= Config['OilRigHeist']['requiredPlayersForHeist'] then
            cb({status = true})
        else
            TriggerClientEvent('oilrig:client:showNotification', src, Strings['need_people'] .. playersInArea .. '/' .. Config['OilRigHeist']['requiredPlayersForHeist'])
            cb({status = false})
        end
    end)
end)

RegisterServerEvent('oilrig:server:rewardItem')
AddEventHandler('oilrig:server:rewardItem', function(data)
    local src = source
    local allowed = consumeRateLimit(src, 'rewardItem', rateLimits.rewardItem)
    if not allowed then
        blockAction(src, 'reward_item', 'rate_limited')
        return
    end
    if not isTable(data) then
        blockAction(src, 'reward_item', 'invalid_data_type')
        return
    end
    if not canLootCrate(src, data.crateId) then return end
    if not isSourceNearCoords(src, Config['OilRigSetup']['middleArea'], 100.0) then
        blockAction(src, 'reward_item', 'too_far_rig')
        return print('['..Config['Branding']['Name']..'] add item exploit playerID: '.. src .. ' name: ' .. GetPlayerName(src))
    end

    local crateState = activeHeist.crates[data.crateId]
    if not isSourceNearCoords(src, crateState.coords, 6.0) then
        blockAction(src, 'reward_item', 'too_far_crate', ('crate=%s'):format(tostring(data.crateId)))
        return
    end

    crateState.looted = true
    logEvent('crate_looted', src, 'crate_marked_looted', ('crateId=%s'):format(tostring(data.crateId)), 'crate_looted')

    local player = getPlayer(src)
    if player then
        for k, v in pairs(Config['OilRigHeist']['crateSettings']['crateItems']) do
            local chance = math.random(1, 100)

            if chance <= v['chance'] then
                rewardItem = {name = v['itemName'], count = v['itemCount']()}
                addItem(src, rewardItem.name, rewardItem.count)
                logEvent('reward_given', src, 'item_granted', ('item=%s amount=%s crateId=%s'):format(rewardItem.name, tostring(rewardItem.count), tostring(data.crateId)), 'reward_given')
            end
        end
    end

    local lootedCount = 0
    local totalCount = 0
    for _, state in pairs(activeHeist.crates) do
        totalCount = totalCount + 1
        if state.looted then lootedCount = lootedCount + 1 end
    end
    if totalCount > 0 and lootedCount >= totalCount then
        setHeistState(HEIST_STATE.COMPLETED, 'all_crates_looted')
    end
end)

RegisterCommand('pdoilrig', function(source, args)
    local src = source
    local player = getPlayer(src)
    if not player then return end

    local jobName = getPlayerJob(src)
    for k, v in pairs(Config['OilRigHeist']['dispatchJobs']) do
        if jobName == v then
            resetActiveHeist()
            return TriggerClientEvent('oilrig:client:sync', -1, 'resetCrates')
        end
    end

    TriggerClientEvent('oilrig:client:showNotification', src, Strings['not_cop'])
end)

local function hasAdminPermission(source)
    return source == 0 or IsPlayerAceAllowed(source, 'command.nimaoilrig')
end

local function getLootedCratesCount()
    if not activeHeist or not activeHeist.crates then return 0, 0 end
    local looted, total = 0, 0
    for _, crate in pairs(activeHeist.crates) do
        total = total + 1
        if crate.looted then
            looted = looted + 1
        end
    end
    return looted, total
end

RegisterCommand('nimaoilrig_status', function(source, args)
    if not hasAdminPermission(source) then
        blockAction(source, 'admin_status', 'forbidden')
        return
    end
    local looted, total = getLootedCratesCount()
    local crewCount = 0
    if activeHeist and activeHeist.crew then
        for _ in pairs(activeHeist.crew) do crewCount = crewCount + 1 end
    end
    local msg = ('Config:%s | State:%s | Session:%s | Owner:%s | Crew:%s | Hacked:%s | Looted:%s/%s'):format(
        configValidation.valid and 'valid' or 'invalid',
        activeHeist and activeHeist.state or HEIST_STATE.IDLE,
        activeHeist and activeHeist.id or 'none',
        activeHeist and tostring(activeHeist.owner) or 'none',
        tostring(crewCount),
        activeHeist and tostring(activeHeist.hacked) or 'false',
        tostring(looted),
        tostring(total)
    )
    if source > 0 then
        TriggerClientEvent('oilrig:client:showNotification', source, msg)
    end
    logEvent('admin_status', source, 'status_requested', msg, 'nimaoilrig_status')
end, false)

RegisterCommand('nimaoilrig_reset', function(source, args)
    if not hasAdminPermission(source) then
        blockAction(source, 'admin_reset', 'forbidden')
        return
    end
    setHeistState(HEIST_STATE.RESETTING, 'admin_reset')
    TriggerClientEvent('oilrig:client:sync', -1, 'resetCrates')
    resetActiveHeist()
    logEvent('reset', source, 'admin_reset', '', 'nimaoilrig_reset', HEIST_STATE.IDLE)
end, false)

RegisterServerEvent('oilrig:server:sync')
AddEventHandler('oilrig:server:sync', function(syncType, args)
    local src = source
    local allowed = consumeRateLimit(src, 'sync', rateLimits.sync)
    if not allowed then
        blockAction(src, 'sync', 'rate_limited')
        return
    end
    if type(syncType) ~= 'string' or not allowedSyncTypes[syncType] then
        blockAction(src, 'sync', 'invalid_sync_type')
        return
    end
    if not activeHeist then
        blockAction(src, 'sync', 'no_active_session', ('sync=%s'):format(syncType))
        return
    end

    if syncType == 'crateSync' then
        if not isSessionOwner(src) or not isState(HEIST_STATE.STARTING) then
            blockAction(src, 'sync', 'crateSync_forbidden')
            return
        end
        if not isTable(args) or not isValidCrateId(args[1]) then
            blockAction(src, 'sync', 'invalid_crateSync_args')
            return
        end
        local crateId = args[1]
        local crateConfig = Config['OilRigSetup']['crates'][crateId]
        if not crateConfig or activeHeist.crates[crateId] then
            blockAction(src, 'sync', 'invalid_or_duplicate_crate', ('crate=%s'):format(tostring(crateId)))
            return
        end
        activeHeist.crates[crateId] = { looted = false, coords = crateConfig.coords }
    elseif syncType == 'hackSync' then
        if not isSessionOwner(src) or not isState(HEIST_STATE.STARTING) then
            blockAction(src, 'sync', 'hackSync_forbidden')
            return
        end
        setHeistState(HEIST_STATE.HACKING, 'hack_sync_started')
    elseif syncType == 'removeHack' then
        if not isSessionOwner(src) or not isState(HEIST_STATE.HACKING) then
            blockAction(src, 'sync', 'removeHack_forbidden')
            return
        end
    elseif syncType == 'removeCrate' then
        if not isSessionMember(src) or not isState(HEIST_STATE.LOOTING) then
            blockAction(src, 'sync', 'removeCrate_forbidden')
            return
        end
        if not isTable(args) or not isNumber(args[1]) then
            blockAction(src, 'sync', 'invalid_removeCrate_args')
            return
        end
    elseif syncType == 'resetCrates' then
        if not isSessionOwner(src) then
            blockAction(src, 'sync', 'resetCrates_forbidden')
            return
        end
        resetActiveHeist()
    end

    TriggerClientEvent('oilrig:client:sync', -1, syncType, args)
end)

RegisterServerEvent('oilrig:server:hackResult')
AddEventHandler('oilrig:server:hackResult', function(success)
    local src = source
    local allowed = consumeRateLimit(src, 'hackResult', rateLimits.hackResult)
    if not allowed then
        blockAction(src, 'hack_result', 'rate_limited')
        return
    end
    if type(success) ~= 'boolean' then
        blockAction(src, 'hack_result', 'invalid_payload')
        return
    end
    if not activeHeist or not isSessionOwner(src) or not isState(HEIST_STATE.HACKING) then
        blockAction(src, 'hack_result', 'forbidden')
        return
    end

    if success then
        activeHeist.hacked = true
        logEvent('hack_success', src, 'minigame_success', '', 'hack_result')
        setHeistState(HEIST_STATE.LOOTING, 'hack_success')
    else
        activeHeist.hacked = false
        logEvent('hack_failed', src, 'minigame_failed', '', 'hack_result')
        setHeistState(HEIST_STATE.STARTING, 'hack_failed')
        TriggerClientEvent('oilrig:client:sync', -1, 'hackSync')
    end
end)

RegisterServerEvent('oilrig:server:finish')
AddEventHandler('oilrig:server:finish', function()
    local src = source
    local allowed = consumeRateLimit(src, 'finish', rateLimits.finish)
    if not allowed then
        blockAction(src, 'finish', 'rate_limited')
        return
    end
    if not activeHeist then
        blockAction(src, 'finish', 'no_active_session')
        return
    end
    if not isSessionOwner(src) then
        blockAction(src, 'finish', 'not_owner')
        return
    end
    if not isState(HEIST_STATE.COMPLETED, HEIST_STATE.LOOTING) then
        blockAction(src, 'finish', 'invalid_state')
        return
    end

    setHeistState(HEIST_STATE.COOLDOWN, 'finish_called')
    logEvent('finish', src, 'finish_called', '', 'finish')
    TriggerClientEvent('oilrig:client:sync', -1, 'resetCrates')
    resetActiveHeist()
end)
