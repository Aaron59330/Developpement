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


-- ───────────── Base de données ─────────────
MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS pickax_hub_quests (identifier VARCHAR(60) NOT NULL, quest VARCHAR(40) NOT NULL, progress INT NOT NULL DEFAULT 0, claimed TINYINT NOT NULL DEFAULT 0, day VARCHAR(10) NOT NULL DEFAULT '', PRIMARY KEY (identifier, quest))]])
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS pickax_hub_props (identifier VARCHAR(60) NOT NULL, prop VARCHAR(40) NOT NULL, mode VARCHAR(10) NOT NULL, since INT NOT NULL DEFAULT 0, PRIMARY KEY (identifier, prop))]])
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS pickax_hub_pets (id INT AUTO_INCREMENT PRIMARY KEY, identifier VARCHAR(60) NOT NULL, kind VARCHAR(30) NOT NULL, name VARCHAR(30) NOT NULL, hunger INT NOT NULL DEFAULT 100, health INT NOT NULL DEFAULT 100)]])
end)

local function idOf(src) local x = ESX.GetPlayerFromId(src) return x and x.identifier end
local function today() return os.date('%Y-%m-%d') end
local function questDef(id) for _, q in ipairs(Config.Quests) do if q.id == id then return q end end end
local function notify(src, t, title, d) TriggerClientEvent('pickax_notify:notify', src, { type = t, title = title, description = d }) end

-- ───────────── Quêtes ─────────────
local function questRows(id)
    local rows = MySQL.query.await('SELECT quest, progress, claimed, day FROM pickax_hub_quests WHERE identifier = ?', { id }) or {}
    local by = {}
    for _, r in ipairs(rows) do
        local q = questDef(r.quest)
        if q and q.kind == 'daily' and r.day ~= today() then r.progress, r.claimed = 0, 0 end
        by[r.quest] = r
    end
    return by
end

AddEventHandler('pickax_hub:action', function(src, action, n)
    local id = idOf(src)
    if not id then return end
    local by = questRows(id)
    for _, q in ipairs(Config.Quests) do
        if q.action == action then
            local r = by[q.id] or { progress = 0, claimed = 0 }
            if r.claimed ~= 1 and r.progress < q.count then
                local np = math.min(q.count, r.progress + (n or 1))
                MySQL.insert('INSERT INTO pickax_hub_quests (identifier, quest, progress, claimed, day) VALUES (?, ?, ?, 0, ?) ON DUPLICATE KEY UPDATE progress = VALUES(progress), claimed = 0, day = VALUES(day)', { id, q.id, np, today() })
                if np >= q.count then notify(src, 'success', 'Quête terminée', q.label .. ' — à réclamer dans le menu (F5).') end
            end
        end
    end
end)
exports('Progress', function(src, action, n) TriggerEvent('pickax_hub:action', src, action, n or 1) end)

ESX.RegisterServerCallback('pickax_hub:claim', function(src, cb, qid)
    local x, q = ESX.GetPlayerFromId(src), questDef(qid)
    if not x or not q then return cb(false) end
    local r = questRows(x.identifier)[qid]
    if not r or r.progress < q.count or r.claimed == 1 then return cb(false) end
    MySQL.update.await('UPDATE pickax_hub_quests SET claimed = 1, day = ? WHERE identifier = ? AND quest = ?', { today(), x.identifier, qid })
    x.addMoney(q.money)
    notify(src, 'success', 'Récompense', ('+%d $ — %s'):format(q.money, q.label))
    cb(true)
end)

-- ───────────── Propriétés ─────────────
local function propDef(id) for _, p in ipairs(Config.Properties) do if p.id == id then return p end end end
ESX.RegisterServerCallback('pickax_hub:propBuy', function(src, cb, pid, mode)
    local x, p = ESX.GetPlayerFromId(src), propDef(pid)
    if not x or not p or (mode ~= 'buy' and mode ~= 'rent') then return cb(false, 'Bien introuvable.') end
    if MySQL.scalar.await('SELECT 1 FROM pickax_hub_props WHERE prop = ?', { pid }) then return cb(false, 'Ce bien est déjà pris.') end
    local cost = mode == 'buy' and p.price or p.rent
    if x.getAccount('bank').money < cost then return cb(false, 'Fonds insuffisants en banque.') end
    x.removeAccountMoney('bank', cost)
    MySQL.insert.await('INSERT INTO pickax_hub_props (identifier, prop, mode, since) VALUES (?, ?, ?, ?)', { x.identifier, pid, mode, os.time() })
    cb(true, ('%s : %s.'):format(p.label, mode == 'buy' and 'acheté' or 'loué pour une semaine'))
end)
-- loyer : prélevé chaque semaine, sinon le bien est repris
CreateThread(function()
    while true do
        Wait(3600000)
        local rows = MySQL.query.await("SELECT identifier, prop, since FROM pickax_hub_props WHERE mode = 'rent'") or {}
        for _, r in ipairs(rows) do
            local p = propDef(r.prop)
            if p and os.time() - r.since >= 604800 then
                local x = ESX.GetPlayerFromIdentifier(r.identifier)
                if x and x.getAccount('bank').money >= p.rent then
                    x.removeAccountMoney('bank', p.rent) MySQL.update('UPDATE pickax_hub_props SET since = ? WHERE prop = ?', { os.time(), r.prop })
                    notify(x.source, 'info', 'Loyer', ('-%d $ — %s'):format(p.rent, p.label))
                elseif x then MySQL.update('DELETE FROM pickax_hub_props WHERE prop = ?', { r.prop }) notify(x.source, 'error', 'Loyer impayé', p.label .. ' vous a été repris.') end
            end
        end
    end
end)

