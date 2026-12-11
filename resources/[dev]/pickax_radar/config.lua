Config = {}

Config.Enabled = false          -- true = radars actifs (ajoute d'abord tes radars dans Config.Cameras)
Config.Account = 'society_police'   -- compte entreprise qui reçoit les amendes (celui du job police créé avec le Job Builder)
Config.Tolerance = 5            -- km/h de marge au-dessus de la limite avant toute amende
Config.Cooldown = 60            -- secondes avant qu'un même joueur puisse être flashé par le même radar
Config.ExemptJobs = { police = true, sheriff = true, ambulance = true, ems = true }   -- métiers jamais flashés
Config.ExemptEmergencyClass = true   -- véhicules d'urgence (classe 18) jamais flashés
Config.FlashEffect = true       -- éclair blanc à l'écran du conducteur flashé

-- Radars : coords = emplacement, limit = limite en km/h, radius = zone de mesure en mètres
-- Exemple (à adapter) :  { label = 'Autoroute Del Perro', coords = vector3(-1450.0, -650.0, 30.0), limit = 90, radius = 25.0 },
Config.Cameras = {
}

-- Barème : { dépassement minimum au-dessus de la limite (km/h), amende en $ } — la ligne la plus haute atteinte s'applique
Config.Fines = {
    { 0, 90 }, { 10, 135 }, { 20, 375 }, { 30, 750 }, { 50, 1500 },
}
