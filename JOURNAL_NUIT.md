# Journal de la nuit — pivot PC

## Synthèse (à remplir à la fin)
- Phases terminées : P0, P1, P2, P3, P3 bis, P4 (décidée par Max), P5   - Bloquée : aucune
- Tests : 371 passent / 364 au départ (le brief annonçait 225, chiffre périmé ; +7 en P2, +4 en P3 : 375 ; +9 en P5 : 384)
- Commits : voir `git log` de la branche `pc`

## À relire par Max (décisions prises sans lui)
- La branche `pc` locale a été créée à partir de `main` (qui contenait déjà la fusion de `origin/pc`), pas de `origin/pc` seule : elle contient donc aussi tes 2 commits d'avance sur GitHub.
- L'étiquette `mobile-final` pointe sur `origin/main` (état publié avant le pivot), pas sur ces 2 commits.
- **P1, méthode d'agrandissement :** au lieu de multiplier chaque taille de `game/` par la constante (risqué, des centaines de nombres), l'agrandissement passe par le réglage de Godot `content_scale_factor`, alimenté par **une seule constante** `Affichage.ECHELLE_INTERFACE`. Il agrandit d'un coup l'interface **et** la carte : même résultat que le brief, aucun nombre à toucher. Les tailles de `game/` restent en « points d'interface ». Facile à défaire (deux lignes dans `scene_jeu.gd`).
- **P2, démolir d'un clic :** sans bouton « Valider », la démolition se fait aussi d'un seul clic (comme la pose). « Retour » / Ctrl+Z la défait, prix compris.
- **P2, Échap / clic droit** reculent d'un pas, dans cet ordre : tracé en cours → bâtiment en main → fiche ouverte → catégorie ouverte. Échap ferme aussi l'Aide.
- **P2, Espace** relance le temps à la vitesse d'avant la pause (×1 au départ).
- **P2, pincement à deux doigts retiré** (le geste n'existe pas à la souris) ; le défilement de l'Aide et du tutoriel au glissé gauche est gardé (il marche à la souris).
- **P3, échelle de l'écran : 2,25** (au lieu de 3,0). L'écran utile fait 853 × 480 points, à 1920×1080 comme à 1280×720 : texte de base de 15 pixels à 1280×720, 22 à 1920×1080. 2,0 rendait le texte trop petit à 1280×720 ; 2,5 laissait peu de gain de place.
- **P3, la barre du haut** garde l'ouverture automatique des détails en cas d'alerte (révolte, famine, émeute, manque de travailleurs, objectif en danger), comme avant. Le tribut et les imprévus sont maintenant sur la ligne principale, qui passe en couleur d'alerte quand le tribut approche ou qu'un imprévu frappe.
- **P3, clic droit** : quand il n'y a plus rien à annuler, un clic droit sur la carte ouvre la fiche de la case (le brief : « la fiche détaillée reste accessible au clic droit »). Le clic gauche sans rien en main l'ouvre aussi, comme avant.
- **P3, infobulles maison** : une bulle dessinée par le jeu (`game/infobulle.gd`), pas celle de Godot : elle apparaît tout de suite, garde la taille et les couleurs du jeu, et se teste sur captures.
- **P5, le sol** est dessiné par le code (décision de Max au checkpoint P4) : les images carrées actuelles (herbe, eau, rocher, route, parcelle) sont plaquées sur les losanges. Les losanges sont agrandis de 0,35 unité pour éviter de fins traits entre deux cases.
- **P5, les bâtiments** gardent leurs images pixel art 32×32, posées debout, le pied sur la pointe du bas de leur losange. Comme elles font 32 de haut pour un losange de 16, elles débordent sur les cases de derrière : c'est voulu (impression de hauteur), mais ces images dessinées « de face » ont l'air un peu décalées sur des losanges. P6 les remplacera.
- Phase 6 (S17, S18) : laissée telle quelle dans `ROADMAP.md`, mais notée « à relire » dans `REPRISE.md` car ses plans parlent de tactile.

## Phase P0 — Cadrage
- Fait : branche `pc`, étiquette `mobile-final` poussée, `CLAUDE.md` (PC d'abord, export Windows), `README.md`, `REPRISE.md` (état corrigé), `ROADMAP.md` (section Pivot PC, S16 mise de côté).
- Tests : 364 / 364 avant tout changement.
- Problèmes : aucun.

## Phase P1 — Projet PC
- Fait : `project.godot` (base 1920×1080, fenêtre 1280×720 redimensionnable, rendu `gl_compatibility`, plus de « Mobile » ni d'orientation forcée, filtre inchangé) ; `Affichage.ECHELLE_INTERFACE = 3.0` et `TAILLE_FENETRE_MINIMALE` (1280×720) appliqués dans `scene_jeu.gd` ; preset « Windows Desktop » ajouté (Android intact) ; export debug réussi (`builds/jeu.exe`, modèles installés).
- Tests : 364 / 364. `--headless --quit` : seulement les 2 avertissements déjà notés dans `TODO.md`.
- Captures : `godot/captures_pc/1920x1080/` et `godot/captures_pc/1280x720/` (33 chacune, `outils/capture.gd` lancé avec `--resolution`, sans changer l'outil). Écran titre, ville, fiche, aide : mise en page identique.
- Problèmes : la capture « 1920×1080 » fait 1920×1061 (l'écran de Max ne laisse pas plus de hauteur à une fenêtre). La taille minimale de fenêtre n'a pas été essayée à la main.

## Phase P2 — Souris et clavier
- Fait : `game/commandes_de_camera.gd` réécrit (glissé clic droit / molette, zoom au curseur, déplacement et zoom au clavier, plus de doigts) ; `game/raccourcis.gd` (actions nommées, touches physiques pour ZQSD/WASD) ; `game/scene_jeu.gd` : appuis par `_unhandled_input`, relâchements et mouvements par `_input` (un tracé qui finit sur une barre se termine bien), aperçu vert/rouge qui suit le curseur, un clic pose, glisser trace ; `game/barre_de_construction.gd` : boutons Valider, Annuler et Tracer retirés ; `outils/capture.gd` simule clics, glissés, molette et touches.
- Raccourcis réellement en place : flèches et ZQSD (WASD en QWERTY) = déplacer ; + / - = zoom ; molette = zoom au curseur ; Espace = pause ; 1 = ×1 ; 2 = ×2 ; Échap = annuler / fermer l'Aide ; F11 = plein écran ; Ctrl+Z = Retour ; clic droit = annuler ; glisser clic droit ou clic molette = déplacer la carte.
- Tests : 371 / 371 (nouveau `tests/test_commandes_de_camera.gd` : zoom autour du curseur, limites, glissé, clic court, raccourcis AZERTY).
- Captures : `godot/captures_pc/p2c_1280x720/` et `godot/captures_pc/p2_1920x1080/` (45 chacune) : aperçu vert sous le curseur, puits posé d'un clic avec aperçu rouge dessus, case occupée refusée, pose en série, Ctrl+Z, tracé de route en cours et posé, parcelles en rectangle puis Retour, clic droit, Échap, glissés, molette, touches, pause, ×2, Aide.
- Problèmes : aucun bloquant. Les textes de l'Aide et du tutoriel parlent encore de « touchez », « Tracer » et « Valider » : c'est l'étape 5 de P3. F11 et la taille minimale de fenêtre n'ont pas été essayés à la main.

## Phase P3 — Interface PC
- Fait : `game/barre_du_haut.gd` (une ligne + détails au survol ou au clic de la date) ; `game/scene_jeu.gd` (répartition des textes de la barre, bulle de la carte, fiche au clic droit) ; `game/infobulle.gd` (nouveau) ; `game/barre_de_construction.gd` (infobulles : prix, entretien, service et rayon, travailleurs, blé de la ferme et du grenier, tirés de `data/`) ; `Affichage.ECHELLE_INTERFACE = 2.25` ; textes de `game/aide.gd` (nouvelles sections « Construire » et « Souris et clavier »), `game/tutoriel.gd` et `game/ecran_titre.gd` passés au clic.
- Tests : 375 / 375 (nouveau `tests/test_infobulles.gd`).
- Captures : `godot/captures_pc/p3_225_1920x1080/` et `godot/captures_pc/p3_225_1280x720/` (50 chacune) : barre sur une ligne, détails au survol de la date, infobulle du menu (route, temple), infobulle de la carte, fiche au clic droit, Aide.
- Problèmes : aucun bloquant. Le panneau de construction n'a pas été redessiné : il montrait déjà nom et prix une fois la catégorie ouverte. P3 bis (préparer P4) n'est pas faite.

## Phase P3 bis — Préparer P4
- Fait : `STYLE.md` (modèle, champs `À DÉCIDER PAR MAX`), section « Banc d'essai P4 » dans `PROMPTS_IMAGES.md` (bloc commun + 8 prompts), fiche « 🔸 P4 » dans `ROADMAP.md` avec « Décision : » vide.
- Tests : non relancés (documents seulement ; dernier passage : 375 / 375 en P3).
- Aucune image générée. Règle 9 : P5 reste bloquée tant que la « Décision » de P4 est vide, sauf si Max déplace P5 avant P4.

## Phase P5 — Vraie isométrie
- Fait : `game/affichage.gd` (géométrie : `centre_sol`, `losange`, `losange_retreci`, `rect_sol`, `rect_debout`, `case_sous` exacte, `taille_du_monde`, `ordre_de_dessin` en diagonales) ; `game/dessin_de_la_carte.gd` (sol, eau, crues, bâtiments dans l'ordre de profondeur, ombres, marques en losanges) ; `game/effets_de_la_carte.gd` (ruines en losange) ; `outils/vitrine.gd` (cadrage). Rien dans `sim/` ni `data/`.
- Tests : 384 / 384 (nouveau `tests/test_isometrie.gd` : aller-retour de chaque case, pointes et bords des losanges, proportions 2:1, carte entière dans le monde, pied des bâtiments, ordre de profondeur).
- Captures : `godot/captures_pc/p5_1280x720/`, `p5_1920x1080/` (scénario complet, 50 chacune) et `p5_vitrine/` (ville au bord de la rivière, incendie, crue, fiches).
- Problèmes : aucun bloquant. Un essai en gros plan (script temporaire, supprimé ensuite) a confirmé que la sélection, l'aperçu et les bâtiments tombent sur la bonne case.
