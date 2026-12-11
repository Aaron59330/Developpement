Config = {}

Config.Enabled = false          -- true = la réputation est suivie et enregistrée
Config.Min, Config.Max = 0, 10000
Config.DecayPerDay = 2          -- points perdus chaque jour (sur les deux axes) pour éviter qu'un score reste figé ; 0 = aucun déclin

-- Paliers : { à partir de (points), nom }
Config.Tiers = {
    legal = { { 0, 'Inconnu' }, { 100, 'Citoyen respecté' }, { 500, 'Notable' }, { 2000, 'Figure locale' }, { 6000, 'Pilier de la ville' } },
    illegal = { { 0, 'Inconnu' }, { 100, 'Petite main' }, { 500, 'Connu du milieu' }, { 2000, 'Parrain' }, { 6000, 'Légende du milieu' } },
}

-- Gains automatiques par action (tu peux aussi appeler exports.pickax_reputation:Add(src, 'illegal', 20, 'braquage') depuis n'importe quel script)
Config.Rewards = {
    -- exemple : ['livraison'] = { axis = 'legal', amount = 5 },
}
