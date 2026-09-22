# REPRISE — où on en est, et ce que j'attends de toi

> Fichier à lire en premier quand on reprend le projet.
> Dernière mise à jour : fin de la session 6.

## Où on en est

| Session | État |
| --- | --- |
| S0 — Règles du jeu | ✅ faite — plus aucun « À DÉCIDER » dans `REGLES.md` |
| S1 — Installation du projet | ✅ faite |
| S2 — Grille et terrain | ✅ faite |
| S3 — Construire, détruire, trésor | ✅ faite |
| S4 — Rayons d'influence | ✅ faite |
| S5 — Évolution des maisons et population | ✅ faite |
| S6 — Temps, impôts, blé | ✅ faite |
| **S7 — Afficher la grille et faire tourner le temps** | ⏭️ **prochaine session** |

**La Phase 1 est terminée : tout le cœur du jeu tourne.** Une ville peut être
construite, les maisons se couvrent en services, montent, descendent, et les
mois passent avec récolte, impôts et famine.

Le jeu **ne s'affiche toujours pas** : l'affichage commence à la S7. Pour
l'instant tout se vérifie avec `npm test` (132 tests).

## Ce que la simulation sait faire

Dans `src/sim/` :

- `carte.ts` — la grille, les terrains, les cases, l'habitation d'une parcelle.
- `ville.ts` — le trésor, le blé, la date, construire et démolir.
- `rayons.ts` — qui couvre quelle case (eau, nourriture, religion,
  divertissement) et « cette parcelle touche-t-elle une route ? ».
- `maisons.ts` — les niveaux (parcelle vide → tente → maison → villa),
  la montée en 2 mois, la descente immédiate, la population.
- `temps.ts` — `passerUnMois(ville)` : récolte → grenier → marchés →
  consommation → impôts → évolution → mois suivant. Chaque mois rend un petit
  rapport (récolte, blé perdu, blé manquant, impôts) que l'affichage pourra lire.

## Questions en attente de ta réponse

### 1. Les détails que j'ai tranchés à ta place — à relire
Pour ne pas te bloquer pendant que tu n'étais pas là, j'ai écrit dans
`REGLES.md` quelques précisions qui manquaient. Elles sont toutes marquées
*(précisé en S5)* ou *(précisé en S6)*. Les quatre qui changent le jeu :

1. **Une maison est toujours pleine** : elle compte autant d'habitants que son
   maximum (pas de remplissage progressif). Sinon il fallait inventer une
   vitesse d'arrivée des habitants.
2. **On monte un seul niveau à la fois**, 2 mois par niveau. Une parcelle qui a
   tout dès le départ met donc 6 mois pour devenir une villa.
3. **Sans grenier, tout le blé récolté est perdu**, et la capacité est de
   400 unités **par** grenier.
4. **Les marchés distribuent dès qu'il reste du blé** après la récolte du mois.
   Une ville peut donc manger sa dernière unité sans descendre tout de suite.

Si l'une de ces quatre ne te plaît pas, c'est une session d'ajustement
(`REGLES.md` + `src/data/` seulement), pas un gros chantier.

### 2. Organisation — Pull Request sur GitHub ?
Toujours pas de Pull Request ouverte. Tout est poussé sur la branche
`claude/confident-fermat-qwprve`. Dis-moi si tu veux une page GitHub pour
relire les changements et cliquer sur *Merge* vers `main`.

### 3. Jeu — les évènements aléatoires
Toujours en attente, dans `TODO.md`. À rediscuter au checkpoint fun n°1.

## Ce qu'il faut savoir pour la suite

- La carte de départ est **fixe** et se modifie à la main dans
  `src/data/carte.ts` : un dessin en texte (`.` herbe, `~` eau, `#` rocher).
- Les rayons se mesurent **en carré** : une case en diagonale compte pour 1.
  « Toucher une route » suit la même règle (diagonale comprise).
- Démolir ne rembourse **rien** (0 %), et les bâtiments n'ont **aucun** entretien.
- Une parcelle d'habitation démarre **vide** (0 habitant) : il lui faut une
  route pour devenir une tente.
- Les graphismes de la S13 seront **générés avec PixelLab** (ton choix).
- Phaser reste en version **4**.
