# REPRISE — où on en est

> Fichier à lire en premier quand on reprend le projet.
> Dernière mise à jour : 2026-11-07 (nuit 2 terminée : voir `JOURNAL_NUIT_2.md`). Le reste du
> fichier date de M10 (2026-10-06) ; l'état à jour est dans les deux sections juste en dessous.

## Session « jouable » (2026-11-26, branche `jouable`) — à lire en premier

Session autonome (`SESSION_JOUABLE.md`), bilan en tête de `JOURNAL_JOUABLE.md`. Sur la branche **`jouable`** (partie de
`termes-simples`, rien sur `main`) :
- **Trois difficultés** (Doux, Normal, Exigeant), choisies dans « Nouvelle partie » ; record par carte et difficulté.
- **L'or compte jusqu'au bout** : taxe du Roi qui grossit avec les années, Colosse beaucoup plus cher (702 000 or en Normal),
  grâce du Roi (une taxe impayable effacée une fois) ; colère de l'eau proportionnelle (fin des effondrements du joueur
  lent).
- **Quartiers illuminés** (carrés de 5 × 5 dont toutes les maisons sont allumées : impôt +5 %, 300 points, un rayon de
  lumière dans la ville) ; ordres **« Garder de l'or »** et **« Deuil »** à la place de deux ordres gratuits.
