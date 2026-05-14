-- NiMa OilRigheist
-- Author: NɪMᴀ
-- Discord: nima_61161

math.randomseed(GetGameTimer())
OilRigHeist = {
    ['startPeds'] = {}
}
crateIndexCheck = {}

ESX, QBCore, targetScript = nil, nil, Config['OilRigHeist']['framework']['targetScript']
Citizen.CreateThread(function()
    if Config['OilRigHeist']['framework']['name'] == 'ESX' then
        while not ESX do
            pcall(function() ESX = exports[Config['OilRigHeist']['framework']['scriptName']]:getSharedObject() end)
            if not ESX then
                TriggerEvent(Config['OilRigHeist']['framework']['eventName'], function(library)
                    ESX = library
                end)
            end
            Citizen.Wait(1)
        end
    elseif Config['OilRigHeist']['framework']['name'] == 'QB' then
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
end)

function TriggerCallback(cbName, cb, data)
    if Config['OilRigHeist']['framework']['name'] == 'ESX' then
        ESX.TriggerServerCallback(cbName, function(cbData)
            if cb then cb(cbData) else return cbData end
        end, data)
    elseif Config['OilRigHeist']['framework']['name'] == 'QB' then
        QBCore.Functions.TriggerCallback(cbName, function(cbData)
            if cb then cb(cbData) else return cbData end
        end, data)
    end
end

Citizen.CreateThread(function()
    for k, v in pairs(Config['OilRigHeist']['startHeist']['peds']) do
        loadModel(v['ped'])
        OilRigHeist['startPeds'][k] = CreatePed(4, GetHashKey(v['ped']), v['pos']['x'], v['pos']['y'], v['pos']['z'] - 0.95, v['heading'], false, true)
        FreezeEntityPosition(OilRigHeist['startPeds'][k], true)
        SetEntityInvincible(OilRigHeist['startPeds'][k], true)
        SetBlockingOfNonTemporaryEvents(OilRigHeist['startPeds'][k], true)
    end

    while true do
        local waitMs = 1500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local nearestDistance = 99999.0

        for _, v in pairs(Config['OilRigHeist']['startHeist']['peds']) do
            local pedCoords = v['pos']
            local distance = #(playerCoords - vector3(pedCoords['x'], pedCoords['y'], pedCoords['z']))
            if distance < nearestDistance then
                nearestDistance = distance
            end

            if distance < 1.5 then
                ESX.ShowHelpNotification(Strings['t_heist'])
                waitMs = 0
                if IsControlJustReleased(0, 38) then
                    TriggerEvent('oilrig:client:startHeist')
                end
            end
        end

        if waitMs ~= 0 then
            if nearestDistance <= 10.0 then
                waitMs = 250
            elseif nearestDistance <= 40.0 then
                waitMs = 500
            end
        end
        Citizen.Wait(waitMs)
    end
end)

RegisterNetEvent('oilrig:client:startHeist')
AddEventHandler('oilrig:client:startHeist', function()
    TriggerCallback('oilrig:server:checkPlayersInArea', function(data)
        if data['status'] then
            TriggerCallback('oilrig:server:checkPoliceCount', function(policeData)
                if policeData['status'] then
                    TriggerCallback('oilrig:server:checkTime', function(timeData)
                        if timeData['status'] then
                            oilrigBlip = addBlip(Config['OilRigSetup']['middleArea'], 181, 1, Strings['oilrig_blip'])
                            ShowNotification(Strings['heist_info'])
                            SetupOilRig()
                        end
                    end)
                end
            end)
        end
    end)
end)

clientCrates = {}

RegisterNetEvent('oilrig:client:sync')
AddEventHandler('oilrig:client:sync', function(syncType, args)
    if syncType == 'crateSync' then
        local crateConfig = Config['OilRigSetup']['crates'][args[1]]
        clientCrates[#clientCrates + 1] = {
            coords = crateConfig['coords'],
            crateId = args[1]
        }
    elseif syncType == 'removeCrate' then
        table.remove(clientCrates, args[1])
    elseif syncType == 'resetCrates' then
        clientCrates = {}
        ClearArea(Config['OilRigSetup']['middleArea'], 100.0)
    elseif syncType == 'hackSync' then
        laptopCoords = Config['OilRigSetup']['laptop']['coords']
    elseif syncType == 'removeHack' then
        laptopCoords = nil
    end
end)

