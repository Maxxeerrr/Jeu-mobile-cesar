# Journal de la nuit 3 — refonte visuelle

## Synthèse
- **Début / fin / durée** : début 2026-11-09 22:25 ; dernier commit avant la coupure 00:05 ; **coupure de 3 h 15**
  (00:05 → 03:21) : la limite d'usage de Claude a été atteinte, la session a repris après sa remise à zéro ; fin
  vers 04:55 (le verrou des 6 h 30 compte depuis 22:25). Temps de travail effectif ≈ 3 h 15 (22:25 → 00:05, puis 03:21 → 04:55).
- **Phases terminées** : R0, R1 (porte HUD franchie), R2, R3, R4, R5 (une ronde des détails complète, pas deux), Fin. Bloquées : aucune.
- **Pas de « peaufinage épuisé »** : la ronde n'a été faite qu'une fois (3 h perdues à la limite d'usage) ; la nuit
  s'arrête au verrou des 6 h 30.
- **Grille de revue : départ 7 / 22 → arrivée 21 / 22**

| # | Critère | Départ | Arrivée | Pourquoi |
|---|---|---|---|---|
| 1 | Lisible en 1 s | 1 | 2 | maisons or, oubli turquoise, souvenir violet, vivres ambre, gardiens braise ; vue des besoins |
| 2 | Contraste bâtiment / sol | 0 | 2 | écart mesuré 0,09 → 0,30 (`outils/mesurer_contraste.py`, même vue) |
| 3 | Couleur | 0 | 2 | 6 familles à rôle + 4 saisons d'étalonnage |
| 4 | Air | 0 | 1 | décor autour des bâtiments, jardins, île sauvage ; le cœur d'une ville dense reste un bloc (c'est le plan du joueur) |
| 5 | HUD cohérent | 1 | 2 | une matière, icônes d'une même main (`docs/refonte/kit_d_interface.png`) |
| 6 | HUD lisible 1280×720 | 1 | 2 | texte ≥ 15 px, test de chevauchement, 5 résolutions regardées |
| 7 | Retours | 1 | 2 | chiffres flottants, journal, curseur selon l'outil, sons |
| 8 | Vie | 1 | 2 | lampes qui vacillent, 2 brumes, fumées, pèlerins, chauves-souris, lucioles, barque |
| 9 | Performance | 2 | 2 | médiane 4,9 → 6,6 à 9,9 ms selon les passages (≤ 10), endurance 10 ans sans erreur |
| 10 | Premier regard | 0 | 2 | menu principal plein écran à image d'accroche |
| 11 | Surprise | 0 | 2 | `docs/refonte/avant_apres_R2_ville.png`, `avant_apres_R4_titre.png` |

- **Crédits Scenario** : 8 images, 20 crédits (plafond 120 / 400) ; solde estimé ≈ 1 370.
- **Skills / agents utilisés** : `godot-ui-theming` (StyleBox maison, états, focus), cadre de `superpowers:brainstorming`
  pour comparer 3 mises en page (DESIGN_REFONTE §6), un agent de relecture en lecture seule sur tout le diff (phase Fin : 8 défauts réels trouvés, tous corrigés).
- **Tests** : 559 passent (départ 517) ; simulation 10 ans **identique** (revérifiée à 04:29 sur l'état final) ; `verifier_sauvegarde.gd` OK ; endurance
  10 ans sans erreur de script ; export Windows de debug fabriqué et lancé (300 images, sans erreur).
- **Branches** : `pc-refonte` poussée ; étiquettes locales `refonte-R1` à `refonte-R4`.
- **Ce qui reste moche à mon avis (honnête)** : le cœur d'une grande ville reste un mur de bâtiments (une règle :
  1 case = 1 bâtiment, on ne peut pas aérer sans changer le plan) ; les maisons riches (dômes gris) sont plus ternes
  que les autres (un reflet doré plus fort a été essayé : invisible, annulé) ; la police est celle de Godot (pas de
  police gravée, faute de réseau) ; la performance a peu de marge (6,6 à 9,9 ms selon les passages, plafond 10).

