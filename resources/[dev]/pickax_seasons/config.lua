Config = {}

Config.Enabled = false
Config.CheckEvery = 10          -- minutes entre deux vérifications du calendrier

-- Périodes : start / stop au format 'JJ-MM' (une période peut passer d'une année à l'autre, ex. 20-12 → 05-01).
-- bonus = multiplicateurs lus par les scripts : xp (déjà branché sur pickax_xp). D'autres clés peuvent être lues avec exports.pickax_seasons:Multiplier('ma_clé').
Config.Events = {
    { id = 'noel',      label = 'Fêtes de fin d\'année', start = '20-12', stop = '05-01', bonus = { xp = 1.25 }, message = 'Les fêtes sont là : +25 % d\'XP jusqu\'au 5 janvier !' },
    { id = 'ete',       label = 'Été',                   start = '21-06', stop = '31-08', bonus = { xp = 1.10 }, message = 'C\'est l\'été : +10 % d\'XP jusqu\'à fin août.' },
    { id = 'halloween', label = 'Halloween',             start = '24-10', stop = '01-11', bonus = { xp = 1.20 }, message = 'Halloween : +20 % d\'XP jusqu\'au 1er novembre.' },
}
