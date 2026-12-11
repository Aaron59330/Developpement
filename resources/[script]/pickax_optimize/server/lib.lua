-- Fonctions pures (sans FiveM) : testables hors jeu avec  lua5.4 tools/tests/optimize_lib_test.lua
PkLib = PkLib or {}

-- Découpe un script SQL en requêtes (sépare sur « ; » en fin de ligne, ignore les commentaires « -- »).
-- Retourne la liste des requêtes et la liste des tables exigées (en-tête « -- requires: a,b »).
function PkLib.splitSql(sql)
    local stmts, cur, requires = {}, {}, {}
    for line in (sql .. '\n'):gmatch('(.-)\r?\n') do
        local req = line:match('^%s*%-%-%s*requires:%s*(.+)$')
        if req then
            for t in req:gmatch('[%w_]+') do requires[#requires + 1] = t end
        elseif not line:match('^%s*%-%-') and line:match('%S') then
            cur[#cur + 1] = line
            if line:match(';%s*$') then
                stmts[#stmts + 1] = (table.concat(cur, '\n'):gsub(';%s*$', ''))
                cur = {}
            end
        end
    end
    if #cur > 0 then stmts[#stmts + 1] = (table.concat(cur, '\n'):gsub(';%s*$', '')) end
    return stmts, requires
end

-- Limiteur : retourne une fonction allow(id, key, intervalMs, nowMs) -> true si l'action est autorisée.
function PkLib.newLimiter()
    local buckets = {}
    local L = {}
    function L.allow(id, key, interval, now)
        local b = buckets[id]
        if not b then b = {} buckets[id] = b end
        local last = b[key]
        if last and now - last < interval then return false end
        b[key] = now
        return true
    end
    function L.forget(id) buckets[id] = nil end
    return L
end

-- Compare les objets d'ox_inventory (noms) à ceux de la table SQL : retourne les noms absents de la base.
function PkLib.missing(oxNames, dbSet)
    local out = {}
    for name in pairs(oxNames) do if not dbSet[name] then out[#out + 1] = name end end
    table.sort(out)
    return out
end
