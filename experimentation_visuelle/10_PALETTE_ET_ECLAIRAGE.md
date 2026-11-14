# 10 — Palette, matières et lumière

Écrit le 13 novembre 2026. Les teintes de pierre viennent de **mesures** (image A, sprites actuels,
bâtiments de la nuit), pas de goûts. Les valeurs sont des propositions à fixer dans `STYLE.md` après
validation. Rien n'est modifié dans le jeu.

## 1. Le langage de la lumière : cinq couleurs, cinq sens

C'est la décision la plus importante de ce document. Chaque couleur vive n'a **qu'un** sens, partout (carte,
interface, lettres). Les décisions D5 à D6 de `13` demandent ta validation.

| Couleur | Code | Sens unique | Où on la voit | Ne sert jamais à |
|---|---|---|---|---|
| **Ambre** | `#e89a3c` (cœur `#ffd08a`) | La vie, quand elle est servie | Fenêtres et lanternes des habitations servies, marchés, lampes des chemins habités | Décorer un bâtiment vide |
| **Turquoise** | `#3fcfc0` (cœur `#bff5ee`) | L'oubli, les âmes, les services | Portes des services, halos de santé et de culture, âmes, fleuve | Éclairer toute la ville |
| **Or** | `#e6b85c` (clair `#f6dc8f`, ombre `#a8802f`) | **Le Roi, et rien d'autre** | Colosse, cachets d'étage, lettres, médaillon du Roi | Aucun autre bâtiment, aucune lampe |
| **Rouge-braise** | `#ff6a3a` | Le feu et le danger immédiat | Incendies, alertes, poste des gardiens (petite braise) | Un décor |
| **Violet** | `#9b7be0` | La malédiction du Passeur | Flaque maudite, flamme d'âme | La culture, les saisons, la brume |

**Trois ajustements par rapport au jeu actuel** (`game/affichage.gd`, `lumiere_du_royaume.gd`, `dessin_de_la_carte.gd`) :

1. La **culture** est violette aujourd'hui (`COULEUR_DE_CATEGORIE`). Elle passe au turquoise blanchi `#8fe0d6`, pour que le violet reste « malédiction ».
2. La **brume haute** est violette (`_brume_haute`). Elle passe au gris-bleu froid `#6a8590`.
3. Les **saisons** étalonnent tout l'écran en turquoise, violet, braises, bleu. Ramener leur force à ±10 % : l'écran ne doit pas teinter les couleurs-signaux.

