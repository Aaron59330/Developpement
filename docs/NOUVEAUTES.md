# Nouveautés (désactivées par défaut)

Chaque nouveau système est une ressource de `[dev]` qui **ne fait rien tant que `Config.Enabled = false`**. Pour en activer un : ouvre son `config.lua`, règle ce qui est indiqué, passe `Config.Enabled = true`, redémarre la ressource. Les calculs (barèmes, paliers, dates, recettes) sont testés hors jeu avec `python3 tools/check.py` ; **le comportement en jeu n'a pas pu être testé** : essaie chaque système sur un serveur de test avant la mise en ligne.

| Ressource | Ce qu'elle fait | À régler avant d'activer |
|---|---|---|
| `pickax_radar` | Radars : le serveur mesure la vitesse réelle, amende selon le dépassement, facture au compte de la police. Métiers et véhicules d'urgence exemptés. | `Config.Cameras` (position, limite, rayon), `Config.Account`, barème `Config.Fines`. |
| `pickax_taxes` | Impôt sur la fortune par tranches (solde bancaire), allocation pour les sans-emploi, TVA calculable (`exports.pickax_taxes:Vat(prix)`). Versé au compte de l'État. `/impots` donne une estimation. | `Config.StateAccount`, tranches `Config.Wealth`, `Config.Allowance`, intervalle. |
| `pickax_reputation` | Réputation légale et illégale (paliers nommés, déclin lent). `/rep`. Exports `Add`, `Get`, `HasTier`, `Reward` pour les autres scripts. | Paliers `Config.Tiers`, gains automatiques `Config.Rewards`. |
| `pickax_tickets` | `/report`, gestion staff `/tickets`, `/ticket take|close|goto`, sanctions `/warn`, `/kicklog`, `/history`. Webhook Discord facultatif. | Groupes staff `Config.StaffGroups`, limites. |
| `pickax_seasons` | Périodes de l'année (Noël, été, Halloween…) avec bonus d'XP (branché sur `pickax_xp`), annonce au début et à la fin, `/saison`. | Dates et bonus de `Config.Events`. |
| `pickax_production` | Usines : recettes matières premières → produits, durée par lot, récupération plus tard ; lié à `pickax_economy` (les prix suivent offre et demande). | `Config.Factories` (au moins une usine avec recettes ; objets existants dans ox_inventory). |

## Toujours actifs (pas de réglage)
- **Historique des notifications** (`pickax_notify`) : `/notifs` affiche les 30 dernières ; attribue une touche dans Paramètres FiveM → Raccourcis clavier → FiveM → « Historique des notifications ».
- **Mode édition du HUD** (`pickax_hud2`) : `/hudedit` (touche attribuable « Déplacer le HUD ») : glisse la carte d'infos, puis Enregistrer / Réinitialiser / Annuler. La position est gardée sur le poste du joueur.
- **Fiabilité** (`pickax_optimize`) : `/pickaxcheck`, migrations SQL, `/audit`, limiteur anti-abus (voir `OPTIMISATION.md`).

## Pas encore fait
- **Logements partagés** (intérieurs partagés, colocation) : demande de choisir comment gérer les clés et les accès par rapport aux propriétés de l'agence immobilière du Job Builder ; à faire avec toi.
- Navigation manette sur tous les menus, fusion des feuilles de style, réglages d'affichage joueur (taille du texte).
