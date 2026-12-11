local ESX = exports['es_extended']:getSharedObject()
local ox = exports.ox_inventory

MySQL.ready(function()
    MySQL.query.await('CREATE TABLE IF NOT EXISTS `pickax_production` (`license` VARCHAR(60) NOT NULL, `factory` VARCHAR(40) NOT NULL, `recipe` VARCHAR(40) NOT NULL, `batches` INT NOT NULL, `ready_at` INT NOT NULL, PRIMARY KEY (`license`, `factory`))')
    for _, e in ipairs(ProdLib.validate(Config.Factories)) do print('^1[pickax_production] config : ' .. e .. '^7') end
end)

local function licenseOf(src) for _, id in ipairs(GetPlayerIdentifiers(src)) do if id:sub(1, 8) == 'license:' then return id end end end
local function factory(id) for _, f in ipairs(Config.Factories) do if f.id == id then return f end end end
local function recipe(f, id) for _, r in ipairs(f.recipes) do if r.id == id then return r end end end
local function near(src, f)
    local c = GetEntityCoords(GetPlayerPed(src))
    return #(vector3(c.x, c.y, c.z) - f.coords) <= (f.radius or 3.0) + 2.0
end
local function allowed(src, f)
    if not f.jobs then return true end
    local x = ESX.GetPlayerFromId(src)
    return x and x.job and f.jobs[x.job.name] == true
end
local function record(item, qty, side)
    if Config.LinkEconomy and GetResourceState('pickax_economy') == 'started' then pcall(function() exports.pickax_economy:Record('prod:' .. item, qty, side) end) end
end

lib.callback.register('pickax_production:status', function(src, fid)
    local f = factory(fid)
    if not Config.Enabled or not f or not near(src, f) or not allowed(src, f) then return nil end
    local row = MySQL.single.await('SELECT `recipe`, `batches`, `ready_at` FROM `pickax_production` WHERE `license` = ? AND `factory` = ?', { licenseOf(src), fid })
    local out = { label = f.label, recipes = f.recipes, now = os.time() }
    if row then out.job = { recipe = row.recipe, batches = row.batches, remaining = ProdLib.remaining(row.ready_at, os.time()) } end
    return out
end)

lib.callback.register('pickax_production:start', function(src, fid, rid, batches)
    local f = factory(fid)
    if not Config.Enabled or not f or not near(src, f) or not allowed(src, f) then return { ok = false, msg = 'Indisponible' } end
    local r = recipe(f, rid)
    if not r then return { ok = false, msg = 'Recette inconnue' } end
    if GetResourceState('pickax_optimize') == 'started' and not exports.pickax_optimize:RateLimit(src, 'prod', 800) then return { ok = false, msg = 'Doucement…' } end
    local lic = licenseOf(src)
    if MySQL.scalar.await('SELECT 1 FROM `pickax_production` WHERE `license` = ? AND `factory` = ?', { lic, fid }) then return { ok = false, msg = 'Un lot est déjà en cours ici' } end
    batches = ProdLib.clampBatches(batches, Config.MaxBatch)
    local ok, item, missing = ProdLib.canStart(r, batches, function(name) return ox:Search(src, 'count', name) end)
    if not ok then return { ok = false, msg = ('Il manque %d × %s'):format(missing, item) } end
    for _, e in ipairs(ProdLib.scale(r.inputs, batches)) do
        if not ox:RemoveItem(src, e[1], e[2]) then return { ok = false, msg = 'Objets introuvables' } end
        record(e[1], e[2], 'buy')
    end
    MySQL.insert.await('INSERT INTO `pickax_production` (`license`, `factory`, `recipe`, `batches`, `ready_at`) VALUES (?, ?, ?, ?, ?)', { lic, fid, rid, batches, ProdLib.readyAt(os.time(), r, batches) })
    return { ok = true, msg = ('Production lancée : %d lot(s) de %s.'):format(batches, r.label or r.id) }
end)

lib.callback.register('pickax_production:collect', function(src, fid)
    local f = factory(fid)
    if not Config.Enabled or not f or not near(src, f) or not allowed(src, f) then return { ok = false, msg = 'Indisponible' } end
    local lic = licenseOf(src)
    local row = MySQL.single.await('SELECT `recipe`, `batches`, `ready_at` FROM `pickax_production` WHERE `license` = ? AND `factory` = ?', { lic, fid })
    if not row then return { ok = false, msg = 'Rien à récupérer' } end
    local left = ProdLib.remaining(row.ready_at, os.time())
    if left > 0 then return { ok = false, msg = ('Pas encore prêt : encore %d s'):format(left) } end
    local r = recipe(f, row.recipe)
    if not r then MySQL.update.await('DELETE FROM `pickax_production` WHERE `license` = ? AND `factory` = ?', { lic, fid }) return { ok = false, msg = 'Recette supprimée : lot annulé' } end
    local outs = ProdLib.scale(r.outputs, row.batches)
    for _, e in ipairs(outs) do if not ox:CanCarryItem(src, e[1], e[2]) then return { ok = false, msg = 'Tu ne peux pas porter tout ça : fais de la place' } end end
    if MySQL.update.await('DELETE FROM `pickax_production` WHERE `license` = ? AND `factory` = ?', { lic, fid }) ~= 1 then return { ok = false, msg = 'Déjà récupéré' } end
    for _, e in ipairs(outs) do ox:AddItem(src, e[1], e[2]) record(e[1], e[2], 'sell') end
    return { ok = true, msg = 'Production récupérée.' }
end)
