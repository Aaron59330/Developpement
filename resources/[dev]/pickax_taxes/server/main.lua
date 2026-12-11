local ESX = exports['es_extended']:getSharedObject()

exports('Vat', function(ttc) return TaxLib.vat(ttc, Config.Vat) end)

local function audit(src, amount, note)
    if GetResourceState('pickax_optimize') == 'started' then exports.pickax_optimize:Audit(src, 'impots', amount, 'bank', note) end
end

local function creditState(amount)
    if amount <= 0 or (Config.StateAccount or '') == '' then return end
    TriggerEvent('esx_addonaccount:getSharedAccount', Config.StateAccount, function(acc) if acc then acc.addMoney(amount) end end)
end

local function takeFromState(amount, cb)
    TriggerEvent('esx_addonaccount:getSharedAccount', Config.StateAccount, function(acc)
        if acc and acc.money >= amount then acc.removeMoney(amount) cb(true) else cb(false) end
    end)
end

local function run()
    for _, id in ipairs(ESX.GetPlayers()) do
        local x = ESX.GetPlayerFromId(id)
        if x then
            local job = x.job and x.job.name
            if Config.Wealth.Enabled and not Config.ExemptJobs[job or ''] then
                local tax = TaxLib.wealth(x.getAccount('bank').money, Config.Wealth.Brackets, Config.Wealth.MaxPerRun)
                if tax > 0 then
                    x.removeAccountMoney('bank', tax, 'Impôt sur la fortune')
                    creditState(tax)
                    audit(id, -tax, 'Impôt sur la fortune')
                    TriggerClientEvent('esx:showNotification', id, ('Impôt sur la fortune : ~r~-%d $~s~ prélevés sur ton compte.'):format(tax))
                end
            end
            if Config.Allowance.Enabled and Config.Allowance.Jobs[job or ''] and Config.Allowance.Amount > 0 then
                local amount = Config.Allowance.Amount
                local pay = function()
                    x.addAccountMoney('bank', amount, 'Allocation')
                    audit(id, amount, 'Allocation')
                    TriggerClientEvent('esx:showNotification', id, ('Allocation : ~g~+%d $~s~ versés sur ton compte.'):format(amount))
                end
                if Config.Allowance.PaidByState and (Config.StateAccount or '') ~= '' then takeFromState(amount, function(ok) if ok then pay() end end) else pay() end
            end
        end
    end
end

CreateThread(function()
    while true do
        Wait(math.max(1, Config.Interval) * 60000)
        if Config.Enabled then pcall(run) end
    end
end)

RegisterCommand('impots', function(src)
    if src == 0 or not Config.Enabled then return end
    local x = ESX.GetPlayerFromId(src)
    if not x then return end
    local est = TaxLib.wealth(x.getAccount('bank').money, Config.Wealth.Brackets, Config.Wealth.MaxPerRun)
    TriggerClientEvent('esx:showNotification', src, ('Prochain impôt sur la fortune estimé : ~r~%d $~s~ (toutes les %d min).'):format(est, Config.Interval))
end, false)