- **Premiers pas du règne** (8 petits objectifs avec un peu d'or, le prochain en tête du panneau) ; carte de début courte.
- **Vue des services** (l'œil de la mini-carte, puis un bouton par service ou la touche V) ; alerte « Taxe du Roi : il
  manque N or » 3 mois avant ; difficulté rappelée dans la bulle de la date.
- **Fluidité** : une pose sur carte pleine fige 28 ms (avant 93), un mois 35 ms (avant 45), image médiane au calme
  3,7 ms (âmes redessinées 30 fois par seconde) ; parties identiques.
- **Cartes à numéro** : le joueur automatique y joue avec `--carte N --symetrie S` ; l'expert s'en sort comme sur la
  classique, le joueur lent moins bien en Normal, très bien en Doux (TODO 47).
- Chaque règle changée : `REGLES.md` section 21 (mesure, « à relire »), un commit annulable chacune.

## Pivot PC en cours (branche `pc`)

Depuis le 2026-11-05, le jeu est un **jeu PC Windows** (souris + clavier, 1920×1080, vraie
isométrie). L'état mobile est gardé sous l'étiquette git `mobile-final`.

**Fait :** P0 à P3 bis, P4 (style), P5 (isométrie) ; voir `JOURNAL_NUIT.md`.

**Décidé le 2026-11-06 :** le jeu quitte Rome et devient un city-builder du **royaume des
morts**, en **gravure** (`THEME_MORTS.md`, `STYLE.md`). Le vocabulaire proposé est
**provisoire** tant que Max ne l'a pas relu ligne à ligne.

**Nuit du 2026-11-06 (`SESSION_NUIT_2.md`, résultat complet dans `JOURNAL_NUIT_2.md`) :**
- **T1 (rethème)** faite sur `pc` : textes du royaume des morts, 384 tests, aucun chiffre changé (`JOURNAL_THEME.md`).
- Sur **`pc-gravure`** (à juger par Max, pas fusionnée) : 22 images Scenario en gravure (`assets_ia/proposes/`),
  intégrées dans le jeu (256 px, lissées), sol dessiné par le code, eau d'inondation corrigée, **392 tests**.
- Chiffres de jeu inchangés : le joueur automatique donne exactement les mêmes 10 ans qu'avant la nuit.
- **Glow up** (demandé par Max, même nuit, sur `pc-gravure`) : interface turquoise avec miniatures dans le menu, sol vivant (herbe, fleurs, os, cristaux, berges, falaise,
  rochers flottants), brume, lueurs, lucioles, vignette, aperçu fantôme avec zone de service, âmes errantes, pose animée, variantes d'habitations, écran titre à emblème, curseur.
  Sol cuit dans une texture : **2× plus rapide** (carte pleine 7 ms par image). 427 tests. Détail : `JOURNAL_NUIT_2.md` ; images : `docs/apercu/`.

**Décidé le 2026-11-09 :** Max garde les bâtiments Scenario mais trouve le reste « moche et terne »
(interface hors thème, bâtiments collés, peu de couleur, ville statique). Une **nuit 3** de refonte
visuelle complète est écrite dans `SESSION_NUIT_3.md` (branche `pc-refonte`, grille de revue, 7 h).

**Nuit 3 (2026-11-09 → 10, `SESSION_NUIT_3.md`, résultat dans `JOURNAL_NUIT_3.md`)** : refonte visuelle complète
sur **`pc-refonte`** (à juger par Max, pas fusionnée ; étiquettes `refonte-R1` à `refonte-R4`) : HUD compact en ardoise,
menus (principal à image d'accroche, pause, options, crédits, confirmation), mini-carte, journal, objectifs, étalonnage
de nuit par saison, lampes et socles par catégorie, décor, fumées, pèlerins, chauves-souris, ambiance sonore.
Simulation 10 ans identique, 559 tests. Grille de revue 7 → 21 / 22.

**Reste, dans l'ordre :**
1. **Max joue** `pc` (textes) puis `pc-gravure` (images, sol) et valide ou refuse chaque image (`JOURNAL_NUIT_2.md`, checklist du matin).
2. Si oui : fusionner `pc-gravure` dans `pc` ; regénérer les sprites refusés (P6) ; relire `THEME_MORTS.md` (vocabulaire provisoire) et choisir le **titre du jeu** (`TODO.md`).
3. Ensuite seulement : les idées de `IDEES_MECANIQUES.md`.

## État réel du jeu (d'après `ROADMAP.md`, `TODO.md` et `git log`)

- Faites : S0 à S15 (règles, simulation, affichage, interface, imprévus, nuisances
  et main-d'œuvre, sauvegarde, victoire/défaite, tutoriel, graphismes en pixel art,
  sons, écran titre).
- **384 tests GUT** sur `pc`, **392** sur `pc-gravure` (225 au moment de M10).
- S16 (appli Android) : icône faite, le reste est **mis de côté** par le pivot PC.
- Phase 6 (S17 bâtiments sous cadenas, S18 barre du haut allégée) : plans écrits
  dans `docs/superpowers/`, **pas commencés**. Ils parlent de tactile : à relire
  avant de les lancer.
- Une relecture complète du code a laissé des points dans `TODO.md`.

## Où on en était à la fin de la migration (M10)

- Le jeu est **entièrement dans Godot 4.7.1** (dossier `godot/`). L'ancienne
  version web (TypeScript + Phaser) a été supprimée en M10, après que Max a
  rejoué sur l'APK et validé que tout marchait.
- Tout ce qui existait est là : construction au doigt, évolution des maisons
  jusqu'au palais, temps qui passe, impôts, blé, dépenses, tribut, famine,
  mécontentement, révolte, et les imprévus (feux, crue, mauvaise récolte,
  épidémie, effondrement).
- **225 tests GUT** passent, dont un contrôle de parité : 24 mois joués avec
  exactement les mêmes chiffres que l'ancienne version.
- L'APK se fabrique en une commande (voir `CLAUDE.md`), et tourne sur le
  téléphone de Max.

*(Obsolète : S10.3 est faite depuis. La prochaine étape est le pivot PC.)*

Les petits défauts repérés pendant la migration (images à fond blanc, six
bâtiments sans image, barre du haut à l'étroit en 16:9, icône) sont dans
`TODO.md`.

---

## Décisions de règles validées par Max

Elles font foi, et le code les applique.

### Règles du jeu (écrites dans `REGLES.md`)

| Décision | Ce que j'ai choisi | Pourquoi |
| --- | --- | --- |
| Conditions entre niveaux | **Cumulatives** : une villa doit garder l'eau, la nourriture **et** la route | Sinon une villa survivrait sans eau, ce qui n'a pas de sens |
| Contact avec une route | **Les 4 côtés seulement**, pas la diagonale | Un coin qui se touche n'est pas une rue |
| Population d'une maison | **Égale à sa capacité** (tente 5, maison 12, villa 25) | `REGLES.md` ne décrit aucune arrivée progressive d'habitants |
| Montée de niveau | **Un seul niveau à la fois**, 2 mois par palier | `REGLES.md` dit « monter d'un niveau » |
| Descente | **Directement au niveau tenable**, même de plusieurs crans | Cohérent avec « descente immédiate » |
| Consommation de blé | **Arrondie au supérieur** (25 habitants → 3 unités) | On ne coupe pas une unité en deux |
| Qui mange | **Toute la ville**, pas seulement les maisons desservies | `REGLES.md` donne un chiffre global |
| Capacité de stockage | **400 par grenier construit** ; sans grenier, le blé produit est perdu | Donne un vrai rôle au grenier |
| Ordre d'un mois | production → repas → impôts → évolution → date | Le blé d'après le repas décide si les marchés nourrissent |

Décisions reprises lors de la fusion avec une session parallèle (avant S7) :

- **Le blé meurt avec son grenier** : démolir un grenier détruit le blé qu'il
  gardait ; la ville ne garde que ce que ses greniers restants contiennent.
- **Les marchés distribuent juste après la récolte**, avant le repas : la ville
  qui mange sa dernière unité ce mois-ci a quand même été nourrie ; la famine
  ne frappe que le mois suivant.
- **« Retour » après plusieurs mois** rend seulement le prix du bâtiment, sans
  effacer les impôts gagnés entre-temps.
- Les graphismes sont **générés avec PixelLab**.

---

## Ce qui garde l'architecture propre

`godot/tests/test_architecture.gd` tourne avec les tests et échoue si un
fichier de `godot/sim/` ou `godot/data/` utilise l'affichage (nœuds, scènes,
`get_tree`, `Input`, référence à `game/`).

Les pièges du passage de TypeScript à GDScript (division entière, arrondis,
copie des données pour « Retour », ordre des tris, hasard reproductible) sont
couverts par les tests et par le contrôle de parité.
