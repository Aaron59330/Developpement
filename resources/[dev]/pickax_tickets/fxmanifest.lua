fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_tickets'
description 'Tickets joueurs (/report) et historique des sanctions par joueur (/warn, /history) pour le staff (désactivé par défaut)'
version '1.0.0'

shared_scripts { 'config.lua', 'lib.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }
dependencies { 'es_extended', 'oxmysql' }
