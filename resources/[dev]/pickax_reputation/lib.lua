-- Fonctions pures (tests : lua5.4 tools/tests/reputation_lib_test.lua)
RepLib = RepLib or {}

function RepLib.clamp(v, min, max) if v < min then return min elseif v > max then return max end return v end

-- palier atteint : retourne index, nom, seuil suivant (ou nil)
function RepLib.tier(points, tiers)
    local idx, name = 1, tiers[1][2]
    for i, t in ipairs(tiers) do if points >= t[1] then idx, name = i, t[2] end end
    local nxt = tiers[idx + 1] and tiers[idx + 1][1] or nil
    return idx, name, nxt
end

-- déclin : retire `perDay` points par jour écoulé (jamais sous min)
function RepLib.decay(points, days, perDay, min)
    if days <= 0 or perDay <= 0 then return points end
    return math.max(min, points - math.floor(days) * perDay)
end

function RepLib.add(points, delta, min, max) return RepLib.clamp(math.floor(points + delta), min, max) end