**Ne jamais compter sur la couleur seule** (daltonisme : ambre, or et braise se rapprochent). Le sens passe aussi par
la **taille** (l'or est un grand aplat, l'ambre de petits points), le **mouvement** (le feu danse, l'or est stable)
et une **icône** dans l'interface.

## 2. Pierres et matériaux

Mesure sur les images : la pierre des 9 bâtiments de la nuit est trop chaude et trop claire.

| Source | Pierre dominante | Lecture |
|---|---|---|
| Image A (cible) | `#545d4e`, `#6f7058`, `#889275` ; ombres `#2c4642`, `#1b2a28` | Gris-vert froid |
| Sprites actuels (`palais.png`) | `#4e514b` à `#5f7166` | Gris-vert sombre, bon |
| Bâtiments de la nuit | `#847560`, `#9b8c78` | **Kaki clair : trop chaud** |

### La palette de matières proposée

| Matière | Code | Usage |
|---|---|---|
| Encre | `#111111` | Contour de tout |
| Nuit profonde | `#0f1819` | Vide, brume lointaine |
| Ardoise sombre | `#1c2a28` | Sol de lande, joints des pavés, ombres |
| Teal d'ombre | `#2c4642` | Eau profonde, faces à l'ombre |
| **Pierre de nuit** | `#3a4a46` | Pavés, soubassements, rang 1 |
| **Pierre grise-verte** | `#545d4e` | Murs courants (rangs 2 à 4, services) |
| **Pierre claire** | `#889275` | Arêtes, rang 5, monuments |
| Os | `#cfc9b2` | **Liserés seulement** (au plus 5 % d'un bâtiment), croix, âmes |
| Cuivre vert-de-gris | `#3f8f84` (clair `#6fb5a8`) | Dômes et toits de santé, monuments |
| Ardoise bleue | `#4a5568` | Toits de culture |
| Ocre terne | `#8a7a4e` | Toits de vivres |
| Fer | `#2a2f2e` | Grilles, lanternes, sécurité |
| Braise sombre | `#7a3a2e` | Cage de braise des gardiens |
| Bois d'échafaudage | `#5a4632` | **Seul brun du jeu** : échafaudages du Colosse |

### Valeur de la pierre selon l'importance (échelle 0 à 1, valeur HSV)

La richesse se lit à la clarté, mais **chaque niveau reste sous celui du dessus** (charte, §7).

| Objet | Valeur de pierre |
|---|---|
| Rang 1 (abri) | 0,30 |
| Rang 2 (tombe-maison) | 0,34 |
| Rang 3 (caveau) | 0,38 |
| Rang 4 (mausolée) | 0,42 |
| Rang 5 (palais) | 0,46 |
| Services | 0,46 à 0,50 |
| Monuments | 0,52 à 0,58 |
| Colosse (l'or seul) | 0,85 à 0,95 |

### L'étalonnage froid des images existantes (essai sans crédit)

**Mesuré à l'étape 0** (`outils/mesurer_pierre.py`) : le premier réglage proposé (`Color(0,80 ; 0,90 ; 0,92)`) ne suffit pas, la valeur de pierre reste à 0,45-0,54. Réglage retenu : **teinte (0,62 ; 0,76 ; 0,78), désaturation 28 %, clarté 0,88** : la valeur de pierre des 9 images de la nuit passe de 0,50-0,62 à **0,37-0,43**, couleur `#4d5d57` à `#5b6d6a`. Les nouvelles images (abri, sanctuaires), générées avec la règle « pierre gris-vert froid », sont déjà à 0,32-0,43 **sans** étalonnage : il ne faut pas le leur appliquer. Détail dans `14`.

## 3. Toitures

Le toit est la **marque de catégorie**, la première chose lue en vue moyenne.

| Catégorie | Toit | Code |
|---|---|---|
| Habitations rangs 1 à 2 | Toile grise ; ardoise sombre | `#4a4f4a`, `#34393c` |
| Habitations rangs 3 à 4 | Cuivre vert-de-gris ; ardoise + liserés | `#3f8f84`, `#4a5568` |
| Habitations rang 5 | Dôme ou flèches de cuivre sur pierre claire | `#6fb5a8` |
| Vivres | Toit ocre terne | `#8a7a4e` |
| Santé (oubli) | Dôme vert-de-gris, porte turquoise | `#3f8f84` |
| Culture | Ardoise bleue, clocheton | `#4a5568` |
| Sécurité | Fer noir, braise | `#2a2f2e` |
| Monuments | Cuivre vert-de-gris + gradins pâles | `#6fb5a8` |

## 4. Fenêtres et éclairage des bâtiments

**Problème** : les images de Scenario ont leurs fenêtres ambre **dessinées dedans**. Toute la ville est donc
« allumée » quoi qu'il arrive.

| Option | Principe | Coût | Verdict |
|---|---|---|---|
| A. **Refroidir** | Une habitation non servie est teintée bleu-gris (`Color(0,55 ; 0,65 ; 0,75)`) : ses fenêtres paraissent éteintes. C'est ce que fait le prototype | 0 crédit, un paramètre | **Retenu pour la première étape** |
| B. Fenêtres éteintes dans l'image + calque additif | Les images sont générées sans lumière ; le jeu ajoute les points ambre à des endroits mesurés | Un masque de fenêtres par image | Plus tard, pour les palais seulement |

**Règle de génération** pour toute nouvelle image : **1 à 3 ouvertures allumées** pour un 1 × 1, 4 à 8 pour un
2 × 2 ou plus. C'est ce qui rend l'ambre « ponctuel » sans effort du jeu.

### Les quatre états d'une habitation

La lumière d'une habitation mesure **le nombre des six services qui la couvrent** (`ReglesRayons.couverture_de_la_ville`, déjà
calculé : aucune règle nouvelle). *Correction après l'étape 0 : la première définition (« part des services exigés par son rang »)
donnait un abri toujours « allumé », puisqu'il n'exige rien.*

| État | Condition | Rendu |
|---|---|---|
| **Éteinte** | Terrain nu, ou sans âme | Pas de bâtiment (terrain nu) ou bâtiment très sombre, aucune lueur, pas de lampe |
| **Froide** | Habitée, 0 ou 1 service sur 6 | Teinte froide, une fenêtre faible |
| **Tiède** | 2 ou 3 services sur 6 | Teinte neutre, fenêtres ambre |
| **Allumée** | 4 services sur 6 ou plus | Ambre plein, petite flaque au sol, une lampe à la porte |

Un quartier sain est donc une **nappe chaude** ; un quartier oublié reste froid et la brume y entre. La fiche
d'un bâtiment (`11`) dit toujours **pourquoi** un bâtiment est froid.

## 5. Routes et sols

| Élément | Aujourd'hui | Cible |
|---|---|---|
| Chemin | Sable beige `#625a4f` (le « tapis beige » de l'audit) | **Pavés sombres** `#3a4a46`, joints `#1c2a28`, bordure `#545d4e` |
| Lampes | Quelques-unes | Une lampe de fer environ toutes les 3 cases de chemin, **seulement le long des chemins qui touchent une habitation habitée** |
| Lande hors ville | Terre `#35413f`, herbes pâles | `#2c3a37`, herbes `#5f6d66`, asphodèles blanches, os, stèles |
| Socle de bâtiment | Dalle colorée par catégorie | **Dalle neutre** `#1c2a28` ; liseré de couleur seulement pour les services (niveau 3) |
| Place (2 × 2 et plus) | n/a | Dallage clair `#545d4e` autour du bâtiment, mobilier |

## 6. Végétation et décor

| Règle | Détail |
|---|---|
| Arbres | **Cyprès noirs seulement** (image existante), en rangées le long du fleuve et des bords. Saules nus en lande |
| Fleurs | Asphodèles **blanches** (`#b9b8a8`). Aucune fleur colorée |
| Pierre | Mousse pâle `#6a7a62` sur ruines et stèles |
| Décor de ville | Au plus 1 objet pour 6 cases ; lanternes ambre **seulement près d'habitations habitées** |
| Décor lointain | Les 4 ruines (main, couronne, arche, escalier) hors carte, dans la brume, refroidies |

## 7. La brume et les zones non éclairées

Trois couches, trois rôles. Le jeu en a déjà deux (`_brume`, `_brume_haute`) et un voile de lucioles.

| Couche | Rôle | Matière | À changer |
|---|---|---|---|
| **Brume basse** | Monte du sol dans les zones non éclairées | Volutes gravées (hachures épaisses), gris-turquoise `#5f8f8a`, opacité 0,10 à 0,25 | Remplacer le bruit lisse actuel par un motif gravé ; **ses hachures ne doivent pas ressembler à de l'eau** (défaut vu au prototype) |
| **Brume du monde** | Cache le vide hors carte, porte les ruines | Plus dense, `#0f1819` à `#2c4642` | Remplacer l'étoilé de `horizon.gd` |
| **Brume haute** | Profondeur lointaine | Gris-bleu froid `#6a8590` | **Plus de violet** (§1) |

### La carte de lumière (le lien entre le jeu et l'image)

Une petite image **d'un pixel par case** (48 × 48) : la lumière de chaque case (0 = noir, 1 = pleine),
déduite des états du §4, floutée sur 3 cases. Elle sert à trois choses, sans nœud en plus :

1. **La brume recule** : opacité de la brume = `1 − lumière × 0,85`, jamais moins de 0,15 près d'un bâtiment.
2. **Les flaques ambre** : cuites avec le sol (le jeu cuit déjà son sol une fois, voir `12`).
3. **Les lampes et les âmes** n'apparaissent qu'où la lumière dépasse 0,3.

Rien n'est calculé dans la simulation : on **lit** ce qu'elle sait déjà.

## 8. Eau et berges

| Élément | Proposition |
|---|---|
| Fleuve | Turquoise sombre, **hachures horizontales gravées** (pas de vagues), quelques reflets de lampe courts et ambre |
| Berges | Murs de soutènement en pierre, escaliers qui descendent à l'eau, ponts à arches (modèle : image A) |
| Passeur | Barque sombre à lanterne ambre, seul objet chaud du fleuve (existe : `passeur.gd`) |
| Bord de carte | Falaise gravée, cascade (existent), brume qui monte |
| Jardins de berge | Un dessin propre (image `bat_jardin` convient en 2 × 2) |

## 9. Services et bâtiments spécialisés

| Catégorie | Toit | Lumière | Détail animé (code, au plus un) |
|---|---|---|---|
| Vivres | Ocre terne | Ambre doux aux étals | — |
| Santé | Dôme vert-de-gris | Turquoise à la porte | Vapeur des bains |
| Culture | Ardoise bleue | Turquoise blanchi | Encens du sanctuaire |
| Sécurité | Fer noir | Braise rouge dans une cage | Braise qui pulse |

## 10. Dangers (lisibles sur la carte)

| Danger | Image sur la carte | Interface |
|---|---|---|
| **Incendie** | Flamme braise `#ff6a3a` qui danse, colonne de fumée grise, bâtiment qui noircit, lueur au sol ; **seule chose rouge-orangé en mouvement** | Pastille d'alerte avec « aller à » |
| **Malédiction du Passeur** | Flaque violette `#9b7be0` qui s'étend, bâtiment pâle | Jauge de danger, journal |
| **Effondrement, ruine** | Gravats gris, fumée fine | Journal |
| **Famine, dette, mécontentement** | Pas d'image sur la carte : quartiers froids, âmes qui se rassemblent | Jauges de la barre du haut |
| **Audit du Roi** | Cachet noir sur le Colosse | Lettre du Roi |

## 11. Monuments et Colosse

| Élément | Proposition |
|---|---|
| Colosse | Or `#c9a043`, lumières `#f6dc8f`, ombres `#8a6a24`, contour noir. **Seul grand aplat doré de la carte** |
| Halo | Or pâle `#e6b85c`, opacité 0,25, rayon 4 cases, **stable** (aucune vacillation : c'est ce qui le distingue d'une lampe) |
| Socle | Gradins de pierre claire `#9c9f90` ; l'étage scellé grave le cachet de l'année dans le socle |
| Échafaudage | Bois `#5a4632` tant que l'étage n'est pas scellé (calque séparé, `12` §6) |
| Cérémonie d'étage | Anneau d'or qui traverse la ville, les âmes de la place s'arrêtent un instant |
| Monuments 3 × 3 | Cuivre vert-de-gris, gradins pâles, porte turquoise. **Jamais d'or** |
| Mini-carte | Le Colosse = un point d'or ; monuments = points turquoise |

## 12. À valider avant de produire

- Les cinq sens de couleur (§1) et les trois ajustements (culture, brume haute, saisons).
- La table de matières (§2) : à fixer dans `STYLE.md` après le test d'étalonnage froid.
- Le principe « les routes ne sont éclairées que là où l'on vit » (§5) : il coûte un peu de lisibilité en vue large
  (les chemins vides disparaissent) mais donne tout son sens à la lumière.
