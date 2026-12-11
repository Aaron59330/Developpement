# Systèmes de la base — de A à Z

Ce document décrit ce que contient la base, par grande famille. Il est tiré des descriptions des ressources, de leurs `config.lua` et de leurs README. Les modules de `pickax_core/players` marqués « (d'après le nom) » n'ont pas été relus en détail.

Ordre de démarrage (`resources.cfg`) : `pickax_theme` → `basicEvent` → `pickax_notify` → `pickax_creator` → `oxmysql` → `pickax_optimize` → `ox_lib` → `es_extended` → `ox_inventory` + `p_bridge`, `p_itemclothes`, `p_outfits` → `esx_identity` → `pickax_ui` → `pickax_core` → `pma-voice` → tout `[dev]`.

---

## 1. Socle technique

| Ressource | Rôle |
|---|---|
| **es_extended** | Framework ESX : joueurs, jobs, comptes (liquide, banque, argent sale). |
| **oxmysql** | Accès base de données. |
| **ox_lib** | Bibliothèque partagée (callbacks, utilitaires). |
| **ox_inventory** | Inventaire à cases : objets, armes, coffres, boutiques, poids, durabilité, clic droit. |
| **p_bridge / p_itemclothes / p_outfits** | Vêtements en objets et tenues complètes à glisser sur la case « Tenue ». |
| **pma-voice** | Voix de proximité, radio. |
| **esx_identity** | Création de l'identité (nom, date de naissance, taille…). |
| **pickax_theme** | Couleur, nom et logo communs à toutes les interfaces + feuilles de style `pro.css` (écrans) et `pro-hud.css` (HUD). Couleur principale : `AccentColor` dans `pickax_core/config.lua`. |
| **pickax_ui** | Affichage des menus (menu personnel, listes, saisie de texte, choix, barre d'aide des touches). Remplace le rendu natif RageUI. |
| **pickax_optimize** | Index SQL automatiques, purge des journaux, cache mémoire partagé, commande `/pickaxdoctor`. |
| **pickax_settings** | Réglages du serveur dans `config.lua` : maintenance, annonces, redémarrages, monde et PNJ, météo et heure, combat, nouveaux joueurs, interface, voix, économie, carnet. |
| **pickax_manage** | Menu staff : vue d'ensemble en direct, catégories de réglages, journal de session. |
| **pickax_basetools** | Outils de la base : audit de santé (ressources, SQL, items, données), sauvegardes et restauration de la config des builders, nouveautés. |
| **pickax_builderhub** | Panneau central qui regroupe tous les builders (accès rapide, état, statistiques). |
| **pickax_anticheat** | Détections côté serveur (OneSync), scores par module, panneau en jeu (joueurs, bans, détections, règles), conçu pour éviter les faux bans. |
| **pickax_dlogs** | Logs Discord par métier / gang / boutique / événement, réglables dans chaque builder. |
| **pickax_connectui** | Écran de connexion : joueurs en connexion, attente, boutons Jouer / Discord / Boutique. |
| **pickax_creator** | Écrans d'arrivée : identité, apparence, point d'apparition, bienvenue, animations. |
| **pickax_tutorial** | Tutoriel affiché une fois à un nouveau joueur (étapes réglables, récompense optionnelle). |

## 2. Interface et HUD

- **pickax_hud1** : jauges rondes de soif et de faim, barre de vie.
- **pickax_hud2** : carte serveur (logo, nom, Discord, ID, joueurs), carte métier (métier, grade, en poste / civil), carte argent (liquide, sale, banque).
- **pickax_compass** : boussole (cap, points cardinaux, rue, quartier).
- **pickax_speedometer** : compteur de vitesse (vitesse, carburant, moteur, phares).
- **pickax_notify** : notifications (compatibles ESX `ShowNotification`).
- **pickax_context** : menu contextuel (main levée sur joueur / véhicule / objet), sous-menus en cascade.
- **pickax_wheel** : roue d'armes (maintiens C).
- **pickax_keybinds** : « Mes touches » : touches réellement attribuées, détection des conflits. Liste des touches : `docs/TOUCHES.md`.
- **pickax_ui** : menu personnel (F5) : informations, documents, véhicule, préférences, espace VIP, statut des entreprises, touches, commandes.

## 3. Économie et commerce (légal)

- **Boutique à coins** (`pickax_boutique` + logique dans `pickax_core`) : véhicules, motos, avions / bateaux, armes, caisses surprise, packs, VIP, entreprises ; offres du jour, panier, codes promo et parrainage, roulette quotidienne, historique, solde de coins.
- **pickax_shopbuilder** : crée n'importe quelle boutique en jeu (supérette, armurerie, vêtements, coiffeur, pharmacie, bar, marché noir…), avec stocks, promos, accès par métier, statistiques. Importe toutes les supérettes de GTA V.
- **pickax_economy** : multiplicateurs de prix selon l'offre et la demande, retour progressif à la normale, événements de pénurie / surplus.
- **pickax_bourse** : actions fictives dont le prix évolue côté serveur (marche aléatoire + actualités), achat / vente, portefeuille, plus-values.
- **pickax_auction** : hôtel des ventes entre joueurs (objets et véhicules), achat immédiat, mise en dépôt sécurisée, remboursement des surenchères, réclamations.
- **pickax_casino** : caisse (jetons), machines à sous, blackjack, roulette ; tout le hasard est tiré côté serveur.
- **pickax_xp** : niveaux et expérience ; chaque action du serveur rapporte de l'XP, des paliers donnent des récompenses.
- **pickax_carnet** : série de connexion, objectifs du jour et de la semaine, défi de la ville, lieux du jour ; récompenses automatiques.
- **Banque et téléphone** : `pickax_phone` (smartphone complet : appels, messages, réseaux sociaux, banque, crypto, photos, mails, GPS, services, AirShare, App Store). La banque et l'assurance existent aussi côté `pickax_worldbuilder`.

## 4. Métiers légaux (`pickax_jobbuilder`)

Job Builder : crée en jeu des jobs complets (grades, salaires, garages, vestiaires, armureries, coffres, boss, boutiques) avec une « création rapide » (modèle + nom → job complet avec points, véhicules, armurerie de base, puis placement guidé). Types de points : garage (voitures, motos, aéronefs, bateaux), rangement véhicule, vestiaire, armurerie, coffre, boss, boutique, missions PNJ, catalogue, véhicule d'exposition, essai routier, récolte, cuisine / bar, atelier tuning, poste et point d'activité.

Actions par type de job : police (menotter, escorter, fouiller), EMS (réanimer, soigner), mécano (réparer, nettoyer), facturer, props (barrières, plots), vendre un produit (bar), tablettes.

Contenus par type de métier :
- **Police** : tablette (casiers, amendes, dispatch, carte en direct).
- **EMS** : tablette médicale, appels EMS, réanimation après la mort.
- **Mécano** : atelier tuning.
- **Métiers actifs** : éboueur, dépanneur, laveur auto, camionneur, fermier, pompier, conducteur de train.
- **Agence immobilière** : vente / location de biens, meubles pour les propriétaires.
- **Concessionnaire** : catalogue, véhicule d'exposition, essai routier.
- **Gouvernement** : gestion type gouverneur.
- **Restaurant / bar** : récolte → frigo → cuisine → vente.
- **Banque** : tablette bancaire.
- Annonces d'entreprise, coffre d'entreprise, missions PNJ activables par job, couleur des menus modifiable en jeu.

Autres systèmes liés :
- **pickax_medical** : blessures par zone, saignements, soins (bandage, suture, attelle, chirurgie), RCR, dossier médical, groupe sanguin / transfusion, triage.
- **pickax_mechanic** : usure des véhicules, diagnostic, réparations avec mini-jeux, pièces à acheter (stock limité qui se reconstitue).
- **pickax_justice** : mandats (perquisition, arrestation) délivrés par un juge, journal des saisies, alcootest, contrôle des papiers (faux détectés selon la qualité).
- **pickax_forensics** : douilles laissées par les tirs, empreinte balistique, analyse au laboratoire (arme, numéro de série, propriétaire, correspondances entre scènes).

## 5. Activités et vie quotidienne

- **pickax_life** : pêche (permis, appâts, zones, mini-jeu, espèces à valeur différente), chasse, cuisine, taxi, livraison (permis, quotas, revente, pourboire selon la conduite).
- **pickax_worldbuilder** : modules en jeu : garages, fourrières, location de véhicules, stations essence, lavage auto, concession, assurance véhicule (avec enchères des épaves), serrurier, auto-école, centre pour l'emploi, casinos, banque, courses-poursuites (chase), PVP, serrures de portes, job gazoline (ravitaillement des stations).
- **pickax_minigames** : crée des mini-jeux en jeu (basket, football, tennis, boxe, paintball, laser game, courses…) avec lobby, scores, récompenses, classements.
- **pickax_skillgames** : bibliothèque de mini-jeux et interface commune (crochetage, piratage, RCR, suture, bandage, cuisson, pêche, faux papiers). `ui.lua` remplace les interfaces d'ox_lib.
- **pickax_carplay** : autoradio de véhicule (YouTube, liens, radios, file d'attente, son synchronisé et spatialisé) ; demande l'objet CarPlay.
- **pickax_radar** (nouveau, désactivé par défaut) : radars automatiques. Le serveur mesure la vitesse réelle du véhicule quand le joueur passe dans la zone d'un radar de `Config.Cameras`, applique un barème d'amende (`Config.Fines`, marge de tolérance) et ajoute une facture au compte de la police (`Config.Account`). Métiers d'urgence et véhicules d'urgence exemptés. Pour l'activer : ajoute tes radars puis `Config.Enabled = true`.
- **pickax_driveby** : tir depuis un véhicule (armes, places, vitesse, types de véhicules) et buste par la fenêtre.
- **pickax_weaponcarry** : armes portées visibles (dos, ceinture, poche) ou invisibles.
- **pickax_dialog** : dialogue de PNJ (le PNJ se tourne, texte, Accepter / Refuser) avant d'ouvrir un service.
- **Modules de `pickax_core/players`** (d'après le nom pour plusieurs d'entre eux) : ancre, anti-carkill, armes permanentes, ascenseurs, boîte à gants, caméra libre, chargeur, chasse au trésor, craft, décoration de propriété, distributeurs, portes (builder de serrures), douche, traîner une personne, GTA Online (`gtao`), gyrophare police, synchro des items avec la base, prison (`jail`), carte d'identité, KO, loteries, `/me`, menu admin, menu des emotes, sac, HUD joueur, porter un otage, radio, ragdoll, zone safe, tacle, tatouages, télescopes, coffre de véhicule, VIP, wipe, token.

## 6. Activités illégales

### 6.1 Builder Illégal (`pickax_illegalbuilder`)
Quatre types de modules créés en jeu :
- **Drogues** : filières complètes : récolte, laboratoires, traitement, vente, blanchiment. Drogues prévues : cannabis, cocaïne, méthamphétamine, opium / héroïne. Laboratoires avec tenue exigée et intoxication. Tablette vendeur (dealer à PNJ), vente dans la rue par menu contextuel, pureté → prix de vente, réputation de dealer et quartiers.
- **Braquages** : supérettes, banques, bijouteries…
- **Go Fast** : livraison illégale en véhicule (départ, sortie du véhicule, points).
- **Armes** : atelier de fabrication et de personnalisation (accessoires, teintes).

Côté police : perquisitions et saisies, casier judiciaire, informateurs, récidive, prison et planques, évasion et caution, équipes de braquage, marché noir et contrats de livraison.

### 6.2 Gangs (`pickax_gangbuilder`, basé sur `job2`)
Gangs, grades, garages, vestiaires, armureries, coffres, trésorerie, activités illégales ; territoires (niveaux, équité, racket), zones de tribut, guerre de zone déclarée, saisons de gangs, QG avec niveaux et raids, affrontements de territoire, missions « colis », convois de gang, tags de territoire. Commandes et exports documentés dans son README.

### 6.3 Événements (`pickax_eventbuilder`)
Crée et lance des événements en jeu avec butin, police, blips et planification automatique. Types livrés : fourgon blindé (Brinks, normal et renforcé), convoi de bijoux, largage militaire, largage par hélicoptère (normal, gros, médical), largage médical, braquage de supérette, braquage de bijouterie, épave d'avion, livraison de voiture volée, livraison de supercar, contrôle de zone.

### 6.4 Crime à mini-jeux (`pickax_crime`)
Crochetage de véhicules, piratage de terminaux, faux papiers (qualité contrôlée), désossage de véhicules (portière, roues, capot, coffre, moteur) et recel auprès d'un receleur.

### 6.5 Braquage de Cayo Perico (`pickax_cayo`)
Tablette de planification (cible, approche, équipement, équipe), préparatifs, drone de reconnaissance, île avec gardes (chiens, tireurs, caméras), butin et bijoux en vitrine, fuite, alerte police, partage des gains, défi Élite.

## 7. Où régler quoi

- **Couleur et style** : `pickax_core/config.lua` (`AccentColor`) et `pickax_theme/pro.css`, `pro-hud.css`.
- **Réglages serveur** : `server.cfg` et `config.lua` de chaque ressource ; `docs/CONFIGURATION.md`.
- **Touches** : `docs/TOUCHES.md`.
- **Optimisation et base de données** : `docs/OPTIMISATION.md`, `/pickaxdoctor`.
- **Audit** : `docs/AUDIT.md`.
- **Systèmes illégaux en détail** : `docs/systemes-illegaux.md`.
- **Base de données** : `database.sql` (installation propre), `itemsync` de `pickax_core` (crée au démarrage les objets d'ox_inventory absents de la table `items`).

## 8. Systèmes qui se ressemblent mais ont chacun leur rôle

| Fonction | Qui fait quoi |
|---|---|
| Casino | `pickax_worldbuilder` place la caisse, les machines et les tables et règle le prix des jetons ; `pickax_casino` contient les jeux (règles, gains). Les deux sont nécessaires ensemble, ce n'est pas un doublon. |
| Véhicules à vendre | Boutique à coins (`pickax_boutique`) : achat premium avec des coins. Concessionnaire du Job Builder : un métier de joueurs qui vend avec l'argent du jeu. Point de vente « Occasion » du World Builder : annonces de véhicules entre joueurs. Trois usages différents. |
| Dispatch police | Il existe déjà dans la tablette police du Job Builder (appels citoyens, panique, dispatch, carte en direct). |
