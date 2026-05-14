-- NiMa OilRigheist
-- Author: NÉªMá´€
-- Discord: nima_61161

Config = {}
Config['Branding'] = {
    Name = 'NiMa OilRigheist',
    Author = 'NÉªMá´€',
    Discord = 'nima_61161',
    Invite = 'https://discord.gg/aevtyT7h2N'
}
Config['Security'] = {
    EnableValidation = true,
    Debug = false
}
Config['UpdateCheck'] = {
    Enabled = true,
    CurrentVersion = '1.0.0',
    VersionUrl = 'https://raw.githubusercontent.com/NiMA264/nima_oilrigheist/main/version.json',
    ReleaseUrl = 'https://github.com/NiMA264/nima_oilrigheist/releases'
}

Config['OilRigHeist'] = {
    ['framework'] = {
        name = 'ESX', -- Only ESX or QB.
        scriptName = 'es_extended', -- Framework script name work framework exports. (Example: qb-core or es_extended)
        eventName = 'esx:getSharedObject', -- If your framework using trigger event for shared object, you can set in here.
        targetScript = 'ox_target' -- Target script name (qtarget or qb-target or ox_target)
    },
    ["dispatch"] = "default", -- cd_dispatch | qs-dispatch | ps-dispatch | rcore_dispatch | default
    ['requiredPoliceCount'] = 1, -- required police count for start heist
    ['dispatchJobs'] = {'police', 'sheriff'},
    ['requiredItems'] = { -- Add this items to database or shared. Don't change the order, you can change the item names.
        'hack_usb',
    },
    ['nextRob'] = 7200, -- Seconds for next heist
    ['startHeist'] ={ -- Heist start coords
        pos = vector3(344.9821, 3392.6367, 36.4033),
        peds = {
            {pos = vector3(344.7488, 3393.1152, 36.4034), heading = 180.85, ped = 's_m_m_highsec_01'},
            {pos = vector3(347.0829, 3392.9673, 36.4034), heading = 111.78, ped = 's_m_m_highsec_02'},
            {pos = vector3(342.8435, 3391.8499, 36.4034), heading = 292.42, ped = 's_m_m_fiboffice_02'}
        }
    },
    ['requiredPlayersForHeist'] = 2, -- Required players for start heist.
    ['crateSettings'] = {
        ['crateCount'] = 6, -- Crate with items count for every heist. (Max 10)
        ['crateItems'] = { -- Items for every crate.
            {itemName = 'scrap',   itemCount = function() return math.random(1, 5) end, chance = 90},
            {itemName = 'scrap2',  itemCount = function() return math.random(1, 5) end, chance = 80},
            {itemName = 'scrap3',  itemCount = function() return math.random(1, 5) end, chance = 70},
        },
        ['lootTime'] = 5, -- Seconds
    }
}

Config['OilRigSetup'] = {
    ['middleArea'] = vector3(4337.5386, 3792.7949, 25.3545),
    ['guards'] = { 
        ['peds'] = {-- These coords are for guard peds, you can add new guard peds.
            {coords = vector3(4330.9819, 3827.1462, 10.8563),  heading = 141.2505, model = 'hc_driver'},
            {coords = vector3(4339.9419, 3828.9431, 14.8749),  heading = 318.4076, model = 'csb_janitor'},
            {coords = vector3(4329.1089, 3754.8154, 14.8555),  heading = 177.04, model = 'hc_gunman'},
            {coords = vector3(4337.2993, 3756.7263, 10.8369),  heading = 299.2262, model = 'hc_driver'},
            {coords = vector3(4283.6011, 3782.8726, 84.7442),  heading = 12.0221, model = 'csb_janitor'},
            {coords = vector3(4345.8657, 3762.2153, 25.3568),  heading = 215.7623,  model = 'hc_gunman'},
            {coords = vector3(4318.4810, 3772.7405, 25.3575),  heading = 273.3051, model = 'csb_janitor'},
            {coords = vector3(4327.5537, 3783.9746, 42.3338),  heading = 86.5094, model = 'hc_gunman'},
            {coords = vector3(4332.9028, 3802.9629, 42.3338),  heading = 283.2232, model = 'hc_driver'},
            {coords = vector3(4325.3252, 3793.7886, 17.9307),  heading = 40.6024, model = 'csb_janitor'},
            {coords = vector3(4341.7197, 3794.8806, 17.9592),  heading = 91.2477, model = 'csb_janitor'},
            {coords = vector3(4334.9170, 3810.8396, 17.9388),  heading = 171.5949, model = 'hc_gunman'},
            {coords = vector3(4324.3530, 3811.5947, 25.3584),  heading = 214.1521, model = 'csb_janitor'},
            {coords = vector3(4339.0205, 3793.9180, 25.3572),  heading = 294.1839, model = 'csb_janitor'},
            {coords = vector3(4329.1011, 3774.3403, 25.3575),  heading = 91.2478, model = 'hc_gunman'},
            {coords = vector3(4350.1646, 3835.9546, 25.3575),  heading = 301.0384, model = 'hc_driver'},
            {coords = vector3(4287.1030, 3780.9285, 73.2289),  heading = 289.3742, model = 'csb_janitor'},
            {coords = vector3(4345.0361, 3798.6101, 18.1606),  heading = 86.9946, model = 'hc_gunman'},
            {coords = vector3(4281.2466, 3811.1758, 22.0223),  heading = 50.7403, model = 'csb_janitor'},
        },
        ['weapons'] = {'WEAPON_PISTOL', 'WEAPON_ASSAULTSMG', 'WEAPON_ASSAULTRIFLE'} -- You can change this.
    },
    ['crates'] = {
        {coords = vector3(4355.4141, 3840.3862, 25.3578), heading = 6.0},
        {coords = vector3(4293.8623, 3820.4963, 25.3578), heading = 269.7837},
        {coords = vector3(4325.5078, 3745.8860, 25.3575), heading = 178.3387},
        {coords = vector3(4294.4927, 3760.8193, 25.3574), heading = 90.0},
        {coords = vector3(4300.8203, 3760.5588, 25.3574), heading = 268.3042},
        {coords = vector3(4309.0938, 3775.9170, 25.3575), heading = 180.4046},
        {coords = vector3(4347.3638, 3784.6035, 17.9603), heading = 267.4897},
        {coords = vector3(4325.2378, 3788.6558, 17.9307), heading = 90.0},
        {coords = vector3(4333.4038, 3769.5754, 17.9387), heading = 358.9403},
        {coords = vector3(4310.2466, 3797.5264, 3.0553), heading = 176.0},
    },
    ['laptop'] = {coords = vector3(4308.5527, 3812.3987, 25.3578), heading = 314.0176}
}

