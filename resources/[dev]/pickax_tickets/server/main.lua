local ESX = exports['es_extended']:getSharedObject()
local lastReport = {}

MySQL.ready(function()
    MySQL.query.await('CREATE TABLE IF NOT EXISTS `pickax_tickets` (`id` INT NOT NULL AUTO_INCREMENT, `license` VARCHAR(60) NOT NULL, `name` VARCHAR(80) NOT NULL, `message` VARCHAR(320) NOT NULL, `status` VARCHAR(10) NOT NULL DEFAULT \'open\', `staff` VARCHAR(80) NULL, `note` VARCHAR(200) NULL, `created` INT NOT NULL, `closed` INT NULL, PRIMARY KEY (`id`), KEY `idx_t_status` (`status`), KEY `idx_t_license` (`license`))')
    MySQL.query.await('CREATE TABLE IF NOT EXISTS `pickax_sanctions` (`id` INT NOT NULL AUTO_INCREMENT, `license` VARCHAR(60) NOT NULL, `name` VARCHAR(80) NOT NULL, `kind` VARCHAR(10) NOT NULL, `reason` VARCHAR(200) NOT NULL, `staff` VARCHAR(80) NOT NULL, `created` INT NOT NULL, PRIMARY KEY (`id`), KEY `idx_s_license` (`license`))')
end)

local function licenseOf(src) for _, id in ipairs(GetPlayerIdentifiers(src)) do if id:sub(1, 8) == 'license:' then return id end end end
local function isStaff(src)
    if src == 0 then return true end
    local x = ESX.GetPlayerFromId(src)
    return x and Config.StaffGroups[x.getGroup()] == true
end
local function say(src, text) if src == 0 then print(text) else TriggerClientEvent('chat:addMessage', src, { args = { 'Staff', text } }) end end
local function nameOf(src) return src == 0 and 'console' or (GetPlayerName(src) or '?') end

local function notifyStaff(text)
    for _, id in ipairs(ESX.GetPlayers()) do if isStaff(tonumber(id)) then TriggerClientEvent('esx:showNotification', id, text) end end
    if (Config.WebhookUrl or '') ~= '' then PerformHttpRequest(Config.WebhookUrl, function() end, 'POST', json.encode({ content = text:gsub('~%a~', '') }), { ['Content-Type'] = 'application/json' }) end
end

RegisterCommand('report', function(src, args)
    if src == 0 or not Config.Enabled then return end
    if GetResourceState('pickax_optimize') == 'started' and not exports.pickax_optimize:RateLimit(src, 'report', Config.ReportCooldown * 1000) then
        return TriggerClientEvent('esx:showNotification', src, 'Patiente avant d\'envoyer un nouveau ticket.')
    end
    local msg = TicketLib.clean(table.concat(args, ' '), Config.MaxLength)
    if msg == '' then return TriggerClientEvent('esx:showNotification', src, 'Utilisation : /report ton message') end
    local lic = licenseOf(src)
    if not lic then return end
    local open = MySQL.scalar.await('SELECT COUNT(*) FROM `pickax_tickets` WHERE `license` = ? AND `status` <> \'closed\'', { lic }) or 0
    if open >= Config.MaxOpenPerPlayer then return TriggerClientEvent('esx:showNotification', src, 'Tu as déjà des tickets ouverts : attends qu\'un membre du staff les traite.') end
    local id = MySQL.insert.await('INSERT INTO `pickax_tickets` (`license`, `name`, `message`, `created`) VALUES (?, ?, ?, ?)', { lic, nameOf(src), msg, os.time() })
    TriggerClientEvent('esx:showNotification', src, ('Ticket ~g~#%d~s~ envoyé au staff.'):format(id))
    notifyStaff(('~r~Nouveau ticket #%d~s~ de %s : %s'):format(id, nameOf(src), msg))
end, false)

RegisterCommand('tickets', function(src)
    if not Config.Enabled or not isStaff(src) then return end
    local rows = MySQL.query.await('SELECT `id`, `name`, `message`, `status`, `staff` FROM `pickax_tickets` WHERE `status` <> \'closed\' ORDER BY `id` LIMIT 20') or {}
    if #rows == 0 then return say(src, 'Aucun ticket ouvert.') end
    for _, t in ipairs(rows) do say(src, TicketLib.line(t)) end
end, false)

