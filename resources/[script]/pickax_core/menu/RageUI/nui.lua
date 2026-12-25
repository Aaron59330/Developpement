-- Rendu NUI des menus RageUI : la logique (touches, pagination, callbacks, sous-menus) reste celle de RageUI,
-- seul l'affichage est envoyé à la ressource pickax_ui. Charger après tous les fichiers RageUI.

-- Deux rendus au choix (Préférences du menu personnel) : RageUI natif (GTA) ou NUI (style rouge). On mémorise les fonctions
-- d'origine ici, puis celles du rendu NUI en bas de fichier ; RageUI.SetNativeMode permute entre les deux à chaud.
local NativeFns = {}
for k, v in pairs(RageUI) do if type(v) == 'function' then NativeFns[k] = v end end

local UI = 'pickax_ui'
local frame = nil
local lastJson = nil
local lastFrame = 0
local shown = false

local BadgeIcon = { shop_lock = 'lock', shop_tick_icon = 'tick', shop_new_star = 'star' }

local function badgeName(badge, active)
    if badge == nil or badge == RageUI.BadgeStyle.None then return nil end
    local ok, data = pcall(badge, active)
    if not ok or type(data) ~= 'table' then return 'dot' end
    return BadgeIcon[data.BadgeTexture] or 'dot'
end

local function uiCall(name, ...)
    if GetResourceState(UI) ~= 'started' then return end
    exports[UI][name](exports[UI], ...)
end

local function hide()
    if not shown then return end
    shown = false
    lastJson = nil
    uiCall('Hide')
end

