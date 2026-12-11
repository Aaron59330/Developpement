-- Migrations SQL versionnées : les fichiers de migrations/ listés dans Config.Migrations sont joués UNE fois, dans l'ordre.
-- L'historique est dans la table `pickax_migrations`. Une migration en échec s'arrête là (rien n'est marqué comme fait) : corrige puis redémarre.
local function tableExists(t)
    return MySQL.scalar.await('SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ? LIMIT 1', { t }) ~= nil
end

function PickaxRunMigrations()
    MySQL.query.await('CREATE TABLE IF NOT EXISTS `pickax_migrations` (`name` VARCHAR(100) NOT NULL, `applied_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY (`name`))')
    local done = {}
    for _, r in ipairs(MySQL.query.await('SELECT `name` FROM `pickax_migrations`') or {}) do done[r.name] = true end
    local applied, skipped, failed = {}, {}, nil
    for _, name in ipairs(Config.Migrations or {}) do
        if not done[name] then
            local sql = LoadResourceFile(GetCurrentResourceName(), ('migrations/%s.sql'):format(name))
            if not sql then
                failed = ('%s : fichier migrations/%s.sql introuvable'):format(name, name) break
            end
            local stmts, requires = PkLib.splitSql(sql)
            local missing
            for _, t in ipairs(requires) do if not tableExists(t) then missing = t break end end
            if missing then
                skipped[#skipped + 1] = ('%s (table %s absente)'):format(name, missing)
            else
                local ok, err = pcall(function() for _, s in ipairs(stmts) do MySQL.query.await(s) end end)
                if not ok then failed = ('%s : %s'):format(name, tostring(err):sub(1, 160)) break end
                MySQL.insert.await('INSERT INTO `pickax_migrations` (`name`) VALUES (?)', { name })
                applied[#applied + 1] = name
            end
        end
    end
    return applied, skipped, failed
end
