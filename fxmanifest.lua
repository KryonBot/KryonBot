fx_version 'cerulean'
game 'gta5'

author 'Tu Nombre'
description 'Chat Avanzado para QBCore - Sistema de chat moderno con comandos y interfaz mejorada'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/sounds/*.ogg'
}

dependencies {
    'qb-core'
}

lua54 'yes'