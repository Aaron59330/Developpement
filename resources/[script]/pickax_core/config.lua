Config = {
	MenusNatifs = false,--true = vrais menus RageUI natifs (affichage GTA d'origine) ; false = menus affichés par pickax_ui (styles Moderne / Doré / Classique, au choix dans Préférences). Après modification : restart pickax_core
	-- ══════════ IDENTITÉ DU SERVEUR (appliquée à toutes les interfaces) ══════════
	-- Après modification : restart pickax_theme puis relance des ressources (ou reconnexion).
	AccentColor = '#c8a76a',--COULEUR PRINCIPALE de toutes les interfaces (format #RRGGBB)
	InventoryColor = '',--Couleur de l'inventaire (#RRGGBB) ; laisser vide = même couleur que AccentColor. Ex : '#dc2626' pour un inventaire rouge
	ServerName = 'Bluebay Roleplay',--Nom complet du serveur (menu pause, identité, textes…)
	ServerShortName = 'BLUEBAY',--Nom court (HUD, écran de connexion, Discord, menus RageUI…)
	ServerTagline = 'RP sérieux · Free-Access',--Slogan affiché sous le nom
	ServerDiscord = 'discord.gg/bluebayrp',--Invitation Discord (sans https://)
	ServerLogo = 'logo_bluebay.png',--Logo principal : fichier placé dans pickax_theme/logo/ (HUD, inventaire, pause, identité…) ou lien https://...
	ServerMenuBanner = '',--Bannière du menu F5 (lien https://… d'une image) ; vide = bannière d'origine
	ServerLoadingBanner = '',--Image de fond de l'écran de chargement (lien https://…) ; vide = fond d'origine (le fond de l'écran de chargement se règle aussi dans Config.Loading.Background)
	TebexStore = '',--Adresse de ta boutique Tebex (ex : 'https://bluebay.tebex.io'). Le bouton « Acheter des coins » de la boutique en jeu ouvre ce lien. Vide = lien de players/boutique/config.lua
	-- ═════════════════════════════════════════════════════════════════════════

	-- ══════════ ÉCRAN DE CHARGEMENT ══════════
	-- Écrit au démarrage de pickax_core dans loading/loading.json (lu par l'écran de chargement). Chaque champ est facultatif.
	-- Après modification : restart pickax_core. Les joueurs voient le changement à leur prochaine connexion.
	Loading = {
		Enabled = true,--false = ne touche pas à loading/loading.json (l'écran garde les valeurs écrites en haut de loading/ui.js)
		Music = { enabled = true, url = '', volume = 10, autoplay = true },--url : lien https://… d'un .mp3 ; vide = la musique du dossier loading/music/ ; volume de 0 à 100
		Links = { reglement = '', discord = 'https://discord.gg/JGxkBuckU', boutique = 'https://bluebayrp.tebex.io/' },--liens https:// des boutons ; un lien vide = bouton masqué
		Team = {--Équipe affichée (créateurs, développeurs…)
			{ name = 'Pickax', role = 'Fondateur · Développeur' },
			{ name = 'Pseudo', role = 'Co-fondateur' },
			{ name = 'Pseudo', role = 'Développeur' },
			{ name = 'Pseudo', role = 'Responsable staff' },
		},
		Updates = {--Dernières mises à jour (la plus récente en premier)
			{ date = '20/10/2026', title = 'Boutique & Tebex', items = { 'Nouvelle boutique avec panier et codes promo', 'Achat de coins via Tebex', 'Give de coins à tous les joueurs' } },
			{ date = '19/10/2026', title = 'Interface', items = { 'Couleur et logo du serveur configurables', 'Nouveau menu pause', 'Builder d\'événements' } },
		},
		Tips = {},--Messages du bandeau défilant (vide = ceux d'origine)
		Stages = { 'Initialisation…', 'Chargement de la carte…', 'Démarrage…', 'Connexion à la session…' },--Les 4 textes de progression
		ShowTeam = true,--Onglet « Équipe »
		ShowUpdates = true,--Onglet « Mises à jour »
		Background = { image = '', dim = 0, blur = 0 },--image : lien https://… (vide = fond d'origine) ; dim 0-100 = assombrissement ; blur 0-20 = flou
		Logo = '',--Lien https://… du logo (vide = logo du serveur)
		Texts = {},--Remplacer un texte de la page : ['Texte d'origine'] = 'Nouveau texte'
		Hide = { logo = false, ticker = false, links = false, progress = false, name = false },--true = masquer cet élément
	},

	DisableTitle = true,--Si vous utilisez une bannière alors mettez true pour enlever le title des menu en RageUI si nécessaire
	DisableMenuskin = false,--Mettre true si vous utiliser un autre skinMenu

	Trigger = {
		TriggerNotification = "esx:showNotification",
		TriggerAdvancedNotification = "esx:showAdvancedNotification",
    },

	WantToUseME = true,--Si vous ne voulez pas les /me automatique mettez en false.
	HaveJob2SQL = true,--a mettre sur true si vous avez une base possdent le jobs2 & jobs2_grades sql
	Debug = false,
	Snow = false,--Mettre true si vous voulez mettre la neige
	SynchroRealTime = true,--Mettre true si vous voulez lheure de IRL (les commandes /time, /morning, /noon… la suspendent ; /realtime la rétablit)
	RealTimeUtcOffset = 2,--Décalage horaire de l'heure réelle par rapport à UTC (France : 2 en été, 1 en hiver)

    Licensestaff = {--License pour allow la météo et les acces au maintenance
        ["license:0155311d5350cbfe73f6d33c117fd0b8675be1e8"] = true
    },

	MaxSalary = 400,--évite que les boss abuse sur les salaires (salaire par fiche de paie = 1 journée de travail net)
	ServicePayCheck = false,--true = en plus du salaire es_extended, une paie toutes les 20 min en service (double salaire : déconseillé)

	ArmesPerm = {
		["WEAPON_PISTOL_MK2"] = true,
		["WEAPON_SMG_MK2"] = true,
		["WEAPON_SNSPISTOL_MK2"] = true,
		["WEAPON_ASSAULTRIFLE_MK2"] = true
	},

	HandsupRequired = true,--mettre false si vous voulez que vous n'ayez pas besoin de lever les mains
    AnimationsHandsupList = {
        {dict = "missminuteman_1ig_2", anim = "handsup_base"},
        {dict = "mp_arresting", anim = "idle"},
    },


    RageUI = {
		TitleScale = 1.0,
		ScaleText = 0.29,
		MenuPose = {X = 0, Y = 25},
		ColorMenu = {Default = true, R = 0, G = 0, B = 0, A = 255},--Pour que le RGBA soit changer mettez le default en false
		Width = 0,
		MaxBoutton = 10,

	}
}


-- Style global de tous les markers de cette ressource.
-- Modifier uniquement ces valeurs pour changer tous les DrawMarker.
Config.GlobalMarker = {
    Enabled = true,
    Type = 23,
    Size = { x = 1.0, y = 1.0, z = 0.5 },
    -- Couleur : celle du serveur (AccentColor) tant que r / g / b ne sont pas renseignés. Ajoute r = 0, g = 0, b = 0 pour imposer une autre couleur à tous les markers.
    Color = { a = 150 },
    BobUpAndDown = false,
    FaceCamera = false,
    Rotate = false,
    DrawOnEnts = false,

    -- Placement automatique au sol.
    Grounded = true,

    -- Décalage général après détection du sol. Laisse 0.0 pour coller au GroundZ réel.
    GroundOffset = 0.10,

    -- Compensation visuelle automatique pour les markers plats.
    -- Le type 23 a besoin d'être très légèrement enfoncé pour être visuellement posé au sol.
    AutoVisualGroundOffset = true,
    Type23GroundOffset = -0.10,

    -- Le systeme refuse une surface trop eloignee du Z configure.
    -- Cela evite qu'un marker dans un parking/MLO saute sur un autre etage.
    MaxGroundSnapDistance = 6.0,

    -- Rayon vertical de secours autour du marker.
    GroundRayUp = 1.5,
    GroundRayDown = 6.0,

    -- Sondes progressives : la surface la plus proche du Z original gagne.
    GroundProbeSteps = { 0.35, 0.75, 1.25, 2.0, 3.0, 5.0, 8.0, 15.0, 30.0, 50.0 },

}

-- Blips de TOUT le serveur (Job / Gang / Shop / World Builder). Un réglage fait en jeu dans un builder (blip d'un point ou d'un module) reste prioritaire et n'est jamais écrasé.
Config.GlobalBlip = {
    Scale = 0.5,   -- taille de TOUS les blips du serveur (0.5 petit … 1.2 grand)
    Color = -1,    -- couleur GTA imposée à tous les blips des builders (-1 = couleur propre à chaque catégorie)
}


-- Style des menus RageUI.
-- Couleurs : {rouge, vert, bleu, opacité}, de 0 à 255.
RageUIStyle = {
    BannerGlare = false, -- Désactive le reflet GTA au-dessus de ta bannière.
    Background = {77, 77, 77, 170},           -- Fond du menu
    Shadow = {20, 25, 34, 85},               -- Ombre
    Button = {55, 151, 255, 255},            -- Bouton sélectionné

    Text = {225, 229, 236, 255},             -- Texte des boutons
    SelectedText = {255, 255, 255, 255},     -- Texte sélectionné
    DisabledText = {145, 151, 162, 255},     -- Texte désactivé
    Subtitle = {195, 202, 214, 255},         -- Sous-titre

    CounterBackground = {35, 42, 55, 220},   -- Fond du compteur
    CounterText = {232, 238, 248, 255},      -- Texte du compteur

    Separator = {55, 151, 255, 255},         -- Lignes et accents
    SeparatorText = {165, 177, 195, 255},    -- Titres des catégories
    SeparatorLine = {165, 177, 195, 55},     -- Traits discrets

    DescriptionBackground = {48, 55, 68, 235},
    DescriptionText = {222, 229, 240, 255},

    InfoBackground = {48, 55, 68, 235},      -- Panneau à droite
    InfoTitle = {255, 255, 255, 255},
    InfoLabel = {174, 193, 221, 255},
    InfoValue = {240, 244, 252, 255},

    Font = 0,
    DescriptionScale = 0.30,
    InfoScale = 0.30,
    InfoTitleScale = 0.36,

    -- true : conserve les couleurs ~r~, ~p~, etc. de tes scripts.
    -- false : applique les couleurs ci-dessus aux descriptions et infos.
    KeepTextCodes = true,
	
}