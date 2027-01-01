fx_version 'cerulean'
game 'gta5'
lua54 'yes'
use_experimental_fxv2_oal 'yes'

name 'SY_Hud'
description 'HUD for ESX, QBCore, Qbox and standalone servers'
version '1.1.0'

shared_script '@ox_lib/init.lua'

client_script 'client/init.lua'
server_script 'server/init.lua'

ui_page 'web/dist/index.html'

files {
    'shared/*.lua',
    'shared/*.json',
    'shared/bridge/init.lua',
    'shared/bridge/client/*.lua',
    'client/*.lua',
    'web/dist/index.html',
    'web/dist/assets/*',
}

dependency 'ox_lib'
