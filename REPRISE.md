# REPRISE — où on en est, et ce que j'attends de toi

> Fichier à lire en premier quand on reprend le projet.
> Dernière mise à jour : fin de la session 3.

## Où on en est

| Session | État |
| --- | --- |
| S0 — Règles du jeu | ✅ presque : il reste **une** décision (voir plus bas) |
| S1 — Installation du projet | ✅ faite |
| S2 — Grille et terrain | ✅ faite |
| S3 — Construire, détruire, trésor | ✅ faite |
| **S4 — Rayons d'influence** | ⏭️ **prochaine session** |

Le jeu **ne s'affiche pas encore** : c'est normal, l'affichage commence à la S7.
Pour l'instant tout se vérifie avec `npm test` (45 tests).

La S4 n'est bloquée par rien : on peut la lancer telle quelle.

---

## Questions en attente de ta réponse

### 1. Règle du jeu — bloque la S5
**La descente d'une maison est-elle immédiate ou après un délai ?**
Quand un service disparaît (le puits est démoli, le blé manque…), la villa
redescend-elle tout de suite, ou après un ou deux mois de patience ?

- *Immédiate* : plus dur, plus nerveux, plus lisible.
- *Après un délai* : plus pardonnant, laisse le temps de réparer.

C'est le dernier « À DÉCIDER » de `REGLES.md`. Il faut y répondre avant la S5.

### 2. Organisation — Pull Request sur GitHub ?
Tu voulais « aller sur GitHub accepter ». Pour l'instant il n'y a **aucune
Pull Request** : tout est poussé directement sur la branche
`claude/nice-bardeen-ao03mm`, il n'y a donc rien à accepter.

Veux-tu que j'ouvre une Pull Request ? Ça te donnerait une page où relire tous
les changements et cliquer sur *Merge* pour les verser dans `main`.

### 3. Organisation — je pousse tout seul ou je demande ?
Tu m'as demandé de te prévenir avant chaque push. Un contrôle automatique du
dépôt, lui, me réclame de pousser dès qu'un commit traîne. Les deux se
contredisent à chaque fin de session.

Tu préfères : je pousse systématiquement, ou je continue à demander ?

### 4. Jeu — les évènements aléatoires
Tu as dit « il y aura des évènements aléatoires ». Je les ai mis de côté dans
`TODO.md` : la ROADMAP range déjà « incendies et effondrements » dans l'après-V1.
À rediscuter au **checkpoint fun n°1**, quand tu sauras si le jeu est amusant
sans eux. Si tu les veux dans la V1, il faudra les écrire dans `REGLES.md` et
ajouter une session.

### 5. Technique — Phaser 4 ou Phaser 3 ?
J'ai installé **Phaser 4**, la version actuelle. La plupart des tutoriels que
tu trouveras en ligne parlent de Phaser **3**, et le code diffère par endroits.
Si tu comptes suivre des tutos, dis-le : on peut redescendre en v3.
Ça n'a aucune conséquence sur `src/sim/`, qui ne touche pas à Phaser.

---

## Ce qu'il faut savoir pour la suite

- La carte de départ est **fixe** et se modifie à la main dans
  `src/data/carte.ts` : c'est un dessin en texte (`.` herbe, `~` eau, `#` rocher).
- Les rayons se mesurent **en carré** : une case en diagonale compte pour 1.
- Démolir ne rembourse **rien** (0 %), et les bâtiments n'ont **aucun entretien**.
- Un bâtiment n'a **pas** besoin de toucher une route pour fonctionner —
  sauf les maisons, qui en ont besoin pour devenir une tente.
