-- Hub F5 : une seule interface qui regroupe le menu personnel. Toutes les données viennent de pickax_core / ESX (aucune logique dupliquée).
local ESX = exports['es_extended']:getSharedObject()
local open = false
local mode = 'main'

local function call(name, ...)
    local p = promise.new()
    local ok = pcall(ESX.TriggerServerCallback, name, function(...) p:resolve({ ... }) end, ...)
    if not ok then return nil end
    SetTimeout(3000, function() if p.state == 0 then p:resolve({}) end end)
    return Citizen.Await(p)[1]
end

local function Collect()
    local pd = ESX.GetPlayerData()
    local id = call('CorePickax:GetIdentity') or {}
    local cash, bank, black = 0, 0, 0
    for _, a in ipairs(pd.accounts or {}) do
        if a.name == 'money' then cash = a.money elseif a.name == 'bank' then bank = a.money elseif a.name == 'black_money' then black = a.money end
    end
    local name = (((id.firstName or pd.firstName or '') .. ' ' .. (id.lastName or pd.lastName or ''))):gsub('^%s+', ''):gsub('%s+$', '')
    if name == '' then name = GetPlayerName(PlayerId()) end
    local data = {
        name = name, first = (id.firstName or pd.firstName or name):match('^%S+') or name,
        sid = GetPlayerServerId(PlayerId()), cash = cash, bank = bank, black = black,
        job = pd.job and (pd.job.label or pd.job.name) or '-', grade = pd.job and pd.job.grade_label or '',
        bills = call('CorePickax:GetBills') or {},
        vip = call('CorePickax:Vip:info') or false,
        status = (GetResourceState('pickax_jobbuilder') == 'started') and (call('jobbuilder:dutyStatus') or {}) or {},
        keys = {}, cmds = {},
        vehicles = {}, xp = call('pickax_hub:xp') or false,
        coins = nil,
    }
    for _, v in ipairs(call('pickax_hub:vehicles') or {}) do
        local label = v.model and GetDisplayNameFromVehicleModel(v.model) or ''
        label = (label ~= '' and label ~= 'CARNOTFOUND') and GetLabelText(label) or (label ~= '' and label or 'Véhicule')
        if label == 'NULL' then label = 'Véhicule' end
        data.vehicles[#data.vehicles + 1] = { plate = v.plate, label = label, fuel = v.fuel, engine = v.engine, stored = v.stored }
    end
    local okK, k = pcall(function() return exports['pickax_core']:HubKeys() end)
    local okC, c = pcall(function() return exports['pickax_core']:HubCommands() end)
    if okK and type(k) == 'table' then for _, x in ipairs(k) do data.keys[#data.keys + 1] = { x[1], tostring(x[2]) } end end
    if okC and type(c) == 'table' then for _, x in ipairs(c) do data.cmds[#data.cmds + 1] = { x[1], x[2] } end end
    return data
end

local function Open(m)
    mode = m or 'main'
    if open or IsPauseMenuActive() or LocalPlayer.state.isDead == true then return end
    open = true
    SetNuiFocus(true, true)
    TriggerEvent('pickax:inventory', true)          -- masque les HUD, comme l'inventaire
    SendNUIMessage({ action = 'open', mode = mode, discord = Config.Discord, data = Collect() })
end

local function Close()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    TriggerEvent('pickax:inventory', false)
end

exports('Open', Open)
exports('Close', Close)
exports('Toggle', function(m) if open then Close() else Open(m) end end)

RegisterNUICallback('gta', function(_, cb) Close() cb(1) Wait(150) ActivateFrontendMenu(`FE_MENU_VERSION_LANDING_MENU`, false, -1) end)
RegisterNUICallback('close', function(_, cb) Close() cb(1) end)
RegisterNUICallback('boutique', function(_, cb) Close() cb(1) Wait(150) pcall(function() exports['pickax_boutique']:Open() end) end)
RegisterNUICallback('classic', function(_, cb) Close() cb(1) Wait(150) pcall(function() exports['pickax_core']:OpenClassicMenu() end) end)
RegisterNUICallback('discord', function(_, cb) cb(1) SendNUIMessage({ action = 'copy', text = Config.Discord }) end)
RegisterNUICallback('refresh', function(_, cb) cb(Collect()) end)
RegisterNUICallback('pay', function(d, cb)
    call('esx_billing:payBill', d.id)
    cb(Collect())
end)
RegisterNUICallback('vipClaim', function(_, cb)
    local _ = call('CorePickax:Vip:claim')
    cb(Collect())
end)
RegisterNUICallback('run', function(d, cb)
    cb(1)
    if type(d.cmd) == 'string' and d.cmd:match('^[%w_%-]+$') then Close() Wait(150) ExecuteCommand(d.cmd) end
end)
RegisterNUICallback('doc', function(d, cb)
    cb(1)
    local me = GetPlayerServerId(PlayerId())
    local kind = (d.kind == 'driver' or d.kind == 'weapon') and d.kind or nil
    if d.mode == 'show' then
        local p, dist = ESX.Game.GetClosestPlayer()
        if p == -1 or dist > 3.0 then ESX.ShowNotification('Personne à proximité.') return end
        TriggerServerEvent('jsfour-idcard:open', me, GetPlayerServerId(p), kind)
    else
        TriggerServerEvent('jsfour-idcard:open', me, me, kind)
    end
    Close()
end)

CreateThread(function()
    while true do
        Wait(0)
        if open then
            DisableControlAction(0, 1, true) DisableControlAction(0, 2, true) DisableControlAction(0, 24, true) DisableControlAction(0, 25, true)
        else Wait(400) end
    end
end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() and open then SetNuiFocus(false, false) TriggerEvent('pickax:inventory', false) end end)

-- F5 : menu principal (remplace le menu personnel) ; F6 : entreprise / organisation / groupe
RegisterCommand('hubmenu', function() if open then Close() else Open('main') end end, false)
RegisterKeyMapping('hubmenu', 'Menu principal', 'keyboard', 'F5')
RegisterCommand('hubentreprise', function() if open then Close() else Open('orga') end end, false)
RegisterKeyMapping('hubentreprise', 'Entreprise / organisation / groupe', 'keyboard', 'F6')
