# REPRISE — où on en est, et ce que j'attends de toi

> Fichier à lire en premier quand on reprend le projet.
> Dernière mise à jour : fin de la session 7.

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
| S7 — Afficher la grille et faire tourner le temps | ✅ faite |
| **S8 — Caméra (déplacer et zoomer au doigt)** | ⏭️ **prochaine session** |

**Le jeu s'affiche et tourne tout seul.** `npm run dev` montre une ville de
démonstration en carrés de couleur : 14 parcelles desservies par tous les
services, qui deviennent des tentes en 2 mois, des maisons en 4 et des villas
en 6. Un mois passe toutes les 5 secondes.

Ce qu'on ne peut pas encore faire : déplacer la carte (S8), construire au
doigt (S9), changer la vitesse (S10). 141 tests couvrent la simulation.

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
- `demonstration.ts` — la ville de démonstration affichée au lancement.

Dans `src/game/` : `SceneVille.ts` dessine tout ça. Elle ne décide rien, elle
lit la simulation. Les couleurs et les lettres sont dans `src/data/couleurs.ts`,
la ville de démonstration se redessine à la main dans
`src/data/ville-de-demonstration.ts`.

## Lire l'écran

- **Terrains** : vert = herbe, bleu = rivière, gris = rochers.
- **Bâtiments** : `R` route, `E` puits, `F` ferme, `G` grenier, `M` marché,
  `T` temple, `S` théâtre (spectacle).
- **Habitations** : `·` parcelle vide, `t` tente, `m` maison, `V` villa.
  Plus le carré est clair, plus la maison est montée.

## Questions en attente de ta réponse

### 1. Les quatre gros choix : validés ✅
Les quatre détails que j'avais tranchés à ta place sont maintenant validés par
toi, et portent la mention *(validé par Max)* dans `REGLES.md` :

1. **Une maison est pleine dès qu'elle atteint son niveau** (5, 12 ou 25).
2. **On monte un seul niveau à la fois**, 2 mois par niveau.
3. **Le blé meurt avec son grenier** : démolir un grenier détruit aussitôt le
   blé qu'il gardait, et sans grenier la récolte est perdue.
4. **Les marchés distribuent dès qu'il reste du blé** après la récolte du mois.

Il reste des détails plus petits, encore marqués *(précisé en S5/S6)* : arrondi
de la consommation vers le haut, route en diagonale qui compte, conditions des
niveaux qui se cumulent, ordre des étapes du mois, blé de départ à 0. Ils sont
listés dans `TODO.md` pour le checkpoint fun n°1.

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
