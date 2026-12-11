local active = {}

local function refresh(announce)
    local d = os.date('*t')
    local now = Config.Enabled and SeasonLib.list(Config.Events, d.day, d.month) or {}
    if announce then
        local was = {}
        for _, ev in ipairs(active) do was[ev.id] = true end
        local isNow = {}
        for _, ev in ipairs(now) do
            isNow[ev.id] = true
            if not was[ev.id] and ev.message then TriggerClientEvent('chat:addMessage', -1, { args = { ev.label, ev.message } }) end
        end
        for _, ev in ipairs(active) do
            if not isNow[ev.id] then TriggerClientEvent('chat:addMessage', -1, { args = { ev.label, 'L\'événement est terminé, merci d\'avoir participé !' } }) end
        end
    end
    active = now
end

exports('Active', function() return active end)
exports('Multiplier', function(key) return SeasonLib.multiplier(active, tostring(key)) end)

CreateThread(function()
    Wait(2000)
    refresh(false)
    while true do
        Wait(math.max(1, Config.CheckEvery) * 60000)
        refresh(true)
    end
end)

RegisterCommand('saison', function(src)
    if src == 0 then return end
    if #active == 0 then return TriggerClientEvent('esx:showNotification', src, 'Aucun événement saisonnier en cours.') end
    for _, ev in ipairs(active) do TriggerClientEvent('esx:showNotification', src, ('~y~%s~s~ : %s'):format(ev.label, ev.message or '')) end
end, false)
