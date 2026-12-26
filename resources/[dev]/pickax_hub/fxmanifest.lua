fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_hub'
description 'Menu regroupé (F5) : accueil, factures, documents, entreprises, VIP, touches, commandes — style verre. Les données viennent de pickax_core, rien n\'est dupliqué.'
version '1.0.0'

shared_script 'config.lua'
client_script 'client.lua'
server_scripts { '@oxmysql/lib/MySQL.lua', 'server.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/script.js' }

dependencies { 'es_extended', 'pickax_core', 'oxmysql' }
