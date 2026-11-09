# SESSION_NUIT_3.md — Nuit 3 (7 heures) : refonte visuelle complète

> Écrit le 2026-11-09 pour une session Claude Code qui travaille **seule pendant 7 heures**
> (lancement prévu vers 23 h). Max dort : personne ne répond aux questions.
> À lire d'abord : `THEME_MORTS.md`, `STYLE.md` (surtout §4 et §10), `PROMPTS_IMAGES.md`,
> `JOURNAL_NUIT_2.md`, `REPRISE.md`, et les captures de `docs/apercu/`.

## 0. Pourquoi cette nuit (le verdict de Max, à prendre au sérieux)

Max a joué la version `pc-gravure` et son verdict est net :
- **Les bâtiments faits avec Scenario sont bons : on les garde.**
- **Tout le reste est « moche », terne, et ne donne pas envie de jouer.**
- Précisément : l'**interface (HUD)** n'est pas dans le thème ; les **bâtiments sont trop
  collés** les uns aux autres ; il manque de la **couleur** ; la ville est **statique et pauvre**.
- Références demandées : **SimCity** pour l'énergie (ville colorée, vivante, qui répond quand on
  joue) et **Caesar III pour l'organisation de l'interface** (voir §1, avec une limite stricte).
- Il veut une **refonte complète et intéressante**, pas un nouveau vernis. La nuit 2 a déjà fait
  un « glow up » (turquoise, brume, lucioles) : **ça n'a pas suffi**. Sois plus ambitieux, mais
  prouve chaque amélioration (grille de revue, §3).

Le but de la nuit : quand Max rouvrira le jeu, il doit se dire « ça ressemble à un vrai jeu ».

### AMBITION : Max veut être SURPRIS (demande explicite du 2026-11-09)
Au réveil, Max allume le jeu et il doit avoir **l'impression d'un autre jeu**, avec **une autre ambiance**. **Pas
quelques petites modifications.** Une refonte timide, même propre, est un **échec** de cette nuit.
- **Sois audacieux dès le premier passage**, puis affine. C'est sans risque : tout est sur une branche à part,
  avec un tag par étape ; Max peut annuler n'importe quelle étape. **Ne te bride pas par prudence.**
- **R0 doit fixer une « direction d'ambiance »** dans `DESIGN_REFONTE.md` : l'ambiance en trois mots, le
  « moodboard en mots » (lumière, matières, couleurs, sons, rythme), et **trois images-signatures** (trois moments
  de l'écran dont Max se souviendra : par exemple le menu principal, la ville au crépuscule, l'arrivée des âmes).
- **Ambiance globale, pas seulement des objets** : étalonnage des couleurs de tout l'écran (teinte dominante, contraste,
  ombres colorées), **lumières** qui éclairent le décor (halo additif des lanternes et des flammes, qui colore les
  bâtiments et le sol autour), **brume en plusieurs couches** (proche, lointaine, au sol), **cycle d'ambiance lent**
  (nuit turquoise → crépuscule violet → braises rouges, au fil des mois du jeu, sans effet sur les règles),
  décor lointain vivant (le vide étoilé, les îles flottantes, un horizon), et une **ambiance sonore** (boucle de fond
  par synthèse de code : bourdon grave, vent, souffles, clochettes lointaines).
