local flashing = false

RegisterNetEvent('pickax_radar:flash', function()
    if flashing then return end
    flashing = true
    DoScreenFadeOut(60)
    Wait(80)
    DoScreenFadeIn(350)
    flashing = false
end)

CreateThread(function()
    if not Config.Enabled then return end
    local passed = {}
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
            local pos = GetEntityCoords(ped)
            for i, cam in ipairs(Config.Cameras) do
                local d = #(pos - cam.coords)
                if d < 120.0 then sleep = 150 end
                if d <= (cam.radius or 25.0) then
                    sleep = 100
                    if not passed[i] then
                        passed[i] = true
                        TriggerServerEvent('pickax_radar:passed', i)
                    end
                elseif passed[i] and d > (cam.radius or 25.0) + 30.0 then
                    passed[i] = nil
                end
            end
        end
        Wait(sleep)
    end
end)
