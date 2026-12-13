fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_context'
description 'Affichage du menu contextuel (style ox_lib) : sous-menus en cascade à côté du personnage ; les actions viennent de pickax_core/players/contextMenu'
version '2.0.0'

shared_script 'config.lua'
client_script 'client/main.lua'
dependency 'pickax_core'

ui_page 'html/index.html'
files { 'html/index.html', 'html/fonts.css', 'html/style.css', 'html/menu.css', 'html/script.js', 'html/fonts/*' }
