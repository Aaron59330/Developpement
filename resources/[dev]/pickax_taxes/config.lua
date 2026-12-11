Config = {}

Config.Enabled = false            -- true = impôts et allocations actifs
Config.Interval = 60              -- minutes entre deux prélèvements / versements
Config.StateAccount = 'society_government'   -- compte entreprise de l'État (à créer avec le Job Builder : type gouvernement) ; vide = l'argent est simplement détruit

-- Impôt sur la fortune : taux MARGINAL par tranche, appliqué au solde BANCAIRE à chaque intervalle.
-- { à partir de ($), taux }   ex. 0,5 % sur la part entre 250 000 et 1 000 000, 1 % entre 1 000 000 et 5 000 000, 2 % au-delà.
Config.Wealth = {
    Enabled = true,
    Brackets = { { 0, 0.0 }, { 250000, 0.005 }, { 1000000, 0.01 }, { 5000000, 0.02 } },
    MaxPerRun = 250000,           -- plafond d'impôt prélevé par passage et par joueur
}

-- Allocation : somme versée sur le compte bancaire des joueurs dont le métier est dans la liste, à chaque intervalle.
Config.Allowance = {
    Enabled = true,
    Jobs = { unemployed = true },
    Amount = 60,
    PaidByState = false,          -- true = prélevée sur le compte de l'État (refusée si le compte est vide)
}

-- TVA : taux utilisable par les autres scripts via exports.pickax_taxes:Vat(montant_ttc) -> montant de TVA contenu dans un prix TTC
Config.Vat = 0.2

Config.ExemptJobs = {}            -- métiers jamais imposés, ex. { police = true }