## Décisions prises sans Max (à relire)
- **Message de lancement reçu en image** : le verrou (`.claude/hooks/nuit.py`) n'avait pas noté le départ (le
  texte « SESSION_NUIT_3 » n'était pas lisible par le crochet, et les crochets venaient d'arriver par le `pull`).
  J'ai écrit moi-même l'heure de départ réelle (22:25:18) dans `.claude/nuit_debut.txt`, pour que la règle des
  6 h 30 s'applique comme prévu.
- **Branche `pc-gravure` locale en avance de 40 commits et en retard de 15** : fusion (pas de `rebase`), deux
  conflits (`TODO.md`, `ROADMAP.md`) résolus en gardant les deux côtés. Modifs locales non commitées mises de
  côté (`git stash`) : `project.godot` réécrit par l'éditeur (commentaires perdus, aucun réglage utile) **laissé
  dans le stash** ; les 3 lignes de `.gitignore` pour les clés de signature Android remises et commitées.
- **Base de `pc-refonte`** : `pc` ne contient pas `pc-gravure` → base = `pc-gravure` (après fusion).
- **Scenario** : projet « Default Project » de l'organisation de Max (le connecteur demande de nommer le projet ;
  c'est le seul, celui de la nuit 2).

## Termes ajoutés au vocabulaire (à relire)
- …

## Checklist du matin pour Max
1. `git fetch` ; `git switch pc-refonte` ; `git pull` ; lancer le jeu, jouer 10 minutes.
2. Regarder `docs/refonte/` (avant / après) et la grille de revue ci-dessus.
3. Dire ce qui plaît / déplaît : on garde l'étape (tag) ou on revient en arrière (`git switch refonte-R1`…).
4. Si tu aimes : fusionner `pc-refonte` dans `pc` (Max seulement).
5. Scenario : crédits restants, renouvellement le 6 décembre.

## Compteur Scenario
| Lot | Images | Crédits | Total images | Total crédits |
|---|---|---|---|---|
| R0 essai : planche de 6 icônes de catégories | 1 | 2 | 1 | 2 |
| R1 : planches ressources + boutons | 2 | 4 | 3 | 6 |
| R2 : 2 planches de décor (12 éléments, 11 gardés) | 2 | 4 | 5 | 10 |
| R4 : 2 images d'accroche 1920×1088, qualité moyenne (4 crédits) | 2 | 8 | 7 | 18 |
| R5 : 3ᵉ planche de décor (6 éléments, tous gardés) | 1 | 2 | 8 | 20 |

## Grille de revue
| # | Critère | Départ (R0) | Justification au départ |
|---|---|---|---|
| 1 | Lisible en 1 s | 1 | silhouettes distinctes, mais tout est os / gris : maisons et services se confondent de loin |
| 2 | Contraste bâtiment / sol | 0 | écart de luminance mesuré **0,08** (`outils/mesurer_contraste.py`) : sprites 0,47, sol 0,39 |
| 3 | Couleur (≥ 5 familles à rôle) | 0 | gris-vert, os, turquoise ; l'or n'est que dans le texte |
| 4 | Air | 0 | les quartiers forment des murs de blocs ; le décor (os, cailloux) est semé au hasard, pas autour des bâtiments |
| 5 | HUD cohérent | 1 | une seule matière, mais c'est celle d'un logiciel : rectangles gris, aucune icône |
| 6 | HUD lisible à 1280×720 | 1 | rien de coupé, mais la ligne du haut rétrécit jusqu'à 7 pt et les jauges écrivent en 8 pt (12 px) |
| 7 | Retours | 1 | sons et pose animée ; pas de chiffres, pas de journal, imprévus en texte dans la barre |
| 8 | Vie | 1 | âmes errantes, lucioles, brume, barque, âmes du fleuve : 4 sortes, mais toutes pâles et lentes, peu visibles |
| 9 | Performance | 2 | médiane **4,9 ms** (carte pleine, `mesure_perf.gd`) |
| 10 | Premier regard | 0 | petite boîte de 340 pt sur la carte assombrie ; un texte fantôme « Terre des morts » traîne derrière |
| 11 | Surprise | 0 | (référence) |
| | **Total** | **7 / 22** | |

