# ROADMAP — V1 du city-builder romain

## Mode d'emploi
- Avant chaque session : `/clear` dans Claude Code.
- Message de lancement, toujours le même :
  ```
  Session X : [objectif]. Lis ROADMAP.md, CLAUDE.md et REGLES.md.
  Fais UNIQUEMENT cette tâche. Montre-moi ton plan avant de coder.
  Termine en me disant comment vérifier que ça marche.
  ```
- On ne passe **jamais** à la session suivante tant que « Terminé quand » n'est pas vrai.
- Une idée en cours de route → `TODO.md`, pas dans la session.
- Les **🔸 CHECKPOINTS FUN** ne sont pas des sessions de code : c'est toi qui joues et qui tranches. Tu remplis la ligne « Décision » **avant** de lancer la session suivante.

---

## Phase 0 — Fondations

### [x] S0 — Règles du jeu *(Max seul, sans Claude Code)*
- **Objectif :** remplir `REGLES.md`.
- **Terminé quand :** chaque bâtiment a son coût, son rayon et son effet ; chaque niveau de maison a ses conditions ; l'objectif du scénario est fixé ; plus aucune case « à décider ».

### [x] S1 — Installation du projet
- **Objectif :** projet Vite + TypeScript + Phaser + Vitest ; dossiers `src/sim`, `src/data`, `src/game` ; git initialisé ; `TODO.md` vide créé ; une scène Phaser plein écran en paysage qui affiche un fond uni et un texte.
- **Hors périmètre :** toute logique de jeu, tout graphisme.
- **Terminé quand :** `npm run dev` affiche la scène sur PC **et** sur le téléphone (même Wi-Fi) ; `npm test` passe avec un test d'exemple ; premier commit fait.

---

## Phase 1 — Simulation (zéro graphisme, uniquement `src/sim` et `src/data`)

### [x] S2 — Grille et terrain
- **Objectif :** structure de données de la carte (taille, terrain de chaque case, bâtiment éventuel) et création d'une carte de départ selon `REGLES.md`.
- **Hors périmètre :** construction, affichage.
- **Terminé quand :** les tests vérifient la taille de la carte, la lecture d'une case, et le refus des coordonnées hors carte.

### [x] S3 — Construire, détruire, trésor
- **Objectif :** valeurs des bâtiments dans `src/data/` ; fonctions construire / détruire ; refus si case occupée, terrain interdit ou fonds insuffisants, avec la raison du refus ; trésor débité.
- **Hors périmètre :** rayons, évolution, affichage.
- **Terminé quand :** les tests couvrent chaque cas de refus et chaque mouvement d'argent.

### [x] S4 — Rayons d'influence
- **Objectif :** pour chaque maison, calculer quels services la couvrent (eau, nourriture, religion, divertissement) selon les rayons de `REGLES.md` ; recalcul après chaque construction ou destruction.
- **Hors périmètre :** évolution des maisons, affichage.
- **Terminé quand :** les tests prouvent qu'une maison pile à la limite du rayon est couverte, et qu'une case plus loin ne l'est pas.

### [x] S5 — Évolution des maisons et population
- **Objectif :** niveaux tente → maison → villa ; montée si les conditions sont remplies, descente si un service disparaît ; capacité en habitants par niveau.
- **Hors périmètre :** écoulement du temps (l'évolution est déclenchée par une fonction appelée à la main).
- **Terminé quand :** les tests couvrent une montée, une descente et le calcul de la population totale.

### [x] S6 — Temps, impôts, blé
- **Objectif :** un « tick » = un mois ; à chaque tick : production des fermes, stockage au grenier, distribution par les marchés, consommation, impôts, évolution des maisons.
- **Hors périmètre :** affichage, sauvegarde, horloge en temps réel.
- **Terminé quand :** un test simule 12 mois sur une petite ville et vérifie trésor, stock de blé et population selon `REGLES.md`.

---

## Phase 2 — Affichage et contrôles (`src/game`)

### [x] S7 — Afficher la grille et faire tourner le temps
- **Objectif :** Phaser dessine la carte en carrés de couleur (une couleur par terrain, un carré coloré + une lettre par bâtiment, une teinte par niveau de maison) ; l'affichage se met à jour quand l'état change. Le temps s'écoule tout seul (durée d'un mois selon `REGLES.md`), avec date, trésor et population en texte brut dans un coin. Au lancement, une ville de test préremplie.
- **Hors périmètre :** caméra, construction au doigt, boutons de vitesse.
- **Terminé quand :** la ville de test s'affiche sur PC et sur le téléphone, et on voit les maisons évoluer au fil des mois.

