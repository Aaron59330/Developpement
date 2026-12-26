# Menus RageUI (version « Full ESX »)

Cette version remet les menus à liste en **RageUI**, comme la base d'origine. Tout se règle par fichier de configuration :

| Réglage | Fichier | Défaut | Effet |
|---|---|---|---|
| `ConfigContextList.Enabled` | `pickax_core/players/contextlist/config.lua` | `true` | Menus à liste des ressources pickax_* (life, justice, crime, bourse, médical, mécano…) en RageUI. `false` = menus NUI. |
| `ConfigContextList.NativeKeyboard` | idem | `true` | Saisies de texte avec le clavier natif de GTA. `false` = fenêtre de saisie NUI. |
| `Config.DisableCreatorUI` | `pickax_core/config.lua` | `true` | Menu d'apparence RageUI (skinchanger). `false` = écran NUI de pickax_creator. |
| `Config.UseCreator` | `esx_identity/config.lua` | `false` | Formulaire d'identité et carte d'apparition d'origine. `true` = écrans NUI de pickax_creator. |
| `ConfigMenuEmote.UseNUI` | `pickax_core/players/menuemote/config.lua` | `false` | Menu d'emotes RageUI. `true` = « Gestionnaire d'animations » NUI. |
| `ConfigContextMenu.Menu.UseNUI` | `pickax_core/players/contextMenu/config.lua` | `false` | Menu contextuel natif. |

Les formulaires (`lib.inputDialog`), confirmations, barres de progression et mini-jeux restent en NUI : RageUI ne sait pas les afficher.
La boutique à coins, la banque, les garages et les builders restent aussi en NUI.
