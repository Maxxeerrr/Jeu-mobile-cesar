# 12 — Analyse technique de la refonte

Écrit le 13 novembre 2026, d'après la lecture du code actuel (`godot/sim/`, `godot/game/`, `godot/data/`).
Rien n'est modifié. Les chiffres marqués *relevé* viennent du code ; ceux marqués *estimé* sont des calculs ; ce
qui est *non mesuré* est dit.

## 1. Le partage fondamental : graphique ou mécanique

C'est la ligne qui décide du risque. **Tout ce qui est graphique se fait dans `game/` et `assets/`**
(sans toucher `sim/`, comme en nuit 3, règle 12 de `CLAUDE.md`). Tout ce qui est mécanique touche `sim/`,
demande des tests, une validation de `REGLES.md`, et un nouveau type de session (aucune règle actuelle
de `CLAUDE.md` ne couvre « changer les règles d'emprise » : à ajouter à `ROADMAP.md` par toi).

| Chantier | Nature | Fichiers principaux |
|---|---|---|
| Étalonnage froid des sprites | **Graphique** | `batiments_de_la_carte.gd` (teinte à la pose) |
| Routes pavées, lampes le long des chemins habités | **Graphique** | `shader_du_sol.gd`, `decor_de_la_ville.gd`, `affichage.gd` |
| Carte de lumière, états d'habitation, brume qui recule | **Graphique** (lit la sim) | nouveau `carte_de_lumiere.gd`, `dessin_de_la_carte.gd` |
| Sprites non carrés, tours hautes, variantes par quartier | **Graphique** | `affichage.gd`, `batiments_de_la_carte.gd` |
| Remplacer la brume haute violette, l'horizon | **Graphique** | `dessin_de_la_carte.gd`, `horizon.gd` |
| Colosse affiché (six états) | **Graphique** pour l'image ; **Mécanique** pour son site et ses étages | voir §6 |
| Interface | **Graphique** | `theme_hud.gd`, panneaux (`11`) |
| **Empreintes multi-cases** | **Mécanique** | `sim/` et `game/` (§3) |
| Rotation des rectangles | **Mécanique** | `Case`, sauvegarde |

## 2. Ce qui est déjà prêt (à réutiliser, pas à refaire)

| Pièce | Où | Pourquoi elle sert |
|---|---|---|
| **Sol cuit** : le sol et les contours sont dessinés une fois dans une texture, rafraîchis seulement si la ville change | `dessin_de_la_carte.gd` (`_creer_une_vue_cuite`, `_recuire_si_besoin`) | Y ajouter les flaques de lumière ne coûte rien par image |
| **Masque d'un pixel par case** (chemin, eau, terre) lu par les shaders du sol et du fleuve | `masque_du_sol.gd` | Modèle exact de la future carte de lumière |
| **Atlas** : tous les bâtiments dans une texture, dessinés en quelques appels | `atlas_des_images.gd` | À garder ; à étendre (§5) |
| **Calques additifs** de lueurs et de lampes | `_lueurs`, `_lampes` | Les flaques ambre y passent déjà |
| **Étalonnage plein écran** par saison, une fois | `etalonnage.gd` | Ne pas en ajouter un deuxième (`06b`) |
| **Couverture de toute la ville en un passage** | `ReglesRayons.couverture_de_la_ville` | Fournit la lumière sans nouvelle règle |
| **Services exigés par rang** | `DonneesMaisons.SERVICES_EXIGES` | Définit les états d'habitation (`10` §4) |
| **Pose animée, ombres, fumées, âmes** | `effets_de_la_carte.gd`, `fumees.gd`, `ames_errantes.gd` | À adapter aux empreintes, pas à refaire |

L'ordre de dessin actuel, de bas en haut (*relevé*, `dessin_de_la_carte.gd`) : rochers → falaise + sol (cuits) → cascade →
eau → âmes du fleuve, passeur → contours (cuits) → **brume** → **lueurs** (additif) → traces → âmes errantes → **bâtiments** →
**lampes** (additif) → fumées → malédiction → effets → brume haute → lucioles → météo → chauves-souris → âmes arrivantes → marques.
Il n'y a pas de `z_index` : l'ordre est celui des nœuds.

## 3. La grille et les empreintes : ce qu'il faut changer

### 3.1 Le modèle recommandé : une ancre et des cases réservées

Aujourd'hui, une `Case` porte `batiment` (`sim/case.gd`) et tout le jeu lit ce champ (~80 lectures dans `sim/`
et `game/`, *relevé*). Deux façons d'ajouter des empreintes :

