-- Détection fiable : inventaire (signal direct + état du joueur) et menu pause / carte (plusieurs méthodes)
local invFlag = false
AddEventHandler('pickax:inventory', function(open) invFlag = open == true end)

local function inventoryOpen()
    return invFlag or LocalPlayer.state.invOpen == true
end

local function pauseOpen()
    if IsPauseMenuActive() then return true end
    local state = Citizen.InvokeNative(0x272ACD84970869C5, Citizen.ResultAsInteger())   -- état du menu pause (0 = fermé)
    return state ~= nil and state ~= 0
end

local uiFaded = false
local ESX = exports["es_extended"]:getSharedObject()

-- ── Réglages du joueur (menu personnel → Préférences → Affichage du HUD) ──
local KVP = 'pickax_hud2:settings'
local DEFAULTS = { hud = true, server = true, job = true, money = true, radius = 6, scale = 100 }
local Settings = {}
for k, v in pairs(DEFAULTS) do Settings[k] = v end

local function loadSettings()
    local raw = GetResourceKvpString(KVP)
    local ok, saved = pcall(json.decode, raw or '')
    if ok and type(saved) == 'table' then
        for k, def in pairs(DEFAULTS) do
            if type(saved[k]) == type(def) then Settings[k] = saved[k] end
        end
    end
end

local Remote = {}   -- limites imposées par le serveur (panel web > Réglages) : une carte désactivée l'est pour tout le monde
local function applySettings()
    local cfg = {}
    for k, v in pairs(Settings) do cfg[k] = v end
    for _, k in ipairs({ 'server', 'job', 'money' }) do if Remote[k] == false then cfg[k] = false end end
    SendNUIMessage({ action = 'setConfig', config = cfg })
end
AddEventHandler('pickax_settings:changed', function(all, ov)
    if not ov then return end
    Remote.server = ov.hud2_server ~= nil and all.hud2_server or nil
    Remote.job = ov.hud2_job ~= nil and all.hud2_job or nil
    Remote.money = ov.hud2_money ~= nil and all.hud2_money or nil
    applySettings()
end)

exports('GetSettings', function() return Settings end)

exports('SetSetting', function(key, value)
    if DEFAULTS[key] == nil or type(value) ~= type(DEFAULTS[key]) then return false end
    if key == 'radius' then value = math.max(0, math.min(30, math.floor(value))) end
    if key == 'scale' then value = math.max(60, math.min(150, math.floor(value))) end
    Settings[key] = value
    SetResourceKvp(KVP, json.encode(Settings))
    applySettings()
    return true
end)

exports('ResetSettings', function()
    for k, v in pairs(DEFAULTS) do Settings[k] = v end
    DeleteResourceKvp(KVP)
    applySettings()
    return true
end)

loadSettings()

local function fmtMoney(v)
    return ESX.Math.GroupDigits(v or 0) .. ' $'
end

