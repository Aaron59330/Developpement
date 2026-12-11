-- lua5.4 tools/tests/optimize_lib_test.lua   (lancer depuis la racine du dépôt)
dofile('resources/[script]/pickax_optimize/server/lib.lua')
local n, fail = 0, 0
local function eq(a, b, msg) n = n + 1 if a ~= b then fail = fail + 1 print(('ECHEC %s : attendu %s, obtenu %s'):format(msg, tostring(b), tostring(a))) end end

-- découpage SQL
local s, req = PkLib.splitSql("-- requires: items, users\n-- commentaire\nCREATE TABLE a (\n  id INT\n);\nINSERT INTO a VALUES (1);\n\nUPDATE a SET id = 2;")
eq(#s, 3, 'trois requêtes'); eq(#req, 2, 'deux tables exigées'); eq(req[2], 'users', 'nom de table')
eq(s[1], 'CREATE TABLE a (\n  id INT\n)', 'requête multi-lignes sans point-virgule final')
local s2 = PkLib.splitSql('')
eq(#s2, 0, 'sql vide')
-- vrais fichiers de migration
for _, name in ipairs({ '001_audit', '002_items' }) do
    local f = assert(io.open('resources/[script]/pickax_optimize/migrations/' .. name .. '.sql'))
    local st = PkLib.splitSql(f:read('a')) f:close()
    eq(#st > 0, true, name .. ' contient des requêtes')
    for i, q in ipairs(st) do eq(q:find(';%s*$') == nil, true, name .. ' requête ' .. i .. ' sans ; final') end
end

-- limiteur
local L = PkLib.newLimiter()
eq(L.allow(1, 'a', 1000, 0), true, '1er appel autorisé')
eq(L.allow(1, 'a', 1000, 500), false, 'trop rapproché refusé')
eq(L.allow(1, 'b', 1000, 500), true, 'autre clé autorisée')
eq(L.allow(2, 'a', 1000, 500), true, 'autre joueur autorisé')
eq(L.allow(1, 'a', 1000, 1000), true, 'après le délai autorisé')
L.forget(1); eq(L.allow(1, 'a', 1000, 1001), true, 'après départ du joueur')

-- objets manquants
local m = PkLib.missing({ a = true, b = true, c = true }, { b = true })
eq(#m, 2, 'deux objets manquants'); eq(m[1], 'a', 'tri alphabétique')

print(('%d vérifications, %d échec(s)'):format(n, fail))
os.exit(fail == 0 and 0 or 1)
