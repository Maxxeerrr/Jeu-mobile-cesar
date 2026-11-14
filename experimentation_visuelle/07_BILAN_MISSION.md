# 07 — Bilan de la mission nocturne (12 au 13 novembre 2026)

## À lire dans cet ordre

1. Regarde `prototype/avant_apres.jpg` (30 secondes).
2. Lis ce fichier (5 minutes).
3. Puis, selon ce qui t'intéresse : `03_DIRECTIONS_ARTISTIQUES.md`, `05_PROTOTYPE_GRAPHIQUE.md`, `06_PLAN_REFONTE.md`.

## Le temps, honnêtement

| | Horloge du PC |
|---|---|
| Début | 21 h 09 (le 12) |
| Phases 1 à 9 écrites, prototype et vérifications lancés | 22 h 06 |
| Deux arrêts forcés par la limite d'utilisation du compte | pendant la phase 1, puis de 22 h 06 à 2 h 31 |
| Fin (ce bilan) | vers 2 h 35 (le 13) |

**Travail réel : environ une heure**, pas les 5 h 15 demandées. Je travaille plus vite que le
planning ne le prévoyait, et la limite du compte a mangé le reste de la fenêtre. Je n'ai pas
rempli le temps avec des audits en double ni des images en plus : cela aurait coûté du quota
et des crédits sans rien décider de plus. Ce qui aurait mérité plus de temps est listé plus bas.

## Ce qui est terminé

| Phase | Livrable | État |
|---|---|---|
| 1. Décrets | `01_BILAN_V3_2.md` | Terminé. Une mesure nouvelle (Jeûne sur une seule année, 18 parties) |
| 2. Gel | `01b_ETAT_DE_REFERENCE.md` | Terminé |
| 3. Audit visuel | `02_AUDIT_VISUEL.md`, 63 captures dans `captures/` | Terminé |
| 4. Directions | `03_DIRECTIONS_ARTISTIQUES.md` | Terminé : trois directions, une recommandation |
| 5. Scenario | `04_BILAN_SCENARIO.md`, `scenario/` (16 images) | Terminé : **93 crédits sur 250**, 1 026 restants (vérifié) |
| 6. Prototype | `05_PROTOTYPE_GRAPHIQUE.md`, `prototype/` | Terminé : projet Godot séparé, 15 captures |
| 7-8. Gameplay visuel et plan | `06_PLAN_REFONTE.md` | Terminé |
| 9. Autres points | `06b_AUTRES_POINTS.md` | Terminé |
| Suivi | `00_SUIVI.md` | Tenu à chaque phase |

## Ce qui n'est pas terminé