-- ───────────── Animaux ─────────────
local function petKind(id) for _, p in ipairs(Config.Pets) do if p.id == id then return p end end end
ESX.RegisterServerCallback('pickax_hub:petAdopt', function(src, cb, kind, name)
    local x, k = ESX.GetPlayerFromId(src), petKind(kind)
    name = tostring(name or ''):gsub('[^%w%s%-]', ''):sub(1, 20)
    if not x or not k or name == '' then return cb(false, 'Choisissez un animal et un nom.') end
    if (MySQL.scalar.await('SELECT COUNT(*) FROM pickax_hub_pets WHERE identifier = ?', { x.identifier }) or 0) >= Config.PetSlots then return cb(false, 'Plus d\'emplacement libre.') end
    if x.getMoney() < k.price then return cb(false, 'Pas assez d\'argent liquide.') end
    x.removeMoney(k.price)
    MySQL.insert.await('INSERT INTO pickax_hub_pets (identifier, kind, name) VALUES (?, ?, ?)', { x.identifier, kind, name })
    cb(true, name .. ' vous a rejoint.')
end)
ESX.RegisterServerCallback('pickax_hub:petCare', function(src, cb, id, what)
    local x = ESX.GetPlayerFromId(src)
    if not x then return cb(false) end
    local cost = what == 'feed' and Config.PetFeed or Config.PetHeal
    if not MySQL.scalar.await('SELECT 1 FROM pickax_hub_pets WHERE id = ? AND identifier = ?', { id, x.identifier }) then return cb(false, 'Animal introuvable.') end
    if x.getMoney() < cost then return cb(false, 'Pas assez d\'argent liquide.') end
    x.removeMoney(cost)
    MySQL.update.await(what == 'feed' and 'UPDATE pickax_hub_pets SET hunger = 100 WHERE id = ?' or 'UPDATE pickax_hub_pets SET health = 100 WHERE id = ?', { id })
    cb(true, what == 'feed' and 'Votre compagnon a mangé.' or 'Votre compagnon est soigné.')
end)
-- la faim baisse avec le temps
CreateThread(function() while true do Wait(1800000) MySQL.update('UPDATE pickax_hub_pets SET hunger = GREATEST(0, hunger - 5), health = IF(hunger = 0, GREATEST(0, health - 5), health)') end end)

-- ───────────── État complet pour le menu ─────────────
ESX.RegisterServerCallback('pickax_hub:state', function(src, cb)
    local id = idOf(src)
    if not id then return cb({}) end
    local by, quests = questRows(id), {}
    for _, q in ipairs(Config.Quests) do
        local r = by[q.id] or { progress = 0, claimed = 0 }
        quests[#quests + 1] = { id = q.id, kind = q.kind, label = q.label, desc = q.desc, count = q.count, money = q.money, progress = r.progress, claimed = r.claimed == 1 }
    end
    local owned, taken = {}, {}
    for _, r in ipairs(MySQL.query.await('SELECT identifier, prop, mode FROM pickax_hub_props') or {}) do
        taken[r.prop] = true
        if r.identifier == id then owned[r.prop] = r.mode end
    end
    local props = {}
    for _, p in ipairs(Config.Properties) do
        props[#props + 1] = { id = p.id, label = p.label, zone = p.zone, price = p.price, rent = p.rent, x = p.coords.x, y = p.coords.y, mode = owned[p.id], taken = taken[p.id] and not owned[p.id] }
    end
    local pets = MySQL.query.await('SELECT id, kind, name, hunger, health FROM pickax_hub_pets WHERE identifier = ?', { id }) or {}
    for _, p in ipairs(pets) do local k = petKind(p.kind) p.label = k and k.label or p.kind p.model = k and k.model end
    local board, mine = {}, nil
    if GetResourceState('pickax_xp') == 'started' then
        local rows = MySQL.query.await("SELECT x.identifier, x.xp, u.firstname, u.lastname FROM pickax_xp x LEFT JOIN users u ON u.identifier = x.identifier ORDER BY x.xp DESC LIMIT 100") or {}
        for i, r in ipairs(rows) do
            local nm = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
            if i <= 10 then board[#board + 1] = { rank = i, name = nm ~= '' and nm or 'Inconnu', xp = r.xp } end
            if r.identifier == id then mine = i end
        end
    end
    cb({ quests = quests, props = props, pets = pets, petKinds = Config.Pets, petSlots = Config.PetSlots, board = board, rank = mine, shop = { x = Config.PetShop.x, y = Config.PetShop.y }, feed = Config.PetFeed, heal = Config.PetHeal })
end)
