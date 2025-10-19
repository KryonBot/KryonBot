fx_version 'cerulean'
 game 'gta5'

 name 'qb-advanced-chat'
 author 'assistant'
 description 'Advanced modern chat for QBCore with NUI'
 version '1.0.0'

 ui_page 'web/index.html'

 files {
   'web/index.html',
   'web/app.js',
   'web/app.css',
   'web/fonts/*',
   'web/sounds/*'
 }

 shared_scripts {
   '@qb-core/shared/locale.lua',
   'locales/*.lua',
   'config.lua'
 }

 client_scripts {
   'client/main.lua'
 }

 server_scripts {
   '@oxmysql/lib/MySQL.lua',
   'server/main.lua'
 }

 lua54 'yes'