Citizen.CreateThread(function()
    while true do
        local waitMs = 1500
        local nearestDistance = 99999.0
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for i, crate in ipairs(clientCrates) do
            local distance = #(playerCoords - vector3(crate.coords.x, crate.coords.y, crate.coords.z))
            if distance < nearestDistance then
                nearestDistance = distance
            end
            if distance < 1.5 then
                ESX.ShowHelpNotification(Strings['t_search'])
                waitMs = 0
                if IsControlJustReleased(0, 38) then
                    TriggerEvent('oilrig:client:lootCrate', {crateIndex = i, crateId = crate.crateId, targetId = PlayerId()})
                end
            end
        end

        if laptopCoords then
            local distance = #(playerCoords - vector3(laptopCoords.x, laptopCoords.y, laptopCoords.z))
            if distance < nearestDistance then
                nearestDistance = distance
            end
            if distance < 1.5 then
                ESX.ShowHelpNotification(Strings['t_laptop'])
                waitMs = 0
                if IsControlJustReleased(0, 38) then
                    TriggerEvent('oilrig:client:hackLaptop')
                end
            end
        end

        if waitMs ~= 0 then
            if nearestDistance <= 10.0 then
                waitMs = 250
            elseif nearestDistance <= 40.0 then
                waitMs = 500
            end
        end
        Citizen.Wait(waitMs)
    end
end)

RegisterNetEvent('oilrig:client:hackLaptop')
AddEventHandler('oilrig:client:hackLaptop', function()
    TriggerCallback('oilrig:server:hasItem', function(callbackData)
        if callbackData and callbackData['status'] then
            TriggerServerEvent('oilrig:server:sync', 'removeHack')

            local ped = PlayerPedId()
            loadAnimDict('anim@heists@prison_heiststation@cop_reactions')
            TaskPlayAnim(ped, 'anim@heists@prison_heiststation@cop_reactions', 'cop_b_idle', 8.0, 8.0, -1, 1, 1, false, false, false)

            StartFingerprint(function(result)
                if result then
                    TriggerServerEvent('oilrig:server:hackResult', true)
                    ClearPedTasks(ped)
                    local crateBlips = {}

                    for k, v in pairs(clientCrates) do
                        local alpha = 250
                        crateBlips[k] = AddBlipForRadius(v.coords.x, v.coords.y, v.coords.z, 5.0)
                        SetBlipHighDetail(crateBlips[k], true)
                        SetBlipColour(crateBlips[k], 1)
                        SetBlipAlpha(crateBlips[k], alpha)
                        SetBlipAsShortRange(crateBlips[k], true)

                        Citizen.CreateThread(function()
                            while alpha ~= 0 do
                                Citizen.Wait(500)
                                alpha = alpha - 1
                                SetBlipAlpha(crateBlips[k], alpha)
                                if alpha == 0 then
                                    RemoveBlip(crateBlips[k])
                                    return
                                end
                            end
                        end)
                    end

                    ShowNotification(Strings['hack_info'])
                else
                    ClearPedTasks(ped)
                    TriggerServerEvent('oilrig:server:hackResult', false)
                end
            end)
        else
            ShowNotification(Strings['need_this'] .. (callbackData['label'] or ''))
        end
    end, {itemName = Config['OilRigHeist']['requiredItems'][1]})
end)

RegisterNetEvent('oilrig:client:lootCrate')
AddEventHandler('oilrig:client:lootCrate', function(data)
    if type(data) ~= 'table' or not data['crateIndex'] or not data['targetId'] or not data['crateId'] then
        print("^1ERROR: Invalid data passed to 'oilrig:client:lootCrate'. Expected table with 'crateIndex', 'crateId' and 'targetId'.^7")
        return
    end

    TriggerServerEvent('oilrig:server:sync', 'removeCrate', {data['crateIndex'], data['targetId']})

    local ped = PlayerPedId()
    loadAnimDict('mp_take_money_mg')
    TaskPlayAnim(ped, 'mp_take_money_mg', 'stand_cash_in_bag_loop', 1.0, 1.0, -1, 1, 1, false, false, false)

    AddTimerBar(Config['OilRigHeist']['crateSettings']['lootTime'], Strings['looting'], function(status)
        if status then
            ClearPedTasks(ped)
            TriggerServerEvent('oilrig:server:rewardItem', data)
        end
    end)
end)

