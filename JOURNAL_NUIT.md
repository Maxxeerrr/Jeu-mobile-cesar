# Journal de la nuit — pivot PC

## Synthèse (à remplir à la fin)
- Phases terminées : P0, P1   - Bloquée : aucune
- Tests : 364 passent / 364 au départ (le brief annonçait 225, chiffre périmé)
- Commits : voir `git log` de la branche `pc`

## À relire par Max (décisions prises sans lui)
- La branche `pc` locale a été créée à partir de `main` (qui contenait déjà la fusion de `origin/pc`), pas de `origin/pc` seule : elle contient donc aussi tes 2 commits d'avance sur GitHub.
- L'étiquette `mobile-final` pointe sur `origin/main` (état publié avant le pivot), pas sur ces 2 commits.
- **P1, méthode d'agrandissement :** au lieu de multiplier chaque taille de `game/` par la constante (risqué, des centaines de nombres), l'agrandissement passe par le réglage de Godot `content_scale_factor`, alimenté par **une seule constante** `Affichage.ECHELLE_INTERFACE`. Il agrandit d'un coup l'interface **et** la carte : même résultat que le brief, aucun nombre à toucher. Les tailles de `game/` restent en « points d'interface ». Facile à défaire (deux lignes dans `scene_jeu.gd`).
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