### [x] S8 — Caméra
- **Objectif :** déplacer la carte au doigt et à la souris, zoomer en pinçant et à la molette ; limites de zoom et de bord de carte.
- **Hors périmètre :** construction.
- **Terminé quand :** la navigation est fluide sur le téléphone, sans jamais perdre la carte hors de l'écran.

### [x] S9 — Poser un bâtiment au doigt
- **Objectif :** choisir un bâtiment (boutons provisoires) ; toucher une case → aperçu vert si possible, rouge sinon avec la raison ; boutons Valider / Annuler ; bouton Défaire la dernière action ; mode démolition. Un toucher bref = sélection, un glissé = caméra.
- **Hors périmètre :** design de l'interface.
- **Terminé quand :** on construit une petite ville au doigt sans erreur de manipulation.

### 🔸 CHECKPOINT FUN n°1 — Toi seul *(pas une session Claude Code)*
Premier moment où le jeu est jouable : on construit au doigt et les maisons évoluent. **Les graphismes ne rendront jamais fun un jeu qui ne l'est pas en carrés gris.**
- Nouvelle partie, **20 minutes chrono**, sans toucher au code.
- Réponds par écrit, oui ou non :
  1. Quand le chrono a sonné, j'avais envie de continuer.
  2. J'ai fait de vrais choix (où placer le temple, quoi construire avec peu d'argent), pas juste rempli des cases.
  3. J'ai ressenti un petit plaisir quand une maison est montée d'un niveau.
  4. J'ai eu au moins un moment de tension (argent qui manque, blé qui s'épuise).
- **3 ou 4 oui → Go**, passe à S10.
- **2 oui → Ajustement** : une session qui ne modifie **que** `REGLES.md` et `src/data/` (coûts, rayons, délais), puis tu rejoues 20 minutes. Deux ajustements maximum ; toujours 2 oui après → Stop.
- **0 ou 1 oui → Stop.** Le cœur du jeu ne fonctionne pas. On ne continue pas en espérant que l'habillage le sauve : on revoit le concept ici.
- **Décision :** *Go.* Après l'ajustement n°1 (coûts resserrés, 5 bâtiments, trésor à
  1 500), Max valide la tension du début de partie (question 4 : oui), en plus des
  questions 1 et 3 : 3 oui → on passe à S10.1. Pas de rejeu.

### [x] S10 — Interface
- **Objectif :** barre du haut (deniers, habitants, date) ; menu de construction en bas, par catégories ; fiche d'info au toucher d'un bâtiment (pour une maison : services présents et **manquants**) ; boutons pause / vitesse x1 / x2.
- **Hors périmètre :** graphismes définitifs.
- **Terminé quand :** une partie se joue entièrement à l'écran, et on comprend seul pourquoi une maison n'évolue pas.

### 🎲 Les trois sessions de défi (ajoutées par Max après S9)
Sans elles, le jeu n'est que de la construction qui s'améliore : l'argent ne fait
que monter, le blé est vite réglé, rien d'imprévu n'arrive. Elles se placent
**après l'interface** (S10), pour que la fiche d'info puisse montrer les
nouveaux problèmes, et **avant la sauvegarde** (S11), pour que tout soit
sauvegardé d'un coup.
- **Avant chaque session : Max écrit les valeurs dans `REGLES.md`** (coûts,
  seuils, probabilités, rayons). Claude n'invente aucun chiffre ; s'il en
  manque un, la session ne démarre pas.
