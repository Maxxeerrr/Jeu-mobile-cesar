# REPRISE — où on en est, et ce que j'attends de toi

> Fichier à lire en premier quand on reprend le projet.
> Dernière mise à jour : fin de la session 9.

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
| S8 — Caméra (déplacer et zoomer au doigt) | ✅ faite |
| S9 — Poser un bâtiment au doigt | ✅ faite |
| 🔸 **CHECKPOINT FUN n°1** | ⏭️ **c'est à toi de jouer** |

**Le jeu est jouable.** `npm run dev`, et tu construis au doigt sur une carte
qu'on déplace et qu'on zoome. Une ville de démonstration est déjà posée au
lancement, et il te reste 1 870 deniers pour l'agrandir.

Ce qu'on ne peut pas encore faire : mettre en pause ou accélérer, voir la
fiche d'un bâtiment, sauvegarder, gagner ou perdre (sessions 10 à 12).
151 tests couvrent la simulation.

## ⏱️ Ce soir : le checkpoint fun n°1

**C'est le moment le plus important du projet.** Les graphismes ne rendront
jamais fun un jeu qui ne l'est pas en carrés gris.

1. `git pull` puis `npm install` puis `npm run dev`.
2. Ouvre l'adresse **Network** sur ton téléphone (même Wi-Fi), en paysage.
3. **20 minutes chrono**, sans toucher au code.
4. Réponds par écrit, oui ou non, aux 4 questions du checkpoint dans
   `ROADMAP.md` — puis remplis la ligne « Décision ».

Je ne démarrerai pas la session 10 tant que cette ligne est vide : c'est la
règle n°9 de `CLAUDE.md`, et elle existe pour te protéger.

## Après le chrono : 5 points que je n'ai pas pu vérifier

Je teste dans un navigateur, sur un serveur — pas sur un vrai téléphone.
Ces cinq points-là, toi seul peux me les dire. **À regarder après les
20 minutes**, pas pendant : le chrono sert à savoir si le jeu est amusant,
pas à chasser les bugs.

1. **Pincement réel** : ça zoome sans à-coups, avec de vrais doigts ?
2. **Rotation** : tourne le téléphone en cours de partie, les boutons se
   replacent-ils correctement ?
3. **Lisibilité** : dézoomé au maximum, distingues-tu les lettres et les
   couleurs ?
4. **Bas de l'écran** : les boutons masquent le bas de la carte. Arrives-tu
   quand même à construire où tu veux ?
5. **Fluidité** : ça rame, ou c'est fluide quand tu déplaces la carte ?

Et le piège classique : **un toucher bref pose, un glissé déplace**. Si tu
poses des bâtiments par accident en voulant déplacer la carte (ou l'inverse),
dis-le-moi : c'est un réglage à deux valeurs dans `src/data/tactile.ts`.

## Ce qui est normal, et pas un bug

- Pas de pause ni d'accélération : c'est la session 10.
- Pas de victoire ni de défaite : session 12. Après 20 minutes tu seras vers
  l'an 20, c'est normal.
- Une ville est déjà posée au lancement, il te reste 1 870 deniers.
- Démolir ne rembourse rien : c'est la règle que tu as fixée.
- Rien n'est sauvegardé : recharger la page repart de zéro. Session 11.

## Comment on joue

- **Déplacer la carte** : un doigt qui glisse (ou la souris qui tire).
- **Zoomer** : deux doigts qui s'écartent (ou la molette).
- **Construire** : touche un bouton en bas (« Puits 40 »), puis touche une
  case. Vert = possible, rouge = impossible avec la raison écrite juste
  au-dessus. Puis « Valider » ou « Annuler ».
- **Démolir** : bouton « Démolir », puis la case, puis « Valider ».
  On ne récupère aucun denier.
- **Se tromper** : bouton « Défaire », qui annule la dernière action et rend
  son coût. Il remonte jusqu'à 50 actions en arrière.
- Retoucher le bouton d'un bâtiment déjà choisi le repose.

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

Dans `src/game/` : `SceneVille.ts` dessine tout ça, déplace la caméra et
transmet à la simulation ce que le joueur demande. Elle ne décide aucune
règle. `bouton.ts` fabrique les boutons provisoires. Les couleurs et les
lettres sont dans `src/data/couleurs.ts`, la ville de démonstration se
redessine à la main dans `src/data/ville-de-demonstration.ts`.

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
