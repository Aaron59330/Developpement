CreateThread(function()
    if not Config.Enabled then return end
    while true do
        local sleep = 1000
        local pos = GetEntityCoords(PlayerPedId())
        for _, f in ipairs(Config.Factories) do
            local d = #(pos - f.coords)
            if d < 25.0 then
                sleep = 0
                local c = Config.MarkerColor
                DrawMarker(1, f.coords.x, f.coords.y, f.coords.z - 0.95, 0, 0, 0, 0, 0, 0, (f.radius or 3.0), (f.radius or 3.0), 0.4, c[1], c[2], c[3], c[4], false, false, 2, false, nil, nil, false)
                if d <= (f.radius or 3.0) then
                    BeginTextCommandDisplayHelp('STRING') AddTextComponentSubstringPlayerName('~INPUT_CONTEXT~ ' .. (f.label or 'Usine')) EndTextCommandDisplayHelp(0, false, true, -1)
                    if IsControlJustReleased(0, 38) then OpenFactory(f) end
                end
            end
        end
        Wait(sleep)
    end
end)

function OpenFactory(f)
    local st = lib.callback.await('pickax_production:status', false, f.id)
    if not st then return lib.notify({ type = 'error', description = 'Accès refusé' }) end
    local opts = {}
    if st.job then
        local ready = st.job.remaining <= 0
        opts[#opts + 1] = { title = ready and 'Récupérer la production' or ('En cours : encore %d s'):format(st.job.remaining), description = ('%d lot(s)'):format(st.job.batches), disabled = not ready,
            onSelect = function() local r = lib.callback.await('pickax_production:collect', false, f.id) lib.notify({ type = r.ok and 'success' or 'error', description = r.msg }) end }
    else
        for _, r in ipairs(st.recipes) do
            local ins = {}
            for _, i in ipairs(r.inputs) do ins[#ins + 1] = ('%d × %s'):format(i[2], i[1]) end
            local outs = {}
            for _, o in ipairs(r.outputs) do outs[#outs + 1] = ('%d × %s'):format(o[2], o[1]) end
            opts[#opts + 1] = { title = r.label or r.id, description = ('%s → %s · %d s par lot'):format(table.concat(ins, ', '), table.concat(outs, ', '), r.seconds),
                onSelect = function()
                    local n = lib.inputDialog(r.label or r.id, { { type = 'number', label = 'Nombre de lots', default = 1, min = 1, max = Config.MaxBatch } })
                    if not n then return end
                    local res = lib.callback.await('pickax_production:start', false, f.id, r.id, n[1])
                    lib.notify({ type = res.ok and 'success' or 'error', description = res.msg })
                end }
        end
    end
    lib.registerContext({ id = 'pickax_prod_' .. f.id, title = st.label or f.label, options = opts })
    lib.showContext('pickax_prod_' .. f.id)
end
