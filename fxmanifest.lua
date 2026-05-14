-- NiMa OilRigheist
-- Author: NɪMᴀ
-- Discord: nima_61161

fx_version 'cerulean'
games { 'rdr3', 'gta5' }

lua54 'yes'
name 'NiMa OilRigheist'
author 'NɪMᴀ'
description 'NiMa OilRigheist - FiveM Oil Rig Heist Resource'
version '1.0.0'

shared_script '@es_extended/imports.lua'

shared_scripts {
    'config.lua'
}

server_scripts {
    'editable_server.lua',
	'server.lua'
}

client_scripts {
    'editable_functions.lua',
	'client.lua',
    'fingerprint.lua'
}

escrow_ignore {
    '[items]',
    'config.lua',
    'editable_functions.lua',
    'editable_server.lua',
    'server.lua'
}
