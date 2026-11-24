# Audit du jeu avec les outils installés (24 novembre 2026)

Branche `audit-outils` (partie de `outils-godot-ai`). Audit **en lecture seule** : aucun fichier du jeu n'a été
modifié. Les essais qui touchaient un fichier (mutations, outil de mesure réparé le temps d'une mesure) ont été faits
puis annulés par `git restore` ; `git status` vérifié propre après chaque série.

Machine des mesures : Radeon RX 7800 XT, rendu « Compatibilité » (OpenGL 3.3), Godot 4.7.1.

## Résumé en 10 lignes

1. **Le code est très propre** : 59 fichiers de `game/` (15 572 lignes), **0 fonction ni variable sans type**,
   signaux bien utilisés, aucune règle de jeu calculée dans l'affichage (une seule redite, voir A1).
2. **Les tests sont solides** : 854 sur 854 ; **11 mutations sur 13 sont attrapées**. Deux garde-fous ne sont pas testés.
3. **Le point faible est la fluidité en fin de partie** : sur une carte presque pleine (1 912 cases bâties), chaque
   action fige le jeu **≈ 75 ms**, et le mois étalé donne encore **3 images de 52 à 61 ms**.
4. **Cause principale** : la couverture des services (qui sert qui) est recalculée sur toute la carte
   **jusqu'à 7 fois** par mois ou par action, sans mémoire. C'est dans `sim/` : à décider par Max.
5. **Les outils de mesure de performance sont cassés** depuis le commit « Fluidité » (`_sol` n'existe plus).
6. **Export Windows : l'addon Godot AI partirait dans `jeu.exe`** (filtre d'exclusion pas à jour) et les
   métadonnées de l'exe disent encore « Jeu romain ».
7. **Interface** : « Mécontentement » est coupé en « Mécontenteme » à 1280 × 720.
8. Génération des cartes : **3 000 cartes, toutes conformes** ; sauvegarde : **identique après relance**.
9. Audio : bus, limiteur, compression QOA et boucles en place : rien d'important.
10. **Godot AI** se charge sans erreur, mais n'a pas pu être essayé en vrai (il faut ouvrir l'éditeur, voir bloc 12).

## Gravité

- **Important** : à corriger avant le test des amis ou un export.
- **Moyen** : gêne réelle mais limitée, ou dette qui grossira.
- **Mineur** : propreté, confort, idée.

## Constats

