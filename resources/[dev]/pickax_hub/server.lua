-- Données du hub qui ne viennent pas déjà d'ailleurs : véhicules du joueur et niveau / XP (pickax_xp).
local ESX = exports['es_extended']:getSharedObject()

ESX.RegisterServerCallback('pickax_hub:vehicles', function(src, cb)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return cb({}) end
    MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE owner = @o', { ['@o'] = xPlayer.identifier }, function(rows)
        local out = {}
        for _, r in ipairs(rows or {}) do
            local props = type(r.vehicle) == 'string' and json.decode(r.vehicle) or {}
            local stored = r.stored
            if stored == nil then stored = r.state end
            out[#out + 1] = { plate = r.plate, model = props and props.model or nil, fuel = props and props.fuelLevel or nil, engine = props and props.engineHealth or nil, stored = (stored == 1 or stored == true) }
        end
        cb(out)
    end)
end)

ESX.RegisterServerCallback('pickax_hub:xp', function(src, cb)
    if GetResourceState('pickax_xp') ~= 'started' then return cb(false) end
    local ok, info = pcall(function() return exports['pickax_xp']:Info(src) end)
    cb(ok and info or false)
end)
