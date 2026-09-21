# CLAUDE.md — Règles du projet

## Le projet
City-builder romain sur mobile (Android d'abord), inspiré de Caesar III, en parties courtes.
Développeur solo **débutant** : explique ce que tu fais en français simple, sans jargon inutile.
Réponds toujours en français.

## Stack (ne pas en changer sans accord)
- TypeScript + Vite
- Phaser (moteur 2D)
- Vitest (tests)
- Capacitor (emballage Android — seulement en session 16)

## Architecture — règle n°1
```
src/
  sim/    → logique pure du jeu (grille, bâtiments, argent, évolution, temps).
            AUCUN import de Phaser ici. Tout est testé avec Vitest.
  data/   → valeurs du jeu (coûts, rayons, niveaux) recopiées de REGLES.md.
  game/   → Phaser : scènes, affichage, caméra, tactile, interface.
            Lit l'état de src/sim et l'affiche. Ne contient AUCUNE règle de jeu.
```
- La simulation ne sait pas qu'elle est affichée. L'affichage ne décide rien.
- Aucune valeur de jeu « en dur » dans le code : tout passe par `src/data/`.

## Règles de travail — à respecter à chaque session
1. **Une seule tâche par session** : celle indiquée dans `ROADMAP.md`. Rien d'autre.
2. **Hors périmètre = interdit.** Si tu vois un bug, une amélioration ou une idée ailleurs,
   ajoute une ligne dans `TODO.md` et ne la corrige pas.
3. **Plan d'abord.** Avant de coder, présente un plan court (fichiers touchés, étapes)
   et attends ma validation.
4. **Les règles du jeu viennent de `REGLES.md`.** N'invente aucune valeur ni mécanique.
   S'il manque une info, pose la question.
5. **Pas de nouvelle dépendance npm** sans me demander.
6. **Tests obligatoires** pour tout ce qui est dans `src/sim/`.
7. **Mobile d'abord** : écran paysage, contrôles tactiles, aucune action qui dépend du survol souris.
8. **Aucun nom, image ou son issu de Caesar III** ou d'un autre jeu existant.
9. **Checkpoints 🔸 :** ce ne sont pas des sessions de code. Refuse de démarrer une session
   située après un checkpoint dont la ligne « Décision » est vide, et rappelle-le-moi.
10. **Session d'ajustement :** modifie uniquement `REGLES.md` et `src/data/`, rien d'autre.

## Fin de session — checklist obligatoire
1. Lancer `npm test` et `npm run build` : tout doit passer.
2. M'expliquer en 3 à 5 étapes comment vérifier moi-même que ça marche.
3. Me proposer un message de commit git.
4. Cocher la session dans `ROADMAP.md`.

## Commandes
- `npm run dev` → lancer le jeu (accessible sur le téléphone via le réseau local)
- `npm test` → lancer les tests
- `npm run build` → vérifier que le projet compile
