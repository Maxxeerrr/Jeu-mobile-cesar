# MIGRATION_GODOT.md — Plan de passage de Phaser à Godot

> Statut : **proposition, en attente de ta validation.**
> Tant que tu n'as pas validé, rien ne change : `CLAUDE.md`, `ROADMAP.md` et le code
> TypeScript restent la référence.

---

## 1. Pourquoi on migre (rappel de ta décision)

- De vraies animations : feu, eau, bâtiments qui s'écroulent, maisons qui se salissent,
  beaucoup d'habitants qui marchent en même temps.
- Une appli Android **native** (pas une page web emballée).

## 2. Ce qu'on a aujourd'hui (état au 2026-10-06)

| Partie | Taille | Que devient-elle ? |
|---|---|---|
| `REGLES.md` | 233 lignes | **Gardé tel quel.** C'est toujours la loi du jeu. |
| `src/data/` (valeurs du jeu) | ~400 lignes | **Recopié** en GDScript, valeur par valeur. |
| `src/sim/` (logique du jeu) | ~1 300 lignes | **Réécrit** en GDScript. |
| Tests de `src/sim/` | ~190 tests | **Réécrits un par un.** Ce sont eux qui prouvent que la nouvelle version se comporte comme l'ancienne. |
| `src/game/` (affichage Phaser) | ~1 900 lignes | **Refait** avec les outils de Godot (rien n'est récupérable). |
| `public/sprites/` (21 images) | — | **Gardé** : Godot les lit directement. |
| `TODO.md`, idées, checkpoints | — | **Gardé.** |

Sessions déjà faites qui sont à refaire dans Godot : S2 à S10.1.
Sessions pas encore faites (S10.2, S10.3, S11…) : on les fera **directement dans Godot**.

---

## 3. Les choix techniques (mes recommandations)

### Langage : **GDScript** (recommandé) plutôt que C#
- C'est le langage « maison » de Godot : rien d'autre à installer, beaucoup de tutos.
- Proche de Python, plus facile à lire pour un débutant que TypeScript.
- L'export Android en C# est plus lourd et moins rodé.
- On écrira du GDScript **typé** (`var tresor: int = 0`) : Godot attrape alors une
  partie des erreurs avant même de lancer le jeu, comme TypeScript le faisait.

### Version : **Godot 4**, la dernière version stable
- On note le numéro exact dans `CLAUDE.md` le jour de l'installation, et on n'en change
  plus sans raison.

### Tests : **GUT** (Godot Unit Test)
- C'est l'équivalent de Vitest pour Godot. C'est un petit module ajouté au projet
  (dossier `addons/gut/`), gratuit et open source.
- ⚠️ C'est une **nouvelle dépendance** : `CLAUDE.md` m'oblige à te demander. Je te la
  demande ici.
- Les tests se lancent en ligne de commande, sans ouvrir l'éditeur. C'est important :
  c'est comme ça que je peux les lancer et corriger seul.

### Où ranger le projet : un dossier **`godot/`** dans le même dépôt
- On garde l'historique, `REGLES.md`, `TODO.md`, la ROADMAP au même endroit.
- L'ancien code TypeScript reste à côté **comme référence** pendant toute la migration
  (on peut relancer `npm run dev` pour comparer).
- On le supprime à la toute fin (session M10), quand le jeu Godot fait tout pareil.
- Pourquoi pas à la racine : Godot fouille tous les dossiers du projet, y compris
  `node_modules/` (des milliers de fichiers). Un sous-dossier évite ça.

### Construire les scènes **dans le code**, le plus possible
- Godot pousse à tout faire à la souris dans l'éditeur. Le problème : je ne vois pas
  l'éditeur, et je lis mal les fichiers de scène (`.tscn`) complexes.
- On garde donc des scènes très simples et on crée le reste en GDScript. Résultat : je
  peux tout lire, tout modifier et tout tester. Toi, tu n'as pas à cliquer partout.

### Afficher directement les **sprites** (au lieu des carrés de couleur)
- Les 21 images existent déjà, et dans Godot une carte en images (`TileMapLayer`) n'est
  pas plus difficile qu'une carte en carrés.
- Ça avance une partie de la S13. **C'est un choix à valider** : la règle d'origine
  disait « carrés gris jusqu'au checkpoint n°2 ».

---

## 4. La nouvelle architecture (même règle n°1 qu'avant)

```
godot/
  project.godot     → la fiche du projet Godot
  data/             → valeurs du jeu recopiées de REGLES.md (constantes)
  sim/              → logique pure : grille, bâtiments, argent, évolution, temps…
                      AUCUN nœud Godot, aucune scène, aucun affichage.
  game/             → scènes, affichage, caméra, tactile, interface.
                      Lit l'état de sim/ et l'affiche. Aucune règle de jeu.
  assets/sprites/   → les 21 images (copiées depuis public/sprites/)
  tests/            → les tests GUT (un fichier test_xxx.gd par fichier de sim/)
  addons/gut/       → l'outil de test
```

- Comme aujourd'hui, un **test d'architecture** vérifie à chaque lancement que `sim/`
  et `data/` n'utilisent jamais l'affichage (pas de `Node`, pas de `get_tree()`, pas de
  référence à `game/`).
- La simulation reste donc testable sans écran, et c'est elle qu'on pourra réutiliser
  pour les habitants qui marchent (leur trajet = logique, leur dessin = affichage).

---

## 5. La nouvelle ROADMAP de migration (11 sessions)

Une session = une seule tâche, comme d'habitude. Chaque session « M » refait une ou
plusieurs anciennes sessions.

| Session | Objectif | Terminé quand | Remplace | Modèle / effort |
|---|---|---|---|---|
| **M0** | Installer Godot + GUT, créer `godot/` et ses dossiers, une scène plein écran en paysage avec un texte, le test d'architecture, un test d'exemple | la scène s'affiche sur PC ; les tests passent en ligne de commande | S1 | Sonnet / moyen |
| **M1** | **Première APK** : export Android de la scène vide, installée sur ton téléphone | l'APK tourne sur le téléphone | (moitié de S16) | Sonnet / moyen |
| **M2** | `data/` + carte + construire / détruire / trésor | les tests de `carte` et `ville` sont recopiés et passent | S2, S3 | Opus / élevé |
| **M3** | Rayons d'influence + évolution des maisons | les tests de `rayons` et `maisons` passent | S4, S5 | Opus / élevé |
| **M4** | Temps, impôts, blé | les tests de `temps` passent, **et** une partie de 12 mois donne exactement les mêmes chiffres qu'en TypeScript | S6 | Opus / élevé |
| **M5** | Dépenses, famine, révolte | les tests de `depenses` et `mecontentement` passent ; même comparaison sur 24 mois | S10.1 | Opus / élevé |
| **M6** | Afficher la carte (sprites) et faire tourner le temps | on voit les maisons évoluer sur PC et téléphone | S7 | Sonnet / élevé |
| **M7** | Caméra : glisser, pincer, molette, limites | navigation fluide sur le téléphone | S8 | Sonnet / élevé |
| **M8** | Poser un bâtiment au doigt (aperçu, valider, annuler, défaire, démolir) | on construit une ville au doigt sans erreur | S9 | Opus / élevé |
| **M9** | Interface : barre du haut, menu par catégories, fiche d'info, vitesses, taux d'impôt, dépenses, mécontentement | une partie se joue entièrement à l'écran | S10 + écran de S10.1 | Opus / élevé |
| **M10** | **Contrôle de parité** puis suppression de l'ancien code Phaser ; `CLAUDE.md` et `ROADMAP.md` mis à jour pour de bon | tu as rejoué 20 min sur l'APK et tout fonctionne comme avant | — | Sonnet / moyen |

Ensuite, la ROADMAP reprend normalement **dans Godot** : S10.2 (imprévus), S10.3,
S11 (sauvegarde), S12, checkpoint n°2, etc. La S16 devient beaucoup plus courte,
puisque l'export Android est déjà rodé en M1.

### Pourquoi l'APK si tôt (M1) ?
C'est la raison principale de la migration. Si l'export Android coince (Java, SDK
Android…), il vaut mieux le savoir **avant** d'avoir tout réécrit.

### Pourquoi « mêmes chiffres qu'en TypeScript » (M4, M5) ?
Les tests vérifient des cas précis. Pour être sûr que rien n'a dérivé, on fait jouer
la même petite ville aux deux versions pendant 12 puis 24 mois et on compare trésor,
blé, population, mécontentement, mois par mois. Le TypeScript sert de « corrigé ».

---

## 6. Les pièges connus (je les surveillerai)

| Piège | Exemple | Parade |
|---|---|---|
| **Division entière** | en GDScript `5 / 2` vaut `2` si ce sont des entiers ; en TypeScript ça vaut `2.5` | relire chaque division de `src/sim/` ; la comparaison M4/M5 l'attrape |
| **Arrondis** | `Math.ceil` → `ceili()` ; `Math.round` arrondit les ,5 différemment selon les langages | tests sur les valeurs limites (25 habitants → 3 unités de blé) |
| **Copie de données** | en GDScript, un tableau ou un dictionnaire passé à une fonction n'est **pas** copié | copier explicitement (`.duplicate(true)`) pour le « Défaire » |
| **Ordre des dictionnaires** | l'ordre de parcours peut changer le résultat (qui est servi en premier) | trier explicitement quand l'ordre compte |
| **Le tactile** | Godot ne gère pas le pincement tout seul sur téléphone | M7 code le pincement à partir des doigts, comme en S8 |
| **Tests dans le cloud** | une session Claude Code en ligne n'a pas Godot installé | un petit script de démarrage télécharge Godot (version sans écran) au début de chaque session cloud ; en local, c'est ton Godot qui sert |

---

## 7. Ce qui change dans `CLAUDE.md` (appliqué en M0, pas avant)

- **Stack** : Godot 4 (version exacte notée) + GDScript typé + GUT ; plus de
  TypeScript / Vite / Phaser / Vitest / Capacitor (après M10).
- **Architecture** : `godot/sim/`, `godot/data/`, `godot/game/` — même règle n°1.
- **Commandes** :
  - lancer le jeu : ouvrir `godot/project.godot` dans Godot et appuyer sur ▶ (F5) ;
  - lancer les tests : une commande `godot --headless …` (notée exactement en M0) ;
  - vérifier le projet : les tests + une ouverture sans erreur.
- **Règle 5** : « pas de nouvelle dépendance » s'applique aussi aux modules Godot.
- **Fin de session** : `npm test` / `npm run build` remplacés par les tests GUT.
- Tout le reste (une tâche par session, `REGLES.md` fait foi, mobile d'abord, aucun
  nom ou image d'un jeu existant, checkpoints) **ne change pas**.

---

## 8. Ce dont j'ai besoin de toi avant M0

À valider ou corriger (réponds juste par le numéro + oui / non) :

1. **GDScript** plutôt que C# ?
2. **GUT** comme outil de test (nouvelle dépendance) ?
3. Projet dans un dossier **`godot/`** du même dépôt, l'ancien code gardé jusqu'à M10 ?
4. **Sprites dès M6** au lieu des carrés de couleur ?
5. **APK dès M1** (installer Java et le SDK Android tôt) ?
6. On **gèle le développement Phaser** maintenant : plus aucune nouvelle session
   (S10.2…) en TypeScript ?

Et de ton côté, ce soir :
- installer **Godot 4** (version standard, pas « .NET ») depuis godotengine.org ;
- l'ouvrir une fois pour vérifier qu'il démarre.

Quand c'est validé, je mets à jour `ROADMAP.md` avec les sessions M0 à M10, et on lance M0.
