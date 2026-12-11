-- lua5.4 tools/tests/tickets_lib_test.lua   (depuis la racine du dépôt)
Config = nil
dofile('resources/[dev]/pickax_tickets/config.lua'); dofile('resources/[dev]/pickax_tickets/lib.lua')
local n, fail = 0, 0
local function eq(a, b, msg) n = n + 1 if a ~= b then fail = fail + 1 print(('ECHEC %s : attendu %s, obtenu %s'):format(msg, tostring(b), tostring(a))) end end
eq(TicketLib.clean('  bonjour\n\tle   staff  ', 300), 'bonjour le staff', 'nettoyage des espaces et sauts de ligne')
eq(#TicketLib.clean(string.rep('a', 500), 300), 300, 'longueur maximale')
eq(TicketLib.clean(nil, 10), '', 'texte absent')
eq(TicketLib.canMove('open', 'taken'), true, 'ouvert -> pris'); eq(TicketLib.canMove('open', 'closed'), true, 'ouvert -> clos')
eq(TicketLib.canMove('taken', 'closed'), true, 'pris -> clos'); eq(TicketLib.canMove('closed', 'open'), false, 'clos -> ouvert interdit')
eq(TicketLib.canMove('taken', 'taken'), false, 'pris -> pris interdit'); eq(TicketLib.canMove('inconnu', 'closed'), false, 'état inconnu')
eq(TicketLib.line({ id = 4, status = 'open', name = 'Jo', message = 'aide' }), '#4 [open] Jo : aide', 'ligne sans staff')
eq(TicketLib.line({ id = 4, status = 'taken', name = 'Jo', message = 'aide', staff = 'Max' }), '#4 [taken] Jo : aide (pris par Max)', 'ligne avec staff')
eq(Config.Enabled, false, 'désactivé par défaut')
print(('%d vérifications, %d échec(s)'):format(n, fail))
os.exit(fail == 0 and 0 or 1)