local function pushAccounts(accounts)
    local infos = {}
    for _, acc in ipairs(accounts or {}) do
        if acc.name == 'money' or acc.name == 'black_money' or acc.name == 'bank' then
            infos[#infos + 1] = { name = acc.name, value = fmtMoney(acc.money) }
        end
    end
    if #infos > 0 then SendNUIMessage({ action = 'setInfos', infos = infos }) end
end

local function jobIcon(job)
    local icon
    if job and GetResourceState('pickax_notify') == 'started' then
        local jtype
        if GetResourceState('pickax_jobbuilder') == 'started' then
            local ok, t = pcall(function() return exports['pickax_jobbuilder']:GetJobType() end)
            if ok then jtype = t end
        end
        local ok, res = pcall(function() return exports['pickax_notify']:GetJobIcon(job.name, jtype) end)
        if ok then icon = res end
    end
    return icon or 'job'
end

local function pushJob(job)
    if not job then return end
    SendNUIMessage({
        action = 'setJob',
        label = job.label or job.name,
        grade = job.grade_label or '',
        icon = jobIcon(job),
        civil = job.name == 'unemployed'
    })
end

local function pushPlayers()
    SendNUIMessage({ action = 'setId', value = GetPlayerServerId(PlayerId()) })
    SendNUIMessage({ action = 'setPlayers', value = GlobalState.pickaxPlayers or #GetActivePlayers(), max = GlobalState.pickaxMaxPlayers })
end

local function pushAll()
    applySettings()
    local pd = ESX.GetPlayerData()
    if not pd or not pd.job then return end
    pushAccounts(pd.accounts)
    pushJob(pd.job)
    pushPlayers()
end

CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(500) end
    Wait(500)
    pushAll()
    while true do
        pushPlayers()
        Wait(5000)
    end
end)

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    Wait(300)
    pushAccounts(xPlayer.accounts)
    pushJob(xPlayer.job)
    pushPlayers()
end)

RegisterNetEvent('esx:setJob', function(job)
    pushJob(job)
end)

RegisterNetEvent('esx:setAccountMoney', function(account)
    pushAccounts({ account })
end)

AddEventHandler('onClientResourceStart', function(res)
    if res == GetCurrentResourceName() then
        Wait(1000)
        pushAll()
    end
end)

AddEventHandler('tempui:toggleUi', function(value)
    uiFaded = value
    SendNUIMessage({ action = 'fadeUi', value = uiFaded })
end)

CreateThread(function()
    local inFrontend = false
    SendNUIMessage({ action = 'hideUi', value = false })

    local lastSent = 0
    while true do
        Wait(100)
        if not uiFaded then
            -- masqué : menu pause / carte (Échap), changement de personnage, inventaire ouvert
            local hide = pauseOpen() or IsPlayerSwitchInProgress() or inventoryOpen()
            -- l'ordre est ré-envoyé toutes les secondes : un message perdu ne laisse jamais le HUD affiché derrière la carte
            if hide ~= inFrontend or GetGameTimer() - lastSent > 1000 then
                inFrontend = hide
                lastSent = GetGameTimer()
                SendNUIMessage({ action = 'hideUi', value = hide })
            end
        end
    end
end)


-- Signal direct de l'inventaire (ox_inventory) : masque / réaffiche le HUD immédiatement, sans attendre le test périodique
AddEventHandler('pickax:inventory', function(open)
    if uiFaded then return end
    SendNUIMessage({ action = 'hideUi', value = open == true })
end)

-- Message staff plein écran (/smsg <id> <message>, envoyé par pickax.lua) : bandeau GTA pendant quelques secondes
RegisterNetEvent('admin:bscripts:scaleform')
AddEventHandler('admin:bscripts:scaleform', function(title, msg)
    PlaySoundFrontend(-1, 'DELETE', 'HUD_DEATHMATCH_SOUNDSET', 1)
    local sf = RequestScaleformMovie('mp_big_message_freemode')
    local t = GetGameTimer() + 5000
    while not HasScaleformMovieLoaded(sf) and GetGameTimer() < t do Wait(10) end
    if not HasScaleformMovieLoaded(sf) then return end
    PushScaleformMovieFunction(sf, 'SHOW_SHARD_WASTED_MP_MESSAGE')
    PushScaleformMovieFunctionParameterString('~r~' .. tostring(title or 'MSG STAFF'))
    PushScaleformMovieFunctionParameterString(tostring(msg or ''))
    PopScaleformMovieFunctionVoid()
    while GetGameTimer() < t do
        Wait(0)
        DrawScaleformMovieFullscreen(sf, 255, 255, 255, 255, 0)
    end
    SetScaleformMovieAsNoLongerNeeded(sf)
end)

-- ═══ Mode édition : /hudedit (ou touche à choisir dans Paramètres FiveM) permet de déplacer la carte d'infos ; la position est gardée sur le poste du joueur ═══
local KVP = 'pickax_hud2_pos'
local function sendPos()
    local raw = GetResourceKvpString(KVP)
    local ok, pos = pcall(json.decode, raw or 'null')
    SendNUIMessage({ action = 'hudPos', pos = ok and type(pos) == 'table' and pos.x and pos.y and pos or nil })
end
CreateThread(function() Wait(1500) sendPos() end)

RegisterCommand('hudedit', function()
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'hudEdit', value = true })
end, false)
RegisterKeyMapping('hudedit', 'Déplacer le HUD', 'keyboard', '')

RegisterNUICallback('hudEditDone', function(data, cb)
    SetNuiFocus(false, false)
    if data.reset then DeleteResourceKvp(KVP)
    elseif data.pos and tonumber(data.pos.x) and tonumber(data.pos.y) then
        SetResourceKvp(KVP, json.encode({ x = tonumber(data.pos.x), y = tonumber(data.pos.y) }))
    elseif data.cancel then sendPos() end
    cb('ok')
end)
