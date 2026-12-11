-- Fonctions pures (tests : lua5.4 tools/tests/tickets_lib_test.lua)
TicketLib = TicketLib or {}

function TicketLib.clean(text, max)
    text = tostring(text or ''):gsub('[%c]', ' '):gsub('%s+', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    return text:sub(1, max or 300)
end

-- transitions autorisées : open -> taken -> closed ; open -> closed
local NEXT = { open = { taken = true, closed = true }, taken = { closed = true } }
function TicketLib.canMove(from, to) return NEXT[from] ~= nil and NEXT[from][to] == true end

function TicketLib.line(t)
    return ('#%d [%s] %s : %s%s'):format(t.id, t.status, t.name, t.message, t.staff and (' (pris par ' .. t.staff .. ')') or '')
end