| Modèle | Principe | Défaut |
|---|---|---|
| A. Toutes les cases de l'empreinte portent le même `batiment` | Simple à poser | **Tout compte N fois** : travailleurs, entretien, incendies, nombre de bâtiments |
| **B. Une seule case (l'ancre) porte `batiment` ; les autres sont « réservées »** | Chaque règle existante continue de compter **une fois** | Il faut apprendre à « libre ? » et à « démolir » à voir les cases réservées |

**Recommandation : B.** Ajouter à `Case` : `ancre` (la case porteuse, pour une case réservée), et plus tard `orientation`.
Ajouter à `DonneesBatiments` une table `EMPREINTES` (par défaut 1 × 1, donc **tous les bâtiments actuels sont inchangés**).
Les cases réservées sont **déduites** : la sauvegarde n'écrit que l'ancre, et reconstruit le reste au chargement.

### 3.2 Liste des fichiers touchés (relevé)

| Zone | Fichier | Changement |
|---|---|---|
| sim | `case.gd`, `donnees_batiments.gd`, `regles_carte.gd` | Champs, table d'empreintes, aides `cases_de_l_empreinte`, `ancre_de` |
| sim | `regles_ville.gd` | `_peut_poser` (toutes les cases), `_construire`, `demolir`, `raser`, `_photographier`, `_defaire` (Retour) |
| sim | `regles_rayons.gd` | Les deux calculs de couverture : fenêtre élargie de `largeur − 1` et `hauteur − 1` (zone **depuis le bord**, D3) |
| sim | `regles_imprevus.gd` | Feu, ruine, malédiction : par ancre ; l'incendie noircit N cases |
| sim | `regles_main_d_oeuvre.gd`, `regles_depenses.gd`, `regles_maisons.gd` | Vérifier : elles ne comptent que les ancres (modèle B) |
| sim | `sauvegarde.gd` | Version 3 ; ne stocker que les ancres et l'orientation |
| game | `scene_jeu.gd` | Clic et survol : toute case d'une empreinte renvoie à son ancre ; aperçu N × M |
| game | `dessin_de_la_carte.gd` | `_calculer_les_classes` (une lueur par bâtiment, dalle de la taille de l'empreinte), fantôme, zone de service |
| game | `batiments_de_la_carte.gd`, `affichage.gd` | Rectangle debout selon l'empreinte et le ratio de l'image ; **tri** (§4) |
| game | `effets_de_la_carte.gd`, `fumees.gd`, `ames_errantes.gd` | Feu et fumée à la bonne place ; âmes à la porte |
| game | `decor_de_la_ville.gd`, `mini_carte.gd`, `fiche_d_information.gd`, `barre_de_construction.gd` | Ne pas poser de décor sous une case réservée ; couleurs ; pictogrammes |
| outils | `plan_du_joueur.gd`, `simuler_partie_prudente.gd`, `mesures_*.gd` | Recaler les coordonnées du plan ; **remesurer l'équilibre** |
| tests | ~60 fichiers appellent `construire(…)` | Sans effet pour les 1 × 1 ; nouveaux tests d'empreinte, de démolition, de Retour, de sauvegarde |

**Piège central** : tout code qui décide « cette case est libre » en testant `batiment == AUCUN_BATIMENT` doit aussi
regarder la réservation. À faire passer par **une seule aide** (`Case.est_libre()`), pour ne pas oublier un endroit.

### 3.3 Ce qui ne change pas

Le **losange 2:1** et la conversion case ↔ écran (`centre_sol`, `case_sous`) ; la taille de la carte (48 × 48) ;
l'évolution des habitations (toujours 1 × 1) ; la pose en série des routes et des parcelles ; le fait qu'un service
n'exige **pas** de route (`ROUTE_EXIGEE` ne concerne que les habitations, *relevé*).

## 4. Rendu et ordre de dessin

Aujourd'hui l'ordre est « diagonale par diagonale » (`Affichage.ordre_de_dessin`) : correct tant que tout fait 1 case.

**Le cas qui casse** (corrigé après l'étape 0 : mon premier exemple, un 2 × 2 et une maison en (2,−1), était faux, les deux sont côte à côte) :
un **3 × 3** en (10,4) et une maison devant lui en (13,4) ou (10,7). La maison est devant, mais la diagonale de son coin avant est plus basse :
elle est dessinée **avant** le monument, donc cachée à tort. **Un 2 × 2 n'a pas ce défaut** ; les 3 × 3 et les rectangles l'ont. Mesuré :
2 paires sur 21 mal rangées avec la diagonale, 0 avec le tri local ; dans ce test les sprites ne se recouvraient pas, l'image est identique au pixel près.
Il faut un **tri local**
(un bâtiment passe devant un autre si l'un est entièrement « en avant » sur x ou sur y). Il se calcule dans
`BatimentsDeLaCarte.preparer`, qui ne tourne **que quand la ville change** : coût négligeable pour environ 2 000 éléments.
À couvrir par un test dès le premier multi-cases.

Règles de rectangle (proposées) :

| Famille | Largeur d'image | Hauteur d'image | Pied |
|---|---|---|---|
| 1 × 1 standard | 256 | 256 | Bas du losange |
| 1 × 1 haut (tour) | 256 | 384 à 448 | Idem |
| 2 × 2 | 512 | 512 à 640 | Coin bas de l'empreinte |
| 3 × 3 | 768 | 768 à 1 024 | Idem |
| Colosse | 768 | environ 1 280 | Idem |

Règle de densité : **256 px d'image par largeur de case**, pas moins. *Relevé* : au zoom maximal sur un écran de 1080 p,
une case fait environ 162 px et un sprite 1 × 1 environ 212 px de large pour 256 px d'image, donc déjà près de
la limite. La largeur du bâtiment dans l'image reste 65 % (`LARGEUR_BATIMENT_DANS_L_IMAGE`) et dans la case 85 %
(`FACTEUR_DE_LARGEUR_DU_BATIMENT`, choix de Max du 2026-11-11) ; les empreintes plus grandes peuvent monter à 90 %.

Ce qui change dans le code d'image : le rectangle d'un sprite est aujourd'hui **un carré** de `COTE_DU_SPRITE`.
Il devient un rectangle déduit du **ratio de l'image**. `haut_visible_du_sprite` (qui place flammes et fumées) le gère
déjà par fraction de hauteur ; `test_echelle_des_sprites.gd` est à adapter.

## 5. Résolution, mémoire, performances

| Sujet | Constat | Conséquence |
|---|---|---|
| Atlas | Une seule page de **2 048 px de large**, hauteur libre (`LARGEUR_MAXIMALE`) | Avec ~14 millions de pixels de sprites (*estimé* : 20 habitations 256 × 256-384, 30 services, 10 grands à 512, 4 à 768, Colosse, décor), la page ferait **~6 900 px de haut** : au-dessus de 4 096, risque sur un très vieux PC. **Deux pages** (petits / grands) règlent le problème |
| Mipmaps | L'atlas est créé **sans mipmaps** (`Image.create(…, false, …)`), le filtre `LINEAR_WITH_MIPMAPS` du calque n'a donc rien à utiliser | À vue large, un sprite 1 × 1 de 256 px est affiché à **~51 px** (case ≈ 39 px sur 1080 p, *estimé*) : réduction ×5 sans filtrage. Un 3 × 3 de 768 px passe à ~117 px : ×6,5. **Non mesuré** : à juger à l'œil. Remède : copies pré-réduites par niveau de zoom (images « lointaines » à 128 / 256 px) |
| Mémoire | 14 Mpx × 4 octets = ~56 Mo, ~75 Mo avec mipmaps (*estimé*) | Sans problème sur PC |
| Temps d'image | **3 ms** par image, carte 48 × 48 pleine (*relevé*, audit) ; **1,9 ms** pour le prototype, mais 976 appels de dessin et 1 625 nœuds | Ne **jamais** ajouter un nœud par bâtiment, lampe ou flaque : tout passe par l'atlas, le sol cuit ou une texture d'un pixel par case |
| PC modeste | **Aucune mesure** | À faire avant la fin de l'étape 2 (`13`, porte G2) |
| Animation | `dessiner` rejoue toutes les fiches à chaque image pendant un feu ou un rebond | Sans souci avec de gros sprites (le coût est le recouvrement, pas le nombre) |

## 6. Lumière, brume, Colosse : comment les faire sans refonte technique

| Besoin | Technique retenue | Pourquoi pas autre chose |
|---|---|---|
| Zones éclairées | **Carte de lumière** : une image 48 × 48 (`carte_de_lumiere.gd`, sur le modèle de `MasqueDuSol`), floutée par le filtrage bilinéaire de la texture | Les vraies lumières 2D du moteur (`Light2D`) sont lourdes en rendu Compatibilité et inutiles ici |
| Flaques ambre | Dessinées dans le **sol cuit** à partir de cette carte | Sinon +850 nœuds (prototype) |
| Brume qui recule | La brume basse devient un **shader** qui lit la carte de lumière et dessine des hachures dont la densité suit l'opacité (modèle : le shader de 25 lignes du prototype) | Un shader de plus par pixel, mais lisant 2 petites textures : peu coûteux, à mesurer sur carte intégrée |
| Routes pavées | Changer couleurs et grain du chemin dans `shader_du_sol.gd` | Pas de tuiles d'image : le sol reste dessiné par le code |
| Colosse par étages | **Découper la région de l'atlas** de la statue du bas vers le haut (E1 = 20 % du bas…, E5 = couronne en plus) et poser un bord de blocs dessiné par le code ; l'échafaudage est un **second calque** réutilisé | Pas de shader ni de six images : l'échelle ne dérive jamais, et le Colosse reste **dans** l'atlas, donc bien trié avec ses voisins |
| Étage « payé d'avance, pas scellé » | Échafaudage affiché par-dessus l'état | Image fournie par le calque, pas par la statue |

Ce qui reste **hors de portée graphique** pour le Colosse : son site fixe (des cases réservées dès la création de la carte),
ses étages payés et scellés (règles des décrets). On prépare les images ; on ne branche rien avant les règles.

## 7. Compatibilité avec les ressources actuelles

| Ressource | Verdict |
|---|---|
| 45 sprites 256 × 256 (`godot/assets/sprites/`) | **Tous valables** en 1 × 1 après étalonnage froid ; remplacés au fil de l'eau |
| Variantes (`Affichage.VARIANTES`) | Données seulement : passer à 3 à 8 par rang, choix **par quartier** plutôt que par hachage de case |
| Outil `preparer_sprites.py` | À étendre (largeur selon l'empreinte, ratio libre) |
| Sol, falaise, eau, cascade, passeur, âmes, météo | Conservés ; seules les couleurs, la brume et l'éclairage changent |
| Prototype (`experimentation_visuelle/prototype/`) | **Reste isolé** : sert d'essai, jamais copié tel quel (son sol est plus pauvre, sa ville écrite à la main) |

## 8. Les risques, du plus grave au moins grave

| # | Risque | Parade |
|---|---|---|
| T1 | **L'équilibre change** quand les services prennent 4 ou 9 cases (la ville coûte plus cher en place) | Remesurer avec le joueur automatique **avant** d'élargir au-delà du pilote (`13`, étapes 4 et 5) |
| T2 | Oublier un `batiment == AUCUN_BATIMENT` : case réservée vue comme libre | Une seule aide `est_libre()` ; test qui parcourt la carte après chaque pose |
| T3 | Mauvais tri d'affichage avec des tailles mixtes | Tri local + test du cas d'école (§4) |
| T4 | Atlas trop haut et réduction sans mipmaps | Deux pages ; niveaux de détail ; essai sur le prototype |
| T5 | Un bâtiment haut masque la case à cliquer | Translucidité au survol (`11` L8) |
| T6 | Vieille sauvegarde | Version 3 ; les sauvegardes de test sont jetables avant la sortie (déjà le cas dans le projet) |
| T7 | Le joueur automatique n'est plus représentatif (plan en coordonnées fixes) | Le recaler à chaque étape d'empreinte |
| T8 | Lumière trop coûteuse sur carte intégrée | Mesurer, sinon retirer les hachures de la brume avant toute autre chose |

## 9. Ce que je ne propose pas

Passer en 3D ; changer de moteur de rendu ; des `Light2D` ou des cartes de normales ; changer l'angle ou le rapport 2:1 ;
remplacer le sol par des tuiles d'image ; entraîner un modèle ; refaire `sim/` pour autre chose que l'emprise.
