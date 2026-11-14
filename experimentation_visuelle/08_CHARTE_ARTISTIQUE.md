# 08 — Charte artistique d'Asphodèle

Écrit le 13 novembre 2026. Direction A « Estampe royale » : **décidée, on ne la rouvre pas**.
Ce document dit à quoi ressemble le jeu et pourquoi. Les détails sont dans `09` (bâtiments),
`10` (couleurs et lumière), `11` (interface), `12` (technique), `13` (ordre de travail).
Rien n'est modifié dans le jeu.

## 1. Le jeu en dix lignes

Asphodèle est une **gravure de nuit**. Une ville de pierre grise et verte, posée dans un fleuve et
une brume froide. On y voit surtout du sombre. Les endroits où **des âmes vivent et sont bien servies**
brillent d'une lumière chaude, petite et rare : fenêtres, lanternes, files de pèlerins. Au milieu,
un seul objet **doré** : le Colosse sans tête du Roi, plus haut que tout. Tout le reste est
au service de cette image : une grande masse sombre, quelques points chauds, un point d'or.

Test en 5 secondes sur une capture en vue large : on doit pouvoir dire **où est le Roi**, **où la ville
vit**, **où elle est mal servie**. Si une de ces trois réponses manque, l'image est ratée.

## 2. Les cinq règles d'or

| # | Règle | En pratique |
|---|---|---|
| R1 | **Sombre d'abord, chaud ensuite** | Le fond est froid et sombre. L'ambre est une récompense, jamais un fond. Budget chiffré en §3 |
| R2 | **Une couleur = un sens** | Ambre = vie servie. Turquoise = oubli, âmes, services. Or = le Roi, rien d'autre. Rouge-braise = feu. Violet = malédiction. Voir `10` |
| R3 | **La taille dit l'importance** | Plus un bâtiment compte (coût, rayon, rang), plus il est large **et** haut. Une ville se lit à ses silhouettes |
| R4 | **Une seule matière : la gravure** | Contour noir, aplats, hachures, grain d'imprimerie, partout : bâtiments, sol, brume, interface. Rien de peint, rien de lisse |
| R5 | **Le Roi est or, et seul** | Aucun autre objet ne porte de grand aplat doré. Le Colosse est la seule chose qu'on voit de loin sans zoomer |

## 3. L'ambiance, mesurée

J'ai mesuré cinq images avec le même script (`outils/mesurer_ambiance.py`, miniatures de 400 px) :

