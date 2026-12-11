Config = {}

Config.Enabled = false
Config.LinkEconomy = true         -- enregistre la production / consommation dans pickax_economy (les prix suivent l'offre et la demande)
Config.MaxBatch = 10              -- nombre maximum de lots lancés d'un coup
Config.MarkerColor = { 200, 167, 106, 140 }

-- Usines : coords = emplacement, jobs = métiers autorisés (nil = tout le monde), recipes = recettes.
-- Une recette consomme `inputs`, produit `outputs` au bout de `seconds` secondes (par lot). Tous les objets doivent exister dans ox_inventory.
-- Exemple (à adapter, puis Config.Enabled = true) :
--   { id = 'moulin', label = 'Moulin', coords = vector3(2000.0, 4800.0, 41.0), radius = 3.0,
--     recipes = { { id = 'farine', label = 'Farine', inputs = { { 'wheat', 5 } }, outputs = { { 'flour', 2 } }, seconds = 120 } } },
Config.Factories = {
}
