# src/sim — la logique pure du jeu

Ici vivent la grille, les bâtiments, l'argent, l'évolution des maisons et le temps.

Deux règles absolues :
- **aucun import de Phaser** dans ce dossier ;
- **tout est testé** avec Vitest (fichiers `*.test.ts`).

La simulation ne sait pas qu'elle est affichée.

`aides-de-test.ts` n'est pas du jeu : ce sont des petits outils partagés par
les fichiers de test (une ville d'essai toute en herbe, avec de l'argent et du
blé). Aucun fichier du jeu n'a le droit de l'importer — `architecture.test.ts`
le vérifie.
