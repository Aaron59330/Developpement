-- Limiteur anti-abus : exports.pickax_optimize:RateLimit(src, 'achat', 1500) -> true si l'action est autorisée, false si trop rapprochée.
-- À mettre au début des callbacks sensibles (achat, enchère, casino…) : if not exports.pickax_optimize:RateLimit(src, 'bid', 1000) then return end
local limiter = PkLib.newLimiter()
exports('RateLimit', function(src, key, intervalMs)
    return limiter.allow(src, tostring(key), tonumber(intervalMs) or 1000, GetGameTimer())
end)
AddEventHandler('playerDropped', function() limiter.forget(source) end)