local function setStatus(src, id, to, note)
    id = tonumber(id)
    if not id then return say(src, 'Numéro de ticket invalide.') end
    local t = MySQL.single.await('SELECT `status` FROM `pickax_tickets` WHERE `id` = ?', { id })
    if not t then return say(src, 'Ticket introuvable.') end
    if not TicketLib.canMove(t.status, to) then return say(src, ('Impossible : le ticket est « %s ».'):format(t.status)) end
    MySQL.update.await('UPDATE `pickax_tickets` SET `status` = ?, `staff` = ?, `note` = ?, `closed` = ? WHERE `id` = ?', { to, nameOf(src), note, to == 'closed' and os.time() or nil, id })
    say(src, ('Ticket #%d : %s.'):format(id, to == 'taken' and 'pris en charge' or 'clos'))
end

RegisterCommand('ticket', function(src, args)
    if not Config.Enabled or not isStaff(src) then return end
    local act, id = args[1], args[2]
    if act == 'take' then setStatus(src, id, 'taken')
    elseif act == 'close' then setStatus(src, id, 'closed', TicketLib.clean(table.concat(args, ' ', 3), 200))
    elseif act == 'goto' and src ~= 0 then
        local t = MySQL.single.await('SELECT `license` FROM `pickax_tickets` WHERE `id` = ?', { tonumber(id) or 0 })
        if not t then return say(src, 'Ticket introuvable.') end
        for _, pid in ipairs(GetPlayers()) do
            if licenseOf(tonumber(pid)) == t.license then
                local c = GetEntityCoords(GetPlayerPed(pid))
                SetEntityCoords(GetPlayerPed(src), c.x, c.y, c.z)
                return say(src, 'Téléporté auprès du joueur.')
            end
        end
        say(src, 'Le joueur n\'est plus connecté.')
    else say(src, 'Utilisation : /ticket take|close|goto <numéro> [note]') end
end, false)

local function sanction(src, kind, args)
    if not Config.Enabled or not isStaff(src) then return end
    local target = tonumber(args[1])
    local reason = TicketLib.clean(table.concat(args, ' ', 2), 200)
    if not target or reason == '' or not GetPlayerName(target) then return say(src, ('Utilisation : /%s <id joueur> <raison>'):format(kind)) end
    MySQL.insert('INSERT INTO `pickax_sanctions` (`license`, `name`, `kind`, `reason`, `staff`, `created`) VALUES (?, ?, ?, ?, ?, ?)', { licenseOf(target), nameOf(target), kind, reason, nameOf(src), os.time() })
    TriggerClientEvent('esx:showNotification', target, ('~r~%s~s~ : %s'):format(kind == 'warn' and 'Avertissement' or 'Sanction', reason))
    say(src, ('%s enregistré pour %s.'):format(kind, nameOf(target)))
    if kind == 'kick' then DropPlayer(target, reason) end
end
RegisterCommand('warn', function(src, args) sanction(src, 'warn', args) end, false)
RegisterCommand('kicklog', function(src, args) sanction(src, 'kick', args) end, false)

RegisterCommand('history', function(src, args)
    if not Config.Enabled or not isStaff(src) then return end
    local target = tonumber(args[1])
    local lic = target and GetPlayerName(target) and licenseOf(target)
    if not lic then return say(src, 'Utilisation : /history <id joueur en ligne>') end
    local rows = MySQL.query.await('SELECT `kind`, `reason`, `staff`, `created` FROM `pickax_sanctions` WHERE `license` = ? ORDER BY `id` DESC LIMIT 15', { lic }) or {}
    local t = MySQL.query.await('SELECT COUNT(*) AS c FROM `pickax_tickets` WHERE `license` = ?', { lic })
    say(src, ('Historique de %s : %d sanction(s), %d ticket(s).'):format(nameOf(target), #rows, t and t[1] and t[1].c or 0))
    for _, r in ipairs(rows) do say(src, ('%s | %s | %s (par %s)'):format(os.date('%d/%m/%Y', r.created), r.kind, r.reason, r.staff)) end
end, false)
