fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_reputation'
description 'Réputation globale du joueur sur deux axes (légale / illégale) : paliers nommés, déclin lent, exports pour débloquer contrats, remises ou accès dans les autres scripts (désactivé par défaut)'
version '1.0.0'

shared_scripts { 'config.lua', 'lib.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }
dependencies { 'es_extended', 'oxmysql' }