guardPeds = {}
function SetupOilRig()
    while true do
        local waitMs = 1000
        local ped = PlayerPedId()
        local pedCo = GetEntityCoords(ped)
        local dist = #(pedCo - Config['OilRigSetup']['middleArea'])
        if dist <= 100.0 then
            break
        end
        if dist <= 200.0 then
            waitMs = 250
        end
        Wait(waitMs)
    end

    policeAlert(Config['OilRigSetup']['middleArea'])
    for i = 1, Config['OilRigHeist']['crateSettings']['crateCount'] do
        local crateIndex = math.random(1, #Config['OilRigSetup']['crates'])
        repeat
            if crateIndexCheck[crateIndex] then
                crateIndex = math.random(1, #Config['OilRigSetup']['crates'])
            end
            Wait(1)
        until not crateIndexCheck[crateIndex]
        crateIndexCheck[crateIndex] = true
        TriggerServerEvent('oilrig:server:sync', 'crateSync', {crateIndex})
    end
    crateIndexCheck = {}
    TriggerServerEvent('oilrig:server:sync', 'hackSync')

    local ped = PlayerPedId()
    SetPedRelationshipGroupHash(ped, GetHashKey('PLAYER'))
    AddRelationshipGroup('GuardPeds')
    for k, v in pairs(Config['OilRigSetup']['guards']['peds']) do
        loadModel(v['model'])
        guardPeds[k] = CreatePed(4, v['model'], v['coords'], 1, 1, 0)
        SetEntityHeading(guardPeds[k], v['heading'])
        NetworkRegisterEntityAsNetworked(guardPeds[k])
        networkID = NetworkGetNetworkIdFromEntity(guardPeds[k])
        SetNetworkIdCanMigrate(networkID, true)
        SetNetworkIdExistsOnAllMachines(networkID, true)
        SetEntityAsMissionEntity(guardPeds[k])
        SetEntityVisible(guardPeds[k], true)
        SetPedRelationshipGroupHash(guardPeds[k], GetHashKey('GuardPeds'))
        SetPedAccuracy(guardPeds[k], 50)
        SetPedArmour(guardPeds[k], 100)
        SetPedCanSwitchWeapon(guardPeds[k], true)
        SetPedDropsWeaponsWhenDead(guardPeds[k], false)
        SetPedFleeAttributes(guardPeds[k], 0, false)
        local randomWeapon = math.random(1, #Config['OilRigSetup']['guards']['weapons'])
        GiveWeaponToPed(guardPeds[k], GetHashKey(Config['OilRigSetup']['guards']['weapons'][randomWeapon]), 255, false, false)
        TaskGuardCurrentPosition(guardPeds[k], 115.0, 115.0, 1)
        Wait(50)
    end
    SetRelationshipBetweenGroups(0, GetHashKey('PLAYER'), GetHashKey('PLAYER'))
    SetRelationshipBetweenGroups(0, GetHashKey('GuardPeds'), GetHashKey('GuardPeds'))
    SetRelationshipBetweenGroups(5, GetHashKey('GuardPeds'), GetHashKey('PLAYER'))
    SetRelationshipBetweenGroups(5, GetHashKey('PLAYER'), GetHashKey('GuardPeds'))
    CreateThread(function()
        Wait(20000)
        RemoveBlip(oilrigBlip)
    end)
end

function loadPtfxAsset(dict)
    while not HasNamedPtfxAssetLoaded(dict) do
        RequestNamedPtfxAsset(dict)
        Citizen.Wait(50)
    end
end

function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Citizen.Wait(50)
    end
end

function loadModel(model)
    if type(model) == 'number' then
        model = model
    else
        model = GetHashKey(model)
    end
    while not HasModelLoaded(model) do
        RequestModel(model)
        Citizen.Wait(0)
    end
end

function addBlip(coords, sprite, colour, text)
    local blip = AddBlipForCoord(coords)
    SetBlipSprite(blip, sprite)
    SetBlipColour(blip, colour)
    SetBlipScale(blip, 0.8)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(text)
    EndTextCommandSetBlipName(blip)
    return blip
end
