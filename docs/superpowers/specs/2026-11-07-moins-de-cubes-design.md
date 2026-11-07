# Conception — « Moins de cubes » (glow up n°2, chantier 1)

*Écrit le 2026-11-07 avec Max, branche `pc-gravure`.*

## Intention

Max trouve le jeu « trop en cube ». En regardant les captures (`docs/apercu/`), ce n'est pas
tant le dessin des bâtiments qui gêne que **tout ce qui montre la grille** : le quadrillage du
sol, les bords droits des chemins et du fleuve, les parcelles cerclées de noir, et des maisons
qui remplissent toutes leur case au point que le centre-ville n'est plus qu'un tapis de toits.

But : que la ville ait l'air **organique et vivante**, comme une ville qui a poussé dans le
royaume des morts, et non une grille de boîtes. Référence de Max pour une ville dense agréable :
les city-builders classiques (Caesar III, souvenirs) — on reprend des **principes** (des maisons
pauvres qui ne remplissent pas leur case, des quartiers qui respirent), rien d'autre.

## Ce que ce chantier n'est pas (non-objectifs)

- **Aucune règle ne change.** Pas un chiffre, pas une mécanique, pas un identifiant interne.
  Tout se passe dans `godot/game/` (affichage). `godot/sim/` et `godot/data/` ne bougent pas.
  Le joueur automatique (`outils/simuler_partie.gd`) doit donner exactement les mêmes 10 ans.
- Pas de bâtiments sur plusieurs cases, et **pas de « fusion » visuelle** de maisons voisines en
  un grand édifice (proposé, **refusé par Max** : « on place 4 maisons, pas un grand palais »).
