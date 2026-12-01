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

## Migration Godot (voir MIGRATION_GODOT.md)

### [x] M0 — Installer Godot + GUT, structure `godot/`, test d'architecture
- **Fait :** GUT 9.7.1, dossiers `data/ sim/ game/ assets/ tests/`, 21 sprites copiés, test d'architecture, test d'exemple, `CLAUDE.md` mis à jour.

### [x] M1 — Première APK
- **Fait :** `godot/` (projet minimal, scène avec un texte, paysage), `export_presets.cfg` Android, APK de debug générée dans `builds/jeu.apk` (ignorée par git).
- **Vérifié par Max sur son téléphone.**

### [x] M2 — `data/` + carte + construire / détruire / trésor (S2, S3) — Opus / élevé
- **Fait :** les 7 fichiers de `data/` recopiés ; `sim/` : fiches (`Case`, `Carte`, `Ville`…) + `ReglesCarte`, `ReglesVille` ; tests `carte` (16) et `ville` (36) passent.
- **Écart avec le TypeScript :** case vide = `""` au lieu de `null` ; hors carte → `push_error` + `null` au lieu d'une erreur levée ; test « coordonnées non entières » retiré (impossible en GDScript typé).
### [x] M3 — Rayons d'influence + évolution des maisons (S4, S5) — Opus / élevé
- **Fait :** `ReglesRayons`, `ReglesMaisons` (évolution, population, diagnostic) ; tests `rayons` et `maisons` recopiés (test « case décimale » retiré, impossible en GDScript typé).
### [x] M4 — Temps, impôts, blé ; 12 mois identiques au TypeScript (S6) — Opus / élevé
### [x] M5 — Dépenses, famine, révolte ; 24 mois identiques (S10.1) — Opus / élevé
- **Fait (M4 + M5 ensemble, car le passage du mois a besoin de tout) :** `Hasard`, `ReglesDepenses`, `ReglesMecontentement`, `ReglesImprevus` (S10.2, ajoutée car déjà faite en TypeScript), `ReglesTemps` ; tests `hasard`, `depenses`, `temps`, `mecontentement`, `imprevus`, `rapidite` recopiés.
- **Parité :** `tests/test_parite_typescript.gd` joue 24 mois (crue, feux, épidémies, 3 taux d'impôt) : chiffres identiques au TypeScript, mois par mois.
- **Rapidité :** 65 ms par mois sur PC pour 590 habitants (calcul des rayons et des quartiers limité aux cases proches, même résultat).
### [x] M6 — Afficher la carte (sprites) et faire tourner le temps (S7) — Sonnet / élevé
### [x] M7 — Caméra : glisser, pincer, molette, limites (S8) — Sonnet / élevé
### [x] M8 — Poser un bâtiment au doigt (S9) — Opus / élevé
### [x] M9 — Interface complète (S10 + écran de S10.1) — Opus / élevé
- **Fait (M6 à M9 ensemble) :** `godot/game/` : carte dessinée avec les sprites (carré + lettre pour les 6 bâtiments sans image), temps qui passe (pause, ×1, ×2), caméra (glisser, pincer à deux doigts, molette, limites), construction au doigt (aperçu vert/rouge, Valider, Annuler, Retour, Démolir), barre du haut sur deux lignes (finances, tribut, imprévus), menu par catégories, fiche d'info, taux d'impôt.
- **Vérifié par Claude :** `godot/outils/capture.gd` joue des gestes au doigt et prend des captures d'écran ; APK de debug régénérée.
- **Écarts :** les coches ✓ ✗ et les symboles ⚠ 🔥 ↩ sont remplacés par des mots (absents de la police de Godot).
### [x] M10 — Contrôle de parité, suppression de l'ancien code Phaser — Sonnet / moyen
- **Fait :** Max a rejoué sur l'APK : tout marche. Supprimés : `src/`, `public/`, `index.html`, `package.json`, `package-lock.json`, `tsconfig.json`, `vite.config.ts`. `CLAUDE.md`, `README.md`, `REPRISE.md` et cette ROADMAP passés à Godot pour de bon.

> **Note :** les sessions S1 à S10.2 ci-dessous ont été faites en TypeScript puis
> refaites dans Godot (M0 à M9). Leurs textes parlent encore de `src/`, Phaser
> ou `npm` : c'est l'historique. À partir de S10.3, tout se fait dans `godot/`.

*(Détails : `MIGRATION_GODOT.md` §5. Les sessions S10.2 et suivantes se feront dans Godot, après M10.)*


---

## Habillage avancé (décidé par Max le 2026-10-06, après la migration)

Max trouve le jeu « figé » et « trop vu du dessus ». Pas de crédits PixelLab
pour refaire les images : on fait avec les images actuelles.

### [x] S13.0 — Animations et vue plongée (sans nouvelles images)
- **Fait :** vue plongée (« fausse 3/4 ») : sol aplati à 75 %, bâtiments debout qui dépassent sur la rangée de derrière, avec une ombre ; eau qui ondule ; vraies flammes et fumée sur les bâtiments en feu ; ruines noircies et fumantes après un incendie, un effondrement ou une émeute ; fermes inondées les pieds dans l'eau ; poussière à chaque construction ou démolition ; rebond et étincelles quand une maison monte de niveau ; bouton « Aide » (mini tuto « Que faire quand… ») ; fonds blancs des images retirés.
- **Toujours après la V1 :** la vraie vue isométrique (il faudrait refaire toutes les images).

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
- **2 oui → Ajustement** : une session qui ne modifie **que** `REGLES.md` et `godot/data/` (coûts, rayons, délais), puis tu rejoues 20 minutes. Deux ajustements maximum ; toujours 2 oui après → Stop.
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

### [x] S10.2 — Imprévus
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

### [x] S10.3 — Nuisances et main-d'œuvre
- **Fait (dans Godot) :** valeurs dans `REGLES.md` section 12 (proposées par Claude, validées par Max) ; `ReglesMainDOeuvre` (répartition par priorité, bâtiments à l'arrêt), nuisances dans `ReglesMaisons` ; 32 nouveaux tests (257 en tout) ; barre du haut « Travailleurs utilisés / disponibles », bâtiments à l'arrêt grisés, fiches qui expliquent (« À L'ARRÊT », « BLOQUÉE au niveau… ») ; deux rubriques de plus dans l'Aide.
- **Note :** la ville d'essai des tests ignore la main-d'œuvre (sauf dans ses propres tests), comme elle ignore déjà le trésor de départ ; le contrôle de parité sur 24 mois a été mis à jour exprès.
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

### [x] S11 — Sauvegarde automatique
- **Fait :** `sim/sauvegarde.gd` (ville ⇄ JSON, avec contrôle strict : une sauvegarde abîmée est refusée) ; `game/stockage.gd` (fichier `user://sauvegarde.json`, écriture sûre via un fichier temporaire) ; sauvegarde après chaque action, chaque mois et quand l'appli passe en arrière-plan ; reprise au lancement ; bouton « Nouvelle partie » (deux touchers) dans l'Aide ; 28 nouveaux tests (285 en tout) ; `outils/verifier_sauvegarde.gd`.
- **Pas sauvegardé (choix) :** la liste du bouton « Retour » et le hasard.
- **Objectif :** état complet en JSON, sauvegardé après chaque action et à chaque changement de mois ; restauré au lancement ; bouton Nouvelle partie. Le stockage passe par une seule petite fonction (fichier dans `user://`, qui marche aussi sur le téléphone).
- **Hors périmètre :** plusieurs emplacements de sauvegarde.
- **Terminé quand :** on ferme le jeu, on le relance, la ville est identique.

### [x] S12 — Scénario, victoire, défaite
- **Fait :** valeurs dans `REGLES.md` section 13 (mesurées avec un joueur automatique, puis validées par Max) : victoire à **1 500 habitants** (vérifiée à la fin de chaque mois), défaites par la dette, par le temps (fin de l'an 10) et **ville vidée** (nouveau) ; la victoire passe en premier ; « Continuer à jouer » (partie libre) ; `ReglesScenario`, `DonneesScenario`, écran de fin (`game/fin_de_partie.gd`), objectif dans la barre du haut (alerte les 12 derniers mois), rubrique dans l'Aide ; la fin est sauvegardée (l'écran réapparaît au relancement ; les anciennes sauvegardes restent lisibles) ; 32 nouveaux tests (317 en tout), dont une vraie partie qui monte jusqu'à la victoire ; `outils/simuler_partie.gd` (équilibrage).
- **Titres Consul / Préteur / Édile :** abandonnés (Max : pas utile).
- **Objectif :** objectif et condition de défaite selon `REGLES.md` ; écrans de victoire et de défaite. Revoir l'objectif (500 habitants est devenu trop facile, voir `TODO.md`) et vérifier que chaque défaite est vraiment possible depuis S10.1.
- **Hors périmètre :** plusieurs scénarios.
- **Terminé quand :** une partie complète se joue du début à la fin.

### [x] S12.1 — Premiers pas : le tutoriel du début *(décidée par Max le 2026-10-07)*
- **Pourquoi :** Max a joué 2 minutes : tous ses bâtiments étaient à l'arrêt ou en feu, sans savoir pourquoi. Un joueur automatique débutant a montré la chaîne : bâtiments posés sans habitants → pas de travailleurs → grenier à l'arrêt → famine → émeute. **Décision de Max : on commence toujours sans rien** (pas de tentes de départ), et on ajoute un tutoriel.
- **Objectif :** un tutoriel guidé qui enseigne la bonne manière de commencer (route, maisons, puits, ferme et grenier, patience, marché, première évolution, conseils), avec le nombre d'avancement, « Passer l'étape » et « Quitter » ; il se lance à la toute première partie, reste dans la sauvegarde, et se relance depuis l'Aide.
- **Hors périmètre :** écran titre (S15), changement de règles, surbrillance des boutons.
- **Terminé quand :** les étapes suivies à la lettre donnent une ville qui tient 3 ans (vérifié par un test), et le tutoriel s'affiche et avance sur l'écran.
- **Fait :** 10 étapes (accueil, route, maisons, puits, ferme et grenier, patience, marché, vigiles, première évolution, conseils) qui avancent toutes seules quand le joueur a fait ce qu'on demande ; compteur « Posés : 4 / 6 » ; « Passer l'étape », « Quitter le tutoriel », « Réduire » (la bulle se replie pour voir la carte, texte défilant, jamais cachée par le menu) ; la toute première partie démarre en pause avec le tutoriel, qui ne revient pas ensuite (fichier « déjà vu ») ; « Revoir le tutoriel » dans l'Aide ; l'étape est sauvegardée (`sim/regles_tuto.gd`, `data/donnees_tuto.gd`, `game/tutoriel.gd`) ; 25 nouveaux tests (342 en tout).
- **Mesuré :** l'ouverture enseignée (avec vigiles, ferme et grenier à 3 cases des maisons) tient 3 ans dans **17 parties sur 20** avec le vrai hasard ; sans vigiles, seulement 6 sur 20.

### [x] S12.2 — Pas d'incendie la 1re année *(décidée par Max le 2026-10-07)*
- **Fait :** aucun nouveau départ de feu en l'an 1 (REGLES.md 11.1, `DERNIERE_ANNEE_SANS_INCENDIE`) : les vigiles coûtent cher au début. Parité TypeScript remise à jour exprès.

### [x] S12.3 — Interface plus compacte *(décidée par Max le 2026-10-07)*
- **Pourquoi :** Max : « les HUD sont trop gros et prennent trop de place ».
- **Fait :** barre du haut de 68 à 46 points (boutons de 26, textes de 11 à 12 points), barre du bas de 52+52 à 34+40, boutons Valider/Annuler plus petits, fiche d'info et bulle du tutoriel plus étroites ; les alertes (famine, feu, émeute…) passent en premier dans la 2e ligne pour ne jamais être coupées. Tailles dans `game/affichage.gd` (faciles à retoucher).

### [x] S12.4 — Poser plusieurs routes ou maisons à la fois *(décidée par Max le 2026-10-07)*
- **Fait :** bouton « Tracer » (visible avec une route ou une maison en main) : un glissé au doigt trace une ligne (routes) ou un rectangle (maisons) ; aperçu vert/rouge, prix total, « Valider » pose tout, « Retour » défait tout le lot d'un coup (`sim/regles_trace.gd`, `ReglesVille.construire_en_serie`, `data/donnees_trace.gd`, `ActionAnnulable.lot`) ; deux doigts = pincement comme avant ; texte ajouté au tutoriel et à l'Aide ; 17 nouveaux tests.

### [x] S12.5 — Interface allégée : moins d'infos d'un coup *(décidée par Max le 2026-10-07)*
- **Pourquoi :** Max : sur téléphone, l'écran risque de surcharger le joueur ; l'aide et le tutoriel doivent être réduits de base.
- **Fait :** la bulle du tutoriel est réduite de base (languette « Tuto 3/10 · touchez », un toucher l'ouvre, « Réduire » la referme) ; le bouton « Aide » du menu du bas devient un petit « ? » en haut à droite (le menu du bas ne garde que les catégories) ; la barre du haut n'a plus qu'une ligne (28 points), et la ligne des détails (objectif, mécontentement, travailleurs, entretien, tribut) se pose par-dessus la carte seulement en cas d'alerte ou quand on touche la date ; l'Aide a des textes et des boutons plus petits, avec une rubrique « Les barres ».

### [x] S12.6 — Barres de chargement des dangers *(décidée par Max le 2026-10-07)*
- **Fait :** sous la barre du haut, de petites jauges (`game/jauges_de_danger.gd`) pour ce qui monte peu à peu : mécontentement (trait blanc au seuil de refus de l'impôt), famine, dette ; elles n'apparaissent qu'au-dessus de zéro et passent du jaune au rouge. Pas de jauge pour les aléas (feu, crue…).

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
- **Décision :** *Go* (Max, 2026-10-20 : « checkpoint OK »). On passe à la Phase 4 (S13 graphismes).

---

## Phase 4 — Habillage

### [x] S13 — Graphismes
- **Objectif :** remplacer les carrés par des sprites en vue de dessus **générés avec PixelLab** (choix fait avant la S4) ; un visuel par bâtiment et par niveau de maison ; une seule taille de case pour tous les sprites ; outil et licence notés dans `CREDITS.md`.
- **Hors périmètre :** animations, sons.
- **Terminé quand :** plus aucun carré de couleur à l'écran.
- **Fait (2026-10-20) :** les 6 bâtiments qui restaient en carrés (petit autel, bassin, bains, forum, odéon, vigiles) sont dessinés en pixel art **par du code** (`godot/outils/dessiner_sprites.py`, même vue 3/4 et même palette que les images PixelLab), sur décision de Max (« si ça ne me va pas je ferai PixelLab ») ; un test vérifie que chaque bâtiment, niveau et terrain a son image 32 × 32 (`tests/test_images.gd`) ; `CREDITS.md` créé (licence PixelLab à vérifier par Max) ; capture « bâtiments dessinés en S13 » ajoutée à `outils/vitrine.gd`.

### [x] S14 — Sons et retours visuels
- **Objectif :** sons de pose, de démolition, d'évolution ; petite animation quand une maison évolue ; musique d'ambiance libre de droits ; bouton couper le son.
- **Terminé quand :** chaque action importante a un retour visuel ou sonore.
- **Fait (2026-10-20) :** 8 bruitages et une musique d'ambiance (lyre et bourdon, 32 s en boucle) **fabriqués par synthèse** (`godot/outils/creer_sons.py`, Python standard, aucun droit à payer) dans `godot/assets/sons/` ; `game/sons.gd` les joue : clic des boutons, pose (y compris en série), démolition, montée de niveau, départ de feu, destructions, alerte (début de famine, émeute), victoire et défaite ; bouton « Son : oui / non » dans l'Aide, retenu entre les parties (`user://son_coupe`). L'animation de montée de niveau existait déjà (rebond et étincelles, S13.0).

### [x] S15 — Écran titre et tutoriel
- **Note :** le tutoriel guidé du début est déjà fait (S12.1) ; reste l'écran titre et, si utile, la surbrillance des boutons du menu.
- **Objectif :** menu (Continuer / Nouvelle partie / Options) ; tutoriel guidé sur les premières actions (route, maison, puits, première évolution).
- **Terminé quand :** un nouveau joueur fait évoluer sa première maison sans aide extérieure.
- **Fait (2026-10-20) :** écran titre au lancement de l'appli (`game/ecran_titre.gd`) : nom du jeu, « Continuer » s'il y a une partie, « Nouvelle partie » (toucher deux fois pour effacer) ou « Jouer » la première fois, « Son : oui / non » ; le temps est arrêté derrière ; il ne revient pas après « Nouvelle partie ». Pas de menu « Options » à part : le seul réglage est le son, présent sur l'écran titre et dans l'Aide. Le nom du jeu est provisoire (« Jeu romain », `Affichage.NOM_DU_JEU`) : **à choisir par Max**. Le tutoriel guidé était fait en S12.1 ; la surbrillance des boutons reste dans `TODO.md`.

---

## Phase 5 — Mobile

### [ ] S16 — Appli Android — *mise de côté, remplacée par le pivot PC (2026-11-05)*
- **Objectif :** (l'export Android est déjà rodé depuis M1) icône de l'appli ; orientation paysage verrouillée ; vérifier que la sauvegarde survit sur le téléphone ; APK finale signée.
- **Terminé quand :** l'APK installé tourne sur le téléphone et la sauvegarde survit à la fermeture de l'appli.
- **En cours (2026-10-20) :** icône faite (le temple du jeu sur un fond sable et terre cuite, `godot/outils/creer_icone.py`, icône classique et adaptative Android) ; paysage déjà verrouillé (`window/handheld/orientation=0`). **Reste, avec Max :** tester sur le téléphone que la sauvegarde survit à la fermeture, et créer la clé de signature de l'APK finale (décision de Max : où la ranger, car la perdre empêche toute mise à jour sur le Play Store).

---

## Pivot PC (décidé par Max le 2026-11-05)

Le jeu passe de « téléphone » à « PC Windows ». Brief détaillé : `SESSION_NUIT_PC.md`.
Travail sur la branche `pc` ; l'état mobile est l'étiquette `mobile-final`.
Les idées de `IDEES_MECANIQUES.md` restent **en réserve** jusqu'à la fin de P6.

| # | Session | Contenu |
|---|---|---|
| P0 | Cadrage | Étiquette `mobile-final`, branche `pc`, docs |
| P1 | Projet PC | Résolution, rendu, échelle de l'interface, export Windows |
| P2 | Souris et clavier | Remplacer le tactile |
| P3 | Interface PC | Barre sur une ligne, panneau de construction, infobulles, raccourcis |
| P4 | 🔸 Banc d'essai du style | 6 à 8 images par IA côte à côte ; Max décide |
| P5 | Vraie isométrie | Grille ↔ écran, ordre de profondeur, clic sur la bonne case |
| T1 | Rethème « royaume des morts » | Textes affichés seulement (`BRIEF_THEME_MORTS.md`) ; avant P6 |
| P6 | Production des images | 22 sprites en gravure (`PROMPTS_IMAGES.md`) + sol dessiné par le code ; filtre lissé |

- [x] **P0 — Cadrage** *(2026-11-05)* : branche `pc`, étiquette `mobile-final`, `CLAUDE.md`, `README.md`, `REPRISE.md`, `ROADMAP.md`, `JOURNAL_NUIT.md`.
- [x] **P1 — Projet PC** *(2026-11-05)* : base 1920×1080, fenêtre 1280×720 redimensionnable, rendu `gl_compatibility`, `Affichage.ECHELLE_INTERFACE` (3,0), export Windows (`builds/jeu.exe`).
- [x] **P2 — Souris et clavier** *(2026-11-05)* : un clic pose (aperçu qui suit le curseur), glisser le clic gauche trace routes et parcelles, clic droit annule, glisser au clic droit ou molette déplace la carte, molette = zoom au curseur, raccourcis clavier (`game/raccourcis.gd`). Plus de Valider / Annuler / Tracer.
- [x] **P3 — Interface PC** *(2026-11-05)* : barre du haut sur une ligne (date, deniers, habitants, blé, tribut, imprévus) avec les détails au survol ou au clic de la date ; infobulles sur les bâtiments du menu et sur les cases de la carte ; fiche au clic droit ; échelle de l'écran 2,25 ; Aide et tutoriel réécrits pour la souris et le clavier.
- [x] **P3 bis — Préparer P4** *(2026-11-05)* : `STYLE.md` (modèle à compléter), section « Banc d'essai P4 » dans `PROMPTS_IMAGES.md`, fiche ci-dessous. Aucune image générée.

### 🔸 P4 — Banc d'essai du style
- Max génère les 8 images du banc d'essai (herbe, route, tente, maison, villa, temple, marché, ferme) avec l'outil de son choix (Scenario : voir `BRIEF_SCENARIO.md`), les compare côte à côte, puis remplit `STYLE.md`.
- **Décision :** Style validé, à recadrer (Max, 2026-11-05) : le style peint et lisse est bon ; ferme, marché, villa et temple sont à regénérer plus compacts (1 case) ; le sol sera dessiné par le code ou regénéré plat. Détail : `JOURNAL_SCENARIO.md`.
- **Décision (suite, 2026-11-06) :** monde = **royaume des morts**, style = **gravure** (`STYLE.md`, `THEME_MORTS.md`). Reste : tour 4 (maison recadrée, temple, marché, ferme), puis T1, puis P6.
- [x] **P5 — Vraie isométrie** *(2026-11-05)* : cases en losanges 2:1, sol dessiné par le code (textures actuelles plaquées sur les losanges), bâtiments dessinés du fond vers l'avant, clic exact sur le losange visé, aperçus et sélection en losanges. Images pixel art inchangées jusqu'à P6.
- [x] **T1 — Rethème « royaume des morts »** *(nuit du 2026-11-06, Max n'a pas encore relu une partie)* : changer les **textes affichés** (data, game, messages de sim, vocabulaire de `REGLES.md`) selon `THEME_MORTS.md`, sans toucher aux chiffres ni aux identifiants. Brief : `BRIEF_THEME_MORTS.md`. **Terminé quand** les tests passent, plus aucun mot de Rome ne reste à l'écran et Max a relu une partie.
- **Nuit 2 (2026-11-06, faite) :** `SESSION_NUIT_2.md` : T1 sur `pc` ; tour 4, production des 22 sprites (Scenario, 36 images, 72 crédits), intégration, sol par le code et peaufinage sur `pc-gravure` (392 tests). Max juge : `JOURNAL_NUIT_2.md`.
- **P6 en attente :** Max prendra Scenario Starter (15 $, en mensuel) au moment de P6 ; tour 4 d'abord (`BRIEF_SCENARIO.md`).

---

## Glow up n°2 (décidé par Max le 2026-11-07, branche `pc-gravure`)

Un chantier à la fois, réflexion poussée, validation de Max avant le suivant.
Aucune règle de jeu ne change : tout est de l'affichage (`godot/game/`).

| # | Chantier | Contenu |
|---|---|---|
| G1 | Moins de cubes | Sol sans quadrillage, chemins en sable des âmes, fleuve laiteux, parcelles en terre retournée, taille des maisons selon le niveau |
| G2 | Aléas | Les cinq imprévus mis en scène (feu d'âme, débordement, offrandes gâtées, contagion, éboulement), halo au sol |
| G3 | Bâtiments | Variantes et silhouettes des bâtiments qui n'en ont pas |
| G4 | Ambiances | Lumière, météo, fleuve vivant, horizon |
| G5 | Sons et musiques | Pistes et bruitages proposés via Scenario, choisis à l'écoute avec Max. **Mission audio (2026-11-17, branche `audio`)** : identité sonore complète par synthèse (musique générative, ambiance en couches, 13 bruitages, bus et curseur Musique) . Après écoute : musique trop plate → **4 morceaux Lyria 3.5** (titre, ville calme / vivante / en crise, 64 crédits) qui suivent l'humeur de la ville ; à réécouter en jeu par Max (`BILAN_AUDIO.md` §9) |
| G6 | Nouveautés visuelles | Liste d'idées proposée à Max |

- [x] **G1 — Moins de cubes** *(2026-11-07, validé par Max)* — Opus / élevé. Conception : `docs/superpowers/specs/2026-11-07-moins-de-cubes-design.md`. **Terminé quand** Max a vu les captures avant / après, les tests passent et le joueur automatique donne les mêmes 10 ans.
- [x] **G2 — Aléas** *(2026-11-07, validé par Max)* — Opus / élevé. Conception : `docs/superpowers/specs/2026-11-07-g2-aleas-design.md` ; plan : `docs/superpowers/plans/2026-11-07-g2-aleas.md`. **Terminé quand** Max a vu les captures de chaque aléa, les tests passent et le joueur automatique donne les mêmes 10 ans.
- [x] **G3 — Bâtiments** *(2026-11-07, validé par Max)* — Opus / élevé. Conception : `docs/superpowers/specs/2026-11-07-g3-batiments-design.md` ; plan : `docs/superpowers/plans/2026-11-07-g3-batiments.md`. Tout reste dans une case (Max). **Terminé quand** Max a choisi les images, elles sont dans le jeu, les tests passent et la simulation est identique.
- [x] **G4 — Ambiances** *(2026-11-07, validé par Max)* — Opus / élevé. Conception : `docs/superpowers/specs/2026-11-07-g4-ambiances-design.md` ; plan : `docs/superpowers/plans/2026-11-07-g4-ambiances.md`. **Terminé quand** Max a vu les captures des lumières et des météos, les tests passent et la simulation est identique.
- [x] **Poser mieux** *(2026-11-08, à valider par Max à l'œil)* — Sonnet / moyen. Test des skills `game-feel` et `godot-tweening` : la pose étire puis écrase le bâtiment, la poussière et l'anneau partent à l'impact, une pose en série se décale case par case. Affichage seulement (`effets_de_la_carte.gd`, `dessin_de_la_carte.gd`) ; tests dans `test_pose_animee.gd`.

---

## Refonte visuelle (décidée par Max le 2026-11-09)

### [x] Nuit 3 — Refonte visuelle complète : `SESSION_NUIT_3.md` *(faite la nuit du 2026-11-09, à juger par Max : `JOURNAL_NUIT_3.md`)*
- **Pourquoi :** après la nuit 2, Max garde les bâtiments Scenario mais juge tout le reste « moche,
  terne, pas donne envie de jouer » (HUD hors thème, bâtiments collés, pas de couleur, ville statique).
- **Contenu :** HUD thématique (barre du haut, HUD compact : mini-carte en bas à gauche, onglets et plateau de
  bâtiments en bas, objectifs, informations, journal ; références dans docs/references/), palette v2 colorée, socles par catégorie, décor entre les bâtiments,
  vie (flammes, fumées, âmes, barques), retours (chiffres flottants, effets, sons de synthèse),
  écran titre. Références : SimCity (énergie), organisation générale des city-builders (règle 8).
- **Méthode :** 7 h autonomes, branche `pc-refonte`, grille de revue notée avant / après,
  tags `refonte-R1` à `R4`, Max juge et fusionne.
- **Terminé quand :** grille ≥ 18/22, tests au vert, simulation 10 ans identique, Max a joué et décidé.
- **Décision de Max (2026-11-10) :** « déjà une belle refonte » ; des retouches suivront. Fusion dans `pc` pas encore décidée.

### [ ] Session Steam de test — App ID 480 *(demandée par Max le 2026-11-09, après la nuit 3)*
- **But :** lancer le jeu depuis Steam et tester les fonctions Steam (succès, sauvegardes dans le nuage) avec l'identifiant de test de Valve, sans payer.
- **Avant :** Max télécharge GodotSteam (version compatible Godot 4.7.1, à vérifier) dans `godot/addons/` ; accord sur la nouvelle dépendance (règle 5) donné le 2026-11-09.
- **Terminé quand :** le jeu se lance depuis Steam avec `steam_appid.txt` = 480 et un succès de test se débloque ; les tests passent sans Steam ouvert.
- **Décision de Max :** *(à remplir)*

## Phase 6 — Un écran plus simple (décidé par Max le 2026-11-02)

Max trouve le jeu « trop niche » : dès le début, trop de choses à l'écran.
Conception : `docs/superpowers/specs/2026-11-02-ecran-plus-simple-design.md`.
À faire **après la fin de S16**. Exécution choisie par Max : **Native**
(Claude code chaque tâche du plan, puis une relecture de toute la session à la fin).

### [ ] S17 — Bâtiments sous cadenas — Opus / élevé
- **Objectif :** au départ, seuls Route et Maison ; les autres bâtiments s'ouvrent selon le plus haut niveau d'habitation atteint (nouvelle section 14 de `REGLES.md`).
- **Plan :** `docs/superpowers/plans/2026-11-02-s17-batiments-sous-cadenas.md`
- **Terminé quand :** une nouvelle partie montre les catégories « (fermé) » sauf Base ; poser une maison ouvre Vivres, Santé et Sécurité avec une annonce ; le tutoriel se joue jusqu'au bout ; le joueur automatique gagne encore.

### [ ] S18 — Barre du haut allégée — Opus / élevé
- **Objectif :** une seule ligne (date, deniers, habitants/objectif, vitesse, Menu) ; impôt, Retour, Aide et détails dans le Menu ; pré-alertes et alertes seulement quand il le faut (`REGLES.md` 10.8, 12.3, 13.6 réécrits).
- **Plan :** `docs/superpowers/plans/2026-11-02-s18-barre-du-haut-allegee.md`
- **Terminé quand :** en début de partie, la barre ne montre que la ligne principale ; le tribut, l'impôt, les travailleurs et les dépenses réapparaissent seuls avant de devenir un danger.

### 🔸 CHECKPOINT FUN n°3 — L'écran est-il plus clair ?
- Max joue une partie (et la fait essayer à quelqu'un qui ne connaît pas le jeu, si possible).
- **Décision :**

## Optimisation (demandée par Max le 2026-11-11)

Hors des phases : rendre le jeu plus fluide et le code plus propre, sans changer ni règle, ni chiffre, ni image.
Un chantier à la fois, mesuré avant et après avec `outils/mesure_detail.gd` (carte pleine, 1920×1080).

### [x] O1 — Performance de l'affichage — Fable / moyen
- **Fait :** les images des bâtiments et du décor sont réunies dans une seule texture (`game/atlas_des_images.gd`) ; le dessin des bâtiments est préparé une fois par changement de ville ; le calque des effets ne garde plus d'anneaux de pose invisibles.
- **Mesure (carte seule) :** de 1155 à 196 appels de dessin, image médiane de 6,3 à 3,0 ms. Avec l'interface : de 8,2 à 6,0 ms.
- **À-coup au clic :** un changement de ville (`dessin.rafraichir()`) passe de 30 à 19 ms sur carte pleine (lecture directe des cases, rien de recalculé pour une case inchangée).
- **Reste, vu en passant :** l'interface fait 447 appels de dessin (dont 227 pour la barre du haut) ; la préparation des fiches des bâtiments pèse encore 6 ms.

### [x] O2 — Performance de la simulation — Fable / moyen
- **Fait :** les services et les nuisances de toute la ville sont calculés en un seul passage (`ReglesRayons.couverture_de_la_ville`, `ReglesMaisons.rangs_permis_par_les_nuisances`) au lieu d'être recherchés autour de chaque maison ; épidémies, feux et contact avec un chemin allégés. Aucune règle ni chiffre ne change.
- **Mesure (`outils/mesure_sim.gd`, carte pleine) :** un mois de jeu environ 23 fois plus rapide (341 ms au calme avant ; 2667 -> 116 ms mesurés machine chargée). À remesurer au calme en O4.
- **Preuve :** `tests/test_couverture_de_la_ville.gd` compare les deux calculs sur toutes les cases ; la partie automatique de 10 ans donne un résultat identique avant et après.
- **Reste, vu en passant :** la sauvegarde en texte coûte environ 10 ms à chaque clic sur carte pleine.

### [x] O3 — Nettoyage du code — Opus / moyen
- **Fait (2026-11-11) :** code mort retiré (3 fonctions, 5 déclarations) ; `dessin_de_la_carte.gd` découpé (1265 → 880 lignes) en `decor_du_sol.gd` (petit décor cuit avec le sol) et `batiments_de_la_carte.gd` (fiches et dessin des bâtiments) ; `scene_jeu.gd` allégé du tableau de bord (`tableau_de_bord.gd`). Aucun changement visible (photo comparée), 566 tests.
- **Reste, si on y tient :** `scene_jeu.gd` (≈ 1190 lignes) mêle encore souris/clavier et construction de l'interface ; les séparer demanderait de revoir les liens entre la scène et ses panneaux (gros chantier, peu de gain pour le joueur).

### [x] O4 — Bilan — 2026-11-11, machine au calme, carte 48 × 48 entièrement bâtie (1912 cases)
- **Affichage :** image médiane 3,3 ms (≈ 300 i/s), 95e centile 6,7 ms ; 651 appels de dessin ; carte graphique 2,2 ms. (Le « pire » de 1,3 s est l'outil lui-même, qui chronomètre 20 rafraîchissements pendant la mesure.)
- **Un changement de ville (clic) :** 31,6 ms sur carte pleine (beaucoup moins en partie réelle).
- **Un mois de jeu :** 33 ms (imprévus 13 ms, évolution des maisons 8,6 ms). Sauvegarde 13 ms, lecture 32 ms.
- **Pour aller plus loin :** l'à-coup du clic (31 ms) se réduirait en ne recalculant que les cases modifiées.

### [x] V1 — Bâtiments aérés — Fable / moyen
- **Fait :** bâtiments dessinés à 85 % de leur case (réglage « B » choisi par Max), zoom de départ et zoom maximal rapprochés, bordure sombre le long des chemins. Affichage seul, aucune règle touchée.

### [x] V2 — Une vraie grande carte (48 × 48) — Fable / moyen
- **Fait :** carte de départ 48 × 48 (`REGLES.md` section 1) : l'ancienne carte 32 × 32 est restée telle quelle dans le coin nord-ouest (tests et équilibrage inchangés), la nouvelle terre s'étend à l'est et au sud avec un lac, un bras du fleuve et des massifs de rochers. Version de sauvegarde 2 : les anciennes parties sont refusées.
- **Mesure (ville pleine, 1912 bâtiments) :** image médiane 3 ms, changement de ville 31 ms, un mois de jeu 34 ms.
- **Reste :** objectifs à réajuster en session d'équilibrage (la place a plus que doublé).

### [x] V3 — Un menu principal vivant — Fable / moyen
- **Fait :** l'illustration est gardée et s'anime (aurore qui ondule, lanternes qui vacillent, eau qui scintille) ; la colonne devient une stèle gravée, une icône par bouton, entrée en scène des boutons l'un après l'autre, résumé de la partie avec le trésor, fondu avec plongée dans l'image en lançant la partie. Outil `outils/photo_du_menu.gd`.
- **Non fait :** un titre en lettres ornées (demande une nouvelle police, donc l'accord de Max).

### [x] V4 — Un cran au-dessus (carte blanche de Max) — Fable / moyen
- **Fait :** ombres portées des bâtiments (leur silhouette couchée au sol), bâtiment survolé agrandi et éclairci, plongée de la caméra en quittant le menu ; menu : profondeur à la souris, reflet qui traverse le titre, boutons qui grossissent au survol, étoiles filantes.
- **À juger en jeu par Max :** le dosage des animations (non visible sur capture).

### [x] V5 — Nouvelles images (Scenario) — Fable / moyen
- **Fait :** le passeur du fleuve est une vraie gravure (`godot/assets/vie/passeur.png`) ; les 22 bâtiments de base sont redessinés avec plus de détail (pierres taillées, tuiles, lanternes, accessoires), préparés par `outils/preparer_sprites.py`.
- **Variantes :** les `_2` sont le même dessin retourné (voir `TODO.md`). Anciennes images gardées dans `assets_ia/proposes_avant_v5/`.
- **Crédits :** 51 dépensés (plafond de 50, dépassement de 1 autorisé par Max pour finir le bassin) pour 24 images.
- **Lore :** le Passeur remplace le débordement du fleuve (fin de `THEME_MORTS.md`) ; textes et mise en scène à faire en session de rethème (`TODO.md`).

## Contenu (demandé par Max le 2026-11-12)

Max : « améliorer le jeu, pas seulement le visuel mais le contenu aussi ». Dix points relevés (règles, 55 captures,
partie automatique), traités **un à la fois, par ordre de priorité**.

### [x] C1 — Un joueur automatique qui sait jouer — Opus / élevé
- **Pourquoi :** l'ancien joueur automatique (`outils/simuler_partie.gd`) n'a pas de gardiens : sa ville brûle à l'an 2
  et finit à 70 âmes. Il ne dit donc pas si le jeu est gagnable. Il est gardé tel quel (même résultat qu'avant) comme
  point de comparaison « rien n'a changé ».
- **Fait :** `outils/simuler_partie_prudente.gd` joue plusieurs parties de 10 ans (`-- --parties 20`, `-- --detail`).
  Il pose des gardiens, reconstruit ce qui est détruit, attend d'avoir les travailleurs, met le sacrifice de côté et
  baisse l'impôt quand la ville gronde. Plan de ville partagé : `outils/plan_du_joueur.gd`. Aucune règle touchée.
- **Mesure (20 parties) :** 20 victoires sur 20, **entre l'an 3 mois 11 et l'an 5 mois 1** (médiane : an 4 mois 4),
  pic d'environ **7 900 âmes** (objectif : 1 500), en ne bâtissant que l'ancien coin 32 × 32 de la carte.
- **Ce que ça apprend (à décider par Max, session d'ajustement) :**
  1. L'objectif de 1 500 âmes est atteint en moins de la moitié du temps, et la ville peut en loger cinq fois plus.
  2. À partir de l'an 5 le trésor dépasse 15 000 oboles et ne sert plus à rien.
  3. Les 6 ans qui suivent la victoire n'ont plus d'enjeu.
- **Limite de l'outil :** il n'a que 30 jardins dans son plan, donc sa ville manque d'offrandes après l'an 5
  (mécontentement de 60 à 90). C'est une limite du joueur automatique, pas une règle.

### [x] C2 — Objectif relevé à 5 000 âmes (session d'ajustement) — Opus / moyen
- **Décision de Max (2026-11-12) :** 5 000 âmes au lieu de 1 500. La date limite, les défaites et le sacrifice ne changent pas.
- **Fait :** `REGLES.md` (13.2, 13.6, nouvelle 13.7 avec les mesures) et `data/donnees_scenario.gd`. Les tests du
  scénario suivent le nouveau chiffre (la « vraie partie » bâtit 84 maisons au lieu de 26).
- **Mesure (20 parties) :** 20 victoires sur 20, entre l'an 5 mois 2 et l'an 6 mois 5 (médiane : an 5 mois 6).
- **À juger par Max en jouant :** un humain est plus lent que le joueur automatique ; si l'an 10 arrive trop vite,
  redescendre vers 4 000.

### [x] C3 — Sauvegarde illisible : prévenir au lieu d'écraser — Opus / moyen
- **Fait (2026-11-12) :** si la partie enregistrée ne se relit pas (fichier abîmé ou ancienne version), une copie est
  gardée dans `user://sauvegarde_abimee.json` et le journal le dit au joueur. L'écriture ne peut plus perdre
  l'ancienne sauvegarde quand le remplacement échoue. `game/stockage.gd`, `game/scene_jeu.gd`, 2 tests (568 en tout).
- **Vu en passant :** les messages perdus en ×2 (TODO) étaient déjà réglés par le journal de la nuit 3.
- **Pas vérifié à la main :** le message à l'écran (à voir en abîmant exprès le fichier).

### [x] C4 — L'audit du Roi Sans-Tête — Opus / élevé
- **Décision de Max (2026-11-12) :** proposition de `REGLES.md` section 14 validée telle quelle.
- **Fait :** chaque année, pendant l'avertissement du sacrifice, un bouton du panneau des objectifs change la
  déclaration (Honnête / Arrangée / Truquée) ; contrôle tiré au mois 12, amende, mécontentement ; le journal
  annonce le résultat ; l'Aide l'explique ; la déclaration est sauvegardée (les parties déjà enregistrées se relisent).
  `data/donnees_economie.gd`, `sim/regles_depenses.gd`, `sim/regles_temps.gd`, `game/panneau_objectifs.gd`.
- **Tests :** `tests/test_audit.gd` (13) et 2 tests d'interface ; 583 en tout. L'ancien joueur automatique donne le même résultat.
- **Pas fait :** le joueur automatique prudent déclare toujours honnêtement (il ne mesure pas encore si tricher paie) ;
  corrompre l'inspecteur (14.4) ; le tutoriel n'en parle pas.
- **À juger par Max en jouant :** le bouton est-il assez visible ? La décision est-elle amusante ?

### [x] C5 — Écrans plus clairs — Opus / moyen
- **Fait (2026-11-12) :** la fiche d'une habitation marque ses besoins par une coche verte ou une croix rouge
  (`assets/interface/coche_oui.png`, `coche_non.png`, dessinées par le code) au lieu de « (oui) / (non) » ;
  la vue des besoins affiche sa légende à côté de la mini-carte ; l'écran de fin ajoute le nombre d'habitations
  et le plus haut rang atteint. Affichage seul. 585 tests.

### [x] C6 — L'audit mesuré par le joueur automatique — Opus / moyen
- **Fait (2026-11-12) :** `outils/simuler_partie_prudente.gd -- --declaration arrangee` (ou `truquee`).
- **Mesure (20 parties chacune) :** Honnête : 20 victoires. Arrangée : 19 victoires, gain net médian de 18 400 oboles
  par partie, 37 contrôles sur 174. Truquée : **10 victoires seulement**, perte nette médiane de 9 600 oboles,
  61 contrôles sur 114 (un contrôle tôt, quand le trésor est serré, ruine la ville).
- **Lecture :** tricher un peu paie, tricher beaucoup est un pari qui peut coûter la partie. Les chiffres validés
  tiennent ; rien à changer. (Le joueur automatique ne met pas l'amende de côté : un humain prudent ferait mieux.)

### [x] C7 — Une lande moins vide — Opus / moyen
- **Fait (2026-11-12) :** loin de la ville, le décor se rassemble en **lieux** qu'on reconnaît de loin : bosquets
  (saule, cyprès), cercles de stèles autour d'un cairn allumé, clairières de champignons autour d'une vasque
  lumineuse. Un peu plus d'un bloc de 7 × 7 cases sur deux en porte un. Images déjà présentes, aucune règle :
  on construit par-dessus. `game/decor_de_la_ville.gd`, 1 test de plus (586).
- **Mesure :** carte pleine, image médiane 2,8 ms, 651 appels de dessin (inchangé).
- **À juger par Max :** la densité (`BLOCS_AVEC_UN_LIEU`, `CHANCE_DANS_UN_LIEU`).

### [x] C8 — Un jeu qui explique mieux — Opus / moyen
- **Fait (2026-11-12) :** l'écran de défaite donne un **conseil** selon la cause (dette, temps écoulé, ville vidée) ;
  le journal écrit un **bilan à la fin de chaque année** (âmes gagnées ou perdues, trésor) ; le message du
  sacrifice impayé compte aussi l'amende. Affichage seul, chiffres lus dans `data/`. 2 tests de plus (588).
- **Ménage :** les 7 lignes de code abîmées (un retour à la ligne remplacé par des tabulations, `TODO.md`) sont
  remises en forme ; même comportement (tests et partie automatique identiques).
- **Points à décider par Max :** listés à la fin de `TODO.md` (« Retour », variété des parties, sons, variantes).

### [x] C9 — Le joueur automatique bâtit toute la carte — Opus / élevé
- **Fait (2026-11-12) :** `outils/simuler_partie_prudente.gd` répète ses quartiers au sud et à l'est, met ses jardins
  et ses entrepôts sur toute la bande ouest, pose un puits là où un rocher a pris la place prévue, et laisse les
  gardiens protéger les jardins. Il tient maintenant 10 ans sans disette ni mécontentement (avant : il manquait
  d'offrandes après l'an 5). Outil seul ; l'ancien joueur automatique donne le même résultat qu'avant.
- **Mesure (6 parties, environ 1 minute chacune) :** 6 victoires sur 6 ; 5 000 âmes à l'an 5 mois 8 (médiane).

| Palier d'âmes | Le plus rapide | Médiane | Le plus lent |
|---|---|---|---|
| 5 000 (objectif) | an 5, mois 6 | an 5, mois 8 | an 5, mois 8 |
| 10 000 | an 6, mois 2 | an 6, mois 5 | an 6, mois 5 |
| 15 000 | an 6, mois 8 | an 6, mois 10 | an 7, mois 1 |
| 20 000 | an 7, mois 1 | an 7, mois 3 | an 7, mois 5 |

- **Ce que ça apprend (à décider par Max) :**
  1. La carte entière loge environ **22 500 âmes**, atteintes vers l'an 7 et demi. Un objectif jusqu'à 15 000 reste
     jouable pour ce joueur automatique (un humain est plus lent).
  2. **L'argent déborde en fin de partie** : trésor médian de 31 000 oboles à l'an 6, 195 000 à l'an 7, 740 000 à
     l'an 10. Une fois la ville bâtie, plus rien ne coûte : le sacrifice (3 oboles par âme et par an) ne pèse rien
     face à l'impôt (12 oboles par âme et par an). Les quatre premières années restent serrées (moins de 3 000).
- **Autres ajouts de la même heure :** rappel dans le journal le premier mois où l'on peut déclarer ; la fiche d'une
  habitation qui va redescendre **nomme** ce qui lui manque (vieux point de `TODO.md`) ; 590 tests.

### [x] C10 — Contrôles de fin de session (2026-11-12)
- **Audit remesuré sur toute la carte (6 parties chacune) :** Arrangée : 6 victoires sur 6, gain net médian de
  48 500 oboles par partie (14 contrôles sur 54). Truquée : **4 victoires sur 6**, perte nette médiane de 25 700 oboles
  (20 contrôles sur 42), une partie ruinée à 640 âmes. Même lecture qu'en C6 : tricher un peu paie, tricher beaucoup
  est un pari.
- **Endurance :** 10 ans joués dans la vraie scène (`outils/endurance.gd`), aucune erreur de script.
- **Sauvegarde :** `outils/verifier_sauvegarde.gd` : ville identique après relance.
- **Export Windows :** `builds/jeu.exe` refait avec tout ce qui précède.

---

## Gameplay : les décrets du Roi (décidés par Max le 2026-11-15, « on part là-dessus »)
Spécification : `REGLES.md` section 15 (proposée, non validée). Une tâche par session ; 🔸 = Max joue à la main.
- [x] **D1 — Rédiger `REGLES.md` section 15** (2026-11-15, Sonnet moyen). Reste : Max relit et remplit « Réponses de Max ».
- [x] **D2 — Calibrage de la pénalité** (2026-11-15, Sonnet moyen) : l'argent par année est mesuré (`REGLES.md` §15.7). La pénalité
  « +25 % du sacrifice » pèse 62 % du trésor à l'an 2 et 2 % à l'an 10 ; proposition : **10 % du trésor avant prélèvement**. **Validé par Max le 2026-11-15.**
- [x] **D3 — Données et logique** (2026-11-15) : `data/donnees_decrets.gd`, `sim/regles_decrets.gd` (calendrier, tirage,
  cinq caprices, jugement, sceaux, pénalité plafonnée), branché dans `regles_temps.gd`, sauvegardé ; `tests/test_decrets.gd`
  (22 tests) ; 657 tests sur 657. Précisions : `REGLES.md` §15.8. Aucun affichage encore (D5).
- [x] **D4 — Joueur automatique** (2026-11-15) : il joue les décrets (`-- --sans-decrets` pour les ignorer) ; 20 parties de chaque
  (`REGLES.md` §15.9). Victoire inchangée (20 sur 20) ; 3 caprices sur 5 tenus sans effort, « Grande ville » impossible après l'an 6,
  la pénalité ne pèse pas (l'argent déborde). **Recalibrage à décider** (§15.10).
- [ ] **D5 — Carte du décret à l'écran** + journal. → devenu J8.
- [ ] 🔸 **Checkpoint décrets** : Max joue une partie à la main. Décision : ____
- [ ] **D6 — Le Colosse en jeu** (étages scellés par les sceaux). → devenu J7.

---

## Gameplay jusqu'au test des amis (décidé par Max le 2026-11-16)
Max : « avancer à fond le gameplay » pour le faire tester à des amis. Une étape par session. Phase 1 en autonomie
(Max : « je te laisse prendre les décisions tout seul »), relue par Max ensuite.

**Phase 1 — Boucher les trous**
- [x] **J1 — « Retour » limité au mois en cours** — Sonnet / moyen. Fait le 2026-11-16 : l'historique se vide à la fin de chaque mois (`sim/regles_temps.gd`), `REGLES.md` section 3, Aide, 2 tests (659).
- [x] **J2 — Mesurer l'économie, choisir un remède à l'argent qui déborde** — Opus / élevé. Fait le 2026-11-16 : l'argent ne déborde qu'une fois la carte pleine, **après la victoire** ; impôt, sacrifice et entretien **inchangés** (`REGLES.md` 16.1). Vrai trou trouvé : l'effondrement d'un coup après une disette (16.2).
- [x] **J3 — Coder le remède, remesurer sur 20 parties** — Sonnet / élevé. Fait le 2026-11-16 : **descente progressive** des habitations (un niveau par mois, `data/donnees_maisons.gd`, `sim/regles_maisons.gd`) ; 20 victoires sur 20 inchangées, plus aucun effondrement chez les joueurs lents (`REGLES.md` 16.3-16.4) ; 5 tests mis à jour (659).

**Phase 2 — Une partie sans « victoire » : paliers, Colosse, score** *(direction validée par Max le 2026-11-16,
« la victoire à 5 000 âmes, c'est une bêtise » ; règles proposées : `REGLES.md` section 17)*
- [x] **J4 — Règles de la section 17 validées par Max** (2026-11-16 : oui aux étages payés, aux bonus, au score ; noms des paliers par Claude)
- [x] **J5 — Des décrets plus durs** *(fait le 2026-11-16, mesuré : `REGLES.md` 17.6 bis et 17.9 ; Ville vivante et Grande ville à revoir après le test humain)* : cibles qui grandissent avec la ville et les années, mesurées (but : 5 à 7 sceaux sur 9
  en jouant, 2 ou 3 sans rien faire) ; Grande ville de l'an 2 à 6 — Opus / élevé
- [x] **J6 — Fin de partie à l'an 10, paliers, score** *(fait le 2026-11-16 ; meilleur score gardé sur le PC)* (simulation, sauvegarde, tests ; remplace 13.2 et 13.4-2) — Opus / moyen
- [x] **J7 — Le Colosse dans la simulation** *(fait le 2026-11-16 ; mesure 17.9 : complet = exploit du bon joueur, lent vers 4 étages)* : étages payés, bonus, mesure de l'équilibre (bonus « petits », coûts) — Opus / élevé
- [x] **J8 — À l'écran** *(fait le 2026-11-16 : panneau, journal, aide, tutoriel, écran de fin ; Colosse « Souverain d'os et de fer » à la hache, choisi par Max, sur son îlot au bord de la carte, 6 images Scenario)* : carte du décret (ancien D5), paliers, Colosse sur la carte (images existantes), écran de fin avec
  score et meilleur score — Opus / moyen

**Phase 3 — Envie de rejouer**
- [ ] **J9 — Trois niveaux de difficulté** (à redéfinir : dureté des décrets, trésor de départ ; `REGLES.md` 17.7) — Sonnet / moyen

**Phase 4 — Un nouveau joueur comprend seul**
- [x] **J10 — Bâtiments sous cadenas** (ancien S17) — fait le 2026-11-16 : `REGLES.md` section 18, simulation, sauvegarde, menu grisé « Fermé », bulle et journal pour l'ouvrir, annonce « Nouveau » ; 690 tests. Mesure 18.1 : joueur rapide +12 mois, **gardé par Max**
- [ ] **J11 — Barre du haut allégée** (ancien S18, plan écrit) — Opus / élevé
- [ ] **J12 — Le tutoriel parle de l'audit, des décrets et du Colosse** — Sonnet / moyen

**Phase 5 — 🔸 J13 : Max joue deux parties à la main.** Décision : ____

**Phase 6 — Le kit des amis**
- [ ] **J14 — Kit de test** (`jeu.exe`, bilan de partie écrit par le jeu, fiche de questions, message neutre) — Sonnet / moyen
- [ ] 🔸 **Test amis**, puis dépouillement — Opus / moyen

*Après le test des amis :* carte à graine, sons, Steam, visuel des bâtiments.


## Des cartes différentes à chaque partie (décidé par Max le 2026-11-16, « Go sur les cartes différentes », plan validé « Oui, go »)
- [x] **K1 — La règle** (`REGLES.md` section 19) : numéro de carte, ce qu'une carte contient, garanties. Sonnet / moyen.
- [x] **K2 — Le générateur** (`data/donnees_generation.gd`, `sim/regles_generation.gd`) : fleuve, lac, affluent, rochers ; 300 cartes
  mesurées (`outils/mesurer_cartes.gd`), toutes tiennent les garanties ; sauvegarde ; 8 tests. Opus / élevé.
- [x] **K3 — Le choix au lancement** (« Quelle carte ? » : classique, au hasard, numéro), numéro affiché (panneau, écran titre,
  écran de fin, bilan), meilleur score par carte ; 1 test. Opus / moyen.
- [x] **K4 — Contrôles** : 699 tests, captures de 3 cartes (`outils/capture_carte.gd`), endurance 10 ans, sauvegarde, export.
- Le joueur automatique d'équilibrage joue toujours la carte classique (son plan est dessiné pour elle).

---

## Après la V1 — interdit d'y toucher avant
Vue isométrique · walkers · commerce · dieux · armée · plusieurs scénarios / carrière · publication Play Store

*(Les incendies et effondrements ont été remontés dans la V1, en S10.2, par décision de Max après S9.)*

## Nuit 4 (2026-11-16/17, autonomie demandée par Max : game design + glow-up)
- [x] **Glow-up visuel** : 13 services en deux dessins neufs, sol, fleuve, falaise, rochers, îlots, décor de lande, accroche, bougies (119 crédits).
- [x] **Dossier de game design** : `GAME_DESIGN_NUIT_4.md` (diagnostic, 5 propositions A à E, ordre recommandé, 4 questions).
- [x] **Proposition A codée** : mettre un bâtiment au repos (`REGLES.md` §20), 6 tests. À relire par Max.
- Bilan et liste des changements : `BILAN_NUIT_4.md`. Prochaine étape inchangée : 🔸 J13 (Max joue deux parties).

## Retour du test de Max (2026-11-18, « fais tout »)
- [x] **HUD** : jauge de mécontentement toujours visible (barre du haut, bulle avec les causes), bandeau des alertes au centre
  (disette et compte à rebours, dette, feux, impôt refusé, quartiers exposés à la contagion ; clic : aller voir), panneau des
  objectifs plus large qui ne sort plus de l'écran, pastilles du journal à gauche du panneau, montées de rang sans pastille.
- [x] **Maisons qui disparaissent** : cause expliquée (contagion d'oubli et disette, REGLES §11.4 et §10.5), alertes avant, messages clairs.
- [x] **Rochers** : « Démolir » déblaie un rocher pour 30 oboles (REGLES §1.1, prix à valider par Max), « Retour » le remet ; 6 tests.
- [x] **Tuto et Aide** : étape « Les quartiers serrés » (contagion d'oubli), Aide à jour (bandeau, jauge, rochers).
- [x] **Le Passeur rôde** (affichage seul) : trajet lissé au milieu du fleuve, élan et freinage, demi-tour doux, sillage,
  reflet de la lanterne ; présent en permanence. À la malédiction, il reparaît face aux jardins et frappe de sa lanterne
  (violette tant que dure la malédiction). Version « il maudit un bâtiment à la fois » (nouvelle règle) : pas encore décidée.
- [x] **Le Passeur maudit un bâtiment à la fois** (REGLES §11.2 refaite, choix de Max : près du fleuve, à l'arrêt 3 mois,
  remplace la grande malédiction annuelle) : 20 % par mois dès l'an 2 (ajusté depuis 8 %, « plus mordante »), 4 mois, un bâtiment à 2 cases de l'eau, les jardins d'abord (hors chemins
  et habitations), ses travailleurs libérés ; une frappe par nouveau bâtiment maudit ; journal, fiche, Aide ; 7 tests.

## Retour du premier testeur (2026-11-21)
- [x] **A. Maisons** : « Terrain » devient **Habitation** (le niveau vide : « Habitation vide ») ; une habitation grandit
  avec un chemin à **3 cases ou moins** (carré 7 × 7, diagonales comprises ; REGLES §4) ; fiche « Chemin à 3 cases ou moins » ; 5 tests.
- [x] **B. Vrai tutoriel à part** : bouton « Tutoriel » sur l'écran titre (« conseillé » tant qu'il n'est pas fini), partie
  d'apprentissage jamais sauvegardée (la vraie partie reste intacte), relançable à l'infini (menu ou Aide) ; 15 étapes courtes
  (une action + « Pourquoi ? ») dont 4 nouvelles (vue, temps, fiche, Roi) ; bulle ouverte de base ; une vraie partie ne lance
  plus le tuto ; « Terminer » ou « Quitter » ramène au menu. Captures : .
- [x] **C. « Comment jouer » par chapitres** : sommaire de 14 chapitres à gauche, une page courte à droite ; nouveaux
  chapitres « Premiers pas » et « Les habitations » (chaque niveau, ses âmes, ce qu'il demande et quels bâtiments l'apportent,
  tout lu dans data/) ; le texte d'avant est rangé dans les autres chapitres, sans perte.
- [x] **D. Fluidité** (baisses d'images aux montées de niveau et aux rochers déblayés) : mesurées avec
  `outils/mesure_a_coups.gd` et `outils/mesure_detail_des_coups.gd` (« -- quartier » : ville de 338 bâtiments).
  Le mois est étalé sur plusieurs images (×2 = horloge deux fois plus rapide, un mois à la fois), le sol est
  découpé en 16 carreaux recuits seulement là où la ville change (4 par image au plus ; falaise et contours cuits
  une fois), les chiffres de l'interface calculés une fois, le décor 3× plus rapide (même résultat), les effets
  sautent les cases inchangées. Ville de 338 bâtiments : mois ≈ 100 ms d'un bloc → 32 ms au pire par image ;
  déblaiement ou pose ≈ 100 ms → 48 ms. Aucune règle ni chiffre de jeu changé.

## Questionnaire du premier testeur (2026-11-21, Max : « fais tout, t'es autonome »)
Le testeur avait joué la version d'avant A-D (tuto, Comment jouer, Habitations et fluidité déjà corrigés).
- [x] **E. Le Passeur ne fait plus de « moonwalk »** : la barque attend d'être retournée avant d'avancer, et ne se
  retourne plus sur les bouts de fleuve presque verticaux (`game/passeur.gd`).
- [x] **F. Rythme** (« beaucoup trop vite ») : un mois dure **15 s** en ×1 (avant 10 s) ; une vraie partie neuve
  **commence le temps arrêté** (REGLES §6). **À relire par Max.**
- [x] **G. But du jeu** (« pas compris ») : premier message du journal d'une partie neuve : 10 ans, paliers, Colosse,
  score, éviter la dette, comment lancer le temps.
- [x] **H. Cadenas et décrets** (« gênants », « pas compris ») : la bulle d'un bâtiment fermé dit aussi ce qu'il faut à
  l'habitation (chemin, services et quels bâtiments les apportent) ; l'annonce du décret et le panneau des objectifs
  disent ce que rapporte un décret tenu (un sceau, un étage du Colosse) et ce que coûte un raté (10 % du trésor).
- [x] **I. Bruitages** (« agaçants à la longue ») : 3 dB plus bas, les plus fréquents encore plus bas (clic, curseur,
  sélection, pose, montée) ; la montée d'une habitation sonne au plus une fois par 30 s ; plus de variation de hauteur.
  Les sons « trop IA » eux-mêmes ne sont pas refaits.
- [x] **J. Difficulté** (« trop dur ») : trésor de départ **2 500** oboles (avant 1 500) ; joueur automatique lent :
  2 villes sur 3 au-delà de 5 000 âmes et une bloquée à 3 010 → 3 sur 3, aucune bloquée (REGLES §2). **À relire par Max.**

## Mission 1 et mission 2 (2026-11-22, missions autonomes demandées par Max)
- [x] **Mission 1 — Première expérience** : but du règne, décrets, cadenas, vocabulaire (chapitre « Les mots du
  royaume »). Bilan : `BILAN_MISSION_EXPERIENCE_1.md` ; audit : `AUDIT_FINAL_MISSION_1.md`.
- [x] **Mission 2, phase 1 — Consolidation** : bulle des bâtiments fermés repliée et toujours à l'écran ; « dès l'an 2 »
  partout ; détail exact du sacrifice ; cadenas dessiné sur les cartes ; **bug corrigé** : le bonus « sacrifice −10 % »
  du Colosse ne jouait pas sur le sacrifice payé (`REGLES.md` 17.4 précisé). **À relire par Max.**
- [x] **Mission 2, chantier — Les temps forts du règne** : cartes d'annonce (début du règne, décret, jugement avec le
  sceau qui tombe, décret rempli ou rompu, premier sacrifice et déclaration, palier, étage du Colosse, exemple du
  tutoriel) ; frise des sceaux (panneau, carte, écran de fin ; verdicts gardés dans la sauvegarde, compatible) ;
  « Voir le Colosse » et la statue qui monte ; onde de lumière au palier ; Options « Cartes du Roi / Journal seul ».
  Approfondi : date « An 3/10 », score de l'année, décret raté « de combien », dette et ville vidée annoncées, bouton
  « Bâtir » sur la carte du jugement, courbe du règne sur l'écran de fin. Corrigés en route : un ancien plantage du journal
  (bâtiment maudit disparu) et les écritures du record et du bilan quand la sauvegarde est coupée.
  Bilan : `BILAN_MISSION_2.md`, captures `captures/mission_2/`. **À essayer par Max**, puis par un nouveau joueur.

## Audit du tutoriel (2026-11-25, demandé par Max)
- [x] **Corrections de l'audit** : « Quitter le tutoriel » demande un second clic (« Vraiment quitter ? ») et, quitté
  en route, le tuto reste conseillé dans le menu ; partie d'apprentissage sans imprévus (feu, crue, maladie… : on ne
  peut rien y reconstruire) ; le temps s'arrête aux étapes à lire et repart seul aux étapes d'attente ; « La vue » passe
  dès qu'on bouge la vue et « La fiche » dès qu'on ouvre celle d'une habitation ; nouvelle étape « La barre du haut »
  (or, habitants, nourriture, colère, balance de l'impôt) ; accueil et Roi raccourcis ; « Posées : 0 / 6 » ; Entrée =
  « Suivant » ; glissé au doigt retiré de la bulle. Second audit : « Quitter » caché à la dernière étape, la barre du
  haut brille à son étape (or, habitants, nourriture, impôt, colère), texte de la balance clarifié, tests de la bulle
  (`tests/test_bulle_du_tuto.gd`). **À essayer par Max.**

## Session « jouable » (2026-11-26, autonome, `SESSION_JOUABLE.md`)
- [x] **J0** constat, mesures de départ, captures « avant », `DESIGN_JOUABLE.md` (tag `jouable-J0`)
- [x] **J1** l'or et la difficulté : 3 difficultés, taxe selon les années, Colosse plus cher, grâce du Roi, colère de l'eau
  proportionnelle, conseil de mise en pause (tag `jouable-J1`)
- [x] **J2** quartiers illuminés, « Garder de l'or » et « Deuil » (tag `jouable-J2`) ; vue des services (28/11)
- [x] **J3** premiers pas du règne, carte de début courte, une phrase par terme du panneau (`docs/VOCABULAIRE.md`)
- [x] **J4** fluidité (pose 93 → 28 ms, mois 45 → 35 ms, image médiane 3,7 ms) ; aucune image Scenario ; phares des quartiers par le code ;
  chemin peu visible au début noté en TODO 46
- [x] **J5** revues de code (corrigées ou notées en `TODO.md` 40-49), audits, documentation ; cartes à numéro mesurées
- [ ] 🔸 **Max joue** une partie en *Normal* et une en *Doux* sur `jouable`, puis décide de la fusion. Décision : ____

## Nuit 5 (2026-11-30, branche `nuit-5`, lancée par Max après sa partie en Normal ; la décision de fusion ci-dessus reste à prendre)
- [x] Parchemin des ordres du Roi (pause), fenêtre Finances, barre du haut en bandeau, alertes eau / nourriture / ruines,
  marques sur la carte, aperçu fidèle, liseré adouci, Options qui ne débordent plus
- [x] Équilibrage (à relire, `REGLES.md` 22) : potagers ×2, mois de 12 s, éboulements 1 %, demandes du Roi
- [x] Matin du 2026-12-01 : offrande d'or, « Plus d'habitants » jusqu'à l'an 6, nombres jamais coupés
- [x] Ranger l'écran (2026-12-01, demande de Max) : fenêtres Bâtiments détruits, Objectifs et Alertes, panneau en bref,
  2 alertes à l'écran, marques à la demande, moins de messages, pause à chaque menu ouvert
- [x] Audit « héritage mobile » (2026-12-01, `docs/AUDIT_PC.md`) : taille d'interface, moins de pop-up, point « nouveau »,
  raccourcis clavier, Alt+Tab, mini-carte, confirmation ; révolte à 3 % des bâtiments (décision de Max)
- [ ] 🔸 **Max teste** la branche `nuit-5` (voir `docs/NUIT_5_RAPPORT.md`). Décision : ____
- [x] 🔸 **Fin de partie** : la carte est pleine dès l'an 5-6 ; choix à faire (nouvelles terres, niveau de maison, partie
  plus courte ; `TODO.md` 53). Décision : **nouvelles terres** (Max, 2026-12-01) ; à préparer dans une session à part
  (plan à valider : elle touche `sim/`, la carte et la sauvegarde)
- [x] Nouvelles terres (branche `nouvelles-terres`, 4 étapes, `docs/PLAN_NOUVELLES_TERRES.md`, `REGLES.md` 23) : carte
  64 × 64, 4 terres à acheter dès l'an 4 (15 000 / 40 000 / 100 000 / 200 000 or, à relire), brume, fenêtre « Terres du
  Roi » (T), mesures
- [x] Sceau et signature du Roi (2026-12-01, demande de Max) : il s'appelle **Polydegmon** (`THEME_MORTS.md`) ; grand
  parchemin élargi (400) avec son sceau de cire (rouge, or si l'ordre est tenu, fêlé s'il est raté) qui tombe avec un choc
  sourd, et sa signature calligraphiée (dessin de Max mis au propre par Scenario) ; images dans `godot/assets/roi/`
- [ ] 🔸 **Max teste** les nouvelles terres (branche `nouvelles-terres`, qui contient `nuit-5`). Décision : ____
- Décisions du 2026-12-01 : chiffres de `REGLES.md` 22 validés ; nom affiché « caprice du Roi » ; interface Moyenne
  gardée en attendant le test de Max ; pop-up, raccourcis et variation de l'or validés ; révolte à 3 % à revoir après
  la prochaine partie ; fusion de `nuit-5` dans `main` après la prochaine partie de Max
