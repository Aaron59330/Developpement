fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_radar'
description 'Radars automatiques : excès de vitesse constaté par le serveur, amende selon le dépassement, facture versée au compte de la police (désactivé par défaut)'
version '1.0.0'

shared_scripts { 'config.lua', 'lib.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }
client_scripts { 'client/main.lua' }
dependencies { 'es_extended', 'oxmysql' }
