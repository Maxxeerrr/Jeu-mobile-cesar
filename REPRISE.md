# REPRISE — où on en est

> Fichier à lire en premier quand on reprend le projet.
> Dernière mise à jour : P0 du pivot PC (2026-11-05). Le reste du fichier date de M10
> (2026-10-06) ; l'état à jour est dans les deux sections juste en dessous.

## Pivot PC en cours (branche `pc`)

Depuis le 2026-11-05, le jeu devient un **jeu PC Windows** (souris + clavier,
1920×1080), puis recevra un style lisse et peint en vraie isométrie. L'état
mobile est gardé sous l'étiquette git `mobile-final`. Le plan (P0 à P6) est dans
`ROADMAP.md`, section « Pivot PC ». Les images par IA (P4, P6) attendent : Max n'a
pas pris d'abonnement Scenario, on fait d'abord tout le reste.

## État réel du jeu (d'après `ROADMAP.md`, `TODO.md` et `git log`)

- Faites : S0 à S15 (règles, simulation, affichage, interface, imprévus, nuisances
  et main-d'œuvre, sauvegarde, victoire/défaite, tutoriel, graphismes en pixel art,
  sons, écran titre).
- **364 tests GUT** passent (225 au moment de M10).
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
