fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_optimize'
description 'Optimisation et fiabilité : index SQL, purge des journaux, cache, migrations SQL versionnées, journal d\'audit des mouvements d\'argent, limiteur anti-abus, /pickaxdoctor et /pickaxcheck'
version '1.1.0'

server_scripts { '@oxmysql/lib/MySQL.lua', 'config.lua', 'server/lib.lua', 'server/cache.lua', 'server/migrate.lua', 'server/audit.lua', 'server/ratelimit.lua', 'server/check.lua', 'server/joinwatch.lua', 'server/main.lua' }
files { 'migrations/*.sql' }
dependencies { 'oxmysql' }