| Image | Luminosité moyenne (sur 255) | Part de pixels très sombres | Part de pierre beige | Lue comme |
|---|---|---|---|---|
| `scenario/A_ville_estampe_royale.png` (la cible d'humeur) | **60** | **44 %** | 5 % | Nuit froide, points chauds |
| Prototype, vue moyenne | 91 | 10 % | 26 % | Plus clair de moitié, tout est beige |
| Jeu actuel, ville pleine, vue moyenne | 83 | 15 % | 17 % | Idem |
| Prototype, quartier mal desservi | 81 | 13 % | 19 % | Idem |
| Concept d'interface (Scenario) | 69 | 49 % | 24 % | Bon contraste, panneaux clairs |

**Constat** : le prototype corrige la *structure* (centre, quartiers, bord) mais pas l'*humeur*. Il est
50 % plus lumineux que la cible et presque toute la ville est éclairée : il n'y a donc plus de contraste
entre ville servie et ville oubliée. Le brief demande l'inverse. **Le prototype est une base de structure,
l'image A est la base d'ambiance.**

**Budget cible, vue moyenne** (à re-mesurer sur chaque capture de validation) :

| Mesure | Fourchette |
|---|---|
| Luminosité moyenne | 55 à 70 |
| Pixels très sombres | 38 % à 50 % |
| Pierre beige / chaude | 8 % au plus |
| Pixels très clairs (V > 0,6) | 8 % au plus |
| Surface « ville éclairée en ambre » | un quart au plus de la ville visible, jamais toute la ville |

Pourquoi les nouveaux bâtiments sont trop chauds : leur pierre est autour de `#847560` (kaki clair).
Celle de l'image A est `#545d4e` à `#889275` (gris-vert), et celle des sprites actuels `#4e514b` à `#5f7166`.
Les 9 bâtiments de la nuit sont donc **un tiers trop clairs et trop chauds**. Remède sans crédit :
un étalonnage à l'affichage (voir `10`, §2 ; **l'étape 0 a montré qu'il doit être plus fort que prévu**, voir `14`). Remède pour les futures images : le texte de génération (`13`, §5).

## 4. Prototype : ce qu'on garde, ce qu'on corrige

| On garde (structure) | On corrige (humeur) |
|---|---|
| Un centre (le Colosse) et des quartiers distincts | Pierre beige et crème → pierre gris-vert, crème réservée aux liserés |
| Brume qui entoure la ville, ruines hors carte | Brume en **vagues d'eau** → brume en volutes gravées qui monte du sol |
| Routes en lignes de lumière avec lampes | Tout est allumé → seules les habitations **servies** s'allument |
| Âmes en files à lanterne | Fenêtres ambre sur chaque bâtiment → fenêtres éteintes par défaut |
| Variété de palais par quartier | Colosse : échelles inégales entre étapes → un seul dessin, révélé par étages (`12`, §6) |
| Lumière par zone (idée du quartier mal desservi) | Trop de turquoise en vue large (36 %) : il fatigue et noie l'ambre |

## 5. Le style de gravure : cahier des charges

À respecter pour toute image, tout shader, toute interface.

| Élément | Règle |
|---|---|
| Contour | Noir `#111111`, épais, **toujours**, y compris petit |
| Remplissage | Aplats de 3 à 4 valeurs par matière, hachures croisées pour l'ombre, aucun dégradé lisse |
| Grain | Texture d'imprimerie visible en gros plan, invisible en vue large |
| Lumière dans l'image | Venant du haut-gauche, douce. Pas d'ombre portée dans l'image (le jeu la dessine) |
| Source de lumière dans l'image | Seulement des **ouvertures** (fenêtres, portes, lanternes). Jamais de halo peint |
| Vue | Isométrique 2:1, façade principale à droite-avant |
| Fond | Transparent. Pied du bâtiment sur le bord bas de l'image |

## 6. Pas de médiéval fantastique générique

Le piège : une IA donne par défaut des châteaux crénelés, des tours de magicien, des torches en bois,
des gargouilles, des runes qui brillent. **Asphodèle est une administration funéraire** : son architecture
vient des registres, des casiers et des guichets.

| Toujours (signature) | Jamais |
|---|---|
| **La niche numérotée** : columbarium, façades en casiers, bougie dans chaque niche | Créneaux, pont-levis, donjons, drapeaux à blason |
| **Le dôme de cuivre vert-de-gris** et le toit voûté | Tours de mage pointues, étoiles, cristaux magiques |
| **L'os comme poutre** (côtes de toit, arches, croix de faîtage) | Crânes en décor de mur (réservés aux cachets et icônes) |
| Mausolées à degrés, obélisques, escaliers, passerelles, quais | Colonnes grecques, frontons, frises (déjà écarté par `STYLE.md`) |
| Le **cachet de cire**, le numéro, la plaque, la grille de registre | Torches en bois, chandeliers de taverne, tonneaux |
| Folies du Roi : escalier qui ne mène nulle part, porte trop haute | Dragons, armures, épées, runes lumineuses |
| Lanternes de fer, bougies, flamme froide turquoise aux portes | Brasiers de feu de camp, lave |
| Cyprès, asphodèles blanches, pierre moussue | Arbres à feuilles, fleurs colorées |
| Le Roi : col vide, couronne qui flotte, mains gantées | Un visage, quel qu'il soit |
| Un os de faîte (déjà sur tombes et caveaux), une lanterne de fer | **Une croix latine** : les images 2 × 2 et 3 × 3 de l'étape 0 en portent une et se lisent « église » (ajouté après l'étape 0) |

Une règle de contrôle : **si on cache le contour noir et la palette, le bâtiment doit encore se lire
« mausolée administratif », pas « donjon »**.

