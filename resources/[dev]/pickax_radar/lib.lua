-- Fonctions pures (testables hors jeu : lua5.4 tools/tests/radar_lib_test.lua)
RadarLib = RadarLib or {}

-- vitesse en km/h à partir d'un vecteur vitesse (m/s)
function RadarLib.kmh(vx, vy, vz)
    return math.sqrt(vx * vx + vy * vy + (vz or 0) ^ 2) * 3.6
end

-- amende pour un dépassement donné (km/h au-dessus de la limite) selon le barème ; 0 si sous la marge
function RadarLib.fine(excess, fines, tolerance)
    if excess <= (tolerance or 0) then return 0 end
    local amount = 0
    for _, row in ipairs(fines) do
        if excess >= row[1] and row[2] > amount then amount = row[2] end
    end
    return amount
end

-- le joueur est-il exempté (métier, véhicule d'urgence) ?
function RadarLib.exempt(job, vehClass, cfg)
    if cfg.ExemptJobs[job or ''] then return true end
    if cfg.ExemptEmergencyClass and vehClass == 18 then return true end
    return false
end

-- distance 3D
function RadarLib.dist(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, (a.z or 0) - (b.z or 0)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end
