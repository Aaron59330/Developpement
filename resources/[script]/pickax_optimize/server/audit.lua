-- Journal d'audit des mouvements d'argent : exports.pickax_optimize:Audit(src, 'boutique', -1500, 'bank', 'Achat : Adder')
-- Consultation : /audit [nombre] (staff). Purgé automatiquement (voir Config.Purge).
local function who(src)
    if not src or src == 0 then return 'console', 'console' end
    local license, name = 'inconnu', GetPlayerName(src) or '?'
    for _, id in ipairs(GetPlayerIdentifiers(src)) do if id:sub(1, 8) == 'license:' then license = id break end end
    return license, name
end

function PickaxAudit(src, source, amount, account, note)
    local license, name = who(src)
    MySQL.insert('INSERT INTO `pickax_audit` (`license`, `name`, `source`, `amount`, `account`, `note`) VALUES (?, ?, ?, ?, ?, ?)',
        { license, name, tostring(source or ''):sub(1, 40), math.floor(tonumber(amount) or 0), tostring(account or ''):sub(1, 20), tostring(note or ''):sub(1, 200) })
end
exports('Audit', PickaxAudit)

local function isStaff(src)
    if src == 0 then return true end
    local ok, xPlayer = pcall(function() return exports.es_extended:getSharedObject().GetPlayerFromId(src) end)
    return ok and xPlayer and Config.AdminGroups[xPlayer.getGroup()] == true
end

RegisterCommand('audit', function(src, args)
    if not isStaff(src) then return end
    local n = math.min(tonumber(args[1]) or 15, 50)
    local rows = MySQL.query.await('SELECT `at`, `name`, `source`, `amount`, `account`, `note` FROM `pickax_audit` ORDER BY `id` DESC LIMIT ?', { n }) or {}
    local out = { ('Audit : %d dernières lignes'):format(#rows) }
    for _, r in ipairs(rows) do out[#out + 1] = ('%s | %s | %s | %+d $ (%s) | %s'):format(tostring(r.at), r.name, r.source, r.amount, r.account, r.note) end
    if src == 0 then print(table.concat(out, '\n')) else TriggerClientEvent('chat:addMessage', src, { args = { 'Audit', table.concat(out, '\n') } }) end
end, false)