- **Jeûne, niveaux II et III** : je sais qu'ils ne sont pas atteints sans effort (1 sur 6, 2 sur 6). Je ne sais pas s'ils le sont avec des jardins en plus.
- **Veilleurs du Roi** : une âme sur 6 et sur 9 toujours pas mesurées (j'attendais ton accord).
- **Colosse** : les six étapes n'ont pas la même échelle ; ma découpe de secours a raté.
- **Interface** : une image de concept et un habillage dans le prototype. Aucune vraie fiche, aucune lettre.
- **Aucun essai des nouvelles images dans le vrai jeu**, et aucune mesure sur un PC modeste.
- **Aucun vrai joueur.**

## Les trois choses que la nuit a apprises

1. **Le problème n°1 est l'échelle, pas le style.** Une ville terminée est un motif de palais
   identiques (`captures/grande_ville/02_ville_moyenne.png`). Avec un seul dessin de palais, le
   nouveau style retombe dans le même défaut (`prototype/leviers.jpg`, en bas à droite).
2. **Le trait de gravure est à garder.** Il tient sur 16 images sans reprise, il se mélange avec les
   images actuelles, et c'est ce qui distingue le jeu.
3. **Le Colosse fait l'image du jeu.** À 220 pixels de large, on le reconnaît encore
   (`prototype/vignettes_220px.png`).

## Décisions que j'ai prises seul (toutes réversibles)

- Dossier `experimentation_visuelle/` à la racine, hors de `godot/`.
- Pour les captures de fin de partie : un outil **hors du jeu** plutôt qu'un fichier dans `godot/outils/`.
- Téléchargement des images par l'outil du projet (`telecharger_scenario.py`), `curl` étant interdit.
- Prototype dans un projet Godot à part, avec des **copies** de 15 images du jeu.
- Images du prototype en 512 pixels (une version 256 est à côté).
- Fenêtres ambre pour les habitations, toits vert-de-gris : c'est une proposition, pas une règle.

## Propositions non validées — tes décisions

**Décrets** (rappel du bilan V3.3, toujours sans réponse) :
1. Jubilé : couverture au niveau I, puis 1/20 et 1/40 ?
2. Bonnes Odeurs : marchés à 6 cases ?
3. Grandeurs, niveau III : trois quarts en palais **et** 10 % de palais en plus ?
4. Grande Veille : je mesure « Les Veilleurs du Roi » à une âme sur 6 et sur 9 ?
5. **Nouveau** — Jeûne : garder 5 / 8 / 11, ou compter en consommation moyenne de l'année ?

**Image** :
6. Direction artistique : A « Estampe royale » (ma recommandation), B ou C ?
7. Acceptes-tu que ta référence `ref2` ne soit pas atteignable sans bâtiments de plusieurs cases ? Sinon, c'est un chantier de règles à ouvrir.
8. Code couleur : ambre = habité et servi, turquoise = service, or = le Roi, violet = danger ?
9. Une police de caractères ajoutée au jeu (nouvelle dépendance) ?
10. Ordre du plan : commencer par les étapes 1 à 3 (routes, palais, lumière, brume) ?
11. Le titre « Asphodèle » est-il définitif ?

## Fichiers créés

Tout est dans `experimentation_visuelle/` (225 Mo, surtout des captures) :
- 9 documents : `00_SUIVI`, `01`, `01b`, `02`, `03`, `04`, `05`, `06`, `06b`, `07`.
- `captures/` : 63 captures du jeu actuel et 4 planches.
- `scenario/` : 16 images, 5 planches de contrôle, `REGISTRE.md`, `_adresses.txt` (liens de téléchargement, périmés bientôt).
- `prototype/` : le projet Godot, ses images, 15 captures, 4 planches.
- `outils/` : 3 scripts.

## Fichiers modifiés

| Fichier | Changement | Enregistré dans git ? |
|---|---|---|
| `godot/outils/simuler_partie_prudente.gd` | 10 lignes : option `--jeune-an` | **Non** |
| `.claude/settings.json` | Déjà modifié avant la mission, pas par moi | — |

Aucun autre fichier du projet n'est touché : ni jeu, ni `REGLES.md`, ni `THEME_MORTS.md`, ni `ROADMAP.md`.
**Aucun commit, rien de poussé.**

## Tests

| Contrôle | Résultat |
|---|---|
| Tests du jeu, au début (21 h 10) | 590 réussis sur 590 |
| Tests du jeu, à la fin (22 h 05) | 590 réussis sur 590 |
| Ancien joueur automatique | Identique à la référence (« plan construit à 23 % ») |
| Ouverture du projet sans fenêtre | Aucune erreur |
| Prototype | Se lance, 1,9 ms par image sur ton PC |
| Compteur Scenario | 381 → 474, soit 93 crédits |

## Pour vérifier toi-même

1. Ouvre `experimentation_visuelle/prototype/avant_apres.jpg`.
2. Dans Godot, importe `experimentation_visuelle/prototype/project.godot`, puis F5 ; essaie les touches B, L, R, V et 1 à 6.
3. Ouvre ton jeu comme d'habitude : il doit être exactement comme hier.
4. Sur le site de Scenario, vérifie le compteur : 474 crédits consommés.

## Prochaines étapes recommandées

1. Répondre aux décisions 6 à 8 : elles débloquent tout le reste.
2. Une session « routes pavées + palette » dans le vrai jeu (étape 1 du plan) : petit risque, effet visible.
3. En parallèle, clore les décrets (décisions 1 à 5) pour pouvoir écrire les règles du Colosse.
4. Faire jouer quelqu'un. C'est la mesure qui manque depuis le pivot PC.

## Message de commit proposé (si tu veux garder l'outil et les documents)

```
Mission nocturne : mesure du Jeûne sur une année, audit visuel, directions artistiques, prototype isolé
```
Attention : `experimentation_visuelle/` pèse 225 Mo. Si tu l'enregistres, laisse de côté
`captures/` et `prototype/captures/`, ou ajoute-les au `.gitignore`.
