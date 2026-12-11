-- /pickaxcheck : vérifie que la base est prête (ressources, tables, objets, connexion SQL, couleur). Console serveur ou staff.
local function isStaff(src)
    if src == 0 then return true end
    local ok, xPlayer = pcall(function() return exports.es_extended:getSharedObject().GetPlayerFromId(src) end)
    return ok and xPlayer and Config.AdminGroups[xPlayer.getGroup()] == true
end

local function run()
    local lines, bad = {}, 0
    local function add(ok, text) lines[#lines + 1] = (ok and '^2[OK]^0 ' or '^1[KO]^0 ') .. text if not ok then bad = bad + 1 end end
    for _, r in ipairs(Config.Check.Resources) do add(GetResourceState(r) == 'started', ('ressource %s démarrée'):format(r)) end
    add(GetConvar('mysql_connection_string', '') ~= '', 'mysql_connection_string défini')
    for _, t in ipairs(Config.Check.Tables) do
        add(MySQL.scalar.await('SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ? LIMIT 1', { t }) ~= nil, ('table SQL %s'):format(t))
    end
    local okItems, oxItems = pcall(function() return exports.ox_inventory:Items() end)
    if okItems and type(oxItems) == 'table'
        and MySQL.scalar.await('SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ? LIMIT 1', { 'items' }) then
        local db = {}
        for _, r in ipairs(MySQL.query.await('SELECT `name` FROM `items`') or {}) do db[r.name] = true end
        local names = {}
        for k in pairs(oxItems) do names[k] = true end
        local miss = PkLib.missing(names, db)
        add(#miss == 0, #miss == 0 and 'objets ox_inventory présents dans la table items' or ('%d objet(s) absents de la table items (ex. %s) : relance le serveur, pickax_core les crée'):format(#miss, table.concat(miss, ', ', 1, math.min(#miss, 5))))
    end
    if MySQL.scalar.await('SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ? LIMIT 1', { 'items' }) then
        local dup = MySQL.scalar.await('SELECT COUNT(*) FROM (SELECT `name` FROM `items` GROUP BY `name` HAVING COUNT(*) > 1) d') or 0
        add(dup == 0, dup == 0 and 'aucun objet en double dans la table items' or ('%d objet(s) en double dans la table items : garde une seule ligne par nom (voir docs/OPTIMISATION.md)'):format(dup))
    end
    add(true, 'migrations : ' .. (Config.MigrationsStatus or 'non exécutées'))
    add(bad == 0, bad == 0 and 'base prête' or (bad .. ' point(s) à corriger'))
    return table.concat(lines, '\n')
end

RegisterCommand('pickaxcheck', function(src)
    if not isStaff(src) then return end
    local txt = run()
    if src == 0 then print(txt) else TriggerClientEvent('chat:addMessage', src, { args = { 'Check', (txt:gsub('%^%d', '')) } }) end
end, false)