local function push(it)
    if frame then frame.i[#frame.i + 1] = it end
end

local function describe(Description, Active)
    if frame and Active then frame.ds = (Description ~= nil and Description ~= '') and Description or nil end
end

local function audio(name)
    local a = RageUI.Settings.Audio
    RageUI.PlaySound(a[a.Use][name].audioName, a[a.Use][name].audioRef)
end

-- Sons motion design : les sons natifs de RageUI sont remplacés par ceux de pickax_ui (réglage « Sons des menus »)
local NATIVE_TO_UI = { NAV_UP_DOWN = 'tab', NAV_LEFT_RIGHT = 'tab', SELECT = 'confirm', BACK = 'close', ERROR = 'error' }
local _PlaySound = RageUI.PlaySound
local function uiSound(name)
    if GetResourceState(UI) == 'started' then exports[UI]:Sound(name) return true end
    return false
end
function RageUI.PlaySound(Library, Sound, IsLooped)
    if IsLooped or not uiSound(NATIVE_TO_UI[Sound] or 'click') then return _PlaySound(Library, Sound, IsLooped) end
end

-- Saute les séparateurs pendant la navigation (comme RageUI d'origine)
local function skipIndex(menu, Option)
    if menu.Index == Option then
        if RageUI.LastControl then
            menu.Index = Option - 1
            if menu.Index < 1 then menu.Index = menu.Options end
        else
            menu.Index = Option + 1
        end
    end
end

local function inPage(menu, Option)
    return menu.Pagination.Minimum <= Option and menu.Pagination.Maximum >= Option
end

-- ============ Structure ============
function RageUI.Banner() end
function RageUI.Background() end
function RageUI.Navigation() end
function RageUI.Description() end
function RageUI.ItemsDescription() end
function RageUI.ItemsSafeZone(menu)
    if not menu.SafeZoneSize then menu.SafeZoneSize = { X = 0, Y = 0 } end
end
function RageUI.ItemsMouseBounds() return false end

function RageUI.Subtitle()
    local menu = RageUI.CurrentMenu
    if menu ~= nil and menu() then
        RageUI.ItemsSafeZone(menu)
        menu.SubtitleHeight = 0
        if menu.Index > menu.Options or menu.Index < 0 then menu.Index = 1 end
        RageUI.RefreshPagination()
    end
end

function RageUI.IsVisible(menu, header, glare, instructional, items, panels)
    if RageUI.Visible(menu) then
        local m = RageUI.CurrentMenu
        if m == nil then return end
        frame = { t = m.Title, s = m.Subtitle, i = {} }
        RageUI.Subtitle()
        if items ~= nil then items() end
        if panels ~= nil then panels() end
        if frame then
            frame.c = m.PageCounter or ((m.Index or 1) .. ' / ' .. (RageUI.Options or 0))
            local encoded = json.encode(frame)
            lastFrame = GetGameTimer()
            if encoded ~= lastJson then
                lastJson = encoded
                shown = true
                uiCall('Update', frame)
            end
        end
        frame = nil
        RageUI.Render(false)
    end
end

-- Fermeture immédiate : dès qu'un menu est fermé (Retour, Échap, CloseAll…) et qu'aucun autre menu ne prend le relais,
-- l'affichage NUI disparaît à la frame suivante (au lieu d'attendre le délai de sécurité ci-dessous).
local closeCheck = false

-- Joueur mort (écran EMS) : aucun menu ne peut s'ouvrir tant qu'il n'est pas réanimé, et ceux déjà ouverts sont fermés
local function playerIsDead()
    return IsEntityDead(PlayerPedId()) or LocalPlayer.state.isDead == true
end

CreateThread(function()
    while true do
        Wait(250)
        if playerIsDead() then
            if RageUI.CurrentMenu ~= nil then RageUI.CloseAll() end
            if ESX and ESX.UI and ESX.UI.Menu and ESX.UI.Menu.CloseAll then ESX.UI.Menu.CloseAll() end
        end
    end
end)

-- Pile de navigation : « Retour » revient toujours au menu précédent, même quand un script ouvre un menu à la main
-- (RageUI.Visible(a, false) puis RageUI.Visible(b, true), ou b ouvert alors que a est encore affiché) sans l'avoir créé avec CreateSubMenu.
-- Le menu ouvert prend alors le précédent comme parent ; un menu ouvert « à neuf » (rien avant) n'a plus de parent.
local lastClosed, lastClosedAt = nil, 0
local function isAncestor(a, b)
    local p = b and b.Parent
    local guard = 0
    while p ~= nil and guard < 20 do
        if p == a then return true end
        p = p.Parent
        guard = guard + 1
    end
    return false
end

local _Visible = RageUI.Visible
function RageUI.Visible(Menu, Value)
    if Value == true and playerIsDead() then return false end
    if Menu ~= nil and type(Value) == 'boolean' then
        if Value then
            local from = RageUI.CurrentMenu
            if from == nil and lastClosed ~= nil and GetGameTimer() - lastClosedAt < 150 then from = lastClosed end
            if from ~= nil and from ~= Menu and not isAncestor(Menu, from) and (Menu.Parent == nil or Menu.DynParent) then
                Menu.Parent = from
                Menu.DynParent = true
            elseif from == nil and Menu.DynParent then
                Menu.Parent = nil
                Menu.DynParent = nil
            end
        else
            lastClosed, lastClosedAt = Menu, GetGameTimer()
        end
    end
    local r = _Visible(Menu, Value)
    if Value == false and shown then closeCheck = true end
    return r
end

CreateThread(function()
    while true do
        if closeCheck then
            closeCheck = false
            Wait(0)
            if shown and RageUI.CurrentMenu == nil then hide() end
        else
            Wait(0)
        end
    end
end)

local _CloseAll = RageUI.CloseAll
function RageUI.CloseAll()
    lastClosed = nil
    _CloseAll()
    hide()
end

CreateThread(function()
    while true do
        Wait(60)
        if shown and GetGameTimer() - lastFrame > 450 then hide() end   -- tolérance : un chargement de skin/modèle peut bloquer le menu quelques frames (évite le clignotement)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then hide() end
end)

-- ============ Éléments ============
function RageUI.ButtonWithStyle(Label, Description, Style, Enabled, Callback, Submenu)
    local menu = RageUI.CurrentMenu
    if menu ~= nil and menu() then
        local Option = RageUI.Options + 1
        if inPage(menu, Option) then
            Style = Style or {}
            local Active = menu.Index == Option
            local it = { k = 'b', l = Label, act = Active, en = Enabled and true or false, sub = Submenu ~= nil }
            if Enabled then
                it.r = Style.RightLabel
                it.lb = badgeName(Style.LeftBadge, Active)
                it.rb = badgeName(Style.RightBadge, Active)
            end
            if Style.Color then
                it.bg = Style.Color.BackgroundColor
                it.hl = Style.Color.HightLightColor
            end
            push(it)
            describe(Description, Active)

            if Enabled then
                local Selected = menu.Controls.Select.Active and Active
                if Callback then Callback(false, Active, Selected) end
                if Selected then
                    audio('Select')
                    if Submenu and Submenu() then RageUI.NextMenu = Submenu end
                end
            end
        end
        RageUI.Options = RageUI.Options + 1
    end
end

function RageUI.Button(Label, Description, Enabled, Callback, Submenu)
    return RageUI.ButtonWithStyle(Label, Description, {}, Enabled, Callback, Submenu)
end

function RageUI.Separator(Label)
    local menu = RageUI.CurrentMenu
    if menu ~= nil and menu() then
        local Option = RageUI.Options + 1
        if inPage(menu, Option) then
            push({ k = 's', l = Label })
            skipIndex(menu, Option)
        end
        RageUI.Options = RageUI.Options + 1
    end
end

function RageUI.Line()
    local menu = RageUI.CurrentMenu
    if menu ~= nil and menu() then
        local Option = RageUI.Options + 1
        if inPage(menu, Option) then
            push({ k = 'ln' })
            skipIndex(menu, Option)
        end
        RageUI.Options = RageUI.Options + 1
    end
end

local function listText(Items, Index)
    local v = Items[Index]
    if type(v) == 'table' then return tostring(v.Name) end
    return v ~= nil and tostring(v) or 'NIL'
end

function RageUI.List(Label, Items, Index, Description, Style, Enabled, Callback, onListChange, Submenu)
    local menu = RageUI.CurrentMenu
    if menu ~= nil and menu() then
        local Option = RageUI.Options + 1
        if inPage(menu, Option) then
            Style = Style or {}
            local Selected = menu.Index == Option
            local on = Enabled == true or Enabled == nil
            push({ k = 'l', l = Label, v = listText(Items, Index), r = on and Style.RightLabel or nil, act = Selected, en = on,
                   lb = on and badgeName(Style.LeftBadge, Selected) or nil })
            describe(Description, Selected)

            local C = menu.Controls
            if Selected and C.Left.Active and not C.Right.Active then
                Index = Index - 1
                if Index < 1 then Index = #Items end
                if onListChange ~= nil then onListChange(Index, Items[Index]) end
                audio('LeftRight')
            elseif Selected and C.Right.Active and not C.Left.Active then
                Index = Index + 1
                if Index > #Items then Index = 1 end
                if onListChange ~= nil then onListChange(Index, Items[Index]) end
                audio('LeftRight')
            end

            if Selected and C.Select.Active then
                audio('Select')
                if Submenu ~= nil and type(Submenu) == 'table' then RageUI.NextMenu = Submenu[Index] end
            end

            if Enabled then
                Callback(false, Selected, C.Select.Active and Selected, Index)
            end
        end
        RageUI.Options = RageUI.Options + 1
    end
end

function RageUI.List2(Label, Items, Index, Description, Style, Enabled, Actions, Submenu)
    local menu = RageUI.CurrentMenu
    if menu ~= nil and menu() then
        local Option = RageUI.Options + 1
        if inPage(menu, Option) then
            Style = Style or {}
            Actions = Actions or {}
            local Selected = menu.Index == Option
            local on = Enabled == true or Enabled == nil
            push({ k = 'l', l = Label, v = listText(Items, Index), r = on and Style.RightLabel or nil, act = Selected, en = on,
                   lb = on and badgeName(Style.LeftBadge, Selected) or nil })
            describe(Description, Selected)

            local C = menu.Controls
            if Selected and C.Left.Active and not C.Right.Active then
                Index = Index - 1
                if Index < 1 then Index = #Items end
                if Actions.onListChange ~= nil then Actions.onListChange(Index, Items[Index]) end
                audio('LeftRight')
            elseif Selected and C.Right.Active and not C.Left.Active then
                Index = Index + 1
                if Index > #Items then Index = 1 end
                if Actions.onListChange ~= nil then Actions.onListChange(Index, Items[Index]) end
                audio('LeftRight')
            end

            if Selected and C.Select.Active then
                audio('Select')
                if Actions.onSelected ~= nil then Actions.onSelected(Index, Items[Index]) end
                if Submenu ~= nil and type(Submenu) == 'table' then RageUI.NextMenu = Submenu[Index] end
            elseif Selected then
                if Actions.onActive ~= nil then Actions.onActive() end
            end
        end
        RageUI.Options = RageUI.Options + 1
    end
end

local function checkbox(Label, Description, Checked, Style, Callback, onChecked, onUnchecked)
    local menu = RageUI.CurrentMenu
    if menu ~= nil and menu() then
        local Option = RageUI.Options + 1
        if inPage(menu, Option) then
            Style = Style or {}
            local Selected = menu.Index == Option
            local enabled = Style.Enabled == true or Style.Enabled == nil
            push({ k = 'c', l = Label, act = Selected, en = enabled, ck = Checked and true or false,
                   cs = (Style.Style == RageUI.CheckboxStyle.Cross) and 'cross' or 'tick', r = enabled and Style.RightLabel or nil,
                   lb = enabled and badgeName(Style.LeftBadge, Selected) or nil })
            describe(Description, Selected)

            if Selected and menu.Controls.Select.Active then
                if enabled then
                    Checked = not Checked
                    if not uiSound(Checked and 'on' or 'off') then audio('Select') end
                else
                    audio('Error')
                    Checked = false
                end
                if Checked then
                    if onChecked then onChecked() end
                else
                    if onUnchecked then onUnchecked() end
                end
            end
            Callback(false, Selected, menu.Controls.Select.Active and Selected, Checked)
        end
        RageUI.Options = RageUI.Options + 1
    end
end
RageUI.Checkbox = checkbox
RageUI.Checkbox1 = checkbox

function RageUI.Info(Title, RightText, LeftText)
    RightText, LeftText = RightText or {}, LeftText or {}
    if not frame then return end
    local rows = {}
    for i = 1, math.max(#RightText, #LeftText) do
        rows[i] = { RightText[i] or '', LeftText[i] or '' }
    end
    frame.inf = { t = Title, r = rows }
end

-- ============ Choix du rendu ============
local NuiFns = {}
for k, v in pairs(RageUI) do if type(v) == 'function' and NativeFns[k] ~= v then NuiFns[k] = v end end

local KVP = 'pickax_core:menu_native'
local native = nil
function RageUI.SetNativeMode(on, save)
    on = on and true or false
    if native == on then return end
    native = on
    if on then hide() end
    for k, f in pairs(NuiFns) do RageUI[k] = on and NativeFns[k] or f end
    if save then SetResourceKvp(KVP, on and '1' or '0') end
end
function RageUI.IsNativeMode() return native == true end

do
    local v = GetResourceKvpString(KVP)
    if v == nil then RageUI.SetNativeMode(Config and Config.MenusNatifs, false) else RageUI.SetNativeMode(v == '1', false) end
end