**Critique d'ensemble (R0)** : « on dirait un prototype : des rectangles gris en haut et en bas, une ville
grise sur un sol gris ». C'est d'abord l'interface, puis l'absence de couleur.

## Phase R0 — préparation et conception
- **22:25** début. `git fetch`, fusion de `pc-gravure`, branche `pc-refonte` créée et poussée.
- **Tests de départ : 517 / 517** (38 scripts) ; `--headless --quit` sans erreur.
- **Perf de départ** : médiane 4,87 ms, 95ᵉ centile 34,8 ms (carte pleine).
- **Simulation 10 ans de départ** (référence pour la fin) : an 10 → 70 âmes, trésor −122, mécontentement 60,
  33 bâtiments, plan construit à 23 % (sortie complète gardée dans le bloc-notes de session ; elle sera rejouée).
- **Références de Max (10 lignes)** :
  1. ref1 : HUD ≈ 15 % de l'écran, tout flotte au-dessus de la ville, rien ne fait « barre pleine largeur ».
  2. ref1 : en haut à gauche un emblème rond suivi de 4 pastilles (icône + chiffre + variation par mois).
  3. ref1 : en haut à droite des boutons ronds (vues, objectifs, aide) puis pause / lecture / avance rapide.
  4. ref1 : date et compte à rebours du tribut sous les boutons, objectifs repliables à droite.
  5. ref1 : mini-carte en bas à gauche avec 4 boutons ronds empilés ; îlots aérés, jardins entre les bâtiments.
  6. ref1 refusée pour ses couleurs : blanc, bleu clair, cyan vif, smiley vert.
  7. ref2 : ardoise sombre bleu-vert, métal patiné, coins ouvragés fins, turquoise lumineux, or pour les ressources.
  8. ref2 : onglets de catégories à icône + nom, l'onglet actif est relié au plateau en dessous.
  9. ref2 : plateau de 8 miniatures avec noms, flèches de défilement aux deux bouts.
  10. ref2 : la ville est éclairée par ses lampes (or + turquoise) dans une nuit bleue : c'est la lumière qui colore.
- **Inventaire des outils** :
  - *Skills de conception* : `superpowers:brainstorming` (cadre de réflexion : options, choix justifié — appliqué
    en écrivant `DESIGN_REFONTE.md` §6 et §7 ; pas de dialogue possible, Max dort), `superpowers:writing-plans`,
    `game-ui-ux` (HUD, ancres, états des boutons, navigation clavier), `godot-ui-theming` (StyleBox, thème),
    `game-feel` / `godot-tweening` (retours, R3), `godot-shaders` (étalonnage, R2), `audio-design` / `godot-audio`
    (ambiance sonore, R3), `artifact-design` (non : rien à publier cette nuit).
  - *Relecture* : `code-review` et `superpowers:requesting-code-review` (phase finale), agents `Explore` en
    lecture seule pour relire.
  - *Outils du dépôt* : `capture.gd`, `capture_belle_ville.gd`, `mesure_perf.gd`, `endurance.gd`,
    `simuler_partie.gd`, `verifier_sauvegarde.gd`, `telecharger_scenario.py` ; **ajoutés cette nuit** :
    `outils/decouper_planche.py` (planche d'icônes → icônes), `outils/mesurer_contraste.py` (critère 2).
  - *Scenario* (connecteur MCP) : `model_run` GPT Image 2.5 Flare, `dry_run` = **2 crédits / image** (≤ 10 : on génère).
- **Diagnostic, avec mes yeux** (captures `docs/refonte/avant_*`) : barre du haut = une phrase de texte qui
  rétrécit ; six gros rectangles gris en bas ; la ville est un bloc os/gris sur un sol gris-vert de même valeur ;
  fiche et infobulles = rectangles à fil turquoise ; écran titre = petite boîte au milieu ; un fantôme de texte
  « Terre des morts » apparaît derrière la boîte du titre (infobulle de la carte restée visible) ; les jauges sont
  minuscules ; rien ne bouge assez pour se voir sur une capture.
- **Essai d'icônes (étape 7)** : une planche de 6 icônes de catégories (stèle, asphodèles, urne d'oubli, cierge,
  lanterne, pioche) **réussie au premier tirage** ; découpée, regardée à 32 et 48 px sur ardoise
  (`assets_ia/nuit3/apercu_icones_1_x3.png`) : lisibles, même main, fond vraiment transparent. → voie Scenario
  retenue pour les icônes.
