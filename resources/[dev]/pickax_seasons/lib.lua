-- Fonctions pures (tests : lua5.4 tools/tests/seasons_lib_test.lua)
SeasonLib = SeasonLib or {}

-- 'JJ-MM' -> jour de l'année approximatif (mois*100 + jour) pour comparer sans année
function SeasonLib.key(s)
    local d, m = tostring(s):match('^(%d%d?)%-(%d%d?)$')
    if not d then return nil end
    d, m = tonumber(d), tonumber(m)
    if d < 1 or d > 31 or m < 1 or m > 12 then return nil end
    return m * 100 + d
end

-- la date (jour, mois) est-elle dans [start, stop] ? gère le passage d'une année à l'autre
function SeasonLib.active(ev, day, month)
    local a, b, t = SeasonLib.key(ev.start), SeasonLib.key(ev.stop), month * 100 + day
    if not a or not b then return false end
    if a <= b then return t >= a and t <= b end
    return t >= a or t <= b
end

-- liste des événements actifs
function SeasonLib.list(events, day, month)
    local out = {}
    for _, ev in ipairs(events) do if SeasonLib.active(ev, day, month) then out[#out + 1] = ev end end
    return out
end

-- multiplicateur cumulé pour une clé (produit des bonus des événements actifs)
function SeasonLib.multiplier(active, key)
    local m = 1.0
    for _, ev in ipairs(active) do m = m * ((ev.bonus and ev.bonus[key]) or 1.0) end
    return m
end
