-- lua5.4 tools/tests/production_lib_test.lua   (depuis la racine du dépôt)
Config = nil
dofile('resources/[dev]/pickax_production/config.lua'); dofile('resources/[dev]/pickax_production/lib.lua')
local n, fail = 0, 0
local function eq(a, b, msg) n = n + 1 if a ~= b then fail = fail + 1 print(('ECHEC %s : attendu %s, obtenu %s'):format(msg, tostring(b), tostring(a))) end end
local r = { id = 'farine', inputs = { { 'wheat', 5 }, { 'water', 1 } }, outputs = { { 'flour', 2 } }, seconds = 120 }
local inv = { wheat = 12, water = 3 }
local have = function(i) return inv[i] end
eq((ProdLib.canStart(r, 2, have)), true, '2 lots possibles')
local ok, item, miss = ProdLib.canStart(r, 3, have)
eq(ok, false, '3 lots impossibles'); eq(item, 'wheat', 'objet manquant'); eq(miss, 3, 'quantité manquante')
eq((ProdLib.canStart(r, 1, function() return nil end)), false, 'inventaire vide')
local s = ProdLib.scale(r.outputs, 4); eq(s[1][2], 8, 'sorties × 4'); eq(r.outputs[1][2], 2, 'recette non modifiée')
eq(ProdLib.readyAt(1000, r, 3), 1360, 'fin = maintenant + 120 × 3'); eq(ProdLib.remaining(1360, 1000), 360, 'reste'); eq(ProdLib.remaining(1000, 1360), 0, 'jamais négatif')
eq(ProdLib.clampBatches(0, 10), 1, 'minimum 1'); eq(ProdLib.clampBatches(99, 10), 10, 'maximum'); eq(ProdLib.clampBatches('4', 10), 4, 'texte numérique'); eq(ProdLib.clampBatches(nil, 10), 1, 'absent')
eq(#ProdLib.validate({}), 0, 'aucune usine : valide')
local bad = ProdLib.validate({ { id = 'a', recipes = {} }, { id = 'a', coords = 1, recipes = { { id = 'x', inputs = {}, outputs = {}, seconds = 0 } } } })
eq(#bad >= 4, true, 'erreurs détectées (coords, recettes, doublon, recette invalide)')
eq(#ProdLib.validate({ { id = 'ok', coords = 1, recipes = { r } } }), 0, 'usine correcte')
eq(Config.Enabled, false, 'désactivé par défaut')
print(('%d vérifications, %d échec(s)'):format(n, fail))
os.exit(fail == 0 and 0 or 1)
