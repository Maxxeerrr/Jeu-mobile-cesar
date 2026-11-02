# Un écran de jeu plus simple — conception

*Date : 2026-11-02. Validée dans la conversation par Max (choix faits sur maquettes).*

## Pourquoi

Max trouve le jeu « trop niche » : dès la première minute, l'écran montre
tout (19 bâtiments dans 5 menus, une barre du haut avec une dizaine
d'éléments). Un joueur qui découvre ne sait pas par où commencer.

Ce qui **n'est pas** le problème : l'objectif et la raison de jouer sont
clairs, et chaque élément de la barre se comprend. Le problème, c'est la
**quantité**. Il faut donc **retirer de l'écran**, pas ajouter d'explications.

## Objectifs

1. Au début d'une partie, le joueur ne voit que ce qui lui sert tout de suite.
2. Les bâtiments arrivent au fil de la partie, au moment où ils deviennent utiles.
3. La barre du haut tient sur une ligne courte et calme ; les chiffres
   secondaires ne s'imposent qu'en cas de danger.

## Non-objectifs

- Pas de nouvelle mécanique de jeu, pas de nouveau bâtiment, pas de changement
  d'équilibrage (coûts, rayons, niveaux).
- Pas de refonte du tutoriel : on adapte seulement ses textes à la nouvelle interface.
- Pas de nouvelles images.

## Ce qui serait un échec (même si « ça marche »)

- Un joueur bloqué parce que le bâtiment dont il a besoin est encore sous cadenas.
- Une information vitale (famine, révolte, dette, tribut) qu'on ne voit plus à temps.
- Le tutoriel qui demande de toucher un bouton qui n'existe plus ou qui est verrouillé.

## Contraintes (CLAUDE.md)

- La règle d'ouverture des cadenas est une **règle du jeu** : elle s'écrit dans
  `REGLES.md`, ses valeurs dans `godot/data/`, sa logique dans `godot/sim/`
  (testée avec GUT). `godot/game/` ne fait qu'afficher.
- Mobile d'abord : tout au doigt, rien au survol.
- Une session = une tâche de la ROADMAP.

---

## Partie 1 — Les bâtiments sous cadenas (choix « B » de Max)

### Ce que voit le joueur

- Les 5 catégories du menu restent toujours **visibles**.
- Un bâtiment pas encore ouvert est **grisé avec un cadenas**. Une catégorie
  dont aucun bâtiment n'est ouvert est elle aussi grisée avec un cadenas.
- **Toucher** un bâtiment (ou une catégorie) sous cadenas affiche une phrase
  disant comment l'ouvrir, par exemple : « S'ouvre quand une habitation
  atteint le niveau Maison ». On ne peut pas le poser.
- Quand de nouveaux bâtiments s'ouvrent, une courte annonce le dit :
  « Nouveau : Temple, Petit autel, Odéon, Théâtre ».

### La règle d'ouverture (proposée par Claude, acceptée par Max)

Les bâtiments s'ouvrent selon **le plus haut niveau d'habitation que la ville
a atteint**. Aucune nouvelle valeur chiffrée : on réutilise les niveaux de
`REGLES.md` section 4. Chaque palier ouvre ce que demande le niveau suivant.

| Quand | Ce qui s'ouvre | Pourquoi |
|---|---|---|
| Départ | Route, Maison | Poser ses premières habitations |
| 1ʳᵉ habitation posée | Puits, Bassin public, Fontaine, Ferme, Grenier, Marché, Poste de vigiles | Le niveau Maison demande eau + nourriture ; les feux arrivent dès l'an 2 |
| 1ʳᵉ habitation au niveau **Maison** | Petit autel, Temple, Odéon, Théâtre | Le niveau Villa demande religion + divertissement |
| 1ʳᵉ habitation au niveau **Villa** | Thermes, Bains publics, Grand temple, Arène | Le niveau Domus demande l'hygiène |
| 1ʳᵉ habitation au niveau **Domus** | École, Forum | Le niveau Palais demande l'éducation |

- **Ouvert = ouvert pour toute la partie**, même si les habitations redescendent
  ensuite. *(choix de Claude)*
- « 1ʳᵉ habitation posée » = une parcelle posée, même sans route.
  Ce palier arrive volontairement très vite : il sert à ce que la toute
  première image du jeu soit simple. *(choix de Claude)*
- La règle s'applique aussi en **partie libre**. *(choix de Claude)*
- **« Retour » (défaire) ne referme jamais un cadenas** et ne rejoue pas
  l'annonce « Nouveau ». L'action annulable n'a donc pas à retenir l'état
  des cadenas. *(choix de Claude)*

### Ce que ça demande, côté projet

- `REGLES.md` : nouvelle section « Ouverture des bâtiments » avec ce tableau.
- `godot/data/` : le tableau ci-dessus (paliers → bâtiments), sans valeur en dur ailleurs.
- `godot/sim/` : savoir si un bâtiment est ouvert ; refuser de poser un bâtiment
  fermé ; retenir ce qui est ouvert dans l'état de la ville et dans la
  **sauvegarde** (une ancienne sauvegarde sans cette information doit se
  charger : on recalcule à partir des habitations présentes). Tests GUT.
- Le joueur automatique d'équilibrage (`outils/simuler_partie.gd`) doit
  respecter les cadenas ; relancer l'équilibrage pour vérifier qu'il gagne
  toujours. Critère : il gagne encore, au plus 6 mois plus tard
  qu'avant. Sinon, on ne touche ni aux paliers ni aux valeurs : on le note
  dans `TODO.md` et Max décide (session d'ajustement ou autre). *(choix de Claude)*

---

## Partie 2 — La barre du haut allégée (choix « B » de Max)

### Aujourd'hui

Ligne 1 : date · deniers · habitants · blé — Impôt — Pause ×1 ×2 — Retour — ?
Ligne 2 (si alerte, ou en touchant la date) : objectif, travailleurs,
entretien, tribut, et les alertes du mois (famine, imprévus, émeute, révolte).
Sous la barre : les jauges de danger (mécontentement, famine, dette), qui
n'apparaissent que lorsqu'elles ne sont pas à zéro.

### Demain

**Une seule ligne :**
`date · deniers · habitants/objectif` — puis à droite **un seul bouton de
vitesse** (chaque toucher passe Pause → ×1 → ×2 → Pause, il affiche la vitesse
en cours) et un bouton **☰**.

**Le menu ☰** contient : Impôt (même réglage qu'aujourd'hui), Retour (défaire,
grisé s'il n'y a rien à défaire), Aide, et **Détails du mois** (le contenu de
l'actuelle ligne 2 : objectif, travailleurs, entretien, tribut).

**Les alertes** : sous la barre, en couleur d'alerte, et **seulement** quand il
y a un danger. On garde exactement les conditions d'alerte qui existent déjà
(révolte, tribut proche, manque de travailleurs, objectif en fin de délai,
famine, émeute, imprévus du mois) et les jauges de danger existantes. Aucune
nouvelle valeur.

**Contenu d'une alerte** *(choix de Claude)* : chaque danger a son propre
message court, et seuls les dangers en cours s'affichent (plus de drapeau
unique qui dévoile toute la ligne). On reprend les textes qui existent déjà
dans `scene_jeu.gd` :
- tribut proche → « Attention : tribut à Rome dans N mois : montant » ;
- manque de travailleurs → « Travailleurs X/Y (N bâtiment(s) à l'arrêt) » ;
- objectif en fin de délai → « Objectif X/1500 (fin an 10) » ;
- révolte, famine, émeute, imprévus → leurs messages actuels.

### Pré-alertes (demandées par Max : « pour pas tuer la règle »)

Ce qui quitte la barre ne doit pas disparaître au moment où le joueur en a
besoin. Chaque information cachée **revient d'elle-même avant le danger**, en
couleur neutre (pré-alerte), puis passe en couleur d'alerte (danger). Toutes
les conditions reprennent des règles qui existent déjà : **aucune nouvelle
valeur**. *(seuils proposés par Claude, à valider par Max)*

| Information | Pré-alerte (couleur neutre) | Alerte (rouge) |
|---|---|---|
| Tribut | dès le début de l'avertissement de 3 mois (REGLES 10.3), avec le montant prévu | si le trésor est plus petit que le montant prévu |
| Impôt et mécontentement | dès que le mécontentement dépasse 0 (la jauge apparaît déjà) : un bouton « Impôt : … » s'affiche à côté de la jauge, touchable directement | à partir de 80 (révolte, REGLES 10.7) |
| Travailleurs | quand tous les travailleurs sont utilisés (plus aucun de libre) | dès qu'un bâtiment est à l'arrêt (REGLES 12.3) |
| Dépenses du mois | quand le trésor ne couvre plus l'entretien d'un mois | trésor négatif (jauge de dette, REGLES 10.2) |
| Objectif | toujours visible sur la ligne principale (habitants/objectif) | les 12 derniers mois (REGLES 13.6) |

### REGLES.md à adapter (accord de Max)

Les sections **10.8**, **12.3** et **13.6** disent aujourd'hui que l'impôt,
le tribut, les travailleurs et l'objectif sont toujours affichés. Elles sont
réécrites dans la session de la barre du haut pour décrire la ligne unique,
le menu ☰ et le tableau des pré-alertes ci-dessus.

### Place dans la ROADMAP (accord de Max)

Après la fin de S16 : d'abord la session « bâtiments sous cadenas », puis
la session « barre du haut allégée », puis un checkpoint fun où Max joue.

- **Le blé** quitte la ligne principale. Il n'apparaît en alerte qu'en cas de
  famine (condition qui existe déjà). On n'invente pas de seuil « blé bas » ;
  si Max en veut un plus tard, il passera par une session d'ajustement de
  `REGLES.md`. *(choix de Claude)*
- Le blé et les travailleurs restent consultables à tout moment dans
  ☰ → Détails du mois. *(choix de Claude)*

### Ce que ça demande, côté projet

- `godot/game/barre_du_haut.gd` et `scene_jeu.gd` : nouvelle disposition,
  bouton de vitesse unique, menu ☰.
- `godot/game/aide.gd` : le texte qui décrit la barre du haut.
- `godot/game/tutoriel.gd` : les textes qui parlent de « ×1 ou ×2 » et de
  « Travailleurs dans la barre du haut » (étape « patience »).
- Captures de contrôle (`outils/capture.gd`) mises à jour si elles touchent
  ces boutons.

---

## Laissé au constructeur

- L'apparence exacte du cadenas, de l'annonce « Nouveau » et du menu ☰
  (avec les moyens d'affichage déjà utilisés dans `godot/game/`).
- Le contenu détaillé de chaque session (étapes, fichiers, tests).
