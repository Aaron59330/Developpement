-- lua5.4 tools/tests/radar_lib_test.lua   (depuis la racine du dépôt)
Config = nil
dofile('resources/[dev]/pickax_radar/config.lua')
dofile('resources/[dev]/pickax_radar/lib.lua')
local n, fail = 0, 0
local function eq(a, b, msg) n = n + 1 if a ~= b then fail = fail + 1 print(('ECHEC %s : attendu %s, obtenu %s'):format(msg, tostring(b), tostring(a))) end end
local F, T = Config.Fines, Config.Tolerance
eq(RadarLib.fine(0, F, T), 0, 'pas de dépassement')
eq(RadarLib.fine(5, F, T), 0, 'dans la marge')
eq(RadarLib.fine(6, F, T), 90, 'juste au-dessus de la marge')
eq(RadarLib.fine(12, F, T), 135, 'palier 10')
eq(RadarLib.fine(35, F, T), 750, 'palier 30')
eq(RadarLib.fine(120, F, T), 1500, 'palier maximum')
eq(RadarLib.fine(-20, F, T), 0, 'sous la limite')
eq(math.floor(RadarLib.kmh(10, 0, 0)), 36, '10 m/s = 36 km/h')
eq(math.floor(RadarLib.kmh(3, 4, 0) * 10), 180, 'vecteur 3-4-5 = 5 m/s = 18 km/h')
eq(RadarLib.exempt('police', 0, Config), true, 'police exemptée')
eq(RadarLib.exempt('taxi', 18, Config), true, 'véhicule d\'urgence exempté')
eq(RadarLib.exempt('taxi', 0, Config), false, 'civil non exempté')
eq(RadarLib.dist({ x = 0, y = 0, z = 0 }, { x = 3, y = 4, z = 0 }), 5.0, 'distance')
eq(Config.Enabled, false, 'désactivé par défaut')
print(('%d vérifications, %d échec(s)'):format(n, fail))
os.exit(fail == 0 and 0 or 1)
