fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_taxes'
description 'Impôts et allocations : impôt sur la fortune par tranches (banque), allocation pour les sans-emploi, TVA calculable par les autres scripts — versés au compte de l\'État (désactivé par défaut)'
version '1.0.0'

shared_scripts { 'config.lua', 'lib.lua' }
server_scripts { 'server/main.lua' }
dependencies { 'es_extended' }