## 7. La hiérarchie visuelle en cinq niveaux

Plus le niveau est haut, plus il a de contraste, de taille et de couleur rare. Un niveau ne
doit jamais voler la vedette à celui du dessus.

| Niveau | Objet | Taille | Contraste | Couleur propre | Lisible depuis |
|---|---|---|---|---|---|
| N1 | **Colosse** | 3 × 3 de socle, environ 4 largeurs de case de haut (1,4 × son socle, mesuré à l'étape 0) | Maximum | Or (seul usage) + halo stable | La vue la plus large, mini-carte |
| N2 | **Monuments** (grand sanctuaire, arène, tribunal, bains) | 2 × 3 à 3 × 3, 2 à 3 cases de haut | Fort | Toit vert-de-gris + porte turquoise | Vue large |
| N3 | **Services** (marché, fontaine, sanctuaire, théâtre, jardin…) | 1 × 1 à 2 × 2 | Moyen | Un toit par catégorie | Vue moyenne |
| N4 | **Habitations** | 1 × 1, hauteur selon le rang | Faible, uniforme | Pierre grise ; fenêtres ambre **si servies** | Vue moyenne, en masse |
| N5 | **Sol, routes, eau, décor** | Plat | Le plus bas | Pavés sombres, lampes ambre alignées | Vue proche |

Trois distances de jeu, trois lectures :

| Vue | On doit lire |
|---|---|
| Large (dézoomée) | Le Colosse, les monuments, la nappe de lumière de la ville, la brume qui recule, le fleuve |
| Moyenne | Les quartiers (silhouette dominante), les services (toit coloré), les routes lumineuses, les quartiers froids |
| Proche | Chaque bâtiment, ses fenêtres, ses variantes, les âmes, les décors, les dangers |

## 8. Les 16 images de la nuit : réutilisation

Rien n'est à regénérer pour décider. Verdict image par image (détail technique en `13`, §4).

| Image | Verdict | Usage |
|---|---|---|
| `A_ville_estampe_royale` | **Référence d'ambiance n°1** (non intégrable) | Humeur, matière, éclairage, dallage, murs de soutènement |
| `B_ville_necropole_peinte`, `C_ville_cite_d_albatre` | Écartées | Plus rien à en tirer |
| `colosse_six_etapes` | Garder **la statue finale seule** | Base du Colosse (révélation par étages, `12` §6) |
| `bat_palais_columbarium` | **Garder, signature du jeu** | Palais haut (sprite portrait), 1 × 1 |
| `bat_palais_fleches`, `bat_palais_reliquaire`, `bat_palais_degres` | Garder, à refroidir | Trois des 6 à 8 palais |
| `bat_mausolee`, `bat_caveau`, `bat_tombe_maison` | Garder, à refroidir | Variante 1 des rangs 4, 3, 2 |
| `bat_bains` | Garder | Service de santé ; base pour un 2 × 2 si regénéré en plus grand |
| `bat_jardin` | **Réaffecter** : trop large pour 1 × 1, juste pour 2 × 2 | Jardin d'asphodèles 2 × 2 |
| `decor_petits_objets` | Garder les 6 | Lampe, cyprès, âmes (face, dos), obélisque brisé, banc à bougies |
| `decor_ruines` | Garder les 4, à refroidir | Main, couronne, arche, escalier, hors de la carte |
| `interface_hud_et_fenetre` | **Concept de mise en page seulement** | Voir `11` : on garde la structure, pas les panneaux clairs |

## 9. Ce que la charte ne dit pas encore (renvoyé aux autres documents)

- Les empreintes, tailles et variantes : `09`.
- Les couleurs exactes, les codes de lumière, les brumes : `10`.
- L'interface : `11`. Les contraintes du moteur : `12`. L'ordre et le budget : `13`.
- **À mettre à jour dans `STYLE.md` au moment de la refonte** (il dit encore « calme et cosy », « une seule
  couleur vive : le turquoise », « sprites tous sur 1 case ») : ne pas le toucher avant ta validation.
