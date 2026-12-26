Config = {}

-- Onglets affichés en haut (dans l'ordre) : accueil, factures, documents, entreprises, vip, touches, commandes
-- (les onglets sont définis dans html/script.js : F5 = menu principal, F6 = entreprise / organisation / groupe)

-- Liens (le bouton « Discord » du hub)
Config.Discord = 'https://discord.gg/bluebayrp'

-- ───────── Quêtes ─────────
-- kind : 'daily' (remise à zéro chaque jour) ou 'perm' (cumulative)
-- action : action de pickax_xp qui fait avancer la quête (fish, cook, hunt, run, repair, treat, job_task, minigame, illegal, buy_item…)
Config.Quests = {
    { id = 'd_fish',   kind = 'daily', action = 'fish',     count = 10, label = 'Pêcheur du jour',   desc = 'Attrapez 10 poissons.',        money = 600 },
    { id = 'd_cook',   kind = 'daily', action = 'cook',     count = 5,  label = 'Chef du jour',      desc = 'Cuisinez 5 plats.',            money = 500 },
    { id = 'd_job',    kind = 'daily', action = 'job_task', count = 15, label = 'Employé modèle',    desc = 'Effectuez 15 tâches de métier.', money = 900 },
    { id = 'd_run',    kind = 'daily', action = 'run',      count = 5,  label = 'Livreur',           desc = 'Terminez 5 courses ou livraisons.', money = 800 },
    { id = 'd_mini',   kind = 'daily', action = 'minigame', count = 5,  label = 'Doigts de fée',     desc = 'Réussissez 5 mini-jeux.',      money = 400 },
    { id = 'd_buy',    kind = 'daily', action = 'buy_item', count = 5,  label = 'Client fidèle',     desc = 'Faites 5 achats en magasin.',  money = 300 },
    { id = 'p_hunt',   kind = 'perm',  action = 'hunt',     count = 50, label = 'Grand chasseur',    desc = 'Chassez 50 animaux.',          money = 6000 },
    { id = 'p_fish',   kind = 'perm',  action = 'fish',     count = 200, label = 'Maître pêcheur',   desc = 'Attrapez 200 poissons.',       money = 9000 },
    { id = 'p_repair', kind = 'perm',  action = 'repair',   count = 30, label = 'Mécano',            desc = 'Réparez 30 véhicules.',        money = 7000 },
    { id = 'p_treat',  kind = 'perm',  action = 'treat',    count = 30, label = 'Bon docteur',       desc = 'Soignez 30 patients.',         money = 7000 },
    { id = 'p_run',    kind = 'perm',  action = 'run',      count = 100, label = 'Roi de la route',  desc = 'Terminez 100 courses.',        money = 10000 },
    { id = 'p_job',    kind = 'perm',  action = 'job_task', count = 300, label = 'Bourreau de travail', desc = 'Effectuez 300 tâches de métier.', money = 12000 },
}

-- ───────── Propriétés (achat / location depuis le menu) ─────────
-- rent = prix par semaine, price = prix d'achat ; coords = point GPS
Config.Properties = {
    { id = 'apt_vinewood', label = 'Appartement Vinewood', zone = 'Vinewood',        coords = vec3(-47.0, -585.0, 38.0),   price = 180000, rent = 6000 },
    { id = 'apt_little',   label = 'Appartement Little Seoul', zone = 'Little Seoul', coords = vec3(-612.0, -1139.0, 22.0), price = 120000, rent = 4000 },
    { id = 'house_vespucci', label = 'Maison Vespucci', zone = 'Vespucci',           coords = vec3(-1150.0, -1520.0, 4.0), price = 320000, rent = 10000 },
    { id = 'house_sandy',  label = 'Caravane Sandy Shores', zone = 'Sandy Shores',   coords = vec3(1980.0, 3050.0, 47.0),  price = 60000,  rent = 2000 },
}

-- ───────── Animaux ─────────
Config.PetSlots = 5
Config.PetShop = vec3(1966.0, 3818.0, 33.0)    -- animalerie (point GPS)
Config.Pets = {
    { id = 'dog',  label = 'Chien (Rottweiler)', model = 'a_c_rottweiler', price = 3500 },
    { id = 'shep', label = 'Chien (Berger)',     model = 'a_c_shepherd',   price = 3000 },
    { id = 'cat',  label = 'Chat',               model = 'a_c_cat_01',     price = 1800 },
    { id = 'pug',  label = 'Carlin',             model = 'a_c_pug',        price = 2500 },
}
Config.PetFeed, Config.PetHeal = 50, 150
