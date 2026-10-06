# CLAUDE.md — Règles du projet

## Le projet
City-builder romain sur mobile (Android d'abord), inspiré de Caesar III, en parties courtes.
Développeur solo **débutant** : explique ce que tu fais en français simple, sans jargon inutile.
Réponds toujours en français.

## Stack (ne pas en changer sans accord)
- **Godot 4.7.1** (version standard, pas « .NET ») + **GDScript typé**
- **GUT 9.7.1** (tests, dans `godot/addons/gut/`)
- Export Android natif de Godot (session M1)
- ⚠️ Migration en cours (voir `MIGRATION_GODOT.md`) : l'ancien code TypeScript / Vite / Phaser /
  Vitest (`src/`, `package.json`…) reste **uniquement comme référence** jusqu'à la session M10.
  On n'y ajoute plus rien.

## Architecture — règle n°1
```
godot/
  data/   → valeurs du jeu (coûts, rayons, niveaux) recopiées de REGLES.md.
  sim/    → logique pure du jeu (grille, bâtiments, argent, évolution, temps).
            AUCUN nœud Godot, aucune scène, aucun affichage. Tout est testé avec GUT.
  game/   → scènes, affichage, caméra, tactile, interface.
            Lit l'état de sim/ et l'affiche. Ne contient AUCUNE règle de jeu.
  assets/sprites/ → les images.   tests/ → les tests GUT.   addons/gut/ → l'outil de test.
```
- La simulation ne sait pas qu'elle est affichée. L'affichage ne décide rien.
- Aucune valeur de jeu « en dur » dans le code : tout passe par `godot/data/`.
- Un test (`godot/tests/test_architecture.gd`) vérifie que `sim/` et `data/` n'utilisent pas l'affichage.
- Scènes très simples ; le reste est construit en GDScript (lisible et testable).

## Règles de travail — à respecter à chaque session
1. **Une seule tâche par session** : celle indiquée dans `ROADMAP.md`. Rien d'autre.
2. **Hors périmètre = interdit.** Si tu vois un bug, une amélioration ou une idée ailleurs,
   ajoute une ligne dans `TODO.md` et ne la corrige pas.
3. **Plan d'abord.** Avant de coder, présente un plan court (fichiers touchés, étapes)
   et attends ma validation.
4. **Les règles du jeu viennent de `REGLES.md`.** N'invente aucune valeur ni mécanique.
   S'il manque une info, pose la question.
5. **Pas de nouvelle dépendance** (npm ou module Godot) sans me demander.
6. **Tests obligatoires** pour tout ce qui est dans `src/sim/`.
7. **Mobile d'abord** : écran paysage, contrôles tactiles, aucune action qui dépend du survol souris.
8. **Aucun nom, image ou son issu de Caesar III** ou d'un autre jeu existant.
9. **Checkpoints 🔸 :** ce ne sont pas des sessions de code. Refuse de démarrer une session
   située après un checkpoint dont la ligne « Décision » est vide, et rappelle-le-moi.
10. **Session d'ajustement :** modifie uniquement `REGLES.md` et `src/data/`, rien d'autre.

## Fin de session — checklist obligatoire
1. Lancer les tests GUT (commande ci-dessous) : tout doit passer.
2. M'expliquer en 3 à 5 étapes comment vérifier moi-même que ça marche.
3. Me proposer un message de commit git.
4. Cocher la session dans `ROADMAP.md`.

## Commandes
- Lancer le jeu : ouvrir `godot/project.godot` dans Godot 4.7.1, puis ▶ (F5).
- Lancer les tests (sans écran) :
  `godot --headless --path godot -s addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json`
- Sessions cloud : Godot est installé automatiquement au démarrage (`scripts/installer_godot.sh`).