- `DESIGN_REFONTE.md` écrit (direction d'ambiance, kit d'interface, palette v2, 3 variantes de HUD, choix A,
  coloration des sprites par la lumière, assets, risques).

## Phase R1 — interface (22:35 → 23:07)
- **Fait** : `ThemeHud` + `StyleBoxGravure` (la matière : ardoise en dégradé, grain, bord de métal éclairé
  d'en haut, liseré turquoise, coins en losange d'os, ombre) ; `Bouton` refait (normal, survol, appuyé,
  désactivé, focus clavier, actif, principal ; médaillon rond ; pictogrammes dessinés par le code) ;
  **barre du haut compacte** (emblème du Roi Sans-Tête, pastilles oboles / âmes / offrandes avec variation
  du mois et bulle de détails, impôt, date + sacrifice, vitesses, Retour, objectifs, journal, aide, menu) ;
  **onglets à icône + plateau** à miniatures (nom sur 2 lignes, prix en or qui passe au rouge si le trésor
  ne suffit pas, flèches de défilement) ; **mini-carte** (couleurs de catégorie, cadre de la caméra, clic
  et glissé, recentrer / zoom) ; **objectifs et menaces** (pastilles d'état, jauges) ; **journal** (pastilles
  qui se tassent et s'effacent + liste complète) ; fiche, infobulles, aide, tutoriel, fin de partie dans la
  matière ; **menu principal plein écran** (emblème, titre lumineux qui respire, Continuer + résumé, Nouvelle
  partie / Jouer, Comment jouer, Options, Crédits, Quitter, version) ; **menu pause** (Échap n'ouvre le menu
  que s'il n'y a rien à annuler) ; **Options** (3 volumes, fenêtre / plein écran, Rétablir, `user://reglages.cfg`) ;
  **Crédits** ; **confirmation** « Effacer la partie en cours ? » (remplace le double clic).
- **Icônes** : 3 planches Scenario (18 icônes : 6 catégories, 6 ressources, 6 boutons), 3 images, 6 crédits.
- **Tests** : 536 (+19 : réglages lus / écrits / abîmés, mini-carte aller-retour et couleurs, journal, menu
  principal avec / sans partie, HUD dans l'écran sans chevauchement, HUD ≤ 20 % de hauteur, panneau latéral
  ≤ 12 %, plateau qui défile, prix trop chers, cinq états du bouton). Le test de chevauchement a trouvé un
  vrai défaut (onglets qui grandissaient sur le plateau), corrigé.
- **Tests adaptés** : aucun ancien test modifié. `outils/capture.gd` adapté (confirmation, crédits, pause,
  options, journal ; la « date » survolée devient la pastille des oboles). `jauges_de_danger.gd` supprimé
  (remplacé par les jauges du panneau des objectifs).
- **Mesures** : HUD = 29 (haut) + 67 (onglets + plateau ouvert) = **96 pt sur 480 = 20 %** ; plateau fermé :
  49 pt (10 %). Panneau latéral : **102 pt = 12 %**. Texte le plus petit : 10 pt = **15 px à 1280×720**.
- **Porte HUD** (captures `docs/refonte/r1_1080/`, `r1_720/`, `r1_ville/`, planche `docs/refonte/kit_d_interface.png`) :
  1. critère 5 = 2 (une seule matière, icônes de la même main) ; critère 6 = 2 (rien de coupé à 1280×720,
     texte ≥ 15 px, test de chevauchement) ;
  2. tous les composants du kit sont à l'écran (planche du kit + captures) ;
  3. chaque écran passe dans la matière : jeu, construction, infobulle, fiche, aide, tutoriel, menu principal,
     pause, options, crédits, confirmation, fin de partie ;
  4. cinq états vérifiés (planche du kit, rangée du haut) ;
  5. **regard neuf** : « un city-builder nocturne avec une interface d'ardoise et de métal, des icônes gravées
     et une mini-carte ; l'interface fait jeu fini. La ville, elle, reste grise sur un sol gris : c'est elle
     qui fait encore prototype. » → **porte franchie** pour l'interface ; la ville est le travail de R2.
- **Grille après R1** : 1 Lisible 1 · 2 Contraste 0 · 3 Couleur 1 (or, turquoise, état vert/ambre/rouge dans
  le HUD, mais pas dans la ville) · 4 Air 0 · 5 HUD cohérent **2** · 6 HUD lisible **2** · 7 Retours 1 (journal,
  variations) · 8 Vie 1 · 9 Perf 2 · 10 Premier regard **1** (vrai menu, mais fond = carte grise) · 11 Surprise 1
  (l'interface change tout le haut et le bas de l'écran) → **12 / 22**.
- **Termes** : aucun mot nouveau hors `THEME_MORTS.md` (« Comment jouer », « Options », « Crédits »,
  « Journal », « Objectifs », « Menaces » sont des mots d'interface ordinaires).

## Phase R2 — couleur, ambiance, sol, air (23:08 → 23:22)
- **Étalonnage de tout l'écran** (`game/etalonnage.gd`, calque entre la ville et l'interface) : courbe de nuit
  (tons moyens creusés, lumières gardées), ombres teintées par saison, lumières réchauffées, saturation, halo
  autour de ce qui brille. **Cycle** : nuit turquoise (mois 1-3) → crépuscule violet (4-6) → braises (7-9) →
  aube bleue (10-12), qui glisse avec le temps du jeu, figé en pause (`LumiereDuRoyaume.etalonnage`). La teinte
  G4 de la « nuit des âmes » est réchauffée (sinon les braises restaient bleues) ; ses tests passent toujours.
- **Lumières** : la flaque de lumière sous chaque bâtiment prend la couleur de sa catégorie et déborde sur le
  sol ; une **lampe** par bâtiment (aux fenêtres) et la flamme des lanternes, urnes et bougies du décor,
  qui **vacillent chacune à son rythme** (calque additif `_lampes`). Les bâtiments prennent un reflet (14 %)
  de leur lampe.
- **Socles** : une dalle sombre de la couleur de la catégorie sous chaque bâtiment (cuite avec le sol).
- **Décor** (`game/decor_de_la_ville.gd`) : 11 éléments Scenario (2 planches, 4 crédits) posés sur l'herbe
  vide voisine des bâtiments, choisis selon le voisin (paniers d'offrandes près des vivres, urnes près de
  l'oubli, bougies près du souvenir, grilles près des gardiens, bancs, fleurs et arbres près des maisons,
  lanternes le long des chemins). Déterministe, sans effet sur le jeu. **Écarté** : les tombes de la planche
  (l'une porte une croix, symbole religieux réel).
- **Sol** plus sombre et plus froid (`414f4c` au lieu de `5e6659`), fleurs et os du sol plus discrets.
- **Brume** : une seconde couche, haute et violette, qui passe devant les bâtiments en sens inverse.
- **Mesures** : contraste bâtiments / sol **0,09 → 0,22** (même vue, `outils/mesurer_contraste.py`) ; perf
  médiane **5,9 ms** (départ 4,9) ; 541 tests (+5 : décor déterministe, jamais sur un bâtiment, ≥ 1 décor
  pour 3 bâtiments, chaque élément a son image, étalonnage par saison).
- **Test de la surprise** (`docs/refonte/avant_apres_R2_ville.png`, `avant_apres_R2_titre.png`) : « À gauche,
  un prototype en plein jour gris, des rectangles en guise d'interface. À droite, une cité nocturne éclairée
  par ses lampes, sur une île flottante, avec une interface de jeu d'ardoise. » C'est une autre ambiance.
  Ce qui change le moins : la forme des bâtiments (mêmes dessins, voulu par Max) et le plan de la ville.
- **Grille après R2** : 1 Lisible **2** (or des maisons, turquoise de l'oubli, violet du souvenir) · 2 Contraste
  **1** (0,22) · 3 Couleur **2** (turquoise, or / ambre, violet, braise, vert maladif, + saisons) · 4 Air **1**
  (décor ≥ 1 pour 3 bâtiments, mais le cœur de ville reste dense : c'est le plan du joueur) · 5 **2** · 6 **2**
  · 7 Retours 1 · 8 Vie 1 (lampes qui vacillent, 2 brumes, âmes, lucioles, mais peu visibles sur une image) ·
  9 Perf 2 · 10 Premier regard 1 · 11 Surprise **2** → **17 / 22**.

## Phase R3 — vie et retours (23:23 → 23:36)
- **Chiffres flottants** (`game/chiffres_flottants.gd`) : « −150 » en or au-dessus de ce qu'on pose (total
  d'un tracé au bout du tracé), « + rang » en vert au-dessus des maisons qui montent, « Sacrifice −225 » au
  centre de la ville le mois du sacrifice ; la variation des oboles du mois glisse sous la pastille.
- **Fumées** (`game/fumees.gd`) : fumée tiède des vivres, encens violet de la culture, vapeur turquoise des
  bains ; volutes décalées d'un bâtiment à l'autre.
- **Chauves-souris d'os** (`game/chauves_souris.gd`) : un vol de 4 à 7 toutes les 18 à 40 s, qui bat des ailes.
- **Pèlerins** : une âme errante sur trois part du pas d'une maison, suit le plus court chemin vers un
  service, en prend la couleur et y entre dans un éclat.
- **Ambiance sonore** (`outils/creer_sons.py --ambiance` → `assets/sons/ambiance.wav`) : 40 s en boucle
  sans couture (bourdon 55 / 82,5 Hz qui respire, vent filtré, 6 souffles, 4 clochettes lointaines avec échos) ;
  saut à la couture 462 contre un pas moyen de 597 (inaudible). Volume « Ambiance » des options, −15 dB de base.
  **Décision sans Max** : Max avait fait retirer la musique synthétisée le 2026-11-07 ; ceci n'est pas une
  mélodie mais un fond d'air, demandé par `SESSION_NUIT_3.md`. Curseur « Ambiance » à 0 pour l'éteindre.
  Les bruitages G5 (choisis par Max) ne sont **pas** refaits : l'outil n'écrit que l'ambiance avec `--ambiance`.
- **Journal** relié aux événements depuis R1.
- **Endurance** (10 ans réels avec l'affichage) : aucune erreur de script. `--headless --quit` : un nouvel
  avertissement (flux d'ambiance gardé à la fermeture) trouvé et corrigé (pas d'ambiance sans écran).
- **Tests** : 546 (+5 : fumées par catégorie, chiffres qui s'effacent, vol de chauves-souris, plus court
  chemin des pèlerins, nom de menace sur une ligne — ce dernier a trouvé « Mécontentement » coupé en deux).
- **Grille après R3** : 7 Retours **2** (pose : chiffre + son + rebond ; mois : journal, chiffres, sons ;
  imprévus : effets G2 + journal) · 8 Vie **2** (lampes qui vacillent, 2 brumes, fumées et encens, âmes et
  pèlerins, chauves-souris, lucioles, barque) → **19 / 22**.

## Phase R4 — premier regard (23:36 → 23:38)
- **Image d'accroche** (Scenario, 2 essais, 8 crédits) : la cité des morts sur son île flottante, le fleuve
  d'Oubli qui tombe en cascade dans le vide, le passeur et sa lanterne, une porte d'os éclairée de deux
  lanternes ambrées, aurore turquoise et violette ; le tiers gauche est un ciel vide, pour le menu. Choisie :
  `accroche_1` ; l'autre (`accroche_2`, plus « jardin ») est gardée dans `assets_ia/proposes_v2/accroche/`.
- Le menu principal la montre plein écran (elle s'approche très lentement, 40 s aller-retour), une bande de
  brume glisse devant et des lueurs montent ; le voile sombre à gauche garde les boutons lisibles.
- Premières 30 secondes : rideau qui s'efface, ville de départ sous l'étalonnage de nuit, premier bâtiment
  qui surgit avec son « −coût », premières âmes qui descendent (G4).
- Image avant / après : `docs/refonte/avant_apres_R4_titre.png`.
- **Grille après R4** : 10 Premier regard **2** → **20 / 22**.

## Peaufinage
| Défaut | Effet (a/b/c/d) | Capture | Commit | Utile ? |
|---|---|---|---|---|
| impôt : texte loin de son icône ; vitesses hors de leur plaque | b | barre du haut à 200 % | « pastille d'impôt construite comme les autres » | oui |
| bulle d'un bouton restée sur la fenêtre qu'il ouvre | a | journal 1280×720 | « la bulle d'un bouton disparaît… » | oui |
| curseur identique quel que soit l'outil | b | — (test) | « la lueur du curseur dit l'outil » | oui |
| contraste bâtiments / sol 0,22 | b | mesure | « sol encore un peu plus sombre… 0,30 » | oui |
| 15 « + rang » d'un coup, illisibles | b | vue des besoins | « quatre « + rang » au plus » | oui |
| écran de fin terne | c | victoire avant / après | « écran de fin plus marquant » | oui |
| île vide au premier regard ; décor retourné décalé de son ombre | a | tutoriel, berges à 200 % | « décor sauvage… corrige le décor retourné » | oui |
| médiane perf montée à 9,3 ms | b | `mesure_perf.gd` | « halo sur un seul anneau » | oui |
| dômes gris des maisons riches ternes (reflet doré 22 %) | b | comparaison à 200 % | — | **annulé** : effet invisible |

- Tentation de conclure à T+5 h 04 : refusée, je fais : ronde n° 1 (interface à 400 %).

## Fin — relecture du code (agent en lecture seule, 03:25 → 03:35)
8 défauts réels trouvés, **tous corrigés** (3 verrouillés par des tests) :
1. une fenêtre rouverte pendant son fondu de fermeture comptait pour fermée (Échap ×3 rapide : temps bloqué) ;
2. F11 ne mettait pas à jour les options (un réglage de volume remettait l'ancien mode) ;
3. **Espace validait le bouton qui a le focus** : sur l'écran de défaite, Espace (réflexe de pause) effaçait la
   partie. Espace est retirée de « valider » (Entrée suffit) ;
4. aide et menu de pause s'écrasaient la vitesse mémorisée (temps bloqué ou ville qui tourne derrière le menu) ;
5. une pastille du journal apparaissait sur la liste ouverte ;
6. le bouton Objectifs était inerte pendant le tutoriel (il est maintenant éteint) ;
7. la mini-carte recalculait 16 192 pixels par action (la case de chaque pixel est maintenant calculée une fois) ;
8. un pèlerin continuait sur un chemin démoli ou vers un service disparu.
En plus : fumées redessinées 30 fois par seconde. 553 tests ; endurance 10 ans sans erreur.

## Fin — ronde des détails (03:29 → …)
- 400 % : boutons de la mini-carte alignés sur son cadre, mini-carte lissée, jauge en retrait du bord.
- Tutoriel : les objectifs cèdent toujours la place à sa bulle.
- Bâtiments / aléas : l'encens violet se confondait avec la flamme errante → encens gris lilas pâle
  (`docs/refonte/ronde_encens_contre_feu.png`).
- Sensation de jeu : la zone d'un service s'allume une seconde à la pose ; le plateau apparaît en fondu (un essai
  avec déplacement a été refusé par le test de mise en page, gardé en fondu seul).
- Sons (mesurés, pas écoutés) : ambiance ≈ −32 dB effectifs, bruitages −22 à −26 dB : un fond. Le clic de G5 est
  très faible (−47 dB effectifs) : choix de Max, non touché.
- Profondeur : 3ᵉ planche de décor (champignons lumineux, stèle vierge, cairn à bougie, arche d'os, saule mort, vasque).
- Textes : l'aide disait « contour orange » (feu) et « contour bleu » (inondation), et décrivait l'ancienne barre
  du haut (survol de la date, bouton « ? ») ; le tutoriel renvoyait à « Travailleurs dans la barre du haut ». Tout
  est réécrit pour l'interface actuelle, sans changer un chiffre.
- L'aide ne recouvre plus les boutons de la mini-carte.
- Écran de fin : lueurs or (victoire) ou braises (défaite) qui montent.
- Aperçu de pose aux couleurs d'état de la palette (le vert « logiciel » disparaît).
- La variation des oboles s'allume dans sa pastille (elle glissait sur la fiche d'information).
- Journal : la liste ne colle plus au titre. Fenêtres opaques (la pause transparaissait sous les options).
  Crédits : de l'air avant « Retour », ligne « Ambiance sonore ». Bulle d'un bâtiment du plateau au-dessus des onglets.
- Essai annulé : planche du kit refaite à l'état final (moins lisible que celle de R1, gardée telle quelle).
- Performance (04:15) : des mesures entre 6,6 et 9,5 ms sur la même version ; couper le décor ou les fumées ne
  change rien de net (6,6 à 9,1 ms), donc c'est la machine qui varie, pas une couche. Toujours sous le plafond de
  10 ms, mais **avec peu de marge** : à surveiller si on ajoute encore des choses qui bougent (noté dans TODO).
- Robustesse (04:18) : exécutable lancé avec une sauvegarde abîmée et un `reglages.cfg` abîmé : il démarre (partie neuve, réglages par défaut), seul le message prévu « Sauvegarde illisible » s'affiche.
- Contraste des textes (calculé, seuil 4,5) : texte 12,2 · discret 5,8 · titres 11,6 · or 8,4 · états 7,9 à 8,6 · danger 4,1 → **4,8** (rouge éclairci `eb6455`) · bouton « Effacer » 5,5 · texte sur plaque 10,4.
- Le mois du sacrifice, le compte à rebours pulse ; l'emblème du roi remplit son médaillon avec une lueur d'or.

## Dernier contrôle (04:29, état final)
559 tests ; `--headless --quit` sans erreur ni avertissement ; simulation 10 ans identique ; sauvegarde OK ;
endurance 10 ans sans erreur ; médiane 6,8 à 9,2 ms ; export Windows de debug refait (`builds/jeu.exe`).

## Fin de la nuit (04:34)
Dernier contrôle sur l'état livré : 559 tests, `--headless --quit` propre, simulation 10 ans identique, `builds/jeu.exe` refait. `pc-refonte` poussée, rien en attente. Les 20 minutes qui restent jusqu'au verrou (04:55) : aucune nouveauté (règle des 30 dernières minutes).

- Tentation de conclure à T+6 h 09 : refusée, je fais : ronde n° 2 (résolutions).
- Ronde n° 2 (résolutions, 04:35) : 1366×768, 1600×900, 2560×1440 (jeu, plateau, aide, menu principal, fiche) : rien ne déborde, rien ne se chevauche, texte lisible. Rien à corriger.
- Performance, série de 8 mesures (04:47, état livré) : 6,6 · 6,7 · 6,8 · 7,0 · 7,2 · 9,2 · 9,3 · 9,9 ms. Toujours sous 10 ms, mais un passage sur trois frôle le plafond : **à regarder avant d'ajouter quoi que ce soit qui bouge** (piste : le halo de l'étalonnage, mesuré à ~2 ms).
- Derniers contrôles en lecture seule (04:40 → 04:47) : endurance, sauvegarde, tous les outils de capture (jeu 1280×720 et 1920×1080, aléas, tutoriel, kit, saisons) sans erreur de script ; 559 tests ; export refait.
