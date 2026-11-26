# CLAUDE.md — Règles du projet

## Le projet
City-builder dans le **royaume des morts**, sur PC (Windows), en parties courtes. La boucle de jeu
s'inspire des city-builders classiques (Caesar III), mais aucun nom, image ni son n'en est repris.
Le monde et le vocabulaire sont dans `THEME_MORTS.md`, le style des images dans `STYLE.md`
(décidés le 2026-11-06).
Pivot décidé le 2026-11-05 : l'état mobile est gardé sous l'étiquette git `mobile-final`.
Développeur solo **débutant** : explique ce que tu fais en français simple, sans jargon inutile.
Réponds toujours en français.

## Stack (ne pas en changer sans accord)
- **Godot 4.7.1 (version standard, pas .NET)** + **GDScript typé** (`var tresor: int = 0`)
- **GUT 9.7.1** (tests, dans `godot/addons/gut/`)
- Export Windows natif par Godot (`builds/jeu.exe`, ignoré par git). L'export Android
  existe encore (preset conservé) mais n'est plus maintenu.
- L'ancienne version TypeScript / Phaser a été supprimée en M10 (elle reste dans
  l'historique git, avant le commit de M10).

## Architecture — règle n°1
```
godot/
  sim/    → logique pure du jeu (grille, bâtiments, argent, évolution, temps).
            AUCUN nœud Godot, aucun affichage (RefCounted / Resource seulement).
            Tout est testé avec GUT.
  data/   → valeurs du jeu (coûts, rayons, niveaux) recopiées de REGLES.md.
  game/   → scènes, affichage, caméra, souris et clavier, interface.
            Lit l'état de sim/ et l'affiche. Ne contient AUCUNE règle de jeu.
  assets/sprites/ → images
  tests/  → un test_xxx.gd par fichier de sim/ ; test_architecture.gd vérifie la règle n°1
```
- La simulation ne sait pas qu'elle est affichée. L'affichage ne décide rien.
- Aucune valeur de jeu « en dur » dans le code : tout passe par `godot/data/`.
- Scènes simples ; le reste est construit en GDScript (lisible et testable).

## Règles de travail — à respecter à chaque session
1. **Une seule tâche par session** : celle indiquée dans `ROADMAP.md`. Rien d'autre.
2. **Hors périmètre = interdit.** Si tu vois un bug, une amélioration ou une idée ailleurs,
   ajoute une ligne dans `TODO.md` et ne la corrige pas.
3. **Plan d'abord.** Avant de coder, présente un plan court (fichiers touchés, étapes)
   et attends ma validation.
4. **Les règles du jeu viennent de `REGLES.md`.** N'invente aucune valeur ni mécanique.
   S'il manque une info, pose la question.
5. **Pas de nouvelle dépendance** (module Godot, addon…) sans me demander.
6. **Tests obligatoires** pour tout ce qui est dans `godot/sim/`.
7. **PC d'abord** : écran 16:9 (1920×1080 de base), souris + clavier, toute action faisable
   au clic ; le survol est permis pour informer, jamais pour agir.
8. **Aucun nom, image ou son issu de Caesar III** ou d'un autre jeu existant. Le vocabulaire
   affiché au joueur vient de `THEME_MORTS.md` : n'invente aucun terme.
9. **Checkpoints 🔸 :** ce ne sont pas des sessions de code. Refuse de démarrer une session
   située après un checkpoint dont la ligne « Décision » est vide, et rappelle-le-moi.
10. **Session d'ajustement :** modifie uniquement `REGLES.md` et `godot/data/`, rien d'autre.
11. **Session de rethème (T1) :** exception à la règle 10, décrite dans `BRIEF_THEME_MORTS.md` :
    elle ne change que des **textes affichés** (data, game, messages de sim, vocabulaire de
    `REGLES.md`), jamais un chiffre, une règle ni un identifiant interne.

12. **Session de refonte visuelle (nuit 3) :** exception décrite dans `SESSION_NUIT_3.md` : elle
    touche `game/`, `assets/`, `outils/`, `assets_ia/` et la documentation, **jamais** `godot/sim/`,
    `REGLES.md` ni un chiffre de jeu. L'organisation de l'interface s'inspire des city-builders en
    général ; aucun dessin, nom ni son de Caesar III ou de SimCity n'est repris (règle 8).

13. **Sessions de la refonte visuelle (étape 1 : palette et sol ; étape 2 : lumière et brume)** : décision
    D9 de Max (2026-11-14, « Oui, go » ; étape 2 lancée par Max le même jour, mission 2.0), exception décrite
    dans `experimentation_visuelle/13_PLAN_PRODUCTION.md` et `16_PREPARATION_ETAPE_1.md`. Même périmètre que la règle 12 : `godot/game/`, `assets/`, `outils/`,
    documentation ; **jamais** `godot/sim/`, `REGLES.md` ni un chiffre de jeu. Branche `pc-refonte`.
    Les bâtiments à plusieurs cases (qui touchent `sim/`) demanderont une règle à part, à l'étape 4.

14. *Session « jouable » (2026-11-26) : exception décrite dans `SESSION_JOUABLE.md`. Elle peut changer des chiffres et
    ajouter les mécaniques listées au §4 de ce fichier, dans `sim/`, `data/`, `game/`, `REGLES.md` (section 21) ; tout
    changement de règle est mesuré, testé et noté « à relire ». Jamais les grands bâtiments 2×2, jamais `main`.*

## Fin de session — checklist obligatoire
1. Lancer les tests GUT et vérifier que le projet s'ouvre sans erreur : tout doit passer.
2. M'expliquer en 3 à 5 étapes comment vérifier moi-même que ça marche.
3. Me proposer un message de commit git.
4. Cocher la session dans `ROADMAP.md`.

## Commandes
Godot : `C:\Godot\Godot_v4.7.1-stable_win64_console.exe` (noté `$G` ci-dessous), à lancer depuis `godot/`.
- Lancer le jeu : ouvrir `godot/project.godot` dans Godot, puis ▶ (F5)
- Tests : `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
- Vérifier le projet : les tests ci-dessus + `$G --headless --quit` sans erreur
- Export Windows de debug : `$G --headless --export-debug "Windows Desktop" ../builds/jeu.exe`
  (ancien, non maintenu : APK Android `$G --headless --export-debug Android ../builds/jeu.apk`)
- Équilibrage (un joueur automatique joue 10 ans) :
  `$G --headless -s outils/simuler_partie.gd` (ajouter `-- --detail` pour le détail mensuel)
- Le jeu est-il gagnable ? (un joueur automatique prudent joue plusieurs parties de 10 ans) :
  `$G --headless -s outils/simuler_partie_prudente.gd -- --parties 6` (environ 1 minute par partie ;
  options : `--detail`, `--declaration arrangee` ou `truquee` pour l'audit)
- Vérifier la sauvegarde (joue, ferme, relance, compare) sans toucher à la vraie partie :
  `APPDATA=<dossier-temporaire> $G -s outils/verifier_sauvegarde.gd`
- Captures d'écran de contrôle (gestes simulés, avec une fenêtre ; au doigt jusqu'à P2, puis clics et clavier) :
  `$G -s outils/capture.gd -- <dossier>`
