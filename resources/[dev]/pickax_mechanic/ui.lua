-- Remplace les interfaces d'ox_lib (notifications, menus, formulaires, confirmations, barres de progression) par celles du serveur.
-- Copie de ce fichier dans chaque ressource (shared_scripts { '@ox_lib/init.lua', 'ui.lua', ... }) : plus d'interface ox_lib, même syntaxe lib.*
-- Les appels lib.notify / lib.progressBar / lib.registerContext + lib.showContext / lib.inputDialog / lib.alertDialog gardent la même syntaxe.
if IsDuplicityVersion() then return end

lib = lib or {}

lib.notify = function(d)
    if GetResourceState('pickax_notify') == 'started' then exports.pickax_notify:Notify(d)
    else BeginTextCommandThefeedPost('STRING') AddTextComponentSubstringPlayerName(type(d) == 'table' and (d.description or '') or tostring(d)) EndTextCommandThefeedPostTicker(false, false) end
end

lib.progressBar = function(cfg) return exports.pickax_skillgames:Progress(cfg) end

local contexts = {}
lib.registerContext = function(c) if type(c) == 'table' and c.id then contexts[c.id] = c end end
-- Menus à liste : RageUI (pickax_core/players/contextlist, réglable dans son config.lua) ; repli sur le menu NUI si le core est arrêté ou l'option désactivée
local function ragelist()
    if GetResourceState('pickax_core') ~= 'started' then return false end
    local ok, on = pcall(function() return exports.pickax_core:ContextListEnabled() end)
    return ok and on == true
end
lib.showContext = function(id)
    local c = contexts[id]
    if not c then return end
    if ragelist() then exports.pickax_core:ShowContext({ id = id, contexts = contexts })
    else exports.pickax_skillgames:ShowMenu({ title = c.title, options = c.options }) end
end
lib.hideContext = function()
    if ragelist() then pcall(function() exports.pickax_core:CloseContext() end) end
    exports.pickax_skillgames:CloseKit()
end

lib.inputDialog = function(title, fields, opts) return exports.pickax_skillgames:Input({ title = title, fields = fields }) end
lib.alertDialog = function(cfg) return exports.pickax_skillgames:Confirm(cfg) end
