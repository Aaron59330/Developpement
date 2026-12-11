-- La mesure se fait côté serveur (vitesse réelle du véhicule) : le client ne fait que signaler « je passe près d'un radar ».
local ESX = exports['es_extended']:getSharedObject()
local last = {}   -- [src] = { [camIndex] = os.time() }

local function jobOf(src)
    local x = ESX.GetPlayerFromId(src)
    return x and x.job and x.job.name or nil, x
end

RegisterNetEvent('pickax_radar:passed', function(idx)
    local src = source
    if not Config.Enabled then return end
    local cam = Config.Cameras[tonumber(idx) or 0]
    if not cam then return end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= ped then return end
    local pos = GetEntityCoords(ped)
    if RadarLib.dist({ x = pos.x, y = pos.y, z = pos.z }, { x = cam.coords.x, y = cam.coords.y, z = cam.coords.z }) > (cam.radius or 25.0) + 15.0 then return end
    local job, x = jobOf(src)
    if not x then return end
    local class = GetVehicleClass and GetVehicleClass(veh) or nil
    if RadarLib.exempt(job, class, Config) then return end
    local v = GetEntityVelocity(veh)
    local speed = RadarLib.kmh(v.x, v.y, v.z)
    local excess = speed - cam.limit
    local amount = RadarLib.fine(excess, Config.Fines, Config.Tolerance)
    if amount <= 0 then return end
    last[src] = last[src] or {}
    local now = os.time()
    if last[src][idx] and now - last[src][idx] < Config.Cooldown then return end
    last[src][idx] = now
    local label = ('Excès de vitesse : %d km/h (limite %d) · %s'):format(math.floor(speed), cam.limit, cam.label or 'radar')
    MySQL.insert('INSERT INTO billing (identifier, sender, target_type, target, label, amount) VALUES (?, ?, ?, ?, ?, ?)',
        { x.identifier, 'radar', 'society', Config.Account, label, amount })
    TriggerClientEvent('esx:showNotification', src, ('~r~Radar~s~ : %d km/h pour une limite de %d. Amende de %d $ envoyée dans tes factures.'):format(math.floor(speed), cam.limit, amount))
    if Config.FlashEffect then TriggerClientEvent('pickax_radar:flash', src) end
end)

AddEventHandler('playerDropped', function() last[source] = nil end)