policeAlert = function(coords)
    if Config['OilRigHeist']["dispatch"] == "default" then
        TriggerServerEvent('oilrig:server:policeAlert', coords)
    elseif Config['OilRigHeist']["dispatch"] == "cd_dispatch" then
        local data = exports['cd_dispatch']:GetPlayerInfo()
        TriggerServerEvent('cd_dispatch:AddNotification', {
            job_table = Config["OilRigHeist"]['dispatchJobs'], 
            coords = coords,
            title = Config['Branding']['Name'],
            message = 'A '..data.sex..' robbing a '..Config['Branding']['Name']..' at '..data.street, 
            flash = 0,
            unique_id = data.unique_id,
            sound = 1,
            blip = {
                sprite = 431, 
                scale = 1.2, 
                colour = 3,
                flashes = false, 
                text = '911 - '..Config['Branding']['Name'],
                time = 5,
                radius = 0,
            }
        })
    elseif Config['OilRigHeist']["dispatch"] == "qs-dispatch" then
        local playerData = exports['qs-dispatch']:GetPlayerInfo()
        TriggerServerEvent('qs-dispatch:server:CreateDispatchCall', {
            job = Config["OilRigHeist"]['dispatchJobs'],
            callLocation = coords,
            message = " street_1: ".. playerData.street_1.. " street_2: ".. playerData.street_2.. " sex: ".. playerData.sex,
            flashes = false,
            image = image or nil,
            blip = {
                sprite = 431,
                scale = 1.2,
                colour = 3,
                flashes = false,
                text = Config['Branding']['Name'],
                time = (20 * 1000),     --20 secs
            }
        })
    elseif Config['OilRigHeist']["dispatch"] == "ps-dispatch" then
        local dispatchData = {
            message = Config['Branding']['Name'],
            codeName = 'oilrig',
            code = '10-90',
            icon = 'fas fa-store',
            priority = 2,
            coords = coords,
            gender = IsPedMale(PlayerPedId()) and 'Male' or 'Female',
            street = Config['Branding']['Name'],
            camId = nil,
            jobs = Config["OilRigHeist"]['dispatchJobs'],
        }
        TriggerServerEvent('ps-dispatch:server:notify', dispatchData)
    elseif Config['OilRigHeist']["dispatch"] == "rcore_dispatch" then
        local data = {
            code = '10-64', -- string -> The alert code, can be for example '10-64' or a little bit longer sentence like '10-64 - Shop robbery'
            default_priority = 'high', -- 'low' | 'medium' | 'high' -> The alert priority
            coords = coords, -- vector3 -> The coords of the alert
            job = Config["OilRigHeist"]['dispatchJobs'], -- string | table -> The job, for example 'police' or a table {'police', 'ambulance'}
            text = Config['Branding']['Name'], -- string -> The alert text
            type = 'alerts', -- alerts | shop_robbery | car_robbery | bank_robbery -> The alert type to track stats
            blip_time = 5, -- number (optional) -> The time until the blip fades
            blip = { -- Blip table (optional)
                sprite = 431, -- number -> The blip sprite: Find them here (https://docs.fivem.net/docs/game-references/blips/#blips)
                colour = 3, -- number -> The blip colour: Find them here (https://docs.fivem.net/docs/game-references/blips/#blip-colors)
                scale = 1.2, -- number -> The blip scale
                text = Config['Branding']['Name'], -- number (optional) -> The blip text
                flashes = false, -- boolean (optional) -> Make the blip flash
                radius = 0, -- number (optional) -> Create a radius blip instead of a normal one
            }
        }
        TriggerServerEvent('rcore_dispatch:server:sendAlert', data)
    end
end

Strings = {
    ['wait_nextrob'] = 'You have to wait this long to undress again',
    ['minute'] = 'minute.',
    ['need_this'] = 'You need this: ',
    ['need_police'] = 'Not enough police in the city.',
    ['total_money'] = 'You got this: ',
    ['police_alert'] = 'NiMa OilRigheist alert! Check your gps.',
    ['not_cop'] = 'You are not cop!',
    ['need_people'] = 'Count of people required for heist: ',
    ['oilrig_blip'] = 'NiMa OilRigheist',
    ['heist_info'] = 'Go to the location marked on the GPS with your crew. Take plenty of weapons and armor.',
    ['hack_info'] = 'Full boxes marked on GPS.',
    ['looting'] = 'LOOTING',

    --Target labels
    ['t_heist'] = 'NiMa OilRigheist',
    ['t_search'] = 'Search Crate',
    ['t_laptop'] = 'Hack Laptop',

    --For minigame
    ['confirm'] = 'Confirm',
    ['change'] = 'Change vertical',
    ['change_slice'] = 'Change slice',
    ['exit'] = 'Exit',
}

