# Conception — G2 « Aléas » (glow up n°2, chantier 2)

*Écrit le 2026-11-07, branche `pc-gravure`. Proposition de Claude, validée par Max (« go »).*

## Intention
Les cinq imprévus portent déjà des noms du royaume des morts (`THEME_MORTS.md` §4.5) mais gardent
le look de l'ancien thème (feu orange, bloc d'eau cubique, losange jaune) ou n'ont presque rien
à l'écran. Max : « les aléas font pitié d'un point de vue animation ». But : chaque aléa a une
vraie mise en scène, lisible et propre au royaume des morts.

## Non-objectifs
- **Aucune règle ne change** (`REGLES.md` §11 : chances, durées, effets). Tout est dans
  `godot/game/` ; `sim/` et `data/` ne bougent pas ; le joueur automatique donne les mêmes 10 ans.
- Pas de sons (chantier G5). Pas de nouvelle image Scenario : tout est dessiné par le code et
  par des particules.

## Anti-objectifs
- Un aléa qu'on ne remarque pas, ou qu'on confond avec un autre.
- Un effet qui ramène la grille (losange, bord droit).
- Une animation qui fait ramer la carte (référence : 5,0 ms par image, carte pleine).
- Une animation qui continue pendant la pause comme si le temps passait (les traces au sol
  comptent en mois de jeu).

## Ce qui est décidé

### 1. Flamme errante — feu d'âme
- Flammes **violet pâle à cœur blanc** (« feu froid », le turquoise étant la couleur des âmes et
  de l'interface), fumée de **cendres grises**, flocons de cendre qui retombent.
- **L'urgence se voit** : pendant le mois qu'a le joueur pour réagir, les flammes **grandissent**
  et le bâtiment **noircit** peu à peu (d'après l'avancement du mois de jeu).
- Une **petite flamme violette** flotte au-dessus du bâtiment, lisible dézoomé.
- **Éteint par les gardiens** : bouffée de brume turquoise, le bâtiment reprend ses couleurs.
- **Détruit** : le bâtiment s'affaisse dans le sol en s'effritant, laisse une **trace de
  brûlure** organique qui s'efface en ~1 mois de jeu ; des **étincelles** sautent vers les
  voisins qui prennent feu à leur tour.

### 2. Débordement du fleuve
- Plus de bloc d'eau : l'eau laiteuse de G1 recouvre les jardins inondés (déjà dans le masque).
- Le jardin a **les pieds dans l'eau** : son dessin est enfoncé, le bas caché sous la surface,
  avec des ronds dans l'eau à sa ligne de flottaison.
- Pendant un débordement : le fleuve est **plus agité** et les âmes perdues remontent **2× plus
  souvent**.
- Quand l'eau se retire : une **terre sombre et mouillée** qui sèche en ~1 mois de jeu.

### 3. Offrandes gâtées
- Tant que l'année est gâtée (`ville.mauvaise_recolte`), les jardins sont **pâlis et brunis**,
  avec de temps en temps une **bouffée de spores** grises.

### 4. Contagion d'oubli
- Une **vague de brume grise** s'étend sur les maisons abandonnées ; chacune **se décolore et
  s'efface**, ses âmes s'échappent en **volutes** qui montent ; il reste la parcelle (G1).

### 5. Éboulement
- **Fissures**, le bâtiment **tremble** ~0,5 s, puis **s'écroule** dans un nuage de poussière ;
  un **tas de gravats** reste au sol et s'efface en ~1 mois de jeu.

### 6. Cases touchées
- Le losange jaune disparaît ; à la place, un **halo au sol qui pulse** (couleur d'alerte,
  `COULEUR_TEXTE_ALERTE`), sous les bâtiments.

## Choix techniques (Claude)
- Les **traces au sol** (brûlure, gravats, sol mouillé, halos) sont dessinées **sous** les
  bâtiments ; les animations debout (flammes, effondrement) au-dessus, comme aujourd'hui.
- Le temps des traces se compte en **mois de jeu** (mois écoulés + avancement du mois en cours,
  donné par l'horloge de la scène) : elles ne s'effacent pas pendant la pause.
- Un bâtiment détruit a déjà disparu de la ville quand l'effet est prévenu : les effets se
  **souviennent du dessin** de chaque case (nom d'image, échelle) pour l'animer.
- La destruction est signalée **avec sa cause** (flamme errante, éboulement, révolte) ; la
  révolte garde l'effet actuel (poussière et fumée).

## Contraintes
Les mêmes que G1 : Godot 4.7.1, GDScript typé, pas d'addon, règle n°1, tests GUT pour les
fonctions pures, `mesure_perf.gd` sous 10 ms, simulation identique.

## Vérification
Un outil de captures déclenche chaque aléa à l'écran (sans passer par le hasard) et photographie
chaque étape ; Max regarde les captures, puis joue.
