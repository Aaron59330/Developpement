fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pickax_theme'
description 'Thème général Pickax : couleur, nom et logo communs à toutes les interfaces (réglés dans pickax_core/config.lua)'
version '1.0.0'

-- Pas de script : ressource de données.
--  • theme.js  : valeurs de secours + application automatique aux interfaces NUI (couleur, nom, logo)
--  • logo/     : logo du serveur (logo/logo.png par défaut, remplaçable)
--  • theme.lua : inclus par les autres ressources ('@pickax_theme/theme.lua') pour lire la même couleur côté Lua
files { 'edrp-ui.css', 'edrp-builder.css', 'pickax.css', 'fonts.css', 'fonts/*', 'rivals.css', 'teko.woff', 'pro-hud.css', 'pro.css', 'bb-nav.js', 'theme.js', 'theme.lua', 'theme_live.json', 'logo/*' }
