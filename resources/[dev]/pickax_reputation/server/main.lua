local ESX = exports['es_extended']:getSharedObject()
local cache = {}   -- [src] = { license, legal, illegal, dirty }
local AX = { legal = true, illegal = true }

MySQL.ready(function()
    MySQL.query.await('CREATE TABLE IF NOT EXISTS `pickax_reputation` (`license` VARCHAR(60) NOT NULL, `legal` INT NOT NULL DEFAULT 0, `illegal` INT NOT NULL DEFAULT 0, `updated` INT NOT NULL DEFAULT 0, PRIMARY KEY (`license`))')
end)

local function licenseOf(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do if id:sub(1, 8) == 'license:' then return id end end
end

local function load(src)
    if cache[src] then return cache[src] end
    local lic = licenseOf(src)
    if not lic then return nil end
    local r = MySQL.single.await('SELECT `legal`, `illegal`, `updated` FROM `pickax_reputation` WHERE `license` = ?', { lic })
    local d = { license = lic, legal = r and r.legal or 0, illegal = r and r.illegal or 0 }
    if r and r.updated and r.updated > 0 then
        local days = (os.time() - r.updated) / 86400
        d.legal = RepLib.decay(d.legal, days, Config.DecayPerDay, Config.Min)
        d.illegal = RepLib.decay(d.illegal, days, Config.DecayPerDay, Config.Min)
        d.dirty = true
    end
    cache[src] = d
    return d
end

local function save(d)
    if not d then return end
    MySQL.update('INSERT INTO `pickax_reputation` (`license`, `legal`, `illegal`, `updated`) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE `legal` = VALUES(`legal`), `illegal` = VALUES(`illegal`), `updated` = VALUES(`updated`)',
        { d.license, d.legal, d.illegal, os.time() })
    d.dirty = false
end

-- exports.pickax_reputation:Add(src, 'legal'|'illegal', points, 'raison') -> nouveau score, palier
exports('Add', function(src, axis, delta, reason)
    if not Config.Enabled or not AX[axis] then return nil end
    local d = load(tonumber(src))
    if not d then return nil end
    local before = select(1, RepLib.tier(d[axis], Config.Tiers[axis]))
    d[axis] = RepLib.add(d[axis], tonumber(delta) or 0, Config.Min, Config.Max)
    d.dirty = true
    local idx, name = RepLib.tier(d[axis], Config.Tiers[axis])
    if idx > before then TriggerClientEvent('esx:showNotification', src, ('Réputation %s : tu deviens ~y~%s~s~.'):format(axis == 'legal' and 'légale' or 'illégale', name)) end
    return d[axis], name
end)

exports('Get', function(src, axis)
    local d = load(tonumber(src))
    if not d or not AX[axis] then return 0, Config.Tiers[axis or 'legal'][1][2] end
    local _, name = RepLib.tier(d[axis], Config.Tiers[axis])
    return d[axis], name
end)

-- exports.pickax_reputation:HasTier(src, 'illegal', 3) -> true si le palier numéro 3 (« Parrain ») est atteint
exports('HasTier', function(src, axis, level)
    local d = load(tonumber(src))
    if not d or not AX[axis] then return false end
    return (select(1, RepLib.tier(d[axis], Config.Tiers[axis]))) >= (tonumber(level) or 1)
end)

exports('Reward', function(src, action)
    local r = Config.Rewards[action]
    if r then return exports[GetCurrentResourceName()]:Add(src, r.axis, r.amount, action) end
end)

RegisterCommand('rep', function(src)
    if src == 0 or not Config.Enabled then return end
    local d = load(src)
    if not d then return end
    local function line(axis, label)
        local idx, name, nxt = RepLib.tier(d[axis], Config.Tiers[axis])
        return ('%s : %d pts — %s%s'):format(label, d[axis], name, nxt and (' (prochain palier à ' .. nxt .. ')') or ' (maximum)')
    end
    TriggerClientEvent('chat:addMessage', src, { args = { 'Réputation', line('legal', 'Légale') .. '\n' .. line('illegal', 'Illégale') } })
end, false)

CreateThread(function()
    while true do
        Wait(300000)
        for _, d in pairs(cache) do if d.dirty then save(d) end end
    end
end)
AddEventHandler('playerDropped', function() local d = cache[source] cache[source] = nil save(d) end)
AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() then for _, d in pairs(cache) do save(d) end end end)
