# Journal de la nuit — pivot PC

## Synthèse (à remplir à la fin)
- Phases terminées : P0, P1, P2   - Bloquée : aucune
- Tests : 371 passent / 364 au départ (le brief annonçait 225, chiffre périmé ; +7 en P2)
- Commits : voir `git log` de la branche `pc`

## À relire par Max (décisions prises sans lui)
- La branche `pc` locale a été créée à partir de `main` (qui contenait déjà la fusion de `origin/pc`), pas de `origin/pc` seule : elle contient donc aussi tes 2 commits d'avance sur GitHub.
- L'étiquette `mobile-final` pointe sur `origin/main` (état publié avant le pivot), pas sur ces 2 commits.
- **P1, méthode d'agrandissement :** au lieu de multiplier chaque taille de `game/` par la constante (risqué, des centaines de nombres), l'agrandissement passe par le réglage de Godot `content_scale_factor`, alimenté par **une seule constante** `Affichage.ECHELLE_INTERFACE`. Il agrandit d'un coup l'interface **et** la carte : même résultat que le brief, aucun nombre à toucher. Les tailles de `game/` restent en « points d'interface ». Facile à défaire (deux lignes dans `scene_jeu.gd`).
- **P2, démolir d'un clic :** sans bouton « Valider », la démolition se fait aussi d'un seul clic (comme la pose). « Retour » / Ctrl+Z la défait, prix compris.
- **P2, Échap / clic droit** reculent d'un pas, dans cet ordre : tracé en cours → bâtiment en main → fiche ouverte → catégorie ouverte. Échap ferme aussi l'Aide.
- **P2, Espace** relance le temps à la vitesse d'avant la pause (×1 au départ).
- **P2, pincement à deux doigts retiré** (le geste n'existe pas à la souris) ; le défilement de l'Aide et du tutoriel au glissé gauche est gardé (il marche à la souris).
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