- Une session = une seule des trois. Si une idée ne rentre pas, elle va dans `TODO.md`.

### [x] S10.1 — Dépenses, famine et révolte
- **Objectif :**
  - **Dépenses prévues** : entretien mensuel de chaque bâtiment ; tribut annuel
    exigé par Rome, avec une date limite et une pénalité si on ne paie pas ;
    taux d'impôt réglable (plus haut = plus d'argent, mais des habitants mécontents).
  - Le trésor peut désormais **passer sous zéro** : la défaite « trésor négatif
    pendant 6 mois » devient enfin possible (voir le bug noté dans `TODO.md`).
  - **Famine** : après plusieurs mois sans nourriture, des maisons sont abandonnées.
  - **Mécontentement** de la ville (famine, impôts trop hauts, services
    manquants) ; au-delà d'un seuil, **révolte** : bâtiments détruits ou impôts non payés.
  - Tout est visible à l'écran : dépenses du mois, niveau de mécontentement.
- **Hors périmètre :** évènements aléatoires (S10.2), nuisances et main-d'œuvre (S10.3).
- **Terminé quand :** les tests couvrent chaque dépense, la famine et la révolte ;
  en jouant, on peut perdre par manque d'argent et on sent venir la révolte.

## 🔀 Phase M — Migration vers Godot *(décidée par Max le 2026-10-06, plan validé dans `MIGRATION_GODOT.md`)*

Max a validé les 6 points de la section 8 de `MIGRATION_GODOT.md` : GDScript typé, GUT comme
outil de test, projet dans `godot/` (l'ancien code TypeScript reste comme référence jusqu'à M10),
sprites dès M6, APK dès M1, **développement Phaser gelé** (plus aucune session en TypeScript).
Version de Godot : **4.7.1, standard (pas « .NET »)**.

- Les sessions S2 à S10.1 ci-dessus restent cochées : elles ont été faites en TypeScript et
  servent de « corrigé » pour la migration.
- **Les sessions M0 à M10 passent avant S10.2.** Une session = une seule tâche, comme d'habitude.
- Chaque session M refait une ou plusieurs anciennes sessions : les valeurs viennent de
  `REGLES.md` et de `src/data/`, jamais d'une invention.
- Les règles de `CLAUDE.md` restent valables ; la partie « stack / commandes » est mise à jour en M0
  (appliqué seulement en M0, voir `MIGRATION_GODOT.md` section 7).

### [x] M0 — Installer Godot et GUT, squelette du projet *(remplace S1)*
- **Objectif :** dossier `godot/` avec `project.godot`, `data/`, `sim/`, `game/`, `assets/sprites/`, `tests/`, `addons/gut/` ; une scène plein écran en paysage qui affiche un texte ; le test d'architecture (`sim/` et `data/` n'utilisent ni `Node`, ni `get_tree()`, ni `game/`) ; un test d'exemple ; script de démarrage des sessions cloud qui télécharge Godot 4.7.1 sans écran ; `CLAUDE.md` mis à jour (stack, architecture, commandes).
- **Hors périmètre :** toute logique de jeu, tout sprite affiché, l'export Android (M1), la suppression du code Phaser.
- **Terminé quand :** la scène s'affiche sur PC ; les tests passent en ligne de commande (`godot --headless …`).

### [ ] M1 — Première APK *(moitié de S16)*
- **Objectif :** export Android de la scène vide, installée sur le téléphone de Max.
- **Terminé quand :** l'APK tourne sur le téléphone.

### [ ] M2 — Données, carte, construire / détruire / trésor *(remplace S2, S3)*
- **Objectif :** `data/` recopié de `src/data/` ; carte ; construire, détruire, trésor, avec les raisons de refus.
- **Terminé quand :** les tests de `carte` et `ville` sont recopiés et passent.

