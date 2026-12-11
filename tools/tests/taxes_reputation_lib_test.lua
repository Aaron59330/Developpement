-- lua5.4 tools/tests/taxes_reputation_lib_test.lua   (depuis la racine du dépôt)
Config = nil
dofile('resources/[dev]/pickax_taxes/config.lua'); dofile('resources/[dev]/pickax_taxes/lib.lua')
local TC = Config
Config = nil
dofile('resources/[dev]/pickax_reputation/config.lua'); dofile('resources/[dev]/pickax_reputation/lib.lua')
local RC = Config
local n, fail = 0, 0
local function eq(a, b, msg) n = n + 1 if a ~= b then fail = fail + 1 print(('ECHEC %s : attendu %s, obtenu %s'):format(msg, tostring(b), tostring(a))) end end
local B = TC.Wealth.Brackets
eq(TaxLib.wealth(0, B), 0, 'solde nul'); eq(TaxLib.wealth(-50, B), 0, 'solde négatif'); eq(TaxLib.wealth(250000, B), 0, 'pile au seuil')
eq(TaxLib.wealth(500000, B), 1250, '0,5 % sur 250 000'); eq(TaxLib.wealth(1000000, B), 3750, 'fin de tranche 2')
eq(TaxLib.wealth(2000000, B), 13750, 'tranche 3 : 3 750 + 1 % de 1 000 000')
eq(TaxLib.wealth(100000000, B, 250000), 250000, 'plafond par passage')
eq(TaxLib.vat(120, 0.2), 20, 'TVA 20 % sur 120 TTC'); eq(TaxLib.vat(0, 0.2), 0, 'TVA nulle'); eq(TaxLib.vat(100, 0), 0, 'taux nul')
eq(TC.Enabled, false, 'impôts désactivés par défaut'); eq(RC.Enabled, false, 'réputation désactivée par défaut')
local T = RC.Tiers.illegal
eq(select(2, RepLib.tier(0, T)), 'Inconnu', 'palier 1'); eq(select(2, RepLib.tier(99, T)), 'Inconnu', 'juste avant palier 2')
eq(select(2, RepLib.tier(100, T)), 'Petite main', 'palier 2'); eq(select(1, RepLib.tier(2500, T)), 4, 'index palier 4')
eq(select(3, RepLib.tier(100, T)), 500, 'seuil suivant'); eq(select(3, RepLib.tier(9000, T)), nil, 'dernier palier')
eq(RepLib.add(9990, 50, 0, 10000), 10000, 'plafond'); eq(RepLib.add(10, -50, 0, 10000), 0, 'plancher'); eq(RepLib.add(10, 5.7, 0, 100), 15, 'entier')
eq(RepLib.decay(100, 10, 2, 0), 80, 'déclin 10 jours'); eq(RepLib.decay(5, 10, 2, 0), 0, 'déclin plancher'); eq(RepLib.decay(100, 0.5, 2, 0), 100, 'moins d\'un jour')
print(('%d vérifications, %d échec(s)'):format(n, fail))
os.exit(fail == 0 and 0 or 1)
