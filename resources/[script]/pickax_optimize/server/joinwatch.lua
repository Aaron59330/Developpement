-- Surveillance de la connexion : si un joueur reste bloqué sur « Awaiting scripts » (son personnage ESX n'est jamais chargé),
-- la console serveur indique la cause probable au lieu de rester muette.
local W = Config.JoinWatch
if not W or not W.Enabled then return end

local function state(r) return GetResourceState(r) end

local function diagnose(src, name)
    local out = {}
    local function bad(t) out[#out + 1] = '^1 - ^0' .. t end
    for _, r in ipairs(W.Resources) do
        if state(r) ~= 'started' then bad(('la ressource ^3%s^0 n\'est pas démarrée (état : %s)'):format(r, state(r))) end
    end
    local onesync = GetConvar('onesync', 'off')
    if onesync == 'off' or onesync == 'legacy' then bad('OneSync n\'est pas actif (ajoute « set onesync on » dans server.cfg)') end
    local okDb, one = pcall(MySQL.scalar.await, 'SELECT 1')
    if not okDb or one ~= 1 then bad('la base de données ne répond pas (vérifie mysql_connection_string)') end
    local hasId = false
    for _, id in ipairs(GetPlayerIdentifiers(src)) do if id:find('^license:') then hasId = true end end
    if not hasId then bad('le joueur n\'a pas de licence Rockstar (identifiant license: absent)') end
    if #out == 0 then
        bad('aucune cause côté serveur trouvée : regarde la console F8 du joueur (erreur rouge) et la console serveur autour de la connexion')
    end
    print(('^3[pickax_optimize] Le joueur ^5%s^3 (id %d) n\'est pas chargé %d s après sa connexion — causes possibles :^0'):format(name, src, W.After // 1000))
    for _, l in ipairs(out) do print(l) end
end

AddEventHandler('playerJoining', function()
    local src = source
    local name = GetPlayerName(src) or '?'
    SetTimeout(W.After, function()
        if GetPlayerName(src) ~= name then return end   -- parti entre-temps
        local ok, xPlayer = pcall(function() return exports.es_extended:getSharedObject().GetPlayerFromId(src) end)
        if not (ok and xPlayer) then diagnose(src, name) end
    end)
end)
