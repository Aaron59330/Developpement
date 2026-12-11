-- lua5.4 tools/tests/seasons_lib_test.lua   (depuis la racine du dépôt)
Config = nil
dofile('resources/[dev]/pickax_seasons/config.lua'); dofile('resources/[dev]/pickax_seasons/lib.lua')
local n, fail = 0, 0
local function eq(a, b, msg) n = n + 1 if a ~= b then fail = fail + 1 print(('ECHEC %s : attendu %s, obtenu %s'):format(msg, tostring(b), tostring(a))) end end
local noel = { start = '20-12', stop = '05-01' }
eq(SeasonLib.active(noel, 25, 12), true, '25 décembre'); eq(SeasonLib.active(noel, 3, 1), true, '3 janvier (passage d\'année)')
eq(SeasonLib.active(noel, 19, 12), false, 'veille du début'); eq(SeasonLib.active(noel, 6, 1), false, 'lendemain de la fin')
eq(SeasonLib.active(noel, 20, 12), true, 'premier jour'); eq(SeasonLib.active(noel, 5, 1), true, 'dernier jour')
local ete = { start = '21-06', stop = '31-08' }
eq(SeasonLib.active(ete, 15, 7), true, 'milieu d\'été'); eq(SeasonLib.active(ete, 1, 9), false, 'après l\'été')
eq(SeasonLib.active({ start = 'xx', stop = '01-01' }, 1, 1), false, 'date invalide ignorée'); eq(SeasonLib.key('32-01'), nil, 'jour hors limites'); eq(SeasonLib.key('1-3'), 301, 'jour sans zéro')
eq(#SeasonLib.list(Config.Events, 25, 12), 1, 'une période active à Noël'); eq(#SeasonLib.list(Config.Events, 10, 4), 0, 'rien en avril')
local act = { { bonus = { xp = 1.25 } }, { bonus = { xp = 2.0, autre = 3 } } }
eq(SeasonLib.multiplier(act, 'xp'), 2.5, 'multiplicateurs cumulés'); eq(SeasonLib.multiplier(act, 'autre'), 3.0, 'clé présente sur un seul'); eq(SeasonLib.multiplier({}, 'xp'), 1.0, 'aucun événement')
eq(Config.Enabled, false, 'désactivé par défaut')
print(('%d vérifications, %d échec(s)'):format(n, fail))
os.exit(fail == 0 and 0 or 1)