### [ ] M3 — Rayons d'influence et évolution des maisons *(remplace S4, S5)*
- **Terminé quand :** les tests de `rayons` et `maisons` passent.

### [ ] M4 — Temps, impôts, blé *(remplace S6)*
- **Terminé quand :** les tests de `temps` passent **et** une partie de 12 mois donne exactement les mêmes chiffres qu'en TypeScript.

### [ ] M5 — Dépenses, famine, révolte *(remplace S10.1, partie simulation)*
- **Terminé quand :** les tests de `depenses` et `mecontentement` passent ; même comparaison sur 24 mois.

### [ ] M6 — Afficher la carte (sprites) et faire tourner le temps *(remplace S7)*
- **Terminé quand :** on voit les maisons évoluer sur PC et sur téléphone.

### [ ] M7 — Caméra : glisser, pincer, molette, limites *(remplace S8)*
- **Terminé quand :** la navigation est fluide sur le téléphone.

### [ ] M8 — Poser un bâtiment au doigt *(remplace S9)*
- **Objectif :** aperçu, valider, annuler, défaire, démolir.
- **Terminé quand :** on construit une ville au doigt sans erreur.

### [ ] M9 — Interface complète *(remplace S10 + écran de S10.1)*
- **Objectif :** barre du haut, menu par catégories, fiche d'info, vitesses, taux d'impôt, dépenses, mécontentement.
- **Terminé quand :** une partie se joue entièrement à l'écran.

### [ ] M10 — Contrôle de parité et suppression de Phaser
- **Objectif :** contrôle de parité, puis suppression de l'ancien code TypeScript ; `CLAUDE.md` et `ROADMAP.md` mis à jour pour de bon.
- **Terminé quand :** Max a rejoué 20 minutes sur l'APK et tout fonctionne comme avant.

