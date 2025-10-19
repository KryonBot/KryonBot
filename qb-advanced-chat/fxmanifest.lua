fx_version 'cerulean'
game 'gta5'

name 'qb-advanced-chat'
description 'Advanced modern chat for QBCore'
author 'cursor-agent'
version '1.0.0'
lua54 'yes'

ui_page 'html/index.html'

files {
  'html/index.html',
  'html/styles.css',
  'html/app.js'
}

shared_scripts {
  'config.lua'
}

client_scripts {
  '@qb-core/shared/locale.lua',
  'client/client.lua'
}

server_scripts {
  '@qb-core/shared/locale.lua',
  'server/server.lua'
}