- Pas de nouvelles images de bâtiments (c'est le chantier « Bâtiments », plus tard).
- Pas les aléas, les ambiances, les sons : chantiers suivants.

## Ce qui serait un échec (anti-objectifs)

- On ne sait plus où poser un bâtiment, ou on clique sur la mauvaise case.
- Le sol devient une bouillie où l'on ne distingue plus chemin / herbe / eau / parcelle.
- La carte rame (aujourd'hui : carte pleine ~7 ms par image, sol « cuit » dans une texture).
- Un détail décoratif (visage dans le sable, âme dans le fleuve) devient criard ou répétitif.

## Ce qui est décidé

### 1. Plus de quadrillage — sauf pendant la pose *(décidé par Max)*
- En temps normal : **aucun contour de case** sur la terre, ni joint fin, ni trait épais entre
  deux sortes de sol. Les transitions sont des fondus (voir 2, 3, 4).
- **Quand un bâtiment est en main** (outil choisi), le quadrillage réapparaît.
- Le losange de la case visée, l'aperçu de pose en série (vert / rouge), la zone d'un service et
  la sélection restent comme aujourd'hui : ils sont nécessaires pour viser.
- Le contour noir du **bord de la carte** (au-dessus de la falaise) peut rester : il ne montre
  pas la grille.

### 2. Chemins d'ombre en « sable des âmes » *(décidé par Max, référence : le sable des âmes de Minecraft — idée seulement)*
- Matière : **sable sombre, granuleux, brun-gris**, à la place du carreau beige `COULEUR_CHEMIN`.
- **Bords irréguliers, fondus dans l'herbe** : plus de bordure droite ni de trait noir. Le sable
  déborde un peu sur les cases voisines.
- **Croisements et virages arrondis**, pas d'angles nets.
- Détails rares : un **visage effacé** dans le sable, des traces de pas, un petit os. Rares,
  toujours aux mêmes endroits pour une case donnée (comme le décor actuel, tiré du hachage de
  la case).
- La miniature du chemin dans le menu suit la nouvelle matière.

### 3. Fleuve d'Oubli *(décidé par Max)*
- Couleur : eau **laiteuse, gris-turquoise pâle**, désaturée, comme de la brume liquide.
  **Plus de bleu.** « Des âmes perdues dans le fleuve » : à peu près la couleur des âmes
  errantes (cœur blanc-cyan, halo turquoise), **en un peu plus sombre**, pour qu'elles se
  détachent dessus.
- Presque opaque, avec des **volutes lentes**.
- De temps en temps, une **âme perdue** (silhouette ou visage pâle) remonte doucement et se
  dissout. Rare.
- **Berge arrondie et naturelle**, plus de marches d'escalier ; l'eau peut déborder un peu,
  visuellement, sur le bord des cases de terre voisines (et inversement). Frange de **brume** au
  bord de l'eau à la place de la ligne d'écume blanche.
- L'eau d'un débordement (ferme inondée) prend la même couleur. Son animation reste celle
  d'aujourd'hui (le chantier « Aléas » la refera).

### 4. Parcelles vides : « une tombe qui attend » *(décidé par Max, option A sur trois)*
- Une parcelle (niveau `parcelle`, maison posée mais vide) = un carré de **terre fraîchement
  retournée**, plus sombre que l'herbe, avec une **petite stèle vierge** plantée au fond.
- Plus de trait noir autour. Les bords de la terre retournée sont légèrement irréguliers mais
  restent **lisibles comme un lot** (moins débordants que le sable des chemins).
- Quand l'abri de brume apparaît, il pousse sur cette terre (la terre retournée reste visible
  autour de lui, voir 5).

### 5. La taille du dessin suit le niveau de la maison *(décidé par Max)*
- **Abri de brume** (`tente`) : petit, au milieu de sa case, entouré de terre retournée (et
  peut-être quelques os ou une clôture basse).
- **Niveaux moyens** (`maison`, `villa`) : occupent de plus en plus la case.
- **Mausolée** (`domus`) et **palais** : remplissent leur case et montent en hauteur.
- Résultat attendu : un quartier pauvre **aéré** (on voit le sol entre les maisons), un quartier
  riche **dense mais varié en hauteur**. On lit la richesse d'un quartier à sa silhouette.
- Chaque maison posée reste une maison à l'écran.
- La **pose animée** et le **rebond de montée de niveau** respectent la nouvelle taille.
- *Précision (choix de Claude) :* l'effet de hauteur vient de ce que les **niveaux bas
  rétrécissent** ; le palais garde sa taille actuelle (facteur 1,0). Aucune maison ne dépasse
  davantage qu'aujourd'hui sur la case de derrière (on vise toujours aussi bien).
- *Précision (choix de Claude) :* la **terre retournée** reste sous la parcelle et l'abri de
  brume seulement ; à partir de la tombe-maison, la maison est posée dans l'herbe, avec
  l'ancrage décrit plus bas.

### 6. Âmes errantes avec traînée *(idée de Max)*
- Elles **flottent à ras du sol** sur les chemins (comme aujourd'hui) et laissent une **petite
  traînée** qui s'efface derrière elles, comme un fantôme.

## Choix proposés par Claude — **acceptés par Max** (2026-11-07, « ok à tout »)

- **Ancrage des bâtiments** : sous chaque bâtiment debout, une ombre douce et une petite tache de
  terre ou de gravats aux bords irréguliers, pour qu'il **sorte du sol** au lieu d'être une boîte
  posée dessus. (Les sprites n'ont pas de socle dessiné : c'est le pied qui manque d'ancrage.)
- **Quadrillage pendant la pose** : tracé en fines lignes claires **autour du curseur**
  (quelques cases de rayon, qui s'estompent avec la distance), plutôt que sur toute la carte.
  C'est assez pour viser, sans rendre au sol son air de papier millimétré.
- **Tailles des maisons** (valeurs de départ, à régler sur captures) : abri de brume 0,60 ;
  tombe-maison 0,72 ; caveau 0,84 ; mausolée 0,95 ; palais 1,0 de la largeur actuelle. Ces
  valeurs sont de la **présentation** : elles vont dans `game/affichage.gd`, pas dans `data/`.
- **Technique des bords organiques** (chemins, fleuve, parcelles) : une petite image « masque »
  d'un pixel par case (chemin / eau / parcelle), agrandie avec un lissage et des irrégularités de
  bruit au moment du dessin. Les angles s'arrondissent seuls, les bords ondulent, et ça reste
  cuit dans la texture du sol (pas de coût par image en plus). C'est une suggestion : un
  constructeur peut choisir une autre technique si le rendu et la vitesse sont au rendez-vous.
- **Visages dans le sable et âmes dans le fleuve** : dessinés par le code (formes simples,
  pâles, à peine visibles), pas d'image Scenario pour ce chantier.

## Contraintes

- Godot 4.7.1, GDScript typé, pas de nouvel addon (règle 5 de `CLAUDE.md`).
- `game/` ne contient aucune règle (règle n°1) ; aucune modification de `sim/` ni `data/`.
- Vocabulaire affiché : uniquement `THEME_MORTS.md` (rien de nouveau n'est affiché à l'écran
  dans ce chantier, a priori).
- Performance : garder le sol « cuit » ; la carte pleine doit rester sous ~10 ms par image
  (`outils/mesure_perf.gd`).
- Les clics doivent toujours viser la bonne case : les bords organiques sont **purement
  visuels**, la case sous le curseur se calcule toujours avec le losange (`Affichage.case_sous`).
- Tests : les 434 tests existants passent ; ajouter des tests GUT pour les fonctions pures
  nouvelles (taille par niveau, masque du sol, traînée des âmes…) comme pour `test_dessin_du_sol.gd`.

## Vérification

- Captures **avant / après** de la même ville avec `outils/capture_belle_ville.gd`, aux trois
  zooms. *(Défaut connu : les trois captures actuelles de `docs/apercu/` sont identiques, le zoom
  n'est pas appliqué. **Max a accepté qu'on répare l'outil dans ce chantier**, en première
  étape, pour pouvoir comparer avant / après.)*
- Une capture **pendant la pose** (quadrillage visible autour du curseur).
- Le joueur automatique donne les mêmes chiffres qu'avant ; `mesure_perf.gd` reste dans les clous.
- Max regarde les captures et joue.

## Laissé au constructeur

- Les teintes exactes (sable, fleuve, terre retournée), à partir des descriptions ci-dessus et
  de la palette de `STYLE.md`.
- La forme exacte de la stèle, des visages, des âmes perdues, de la traînée.
- Le découpage du travail en étapes (plan) et l'ordre.

## Place dans la ROADMAP

Section « Glow up n°2 » ajoutée dans `ROADMAP.md`, à la suite de la phase PC (avant la Phase 6
et son checkpoint FUN n°3, qui ne bloque donc pas) : **G1 — Moins de cubes** est ce chantier.