| # | Gravité | Bloc (outil) | Constat | Où |
|---|---|---|---|---|
| P1 | Important | Performance | Carte presque pleine : `rafraichir()` coûte **52 ms même sans changement** ; pose, montée de niveau, déblaiement ≈ 55 ms de script + 22 ms d'image. Le mois étalé : 52, 52, 61 ms sur 3 images. La mesure de la ROADMAP (32 ms) portait sur 338 bâtiments. | `game/dessin_de_la_carte.gd`, `game/scene_jeu.gd` |
| P2 | Important | Performance | La couverture des services est recalculée en entier (toute la carte, chaque bâtiment, son rayon) par **7 appels séparés** : lumière, décrets, maisons, mécontentement, 3 imprévus. Rien n'est gardé d'un appel à l'autre. | `sim/regles_rayons.gd:couverture_de_la_ville`, appelée par `sim/regles_decrets.gd:79`, `regles_imprevus.gd:129, 296, 328`, `regles_maisons.gd:133`, `regles_mecontentement.gd:63`, `game/carte_de_lumiere.gd:76` |
| P3 | Moyen | Performance | Détail d'un mois sur carte pleine : simulation 30,6 ms, chiffres de l'interface 28,2 ms (`_ecrire_les_finances`), préparation des bâtiments 17,7 ms, sauvegarde 15,7 ms (dont 12,4 ms pour fabriquer le texte JSON). | `game/scene_jeu.gd:1511`, `sim/sauvegarde.gd` |
| P4 | Moyen | Performance | 95e centile d'image en jeu sur carte pleine : **58 ms**, pire 97 ms (médiane 2,7 ms) : les à-coups viennent des mois et des actions, pas du dessin courant. | mesure `outils/mesure_perf.gd` |
| O1 | Important | Tests (headless) | **`outils/mesure_perf.gd` plante** (« Invalid access to property 'draw' on Nil », ligne 121) : il attend un calque `_sol` qui n'existe plus depuis le sol en carreaux (commit e84248f). Les 4 outils qui en héritent (`mesure_a_coups`, `mesure_detail`, `mesure_detail_des_coups`, `mesure_sim`) sont cassés aussi. Réparation d'une ligne : ignorer un calque absent. | `godot/outils/mesure_perf.gd:119-121` |
| E1 | Important | Steam | Le préréglage d'export Windows exclut `tests/*, outils/*, addons/gut/*` mais **pas `addons/godot_ai/*`** : les 161 scripts de l'addon (et son outil de mise à jour) partiraient dans `jeu.exe`. Même chose pour Android. | `godot/export_presets.cfg:11, 51` |
| E2 | Moyen | Steam | Métadonnées de l'exe : « Jeu romain » et « City-builder romain » (règle 8). Elles ne sont pas écrites tant que `application/modify_resources=false`, mais alors l'exe garde **l'icône de Godot** dans l'Explorateur. Pas de numéro de version (`config/version`, `file_version`). Le nom du projet est « Royaume des morts », celui du jeu « Asphodèle ». | `godot/export_presets.cfg:70-72`, `godot/project.godot` |
| E3 | Moyen | Steam | Pour Steam plus tard : **déclarer le contenu fait par IA** dans le Content Survey (images Scenario, musique Lyria, bruitages Mirelo : « pré-généré ») ; aucune manette prise en charge (Steam Deck : « non pris en charge » probable) ; GodotSteam a quitté GitHub pour Codeberg. | — |
| U1 | Moyen | Interface | À 1280 × 720, le libellé de la jauge est coupé : **« Mécontenteme »**. Bon à 1366 × 768 et 2560 × 1440. | `game/barre_du_haut.gd` (jauge de mécontentement) ; capture prise avec `outils/capture_hud.gd` |
| T1 | Moyen | Tests (mutation) | Garde-fou **non testé** : la pénalité d'un décret raté est calculée sur `maxi(trésor, 0)`. Si on retire ce `maxi`, aucun des 854 tests ne le voit ; avec un trésor négatif (dette), la pénalité deviendrait négative (un gain). | `sim/regles_decrets.gd:133` |
| T2 | Mineur | Tests (mutation) | Non testé : le diagnostic « mois avant la montée » ne descend jamais sous 1 (`maxi(1, …)`). Le passer à 0 ne fait échouer aucun test. | `sim/regles_maisons.gd:260` |
| A1 | Mineur | Code (signaux, patrons) | Le seuil « 2 services » existe deux fois : constante de l'affichage (`SERVICES_POUR_TIEDE = 2`, plus `ALLUMEE = 4`) et données du décret « Ville vivante » (`"services": 2`). Le comptage des services par maison est aussi écrit deux fois (affichage et `sim`). Si l'un change, l'autre ne suit pas. | `game/carte_de_lumiere.gd:25-26, 96-99` ; `data/donnees_decrets.gd:40` ; `sim/regles_decrets.gd:79-89` |
| A2 | Mineur | Tests (architecture) | `test_architecture.gd` vérifie que `sim/` et `data/` ne touchent pas à l'affichage, mais rien ne vérifie l'inverse (règle dans `game/`). A1 est passé sans alerte. | `godot/tests/test_architecture.gd` |
| S1 | Mineur | Shaders | Paramètre déclaré, rempli, mais jamais lu dans le shader du fleuve : `couleur_profonde`. | `game/shader_du_sol.gd:148, 219` |
| S2 | Mineur | Shaders | L'étalonnage lit l'écran 9 fois par pixel, sur tout l'écran, à chaque image (déjà allégé, ≈ 2,5 ms avant). Rien de grave mesuré à 1080p ; à surveiller sur un écran 4K ou une carte graphique faible. | `game/etalonnage.gd:26-37` |
| F1 | Mineur | Effets (tweens) | L'apparition d'une carte d'annonce lance un tween non gardé, la disparition un autre (gardé) : si une carte se ferme pendant son apparition, les deux animent la même transparence en même temps. À vérifier à l'œil. | `game/proclamation.gd:107, 221` |
| F2 | Mineur | Effets (particules) | Quand la lumière de la ville change, le nombre de lucioles est réglé à nouveau ; Godot **redémarre** alors tout l'émetteur (les lucioles en vol disparaissent d'un coup). À vérifier à l'œil après une pose. | `game/dessin_de_la_carte.gd:647, 720-721` |
| G1 | Mineur | Génération (procedural-gen) | Si une carte ne tient pas ses garanties après 50 essais, le dernier dessin est rendu **sans prévenir**. Probabilité mesurée infime (3 000 cartes : pire cas 24 essais), mais aucun test ne couvre ce cas. | `sim/regles_generation.gd:18-24` |
| V1 | Mineur | Vocabulaire | `outils/verifier_sauvegarde.gd` écrit encore « deniers » (sortie de l'outil, pas vue par le joueur). Les identifiants internes `villa`, `forum`… restent romains, ce que la règle 11 autorise. | `godot/outils/verifier_sauvegarde.gd:41` |
| C1 | Mineur | Caméra | Pas de défilement de la carte quand la souris touche le bord de l'écran (habitude des city-builders). Idée, pas un défaut : à décider. | `game/commandes_de_camera.gd` |
| D1 | Mineur | Dépôt | Le dossier `.git` pèse 415 Mo, `experimentation_visuelle/` 1,2 Go, `assets_ia/` 326 Mo. `jeu.exe` fait 139 Mo, dont 70 Mo de sons. | racine |

## Ce qui va bien (vérifié)

- **Typage** : 580 fonctions et 2 205 variables dans `game/`, toutes typées.
- **Règle n°1** : `sim/` et `data/` = 39 `RefCounted`, aucun nœud ; `game/` lit la simulation par ses fonctions
  (`ReglesMaisons.population`, `ReglesColosse.peut_batir_l_etage`…) et ne modifie jamais l'état directement.
- **Hasard** : tout tirage de `sim/` passe par un hasard injectable (`sim/hasard.gd`), la génération par une graine.
- **Tests de mutation** : 11 sur 13 attrapés (bonus du Colosse, décrets, score, descente des maisons, mécontentement,
  tribut). Le rayon de nuisance est attrapé par la suite complète.
- **Sauvegarde** : `outils/verifier_sauvegarde.gd` → « ville identique après relance » (dans un dossier temporaire).
- **Cartes** : 3 000 numéros générés en 59 s, tous conformes ; 27 % au premier essai, pire cas 24 essais sur 50.
- **Particules** : les effets ponctuels se libèrent seuls à la fin ; les feux éteints aussi.
- **Clavier** : les fenêtres donnent le focus à leur premier bouton ; Échap recule d'une fenêtre à la fois.
- **Audio** : bus Musique / Ambiance / Effets, limiteur posé une seule fois, sons compressés en QOA,
  boucles réglées par le code.
- **Caméra** : bornée, zoom limité, testée (`tests/test_commandes_de_camera.gd`).
- **Textes** : 10 points minimum × échelle 2,25 = 15 px à l'écran en 1280 × 720.

## Bloc par bloc : ce qui a été fait, et ce qui ne l'a pas été

| Bloc | Fait | Pas fait / limites |
|---|---|---|
| 0 Inventaire | Comptes par dossier, branche, état propre | — |
| 1 Structure | `.gitignore`, poids, autoloads (aucun), une seule scène | — |
| 2 Code `game/` | Typage, signaux, connexions en double, règles dans l'affichage, accès à l'état | Lecture par recherches et sondages, pas ligne à ligne des 15 572 lignes |
| 3 Tests | Correspondance `sim/` ↔ tests, 13 mutations, suite complète sur les survivantes | Mutations choisies à la main, pas exhaustives |
| 4 Performance | `mesure_perf`, `mesure_a_coups`, `mesure_detail_des_coups` (carte pleine, 1080p) | Mesures sur une carte graphique puissante ; pas de profil sur un PC modeste |
| 5 Shaders | 7 shaders repérés, sol, fleuve, étalonnage lus | Pas de mesure GPU isolée par shader |
| 6 Effets | Particules, tweens, libération | F1 et F2 non vus à l'écran |
| 7 Interface | Captures HUD à 1280 × 720, 1366 × 768, 2560 × 1440 (la fenêtre 1440 a été réduite à la taille de l'écran : 2560 × 1061) ; tailles de texte ; focus | Pas de passe complète écran par écran (menus, aide, fin) |
| 8 Caméra | Code et tests | — |
| 9 Audio | Bus, limiteur, compression, boucles, poids | Pas d'écoute (niveaux relatifs non mesurés) |
| 10 IA / cartes | 3 000 cartes ; Passeur relu en surface | Joueur automatique non relancé (TODO 35 le dit déjà en retard) |
| 11 Steam | Skill `steam-publish` chargé ; préréglages d'export lus | — |
| 12 Godot AI | L'éditeur s'ouvre avec l'addon, sans erreur ; l'addon dit « disabled in headless mode » | **Non essayé en vrai** : il faut ouvrir Godot avec une fenêtre, cliquer « Configure » pour Claude Code, puis relancer Claude Code |
| 13 Revue | Constats relus un par un, gravité, lignes TODO | — |

**Sur les outils** : seul le skill `steam-publish` a été chargé en entier. Les autres (performance, shaders,
interface, audio, signaux, génération…) ont servi de grille de lecture pour leur domaine, sans charger leur texte.
