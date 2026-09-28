# src/game — l'affichage (Phaser)

Ici vivent les scènes, la caméra, le tactile et l'interface.

Ce dossier **lit** l'état de `src/sim` et le dessine.
Il ne contient **aucune règle de jeu** : l'affichage ne décide rien.

- `SceneVille.ts` : la scène principale. Dessine la carte en carrés de couleur
  et fait passer les mois (via l'horloge de `src/sim/horloge.ts`).
- `apparence.ts` : couleurs et lettres provisoires (remplacées en session 13).
