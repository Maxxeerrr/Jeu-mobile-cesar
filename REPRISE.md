# REPRISE — où on en est, et ce que j'attends de toi

> Fichier à lire en premier quand on reprend le projet.
> Dernière mise à jour : fin de la session 4.

## Où on en est

| Session | État |
| --- | --- |
| S0 — Règles du jeu | ✅ terminée : plus aucun « À DÉCIDER » |
| S1 — Installation du projet | ✅ faite |
| S2 — Grille et terrain | ✅ faite |
| S3 — Construire, détruire, trésor | ✅ faite |
| S4 — Rayons d'influence | ✅ faite |
| **S5 — Évolution des maisons et population** | ⏭️ **prochaine session** |

85 tests passent. Le jeu **ne s'affiche toujours pas** : l'écran arrive à la S7.

**Rien ne bloque la S5.** Toutes les règles nécessaires sont tranchées.

---

## Décisions prises (pour mémoire)

- Carte de départ **fixe**, dessinée dans `src/data/carte.ts`.
- Rayons mesurés **en carré** : une case en diagonale compte pour 1.
- Démolir rembourse **0 %**. Aucun entretien annuel.
- Un bâtiment n'a **pas** besoin de toucher une route pour fonctionner —
  sauf les maisons, qui en ont besoin pour devenir une tente.
- Descente d'une maison : **immédiate**, aucun sursis.
- On reste en **Phaser 4**. Phaser ne sort jamais de `src/game/`.
- Je **pousse seul** sur la branche, sans demander.
- Une **Pull Request** est ouverte pour que tu puisses relire et fusionner.

## Questions encore ouvertes

### Les évènements aléatoires
Tu en as parlé au début. Ils sont rangés dans `TODO.md` : la ROADMAP place
déjà « incendies et effondrements » dans l'après-V1. À rediscuter au
**checkpoint fun n°1** (après la S9), quand tu sauras si le jeu est amusant
sans eux. Si tu les veux dans la V1, il faudra les écrire dans `REGLES.md`
et ajouter une session.

---

## Ce qui garde l'architecture propre

`src/architecture.test.ts` tourne à chaque `npm test` et fait échouer la suite si :

- un fichier de `src/sim/` ou `src/data/` importe Phaser ;
- `src/sim/` ou `src/data/` va chercher quelque chose dans `src/game/` ;
- `src/data/` dépend d'autre chose que de lui-même ;
- un fichier de `src/sim/` n'a pas son fichier de tests.

Ce n'est plus une promesse : c'est vérifié à chaque fois.
