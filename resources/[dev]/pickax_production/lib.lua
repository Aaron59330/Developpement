-- Fonctions pures (tests : lua5.4 tools/tests/production_lib_test.lua)
ProdLib = ProdLib or {}

-- le joueur a-t-il de quoi lancer `batches` lots ? have(item) -> quantité possédée ; retourne true ou (false, item manquant, manque)
function ProdLib.canStart(recipe, batches, have)
    for _, inp in ipairs(recipe.inputs) do
        local need = inp[2] * batches
        local got = have(inp[1]) or 0
        if got < need then return false, inp[1], need - got end
    end
    return true
end

-- quantités totales produites / consommées pour `batches` lots
function ProdLib.scale(list, batches)
    local out = {}
    for _, e in ipairs(list) do out[#out + 1] = { e[1], e[2] * batches } end
    return out
end

-- instant de fin : les lots s'enchaînent (durée totale = secondes × lots)
function ProdLib.readyAt(now, recipe, batches) return now + recipe.seconds * batches end

function ProdLib.remaining(readyAt, now) return math.max(0, readyAt - now) end

function ProdLib.clampBatches(n, max) n = math.floor(tonumber(n) or 1) if n < 1 then return 1 elseif n > max then return max end return n end

-- validation de la configuration : retourne la liste des erreurs lisibles
function ProdLib.validate(factories)
    local errs, seen = {}, {}
    for i, f in ipairs(factories) do
        local where = ('usine #%d (%s)'):format(i, tostring(f.id))
        if not f.id or seen[f.id] then errs[#errs + 1] = where .. ' : identifiant manquant ou en double' end
        seen[f.id or ''] = true
        if not f.coords then errs[#errs + 1] = where .. ' : coords manquantes' end
        if not f.recipes or #f.recipes == 0 then errs[#errs + 1] = where .. ' : aucune recette' end
        for j, r in ipairs(f.recipes or {}) do
            if not r.id or not r.inputs or #r.inputs == 0 or not r.outputs or #r.outputs == 0 or not tonumber(r.seconds) or r.seconds <= 0 then
                errs[#errs + 1] = ('%s recette #%d : id, entrées, sorties et durée > 0 obligatoires'):format(where, j)
            end
        end
    end
    return errs
end
