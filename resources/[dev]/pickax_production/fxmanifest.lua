fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_production'
description 'Chaînes de production : usines avec recettes (matières premières → produits, durée), lots à récupérer plus tard, liées à pickax_economy (offre / demande). Désactivé par défaut'
version '1.0.0'

shared_scripts { '@ox_lib/init.lua', 'config.lua', 'lib.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }
client_scripts { 'client/main.lua' }
dependencies { 'es_extended', 'ox_inventory', 'oxmysql', 'ox_lib' }
