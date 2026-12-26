-- Menu à liste RageUI pour les ressources pickax_* : même format que lib.registerContext (title, options { title, description, metadata, disabled, readOnly, menu, onSelect, event, serverEvent, args }).
-- Appelé par le ui.lua de chaque ressource : exports.pickax_core:ShowContext({ id = 'menu_id', contexts = { [id] = contexte } }).
local ctxRunning = false
local ctxMenu = nil

exports('ContextListEnabled', function() return ConfigContextList and ConfigContextList.Enabled ~= false end)

exports('CloseContext', function()
    if ctxMenu then pcall(function() RageUI.Visible(ctxMenu, false) end) end
    ctxRunning = false
end)

local function describe(o)
    local d = o.description and tostring(o.description) or ''
    if type(o.metadata) == 'table' then
        for _, m in ipairs(o.metadata) do
            if type(m) == 'table' and (m.label or m.value) then
                d = d .. ((d ~= '' and '\n') or '') .. tostring(m.label or '') .. ' : ' .. tostring(m.value or '')
            elseif type(m) == 'string' then
                d = d .. ((d ~= '' and '\n') or '') .. m
            end
        end
    end
    if o.progress then d = d .. ((d ~= '' and '\n') or '') .. ('Progression : %d%%'):format(math.floor(tonumber(o.progress) or 0)) end
    return d ~= '' and d or nil
end

exports('ShowContext', function(cfg)
    if type(cfg) ~= 'table' or type(cfg.contexts) ~= 'table' then return end
    if ctxRunning then return end
    ctxRunning = true
    CreateThread(function()
        local cur = cfg.contexts[cfg.id]
        local after = nil
        while cur and ctxRunning do
            local menu = RageUI.CreateMenu(tostring(cur.title or ''), ConfigContextList.Subtitle or '')
            ctxMenu = menu
            local navigate, back = nil, false
            menu.Closed = function() back = true end
            RageUI.Visible(menu, true)
            while RageUI.Visible(menu) and not navigate and not after and ctxRunning do
                Wait(0)
                RageUI.IsVisible(menu, true, true, true, function()
                    for _, o in ipairs(cur.options or {}) do
                        local enabled = not o.disabled and not o.readOnly
                        local style = {}
                        if o.menu then style.RightLabel = ConfigContextList.SubmenuArrow or '→→→' end
                        if o.arrow and not o.menu then style.RightLabel = '→' end
                        RageUI.ButtonWithStyle(tostring(o.title or ''), describe(o), style, enabled, function(_, _, Selected)
                            if not Selected then return end
                            if o.menu and cfg.contexts[o.menu] then navigate = o.menu
                            elseif o.onSelect or o.event or o.serverEvent then after = o end
                            RageUI.Visible(menu, false)
                        end)
                    end
                end, function() end)
            end
            RageUI.Visible(menu, false)
            if navigate then cur = cfg.contexts[navigate]
            elseif after then break
            elseif back and cur.menu and cfg.contexts[cur.menu] and ctxRunning then cur = cfg.contexts[cur.menu]
            else cur = nil end
        end
        ctxMenu = nil
        ctxRunning = false
        pcall(function() RageUI.CloseAll() end)
        if after then
            local o = after
            if o.onSelect then pcall(o.onSelect, o.args) end
            if o.event then TriggerEvent(o.event, o.args) end
            if o.serverEvent then TriggerServerEvent(o.serverEvent, o.args) end
        end
    end)
end)

-- Choix dans une liste (bloquant, renvoie l'index) : { title, hint, options = { { label, description } }, cancellable = false }
-- Remplace pickax_ui:Choose (menu NUI) pour la destination d'arrivée et la tenue de départ.
function ChooseList(opts)
    opts = opts or {}
    local result, done = nil, false
    local menu = RageUI.CreateMenu(tostring(opts.title or ''), tostring(opts.hint or ConfigContextList.Subtitle or ''))
    if opts.cancellable == false then menu.Closable = false end
    menu.Closed = function() done = true end
    RageUI.Visible(menu, true)
    while not done and RageUI.Visible(menu) do
        Wait(0)
        RageUI.IsVisible(menu, true, true, true, function()
            for i, o in ipairs(opts.options or {}) do
                RageUI.ButtonWithStyle(tostring(o.label or o.title or ''), o.description, {}, true, function(_, _, Selected)
                    if Selected then result = i done = true RageUI.Visible(menu, false) end
                end)
            end
        end, function() end)
    end
    RageUI.Visible(menu, false)
    return result
end
exports('ChooseList', ChooseList)