- **Test de la surprise (obligatoire en fin de R2 et en fin de nuit).** Fais une **image avant / après côte à côte**
  (`docs/refonte/avant_apres_*.png`, même ville, même taille d'écran) et décris-la **comme quelqu'un qui n'a jamais
  vu le jeu** : « est-ce le même jeu ? » Si la réponse honnête est « oui, c'est le même avec un nouvel habillage »,
  **la surprise n'est pas là** : trouve ce qui change le moins (couleur globale ? lumière ? interface ? mouvement ?) et
  pousse-le plus fort. Note le verdict dans le journal.

### PRIORITÉ ABSOLUE : l'interface (HUD)
Max l'a dit : **sans une interface dans le thème, la direction artistique du jeu n'existe pas.**
L'interface est donc **la priorité n°1 de la nuit**, avant la couleur, la vie et le reste :
- elle passe **la première** (R1) et reçoit **le plus de temps** (2 h 30) et **le plus de budget d'images** ;
- **on ne quitte pas R1 tant que la « porte HUD » (§4, R1) n'est pas franchie** ;
- si la nuit prend du retard, **on sacrifie R3 puis R4, jamais R1** ;
- un **deuxième passage sur l'interface** est obligatoire en fin de nuit (R5, voir plus bas), avec un œil neuf.

## 1. Autorisation, règles et limites

Max a validé ce plan à l'avance. **Pour cette session uniquement**, ce document remplace :
- règle 1 de `CLAUDE.md` (une seule tâche) → tu enchaînes les phases R0 à R5 ;
- règle 3 (plan d'abord, attendre la validation) → le plan est ce document, tu le suis ;
- règle 12 (nouvelle, voir `CLAUDE.md`) : la refonte visuelle touche `game/`, `assets/`, `outils/`,
  `assets_ia/` et la documentation. **Jamais** `godot/sim/`, ni `godot/data/` (sauf si un nom
  affiché manque, voir plus bas), ni `REGLES.md`, ni un chiffre de jeu.

**Les autres règles restent en vigueur.** En particulier :
- **Règle 8, appliquée à la lettre.** On s'inspire de l'**organisation générale** d'une interface
  de city-builder classique (**compact**, voir les références de Max en §2 : mini-carte en bas à gauche, onglets et plateau de bâtiments en bas,
  boutons à icônes par catégorie, panneau d'information, bandeau de messages, barre du haut avec ressources et date).
  C'est un usage de la grammaire du genre, pas une copie. **Interdit** : reproduire un dessin,
  une icône, une police, une disposition au pixel près, un nom (« Conseillers », « Sénat »…) ou un
  son de Caesar III ou de SimCity. Les mots viennent de `THEME_MORTS.md` ; un mot manquant :
  prends le plus simple et cohérent, et note-le dans le journal (« Termes ajoutés »).
- **Règle 7** : PC d'abord, 16:9 (1920×1080 de base, vérifie aussi 1280×720), toute action au clic,
  le survol informe seulement.
- **Règle 5** : aucune dépendance (module, addon). Pas de police téléchargée (pas de réseau) :
  utilise la police par défaut de Godot, rendue plus belle par la taille, le contour et l'ombre.
- Pas de `curl`, `wget`, requête écrite à la main. Pas de clé affichée, écrite ou commitée.

### Le temps : tu as 7 heures, utilise-les
- **Dès le début**, lance `date` et note l'heure dans `JOURNAL_NUIT_3.md` (« Début »). Relance
  `date` avant chaque phase et au moins toutes les 30 minutes.
- **RÈGLE STRICTE ET INCONTOURNABLE : 7 heures de travail.** Ne conclus **jamais** avant **T+6 h 30**, que tout
  soit fini ou non, que tu juges le résultat excellent ou non. (La nuit 2 devait durer 7 h et s'est arrêtée au
  bout d'environ 45 minutes parce que tu avais déclaré ta file vide : **c'est exactement ce qu'il ne faut plus
  faire**.) La seule exception est un échec **technique** (outil cassé, plus de crédits d'utilisation).
  **Un verrou technique applique cette règle** : un « hook » (`.claude/hooks/nuit.py`) vérifie l'heure à chaque fois que tu
  essaies de t'arrêter, et **refuse** tant que 6 h 30 ne sont pas écoulées, en te renvoyant un sujet de la
  « ronde des détails » (§4). Tu verras le message « LA NUIT N'EST PAS FINIE » : ce n'est pas une erreur,
  **c'est l'ordre de continuer**. Ne cherche pas à le contourner et ne modifie pas ces fichiers.
  Quand une phase finit en avance, passe à la suivante, puis à la **file d'amélioration (§4, phase R5)**
  et à la **ronde des détails (§4)** : elles ne se vident pas.
- **Les 30 dernières minutes** : phase de fin uniquement. Rien de nouveau.
- **Sortie anticipée, seulement si le peaufinage est VRAIMENT épuisé (accord de Max).** Si, **après T+5 h 00**, tu as
  fait la ronde des détails **deux fois en entier** sans trouver un seul défaut visible de plus, que les chantiers de
  profondeur (variantes, animations, sensation de jeu, ambiance, sons) sont faits, que la grille est ≥ 18/22 et que
  la phase « Fin » (revue de code, audits, export Windows, docs, synthèse) est **entièrement terminée**, alors tu peux
  t'arrêter avant 6 h 30. Pour cela, écris dans `JOURNAL_NUIT_3.md` une ligne exacte `PEAUFINAGE ÉPUISÉ` suivie de la
  preuve : les deux passages de la ronde (sujet par sujet, « rien trouvé » avec la capture ou la mesure qui le montre) et
  la liste des chantiers de profondeur faits. Le verrou lit cette ligne. **Une impression de « j'ai fini » n'est pas une
  preuve** ; avant T+5 h 00 cette sortie n'existe pas.
- Une amélioration est faite si elle **améliore un point de la grille de revue** ou corrige un
  **défaut constaté** (capture, test, mesure). **Max veut que tu peaufines le moindre petit détail** :
  un défaut d'un pixel, visible sur une capture agrandie à 400 %, **compte** comme un défaut. **Un changement = un commit.** Si une mesure ou
  la grille empire, **annule** (`git revert`) et note-le. Une idée hors grille → `TODO.md`.

### Réfléchir avant d'agir (demande explicite de Max)
La phase R0 est faite pour **penser longuement avant de coder**. Réfléchis en profondeur, compare
plusieurs options, écris tes raisons. **Au tout début**, fais l'inventaire de **tous les skills,
agents et outils** que tu as (planification, brainstorming, design d'interface, revue de code,
etc. ; le dossier `docs/superpowers/` contient aussi des plans et spécifications). **Utilise ceux qui
servent** pour concevoir (R0), pour relire ton code (phase finale) et pour vérifier ton travail,
et note dans le journal lesquels tu as utilisés et pourquoi.

### Quand personne ne répond
1. **Ne pose aucune question.** Prends l'option la plus prudente et facile à défaire, note-la
   dans `JOURNAL_NUIT_3.md` (« Décisions prises sans Max »).
2. **Trois essais maximum** par problème. Au-delà : annule les changements non commités de la
   phase, écris « BLOQUÉ » et la raison, passe à une phase qui n'en dépend pas. Jamais
   « BLOQUÉ → tout arrêter » avant T+6 h 30 s'il reste quelque chose de possible.
3. **Un seul fil de travail** sur les mêmes fichiers. Les sous-agents sont permis pour **relire**
   (lecture seule), pas pour écrire en parallèle.
4. **Si ton contexte est compacté** : relis ce fichier, `DESIGN_REFONTE.md` et `JOURNAL_NUIT_3.md`.
   Le journal fait foi pour savoir où tu en es.

### Garde-fous (interdits)
- Travailler, committer ou pousser sur `main`. `push --force`, `reset --hard`, `clean`, `rm -rf`.
- Modifier `godot/sim/`, `godot/addons/`, `REGLES.md`. Changer un chiffre de jeu, une règle, un
  identifiant interne, une clé de sauvegarde. **Si l'affichage a besoin d'une donnée que `sim/`
  ne donne pas : ne touche pas à `sim/`**, calcule-la dans `game/` à partir de l'état public,
  ou renonce à cette fonction et note-le dans `TODO.md`.
- Modifier `godot/tests/` pour « faire passer » un test qui détecte une vraie régression. Les
  tests d'affichage qui dépendent des anciens emplacements (barres, boutons) peuvent être
  **adaptés**, chaque cas noté dans le journal ; ajoute de **nouveaux** tests pour tout code qui
  calcule quelque chose (mise en page, mini-carte, conversions de coordonnées).
- Toucher à l'export Android. Supprimer un fichier, sauf un fichier d'essai créé cette nuit
  ou un fichier d'interface **remplacé** par sa version refaite (note-le).
- Changer de mécanique : rien de `IDEES_MECANIQUES.md` (audit, décrets…) cette nuit.

### Argent : plafond unique de la nuit (Scenario)
- **Solde du forfait : environ 1 390 crédits** (1 500 moins 108 dépensés la nuit 2).
  **Plafond de la nuit : 120 images et 400 crédits, tous appels réunis.** Tiens le compteur à la
  main dans `JOURNAL_NUIT_3.md` et relis la consommation réelle chez Scenario après chaque lot
  (outil `usage` du connecteur).
- **Accès : le connecteur Scenario (MCP)**, comme la nuit 2 (voir `JOURNAL_NUIT_2.md`, « Décisions
  prises sans Max »). Modèle `model_openai-gpt-image-2-5-flare`, qualité **low**, fond **transparent**.
  Fais un `dry_run` d'abord : le coût attendu était de **2 crédits par image** ; si c'est plus de
  10, arrête les images et continue sans. Limite du forfait : 2 images en même temps.
  Le téléchargement d'une image générée se fait avec la fonction `telecharger` de
  `godot/outils/scenario_generer.py` (seule exception au « pas de réseau »).
- **Réserve pour l'interface : au moins 60 images et 200 crédits du plafond sont à elle** (icônes, ornements,
  textures, emblème). Les sprites de bâtiments en couleur (R2) et l'image titre (R4) n'ont que le reste.
  Pour les éléments de l'interface, **jusqu'à 4 essais** sont permis (au lieu de 3).
- **Maximum 3 essais par objet** (4 pour l'interface). À **80 %** du plafond (96 images ou 320 crédits) : plus de
  nouvelle image, sauf une repasse pour un objet inutilisable.
- Les images de la nuit vont dans `assets_ia/nuit3/` ; ce qui est retenu, dans
  `assets_ia/proposes_v2/`. **Les sprites de `godot/assets/sprites/` ne sont remplacés que si le
  nouveau est meilleur à la grille de revue** ; l'ancien reste dans l'historique git.

### Branches
- Base : si `pc` contient déjà le dernier commit de `pc-gravure`
  (`git merge-base --is-ancestor origin/pc-gravure origin/pc`), pars de `pc` ; sinon de **`pc-gravure`**.
- Crée **`pc-refonte`** à partir de cette base (`git switch -c pc-refonte`), pousse-la
  (`git push -u origin pc-refonte`). **Tout se fait sur `pc-refonte`.** Max juge au matin et fusionne
  lui-même. Un **tag local** par étape : `refonte-R1`, `refonte-R2`… (retour en arrière facile).

### Avant chaque commit (obligatoire)
1. Tests GUT depuis `godot/` : `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`.
   Tout doit passer (référence au départ : celle que tu mesures en R0).
2. `$G --headless --quit` sans erreur ni avertissement nouveau.
3. Commit en français, push de `pc-refonte`, entrée dans `JOURNAL_NUIT_3.md`.
(`$G` = `C:\Godot\Godot_v4.7.1-stable_win64_console.exe`.)

## 2. Ce qu'on veut (cahier des charges)

### Références visuelles de Max (2026-11-09) — **à regarder avant tout** (`Read` sur les deux PNG)
Max a fourni deux images de concept générées avec ChatGPT. **Ce sont des références d'ambiance, jamais des assets** : on
n'en recopie ni pixel, ni icône, ni texte (règle 8) ; tout est redessiné par le code et par Scenario.
- `docs/references/ref1_taille_hud_pas_les_couleurs.png` : **Max veut CETTE TAILLE et CETTE DISCRÉTION de HUD**
  (compact, la ville occupe presque tout l'écran), **mais PAS ses couleurs** : le bandeau blanc et bleu clair du bas, les
  pastilles cyan vif, le visage vert, l'aspect « logiciel » sont **refusés**. L'**espacement des bâtiments** de cette image
  lui convient (îlots aérés, routes lisibles, arbres et jardins entre les bâtiments) : c'est la cible pour R2.
- `docs/references/ref2_style_du_jeu.png` : **c'est la référence de STYLE et d'ambiance** : interface sombre (pierre
  d'ardoise, métal patiné), accents turquoise lumineux, touches d'or chaud pour les lampes et les ressources, cadres fins
  avec coins ouvragés, onglets de catégories à icône + nom, **plateau de bâtiments avec miniatures, noms et flèches**
  de défilement, panneau d'objectifs à pastilles de statut, mini-carte en bas à gauche avec ses boutons.
  Les **bâtiments et le style global** des deux images conviennent à Max « plus ou moins » : on garde nos sprites
  gravure (Scenario), on s'inspire de la **lumière** et de la **densité d'ambiance**, pas du rendu 3D lisse.
- **Attention : ces images sont de l'ambiance, pas un cahier des charges de mécaniques.** Elles montrent des éléments qui
  n'existent pas dans notre jeu (électricité, eau, bois, cristaux, zones, bonheur en %, budget de ville…). **Le HUD
  n'affiche que ce qui existe dans `REGLES.md` et dans les données publiques de `sim/`** (oboles, âmes, offrandes, date,
  tribut, etc.), avec le vocabulaire de `THEME_MORTS.md`. N'ajoute ni ressource, ni jauge, ni catégorie de bâtiments
  inventée : si un élément de l'image manque à la simulation, note une ligne dans `TODO.md`, ne le fabrique pas.
- **Vocabulaire (2026-11-09)** : le **tribut** s'appelle maintenant, à l'écran, **le sacrifice au Roi Sans-Tête** (déjà changé
  dans `game/` et `THEME_MORTS.md`, texte seulement ; les identifiants du code, `REGLES.md` et les tests gardent « tribut »).
  Le HUD et les messages disent « sacrifice ». Si en travaillant tu vois d'autres mots qui sonnent encore « Rome » ou
  « SimCity » à l'écran, **ne les change pas toi-même** : liste-les avec une proposition dans « Termes ajoutés au vocabulaire
  (à relire) » du journal, Max tranchera.
- **Conséquence sur le cahier des charges ci-dessous : le HUD est COMPACT.** Le grand panneau latéral droit de 20 % est
  **abandonné** au profit de la disposition suivante (à affiner en R0, en le justifiant) :
  1. **Haut gauche** : emblème rond (la couronne sur un col vide du Roi Sans-Tête, jamais un crâne) + petites pastilles
     de ressources (icône gravée, chiffre, variation par mois) ; **haut droit** : boutons ronds (aide, vues, journal,
     réglages / menu) + commandes de vitesse (pause, ×1, ×2) + date et compte à rebours du tribut juste dessous.
  2. **Panneau d'objectifs** replié sur le côté (pastilles de statut, bouton pour le fermer et le rouvrir).
  3. **Bas centre** : onglets de catégories (icône + nom) puis **plateau de bâtiments** (miniature, nom, coût au survol
     ou sous le nom, flèches de défilement). Un seul étage visible ; la ville reste visible au-dessus.
  4. **Bas gauche** : mini-carte cliquable avec 3 à 5 boutons ronds (centrer, zoom, vues d'information).
  5. **Fiche du bâtiment sélectionné et journal des messages** : petite fenêtre qui apparaît au besoin, repliable ; le
     journal garde ses derniers événements en pastilles colorées par gravité.
  6. **Hauteur totale occupée par le HUD ≤ 20 % de l'écran** (en comptant haut + bas), **largeur latérale ≤ 12 %** ;
     mesure-le sur capture et note-le dans le journal.
- **Couleurs du HUD (décision de Max : « à revoir »)** : fond **sombre** (ardoise / encre bleu-vert très foncé, jamais
  noir pur), **cadres** en métal patiné ou os pâle, **accent actif turquoise**, **or chaud** réservé aux oboles et aux
  lampes, **vert / ambre / rouge** réservés aux états (bon / attention / danger). **Jamais de blanc franc ni de fond clair.**
  Le contraste texte / fond doit rester lisible (clair sur sombre). Définis ces teintes dans `Affichage` et fais valider
  l'ensemble par une capture « avant / après » côte à côte avec `ref2_style_du_jeu.png`.

### A. Interface (HUD) dans le thème — le chantier n°1
Organisation générale proposée (**les références visuelles ci-dessus l'emportent sur la disposition qui suit** : en cas de désaccord, le HUD compact prévaut ; garde du texte ci-dessous le contenu : mini-carte cliquable, boutons de vue, catégories à icônes, fiche d'information, journal) :
- **Barre du haut** : un bandeau en « matière » (pierre sombre, os, fer, liseré de flamme) avec
  **icônes gravées** + chiffres pour oboles, âmes, offrandes ; date ; compte à rebours du tribut ;
  commandes de vitesse en boutons à icônes (pause / ×1 / ×2). Alertes en pastilles colorées.
- **(Remplacé par le HUD compact ci-dessus : plus de grand panneau latéral.)** Contenu à répartir dans les zones compactes :
  1. **mini-carte** dessinée par le code à partir de la grille (couleurs par type de case), avec le
     cadre de la caméra ; **un clic dessus déplace la caméra** ;
  2. **boutons de vue / information** (si les données publiques le permettent : couverture des
     services colorée sur la carte, comme l'aperçu de zone déjà présent) ;
  3. **grille de catégories à icônes** (Base, Vivres, Santé, Culture, Sécurité, Démolir) puis la
     liste des bâtiments de la catégorie, avec miniature, nom et coût ;
  4. **panneau d'information** : bâtiment ou case sélectionnée (remplace la fiche flottante si
     c'est plus lisible) et **journal des messages** (derniers événements, couleurs par gravité).
- **Matière commune** : tous les panneaux, boutons, infobulles, fenêtres (aide, tutoriel, fin de
  partie, pause) partagent la **même construction** (cadre, coins, liseré, fond) dans un seul
  fichier de thème (`game/theme_hud.gd` ou équivalent). États des boutons : normal, survol,
  appuyé, désactivé, **actif** (turquoise). Les valeurs vont dans `Affichage`, pas ailleurs.
- **Moyens** : cadres et fonds dessinés par le code (sûr, net à toutes les tailles) ; **icônes et
  ornements** (coins, emblèmes, textures de pierre/os) générés avec Scenario, mêmes règles de
  style que les sprites. Les icônes doivent être **lisibles à 32–48 px** : fais un essai sur une
  planche de 6 icônes avant de produire le reste, mesure et regarde à taille réelle.
- Les panneaux **réduisent un peu la zone de carte** : la caméra, les limites et le **clic exact
  sur les cases** doivent rester justes, et **aucun clic ne traverse un panneau**.

### A2. Menu principal, menu pause, options, crédits — **à construire de toute pièce**
Aujourd'hui, au lancement, il n'y a qu'une **petite boîte** de 340 px (« Continuer / Nouvelle partie / Son »)
posée sur la carte assombrie (`game/ecran_titre.gd`). Max veut **un vrai menu de démarrage**, construit
de zéro dans la matière de l'interface (A). C'est de l'affichage : **rien dans `sim/`**, la sauvegarde
(`Stockage`) ne change pas.
- **Menu principal** plein écran : fond vivant (la ville de nuit et la brume en arrière-plan, ou l'image
  d'accroche de R4), logo / titre « Asphodèle » dessiné par le code, et des **gros boutons** dans la matière du
  HUD : **Continuer** (seulement s'il existe une sauvegarde, avec un résumé : année, mois, âmes), **Nouvelle partie**,
  **Comment jouer** (rouvre le tutoriel et l'aide), **Options**, **Crédits**, **Quitter**. Le bouton principal
  est mis en valeur ; version du jeu en petit dans un coin.
- **Nouvelle partie quand une partie existe** : une **fenêtre de confirmation** dans le thème (« Effacer la
  partie en cours ? »), à la place du double-clic actuel.
- **Menu pause** : un **nouveau bouton « Menu »** dans la barre du haut, et la touche **Échap** : **Reprendre**,
  **Options**, **Comment jouer**, **Retour au menu principal**, **Quitter**. Le jeu est en pause derrière (la
  simulation s'arrête, pas l'affichage). **Attention : le bouton « Retour » de la barre du haut est « annuler la
  dernière action » (`defaire_demande`) : ne le change pas.** Échap annule déjà une pose en cours
  (`Raccourcis.ANNULER`) : garde ce comportement en premier ; **Échap n'ouvre le menu que s'il n'y a rien à annuler**.
- **Options** : volume général (curseur), effets et ambiance séparés si c'est simple, **plein écran / fenêtré**
  (`DisplayServer`, **sans toucher à `project.godot`**), et un bouton « Rétablir ». Réglages rangés à part dans
  `user://reglages.cfg` (`ConfigFile`), **jamais dans la sauvegarde de la partie**.
- **Crédits** : liste courte (le jeu, Godot, GUT, images générées avec Scenario, `CREDITS.md` en source).
  Aucun nom de jeu existant.
- **Navigation à la souris et au clavier** : toute action au clic (règle 7), Échap pour revenir, Entrée pour
  valider, **focus visible** au clavier. Transitions douces (fondu) entre les écrans.
- Mêmes états de boutons, mêmes cadres, mêmes icônes que le reste du HUD ; un seul composant de bouton.

### B. Couleur et « air » dans la ville
- **Palette v2** : on garde l'os pâle, la pierre et le turquoise comme base gravure, mais on
  ajoute **au moins quatre autres familles de teintes** à rôle clair : lumière chaude **ambre**
  (lanternes, offrandes), **violet** (souvenir, religion), **vert maladif** (oubli), **rouge
  sombre** (Roi Sans-Tête, danger) … à toi de les choisir et de les justifier. Associe chaque
  **catégorie de bâtiment à une couleur** lisible d'un coup d'œil (lueur, socle ou détail).
- **Socle coloré** : chaque case construite reçoit un socle / dalle de sa couleur de catégorie
  (la logique « zones » de SimCity), assez subtil pour ne pas écraser les sprites.
- **Sprites en couleur** : les sprites actuels sont presque monochromes. Deux voies, à comparer
  en R0 puis choisir : (1) **teinte et lueur par code** par catégorie ; (2) **nouvelles versions
  Scenario** avec accents de couleur par catégorie (même style, même emprise 55–75 %, mêmes
  mesures que la nuit 2 : `traiter_sprites.py`). Les 22 sprites + variantes coûteraient environ
  70 crédits : c'est dans le budget. Garde les anciens en alternative.
- **Air entre les bâtiments** : décor posé **autour** des bâtiments, par code ou petits sprites :
  tombes, lanternes, arbres morts, petits murets, jardins, touffes d'asphodèles, marqueurs.
  Déterministe (graine = coordonnées de case, **jamais** le hasard de `sim/`), **sans effet sur le
  jeu** (n'occupe pas de case, ne change aucune règle). Cible : au moins un élément de décor pour
  trois bâtiments dans une ville moyenne, jamais sur le chemin d'une route.
- **Sol** : plus de variété (chemins en pierre ou en os avec raccords, zones de terre différentes,
  contraste plus fort entre sol et bâtiments : le sol doit être **plus sombre et plus calme** que
  les bâtiments pour que ceux-ci ressortent). Relief aux bords de la carte déjà amorcé : garde ce
  qui marche.

### C. Vie
Plusieurs mouvements visibles **en même temps** dans une ville moyenne (au moins quatre sortes) :
- **flammes** qui vacillent (lueur qui pulse, décalée d'un bâtiment à l'autre) ;
- **fumée / brume** qui monte de certains bâtiments (selon la catégorie) ;
- **âmes** qui marchent avec un but visible entre une habitation et un service ou un marché
  (décor déterministe ; elles ne représentent pas de calcul de `sim/`) ;
- **barques** et passeur sur le fleuve d'Oubli ; **oiseaux / chauves-souris** lointains ;
- animation douce des bâtiments (respiration de lueur), éclairage d'ambiance qui varie lentement.
Garde la **performance** : médiane ≤ 10 ms par image sur carte pleine (`outils/mesure_perf.gd`).

### D. Retours quand on joue
- **Chiffres flottants** (+ oboles au tribut, − au coût de construction), couleur par nature.
- **Effets** : montée de niveau d'une habitation, bâtiment desservi, alerte qui apparaît,
  feu / crue plus dramatiques ; **messages dans le journal** du HUD.
- **Sons** : `game/sons.gd` et `outils/creer_sons.py` existent déjà ; améliore **par synthèse de
  code seulement** (clic de bouton, pose, démolition, tribut, alerte, montée de niveau, ambiance
  douce en boucle). Aucun son d'un autre jeu, aucun fichier téléchargé. Volume réglable si c'est
  simple (menu pause).

### E. Premier regard
- **Habillage du menu principal** (la structure et les boutons sont faits en R1, §2.A2) : une vraie image d'accroche générée avec Scenario (porte du royaume, fleuve
  d'Oubli, silhouette de ville, passeur), en 16:9, avec le titre dessiné par le code (**ne demande
  jamais de texte à l'IA**). Boutons dans le nouveau thème. **Titre du jeu : « Asphodèle »** (choisi par Max le 2026-11-09,
  encore provisoire ; « Obole » écarté : trop proche du jeu Steam « O.B.O.L ») avec un sous-titre court dans le thème, par exemple « Cité du royaume des morts ».
  C'est un changement de **texte affiché** : la constante `Affichage.NOM_DU_JEU`, l'écran titre, le titre
  de la fenêtre **posé par le code** (`DisplayServer.window_set_title`) et les mentions dans `README.md` et
  `STYLE.md`. **Ne change surtout pas `application/config/name` dans `project.godot`** : ce nom détermine le
  dossier de sauvegarde de Godot, et le changer ferait perdre les parties de Max. Ne renomme ni
  fichier, ni export, ni identifiant.
- **Premières 30 secondes** : le tutoriel et la première partie doivent avoir de l'allure (ville
  de départ lisible, premier bâtiment qui surgit avec effet, premières âmes qui arrivent).

## 3. La grille de revue (ta boussole, à remplir en R0 puis à chaque étape)

Note chaque critère de 0 (mauvais) à 2 (bon) **sur des captures** (`outils/capture.gd`,
`capture_belle_ville.gd`, 1920×1080 et 1280×720), avec une phrase de justification. Sauve les
captures « avant » (R0) et « après » (chaque étape) dans `docs/refonte/` (ça fait aussi la vitrine).

| # | Critère | Comment le vérifier |
|---|---|---|
| 1 | **Lisible en 1 seconde** : on distingue les types de bâtiments | capture moyenne, sans lire un texte |
| 2 | **Contraste bâtiment / sol** | écart de luminance moyen mesuré par un petit script d'outils |
| 3 | **Couleur** : au moins 5 familles de teintes, chacune avec un rôle | palette relevée sur capture |
| 4 | **Air** : décor autour des bâtiments, pas de « mur » de blocs | comptage décor / bâtiments |
| 5 | **HUD cohérent** : même matière partout, icônes de même main | captures de tous les écrans |
| 6 | **HUD lisible** à 1280×720 : rien de coupé, texte ≥ 14 px, rien qui chevauche | captures + test de mise en page |
| 7 | **Retours** : chaque action importante a un effet visuel ou sonore | liste d'actions testées |
| 8 | **Vie** : ≥ 4 sortes de mouvements en même temps | capture vidéo courte ou images successives |
| 9 | **Performance** : médiane ≤ 10 ms, 10 ans d'endurance sans erreur | `mesure_perf.gd`, `endurance.gd` |
| 10 | **Premier regard** : écran titre et 30 premières secondes | captures |
| 11 | **Surprise** : l'image avant / après donne l'impression d'un autre jeu, d'une autre ambiance | image côte à côte, verdict honnête |

- **Règle d'or** : un changement ne doit **jamais baisser** le total. L'objectif de la nuit est
  d'arriver à **18 sur 22 ou plus**, et surtout à **plus de 9 points au-dessus** de la mesure de départ.
  Sois sévère et honnête : une note gonflée ne sert pas Max, qui jugera lui-même au matin.
- Ajoute la **critique d'ensemble en une phrase** : « un joueur qui voit ça pour la première fois,
  qu'est-ce qui le gêne en premier ? » Corrige ça avant le reste.

## 4. Phases et budget de temps

### R0 — Préparation et conception (T+0 h 00 à 1 h 00) — *réfléchis longuement*
1. `date` → journal. `git fetch`, choix de la base, création de `pc-refonte` (§1, Branches).
1 bis. **Regarde `docs/references/ref1_…png` et `ref2_…png`** (`Read`), décris en 10 lignes dans le journal ce que tu en retiens (taille du HUD, palette, espacement, onglets, plateau), et fais-en le point de départ de `DESIGN_REFONTE.md`.
2. Lis les documents listés en tête. Tests GUT et `$G --headless --quit` : note les chiffres.
3. **Inventaire des skills / agents / outils** disponibles (§1, « Réfléchir avant d'agir »).
4. **Diagnostic** : lance les captures actuelles, regarde-les (Read sur les PNG), remplis la
   **grille de revue de départ**. Liste ce qui est « moche » avec tes yeux, pas avec ceux du
   dernier journal.
5. **Écris `DESIGN_REFONTE.md`** (à la racine). **Sa première et sa plus grande partie est le « kit d'interface »** :
   liste complète des composants (cadre de panneau, bandeau du haut, bouton à 5 états, grille de catégories,
   ligne de bâtiment, jauge, pastille d'alerte, infobulle, fenêtre, mini-carte, journal, curseurs), pour chacun :
   matière, couleurs (hexadécimal), liseré, coins, taille de texte, icône, et comment il est fabriqué (code ou
   image). C'est la **bible de l'interface** : tout l'écran doit s'en déduire. Puis : verdict de Max résumé ; principes (5 maximum) ;
   **palette v2** (codes hexadécimaux et rôle de chaque couleur) ; **2 ou 3 variantes** de mise en
   page du HUD (schéma texte, avantages / inconvénients) puis **ton choix justifié** ; choix entre
   les deux voies de coloration des sprites (§2.B) ; liste des **assets à produire** (icônes,
   ornements, image titre, sprites) avec nombre d'images et coût estimé ; risques et plan B.
6. Crée `JOURNAL_NUIT_3.md` avec le modèle (§6). Commit + push. **Ne code pas l'interface avant
   que `DESIGN_REFONTE.md` soit écrit.**
7. **Essai d'assets** : une planche de 6 icônes (une par catégorie) avec Scenario, lue à 32 et
   48 px. Si les icônes sont illisibles ou incohérentes après 3 essais : icônes **dessinées par le
   code** (formes simples gravées), et note-le.

### R1 — Interface (T+1 h 00 à 3 h 30) — tag `refonte-R1` — **PRIORITÉ N°1**
Cahier des charges §2.A. Ordre : (1) thème commun (cadres, boutons, états) ; (2) barre du haut ;
(3) bas de l'écran : onglets, plateau de bâtiments, fiche d'information, journal ; (4) mini-carte ;
(5) **menu principal, menu pause, options, crédits, confirmation** (§2.A2) ; (6) fenêtres (aide, tutoriel, fin de partie, fiche) ; (7) 1280×720 et 1920×1080.
Tests : mise en page (rectangles du HUD qui ne se chevauchent pas, dans l'écran), **quels boutons du menu principal
existent avec ou sans sauvegarde, lecture et écriture de `reglages.cfg`**, conversion
mini-carte → case et case → mini-carte, clic exact conservé avec le panneau. Captures, grille de
revue, commit, tag.

**Porte HUD (obligatoire avant de passer à R2).** Tous ces points doivent être vrais, **preuves en captures
1920×1080 et 1280×720** dans `docs/refonte/` :
1. critères 5 (cohérence) et 6 (lisibilité) de la grille à **2 sur 2** ;
2. **tous les composants du kit** de `DESIGN_REFONTE.md` existent et sont visibles à l'écran (rien « à faire plus tard ») ;
3. **chaque écran** passe dans la même matière : jeu, menu de construction, infobulle, fiche, aide, tutoriel,
   **menu principal, menu pause, options, crédits, confirmation**, fin de partie ;
4. cinq états de bouton vérifiés (normal, survol, appuyé, désactivé, actif) ;
5. **test du regard neuf** : tu regardes la capture comme quelqu'un qui n'a jamais vu le jeu et tu écris en
   deux phrases ce que tu y vois ; si tu y lis « prototype » ou « rectangles gris », la porte n'est pas franchie.
Si la porte n'est pas franchie à T+3 h 30, **continue R1** : R3 puis R4 seront réduits en conséquence.

### R2 — Couleur, ambiance, sol, air (T+3 h 30 à 4 h 45) — tag `refonte-R2`
Cahier des charges §2.B. Ordre : (0) **étalonnage global, lumières et brume en couches** (§ Ambition) ; (1) palette v2 en constantes ; (2) sol plus sombre et plus
contrasté, chemins ; (3) socles colorés par catégorie ; (4) sprites : voie choisie en R0 ;
(5) décor autour des bâtiments ; (6) captures, grille, **test de la surprise**, commit, tag.

### R3 — Vie et retours (T+4 h 45 à 5 h 45) — tag `refonte-R3` *(réduit en premier si retard)*
Cahier des charges §2.C et §2.D. Ordre : flammes et fumées ; âmes qui vont quelque part ; barques ;
chiffres flottants ; effets ; sons ; journal des messages relié aux événements. Contrôle perf
et endurance à chaque ajout de mouvement.

### R4 — Premier regard (T+5 h 45 à 6 h 15, ou plus tôt) — tag `refonte-R4` *(réduit en second si retard)*
Cahier des charges §2.E : image d'accroche et habillage du menu principal au titre « Asphodèle » (la structure est déjà faite en R1), 30 premières secondes.

### R5 — File d'amélioration (à partir de la fin de R4, ou intercalée si R1–R4 finissent plus tôt)
**Passage obligatoire n°1 : l'interface, avec un œil neuf (au moins 45 minutes, réparties si besoin).** Relance les
captures de tous les écrans, refais la porte HUD de R1 point par point, et corrige : alignements au pixel, espacements
irréguliers, textes trop petits ou collés au bord, icônes de styles différents, états de bouton oubliés, infobulles,
fenêtres qui ne suivent pas la matière, coins ou liserés qui ne se raccordent pas, couleurs hors de la palette.
Un défaut d'interface passe **avant** tout autre.
Ensuite, traite **dans l'ordre**, **à la grille de revue** : prends le **critère le plus bas**, améliore-le,
reprends la mesure, commit. Pistes quand un critère est bas (liste non exhaustive, rien d'obligatoire) :
- infobulles et fiches au nouveau thème ; curseur selon l'outil (poser, démolir, sélection) ;
  contour / surbrillance du bâtiment survolé ; file d'alertes (pastilles qui se tassent) ;
- variantes de chemin (droite, virage, carrefour) ; rivage et ponts décoratifs ;
- éclairage d'ambiance qui change au fil des mois ; lueurs plus fortes la nuit ;
- transitions (ouverture / fermeture de panneau, fondus) ; zoom plus doux ;
- tutoriel remis au thème avec flèches / surbrillance ; écran de fin plus marquant ;
- cohérence de l'ensemble des icônes (planche 48 px) ; textes qui débordent à 1280×720 ;
- tests utiles pour tout le code écrit cette nuit ; suppression de tout test trompeur écrit cette nuit.

### Peaufiner, oui, mais de façon UTILE (demande de Max)
Un détail ne vaut le coup que si **un joueur le verrait ou le sentirait**. Avant chaque correctif de peaufinage :
1. **Classe-le par effet** et prends toujours le plus haut : (a) ce qu'on voit dans les 10 premières minutes
   (menu, tutoriel, premières constructions, interface) ; (b) ce qu'on voit **tout le temps** (barre du haut, panneau,
   bâtiments, sol, mouvements) ; (c) les états rares (feu, crue, ruine, fin de partie) ; (d) les micro-défauts
   de quelques pixels, seulement s'ils sont visibles à 100 % ou dans une zone très regardée.
2. **Preuve** : le message de commit nomme le défaut et les captures avant / après (`docs/refonte/…`). **Pas de
   changement qu'on ne voit pas sur une capture ou qu'aucun test ne mesure** : c'est du bruit, ne le fais pas.
3. **Aucune régression** : tests au vert, grille de revue qui ne baisse pas, performance (`mesure_perf.gd`) intacte. Sinon, annule.
4. **Pas de réécriture « pour faire joli »** : n'ouvre pas du code qui marche pour le reformuler. Pas de
   renommage, pas de déplacement de fichiers, pas de changement de style de code sans défaut associé.
5. Quand les défauts visibles sont épuisés, **passe à un chantier de profondeur** plutôt que de gratter :
   plus de variantes d'habitations et de décor (avec les crédits qui restent), animations plus riches, effets de
   « sensation de jeu » (retours, rythme, transitions), tutoriel et premières 30 secondes encore plus soignés,
   écran de fin de partie, ambiance sonore plus riche. Ces chantiers sont ce qui donne envie de jouer.
6. Tiens dans `JOURNAL_NUIT_3.md` un tableau « Peaufinage » : défaut | effet (a/b/c/d) | capture | commit | utile ? (oui / annulé).

### La ronde des détails (inépuisable : elle remplit tout le temps qui reste)
Quand tout le reste est fait, **recommence cette ronde en boucle**, en cherchant **plus fin à chaque tour**
(le verrou te renvoie un sujet à chaque refus de t'arrêter). Un défaut trouvé = un changement = un commit.
1. **Interface au pixel** : captures agrandies à 400 % ; alignements, espacements réguliers, texte collé au bord,
   icônes centrées à l'œil, liserés et coins qui se raccordent, cinq états de chaque bouton.
2. **Résolutions** : 1280×720, 1366×768, 1600×900, 1920×1080, 2560×1440 ; fenêtre redimensionnée à la souris ;
   débordements, chevauchements, textes illisibles.
3. **Bâtiments** : pour chacun des 22, pose, survol, sélection, ruine, feu, crue, socle coloré.
4. **Couleurs** : toute couleur écrite en dur dans `game/` hors des constantes de `Affichage` ; contraste de chaque texte.
5. **Mouvements** : saccades, départs synchronisés, éléments qui traversent un bâtiment, pics de temps par image
   (`outils/mesure_perf.gd`).
6. **Menus** : principal, pause, options, crédits, confirmation ; clavier (Entrée, Échap, focus visible), bords des
   boutons, avec et sans sauvegarde, durée et cohérence des fondus.
7. **Textes** : fautes, accords, mots de Rome oubliés, termes absents de `THEME_MORTS.md`, mots coupés ou trop longs.
8. **Sons** : niveaux relatifs, ambiance en boucle sans coupure audible, volume des options appliqué.
9. **Ambiance** : refaire l'image avant / après et pousser plus fort ce qui change le moins.
10. **Tests et robustesse** : tests des cas limites (carte pleine, partie vide, sauvegarde absente ou abîmée, clic
    au bord d'un panneau), `endurance.gd`, `verifier_sauvegarde.gd`, `simuler_partie.gd` (résultat identique).
11. **Revue de code** : relire son propre diff, simplifier, supprimer le code mort, commenter en français simple.
12. **Documentation** : `STYLE.md`, `README.md`, `REPRISE.md`, `ROADMAP.md`, `CREDITS.md`, `TODO.md`, `JOURNAL_NUIT_3.md`.
À chaque refus du verrou, écris dans le journal : « Tentation de conclure à T+X : refusée, je fais : … ».

### Fin (T+6 h 30 à 7 h 00) — *le verrou ne s'ouvre qu'à T+6 h 30*
1. **Revue de code** : lance le skill ou l'agent de revue de code que tu as sur ton propre diff
   (`git diff <base>..pc-refonte`) ; corrige les vrais problèmes, note le reste dans `TODO.md`.
2. Audits en lecture seule : `outils/simuler_partie.gd` (**le résultat doit être identique** aux
   10 ans de la nuit 2 : aucun chiffre de jeu n'a changé), `outils/verifier_sauvegarde.gd`,
   `outils/endurance.gd`, `outils/mesure_perf.gd`. Export Windows de debug testé.
3. Documentation : `STYLE.md` (nouvelle §11 « Refonte visuelle » : palette v2, thème du HUD,
   règles du décor), `README.md`, `REPRISE.md`, `ROADMAP.md`, `CREDITS.md`, `TODO.md` à jour.
4. Dernier contrôle : tests, `--headless --quit`, `git status` propre, `pc-refonte` poussée.
5. **Synthèse en tête de `JOURNAL_NUIT_3.md`** (§6), **avec la grille avant / après**, l'heure
   de fin (`date`), les crédits, les décisions à relire, la checklist du matin. Stop.

## 5. Si Scenario ne marche pas
Si le connecteur est indisponible, si le premier `dry_run` échoue 3 fois ou si le coût dépasse
10 crédits par image : **aucune génération**. Fais tout le reste : thème du HUD, cadres,
icônes dessinées par le code, mini-carte, couleur et socles **par code**, décor par code, vie,
retours, sons de synthèse, écran titre dessiné par le code. Note la raison dans le journal.

## 6. Modèle de `JOURNAL_NUIT_3.md`
```
# Journal de la nuit 3 — refonte visuelle

## Synthèse (à remplir à la fin)
- Début / fin / durée :
- Phases terminées : R0, R1, ...   Bloquées :
- Grille de revue : départ X / 22 → arrivée Y / 22 (tableau critère par critère)
- Crédits : images X / 120, crédits Y / 400, solde estimé
- Skills / agents utilisés et pourquoi :
- Tests : N passent (départ : M) ; perf médiane ; endurance ; simulation 10 ans identique : oui / non
- Branches : pc-refonte (commits ...), tags refonte-R1 à R4
- Ce qui reste moche à mon avis (honnête) :

## Décisions prises sans Max (à relire)
## Termes ajoutés au vocabulaire (à relire)
## Checklist du matin pour Max
1. `git fetch` ; `git switch pc-refonte` ; `git pull` ; lancer le jeu, jouer 10 minutes.
2. Regarder `docs/refonte/` (avant / après) et la grille de revue ci-dessus.
3. Dire ce qui plaît / déplaît : on garde l'étape (tag) ou on revient en arrière (`git switch refonte-R1`…).
4. Si tu aimes : fusionner `pc-refonte` dans `pc` (Max seulement).
5. Scenario : crédits restants, renouvellement le 6 décembre.

## Phase R0 ... R5 (une entrée par phase : fait, tests, grille, problèmes)
```