> Ensuite la ROADMAP reprend **dans Godot** : S10.2, S10.3, S11… La S16 sera beaucoup plus courte (l'export Android est rodé en M1).

---

### [ ] S10.2 — Imprévus *(à faire dans Godot, après M10)*
- **Objectif :**
  - **Incendies** : chaque bâtiment a un risque d'incendie. Un puits, une
    fontaine ou la **rivière** à proximité réduit ce risque. Nouveau bâtiment
    **poste de vigiles** qui éteint les feux dans son rayon. Un feu non éteint
    détruit le bâtiment et peut s'étendre aux voisins.
  - **Crue de la rivière** : les fermes au bord de l'eau produisent plus, mais
    une crue peut les inonder (choix risque / récompense).
  - **Mauvaise récolte / sécheresse** : une année où les fermes produisent
    moins ; les réserves du grenier servent à tenir.
  - **Épidémie** dans un quartier dense sans thermes.
  - **Effondrement** des bâtiments trop vieux ou mal entretenus.
  - Le hasard passe par une seule petite fonction, pour que les tests soient
    reproductibles.
  - Chaque imprévu est annoncé à l'écran (message + case mise en évidence).
- **Hors périmètre :** animations et sons de feu (S14).
- **Terminé quand :** les tests couvrent chaque imprévu avec un hasard fixé ;
  en jouant, on a au moins une fois dû réagir à un incendie ou à une crue.

### [ ] S10.3 — Nuisances et main-d'œuvre
- **Objectif :**
  - **Nuisances** : une ferme, un grenier ou un marché trop près d'une
    habitation l'empêche de monter au-delà d'un certain niveau ; il faut séparer
    quartiers riches et quartiers de travail.
  - **Main-d'œuvre** : chaque bâtiment a besoin de travailleurs pour
    fonctionner ; trop de services pour trop peu d'habitants = services à l'arrêt.
  - La fiche d'info d'un bâtiment dit pourquoi il ne fonctionne pas ; celle
    d'une maison dit quelle nuisance la bloque.
- **Hors périmètre :** walkers, commerce (après la V1).
- **Terminé quand :** les tests couvrent les nuisances et le manque de
  travailleurs ; en jouant, on doit réfléchir à où placer les fermes et les marchés.

---

## Phase 3 — Le jeu

### [ ] S11 — Sauvegarde automatique
- **Objectif :** état complet en JSON, sauvegardé après chaque action et à chaque changement de mois ; restauré au lancement ; bouton Nouvelle partie. Le stockage passe par une seule petite fonction (elle sera remplacée en S16).
- **Hors périmètre :** plusieurs emplacements de sauvegarde.
- **Terminé quand :** on ferme l'onglet, on rouvre, la ville est identique.

### [ ] S12 — Scénario, victoire, défaite
- **Objectif :** objectif et condition de défaite selon `REGLES.md` ; écrans de victoire et de défaite. Revoir l'objectif (500 habitants est devenu trop facile, voir `TODO.md`) et vérifier que chaque défaite est vraiment possible depuis S10.1.
- **Hors périmètre :** plusieurs scénarios.
- **Terminé quand :** une partie complète se joue du début à la fin.

### 🔸 CHECKPOINT FUN n°2 — Test à 5 personnes *(pas une session Claude Code)*
Le jeu est complet du début à la fin, toujours en carrés gris. **Dernier moment pour s'arrêter avant d'investir dans l'habillage.**
- 5 personnes, sur **leur** téléphone, 10 minutes, **aucune explication**.
- Tu observes en silence et tu notes. **Ne demande jamais « tu as aimé ? »** : les gens sont polis, seul ce qu'ils font compte.
- Pour chaque testeur, trois cases :
  1. Il a compris seul comment faire évoluer une maison.
  2. Il a continué après les 10 minutes, ou relancé une partie sans qu'on le lui propose.
  3. Il a posé une question sur le jeu (« comment on a des villas ? »).
- **Au moins 3 testeurs sur 5 cochent la case 2 → Go**, Phase 4.
- **1 ou 2 sur 5 → Ajustement** des règles ou des contrôles, puis nouveau test avec 5 **autres** personnes.
- **0 sur 5 → Stop.** Publie-le tel quel sur itch.io pour avoir fini et publié un jeu, et n'y investis plus une heure.
- **Décision (à remplir) :** ______

---

## Phase 4 — Habillage

### [ ] S13 — Graphismes
- **Objectif :** remplacer les carrés par des sprites en vue de dessus **générés avec PixelLab** (choix fait avant la S4) ; un visuel par bâtiment et par niveau de maison ; une seule taille de case pour tous les sprites ; outil et licence notés dans `CREDITS.md`.
- **Hors périmètre :** animations, sons.
- **Terminé quand :** plus aucun carré de couleur à l'écran.

### [ ] S14 — Sons et retours visuels
- **Objectif :** sons de pose, de démolition, d'évolution ; petite animation quand une maison évolue ; musique d'ambiance libre de droits ; bouton couper le son.
- **Terminé quand :** chaque action importante a un retour visuel ou sonore.

### [ ] S15 — Écran titre et tutoriel
- **Objectif :** menu (Continuer / Nouvelle partie / Options) ; tutoriel guidé sur les premières actions (route, maison, puits, première évolution).
- **Terminé quand :** un nouveau joueur fait évoluer sa première maison sans aide extérieure.

---

## Phase 5 — Mobile

### [ ] S16 — Appli Android *(raccourcie : export déjà rodé en M1 ; Capacitor abandonné)*
- **Objectif :** emballage Capacitor ; orientation paysage verrouillée ; icône ; stockage de sauvegarde fiable sur téléphone ; génération de l'APK.
- **Terminé quand :** l'APK installé tourne sur le téléphone et la sauvegarde survit à la fermeture de l'appli.

---

## Après la V1 — interdit d'y toucher avant
Vue isométrique · walkers · commerce · dieux · armée · plusieurs scénarios / carrière · publication Play Store

*(Les incendies et effondrements ont été remontés dans la V1, en S10.2, par décision de Max après S9.)*
