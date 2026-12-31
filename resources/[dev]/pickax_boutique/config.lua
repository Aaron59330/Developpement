Config = {}

-- Couleur principale de la boutique (boutons, traits, détails) au format #RRGGBB, ex. '#ff4655' (rouge), '#00a4ff' (bleu), '#22c55e' (vert).
-- Laisse '' pour utiliser la couleur globale du serveur (pickax_core/config.lua → AccentColor).
Config.AccentColor = '#4c8dff'

Config.CheckoutSpacing = 3000        -- ms entre deux articles du panier (laisse le temps aux véhicules d'être livrés au garage)
Config.MaxCartItems    = 30          -- articles maximum dans un panier (quantités comprises)
Config.CouponSeconds   = 600         -- durée de validité d'une remise appliquée à un panier en cours de paiement
Config.HistoryLimit    = 100         -- lignes d'historique affichées par joueur
Config.Webhook         = ''          -- (optionnel) webhook Discord : achats, codes utilisés, parrainages

-- Parrainage : valeurs par défaut (modifiables en jeu par un administrateur : Boutique → Gestion)
Config.Referral = {
    Enabled      = true,
    FilleulCoins = 100,              -- coins offerts au joueur qui saisit le code d'un parrain
    ParrainCoins = 200,              -- coins offerts au parrain
}

-- Tebex : la boutique web (dossier tebex-theme/) crédite des coins en jeu via une commande console.
-- Dans Tebex, sur chaque pack de coins : Commande de jeu →   pickax_tebex {id} 500 {transaction}
-- ({id} = ID serveur du joueur en ligne ; 500 = coins ; {transaction} = numéro de commande, évite les doublons)
-- Alternative avec l'ID boutique du joueur (visible dans le menu boutique) :   pickax_tebex b{id boutique} 500 {transaction}
Config.Tebex = {
    Command    = 'pickax_tebex',
    BonusPct   = 0,                  -- % de coins offerts en plus sur tous les achats (ex : 10 pour une promo +10 %)
}

-- Qui peut modifier les descriptifs des articles en jeu (clic sur un article → « Modifier le descriptif ») : groupes ESX (colonne `group`)
Config.DescGroups = { _dev = true }

-- « Boutique du jour » : une sélection d'articles qui change chaque jour (même sélection pour tous les joueurs), avec une remise.
Config.Daily = {
    Enabled   = true,
    Discount  = 15,                 -- remise en % sur ces articles (0 = prix normal) ; cumulée avec un code promo du panier
    ResetHour = 0,                  -- heure (serveur) du changement de sélection : 0 = minuit
    Pick = {                        -- combien d'articles tirés au sort par catégorie (0 = aucun)
        { cat = 'vehicle',  count = 2 },
        { cat = 'moto',     count = 1 },
        { cat = 'other',    count = 1 },
        { cat = 'weapon',   count = 1 },
        { cat = 'crate',    count = 1 },
        { cat = 'pack',     count = 1 },
        { cat = 'business', count = 0 },
    },
}

-- « Roulette du jour » : chaque joueur tourne la roue gratuitement (une fois par jour par défaut) et gagne un petit lot.
-- Tout se règle ici (après modification : restart pickax_boutique).
--   kind : 'coins' (coins de la boutique) · 'money' (argent liquide du jeu) · 'item' (objet d'inventaire, champ item)
--          · 'discount' (bon de réduction personnel : amount = % de remise sur la boutique, hours = durée de validité, usage unique) · 'none' (perdu)
--   weight : poids du tirage (plus il est grand, plus le lot sort souvent) ; color : couleur de la part (facultatif, #RRGGBB)
Config.Wheel = {
    Enabled    = true,
    DailySpins = 1,              -- tours gratuits par jour et par joueur
    ResetHour  = 0,              -- heure (serveur) à laquelle les tours sont rendus : 0 = minuit
    Account    = 'money',        -- compte crédité pour les gains en argent : 'money' (liquide) ou 'bank'
    Prizes = {
        { label = '10 coins',     kind = 'coins', amount = 10,    weight = 28 },
        { label = '2 500 $',      kind = 'money', amount = 2500,  weight = 16 },
        { label = '25 coins',     kind = 'coins', amount = 25,    weight = 20 },
        { label = '5 pains',      kind = 'item',  item = 'bread', amount = 5, weight = 14 },
        { label = '50 coins',     kind = 'coins', amount = 50,    weight = 8 },
        { label = '10 000 $',     kind = 'money', amount = 10000, weight = 6 },
        { label = '100 coins',    kind = 'coins', amount = 100,   weight = 2 },
        { label = '-20 % boutique', kind = 'discount', amount = 20, hours = 48, weight = 8 },
        { label = 'Pas de chance', kind = 'none', weight = 4 },
    },
}
