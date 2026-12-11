# Optimisation de la base

## Ce qui est automatique (`pickax_optimize`, démarre après oxmysql)
- **Index SQL** : au démarrage, crée les index manquants sur les colonnes les plus interrogées (véhicules, factures, journaux des builders, téléphone…). Aucune donnée modifiée ; ignoré si la table ou la colonne n'existe pas ou si un index existe déjà. Liste : `Config.Indexes`.
- **Purge des journaux** : supprime les journaux de plus de 60 à 90 jours (builders, mini-jeux, carplay…). Jamais touchés : historiques financiers (boutique, casino), sanctions, véhicules, comptes. Liste : `Config.Purge`.
- **Cache mémoire partagé** : `exports.pickax_optimize:Remember('cle', ttlSecondes, function() … end)` ; `:Get`, `:Set`, `:Invalidate`, `:InvalidatePrefix`. À utiliser pour toute donnée lue souvent et modifiée rarement ; invalide la clé quand tu la modifies.
- **`/pickaxdoctor`** (console serveur ou admin) : ressources non démarrées, état du cache, résumé des index. `/pickaxdoctor run` relance les index et la purge.
- **server.cfg** : `mysql_slow_query_warning 150` affiche en console les requêtes SQL plus lentes que 150 ms.

## Trouver ce qui ralentit (à faire en jeu)
1. Client : F8 → `resmon 1` : repère les ressources au-dessus de 0,05 ms au repos.
2. Serveur : `profiler record 500` puis `profiler view` (txAdmin → Profiler).
3. SQL : surveille les alertes « slow query » de la console.

## Vérifications faites sur le dépôt
- Syntaxe de tous les fichiers Lua (880) et JavaScript (84), validité des 90 JSON : 0 erreur.
- Fichiers référencés par les `fxmanifest` : tous présents (seuls des motifs `*` sans correspondance, sans conséquence).
- Exports `pickax_*` appelés : tous définis.
- Tests automatiques : `for f in tools/tests/*_test.lua; do lua5.4 $f; done` (29 suites).

---

## Fiabilité : migrations, audit, limiteur, vérification (pickax_optimize 1.1)

### Vérifier que la base est prête : `/pickaxcheck`
Console serveur ou staff en jeu. Contrôle : ressources démarrées, `mysql_connection_string`, tables SQL attendues, objets d'`ox_inventory` présents dans la table `items`, état des migrations. La liste se règle dans `Config.Check` (`pickax_optimize/config.lua`).

### Migrations SQL versionnées
Les fichiers de `pickax_optimize/migrations/` listés dans `Config.Migrations` sont joués **une seule fois, dans l'ordre** au démarrage ; l'historique est dans la table `pickax_migrations`.
- `001_audit` : crée la table `pickax_audit`.
- (La migration `002_items` a été retirée : elle écrivait dans `items` en même temps que `itemsync` de `pickax_core` et provoquait l'erreur « Record has changed since last read in table items ». `itemsync` suffit : il crée les objets manquants au démarrage.)
- Pour ajouter une migration : crée `migrations/003_mon_changement.sql` (une requête par `;` en fin de ligne), ajoute `'003_mon_changement'` à `Config.Migrations`, redémarre. En cas d'erreur, la migration s'arrête et n'est pas marquée comme faite : corrige puis redémarre.

### Journal d'audit des mouvements d'argent
`exports.pickax_optimize:Audit(src, 'source', montant, 'compte', 'note')` écrit une ligne dans `pickax_audit` (licence, nom, source, montant, compte, note). `/audit [n]` (staff) affiche les dernières lignes. Déjà branché sur : enchères (mise), casino (achat et rachat de jetons), boutiques du Shop Builder (achats). Purge automatique après 180 jours (`Config.Purge`).

### Limiteur anti-abus
`if not exports.pickax_optimize:RateLimit(src, 'ma_action', 1000) then return end` en tête d'un callback sensible. Les enchères et le casino ont déjà leur propre limiteur interne.

### Contrôles hors jeu
`python3 tools/check.py` : syntaxe Lua (hors code tiers) et JavaScript, JSON, fichiers cités par les manifests, feuilles de style `pickax_theme` référencées par les pages, puis les tests de `tools/tests/`. À lancer avant chaque mise en ligne.

### Objets en double dans la table `items`
La table `items` de `database.sql` n'a pas de clé primaire sur `name`. Si un démarrage a été interrompu ou si deux scripts ont écrit en même temps, des lignes peuvent être en double. `/pickaxcheck` le signale. Pour nettoyer (garde une ligne par nom) :
```sql
CREATE TABLE items_clean AS SELECT `name`, MIN(`label`) AS `label`, MIN(`weight`) AS `weight`, MIN(`rare`) AS `rare`, MIN(`can_remove`) AS `can_remove` FROM items GROUP BY `name`;
RENAME TABLE items TO items_old, items_clean TO items;
ALTER TABLE items ADD PRIMARY KEY (name);
-- vérifie que tout fonctionne, puis : DROP TABLE items_old;
```
