# 15 — Les décisions qui te reviennent (version courte)

Écrit le 14 novembre 2026. Résume `13_PLAN_PRODUCTION.md` §2 et §9 et `14_RESULTATS_ETAPE_0.md` §0. **Rien n'est décidé à ta place** : chaque ligne est ma recommandation, tu réponds oui, non ou autre chose.

## Où on en est

| Porte G0 (étape 0) | État |
|---|---|
| C1 ambiance, C3 silhouettes, C4 états de lumière, C5 performance | **Validés** (mesurés, voir `14` §0) |
| **C2 test des 5 secondes** | **En cours** : trois testeurs, résultats à lire avec `outils/depouiller_test5s.py` |

Le zip envoyé aux testeurs contient l'image **Ax** (la configuration retenue). `14` §11.7 dit qu'il restait à la choisir : c'est fait, `test_5_secondes/image_du_test.png` est l'image Ax.

**Après le test**
- Verdict **réussi** (2 participants sur 3 à 3/3) : G0 est complète, on peut lancer l'étape 1.
- Verdict **échoué** : on corrige la charte (une valeur, une règle) et on refait **cet essai seulement**, pas toute l'étape.
- Verdict **incomplet** (moins de 3 testeurs valides) : on cherche un autre testeur avec un nouveau code.

## Une décision urgente sur le test lui-même (avant le premier passage)

| | La question | Ma recommandation |
|---|---|---|
| **T1** | Pour pointer, la page réaffiche l'image **floue** : la statue y est la seule tache dorée et la plus claire (mesuré), donc un testeur peut la désigner **sans l'avoir vue**. Passer au **repère neutre** (un simple losange à l'emplacement de la ville, sans lumière ni statue) ? | **Oui si le zip n'est pas encore parti.** Rien à régler : **les deux zips existent déjà** dans `envoi_testeurs/` : `test_visuel_neutre.zip` (recommandé) et `test_visuel.zip` (flou, version d'origine). Il suffit d'envoyer l'un des deux, **le même à tous**. S'il est parti : ne rien changer en cours de route, et lire Q1 avec cette réserve. Détail : `test_5_secondes/AUDIT_BIAIS.md` §1 |

## Les décisions, dans l'ordre où elles deviennent nécessaires

### À répondre avant l'étape 1 (peinture et lumière, aucune règle touchée)

| # | La question en clair | Ma recommandation | Si tu dis oui |
|---|---|---|---|
| **D5** | Chaque couleur vive a **un seul sens** : ambre = la vie servie, turquoise = l'oubli et les services, or = le Roi et rien d'autre, rouge-braise = le danger, violet = la malédiction. Trois retouches du jeu actuel : la culture passe du violet au turquoise blanchi, la brume haute du violet au gris-bleu, les saisons teintent l'écran à ±10 % seulement | **Oui** | Étapes 1 et 2 : on change ces couleurs dans `game/`. **Attention, mesuré** : la culture en turquoise blanchi se confond avec la santé pour un joueur daltonien (écart 42 → 7 à 9) ; D5 doit donc inclure une séparation. **Proposition chiffrée** : culture en blanc glacé `#e6fafa` (séparée de la santé par la clarté, L\* 21), ou séparation par la forme ou la taille de la lueur (`16_PREPARATION_ETAPE_1.md` §2) |
| **D6** | Les chemins ne sont éclairés (lampes) **que là où quelqu'un habite** | **Oui**, avec « habite » = **une maison existe** (une simple parcelle vide n'éclaire pas : dans le code actuel, une parcelle compte comme habitation, `16` §6) | Le quartier froid se lit tout seul : ses chemins sont sombres |
| **D9** | Cadre de travail : une branche par étape, `STYLE.md` mis à jour après G0, et plus tard une **nouvelle règle de session** dans `CLAUDE.md` pour autoriser les bâtiments à plusieurs cases (elle touche `godot/sim/`, ce que les règles 10 à 12 interdisent) | **Oui** pour la branche et `STYLE.md` maintenant ; la règle des empreintes se décide à l'étape 4 | Je peux commencer l'étape 1 |

### À répondre avant l'étape 4 (la seule qui change `godot/sim/`)

| # | La question en clair | Ma recommandation | Remarque |
|---|---|---|---|
| **D1** | Des bâtiments qui occupent **plusieurs cases** (2 × 2, 3 × 3) en plus des 1 × 1 ? | **Oui, en pilote** : seulement le Sanctuaire 2 × 2 et le Grand sanctuaire 3 × 3 d'abord | C'est le seul changement risqué : il faut un `REGLES.md` validé, des tests, une sauvegarde v3, et remesurer l'équilibre. Si **non**, `13` §8 donne un plan de repli qui garde l'identité sans toucher une règle |
| **D3** | La zone de service d'un grand bâtiment se mesure **depuis le bord** de son empreinte ? | **Oui** | La zone dessinée reste un carré net |

### À répondre avant l'étape 5 (services au nouveau gabarit)

| # | La question en clair | Ma recommandation |
|---|---|---|
| **D2** | Le Jardin d'asphodèles : 2 × 2 ou 1 × 1 ? | **1 × 1 au début**, décider après la remesure d'équilibre |
| **D4** | Des bâtiments rectangulaires (1 × 2, 2 × 3) avec rotation ? | **Pas maintenant** : après la première vague de services |

### À répondre avant l'étape 7 (interface)

| # | La question en clair | Ma recommandation |
|---|---|---|
| **D7** | Deux « papiers » : papier de nuit (sombre) pour l'écran, papier du Roi (parchemin clair) pour ce qui vient du Roi ; or = le Roi (les oboles passent au laiton) ; turquoise = ce que le joueur manipule | **Oui** |
| **D8** | Un **essai** d'une police gravée dans le prototype isolé (nouvelle dépendance : règle 5 de `CLAUDE.md`) | **Oui pour l'essai seulement** ; l'ajout au jeu se décide après |

### Déjà réglée

| # | |
|---|---|
| **D10** | Les 9 crédits Scenario du kit de validation sont dépensés (compteur 511). Aucune génération sans ton accord explicite. |

## Réponse en 30 secondes

Pour que je puisse lancer l'étape 1 dès que le test est lu, il suffit de répondre : **« T1 neutre, D5 oui (blanc glacé), D6 oui (maison existante), D9 oui »** (ou ce que tu changes). T1 est à décider **avant d'envoyer** le test ; les autres peuvent attendre le résultat du test.

## Ce que ce dossier ne tranche pas
- Les décrets du Roi, le Colosse, le Jeûne : restent ceux de `07_BILAN_MISSION.md`.
- Le budget d'images (≈ 360 à 430 crédits sur 1 026 restants, *estimé*) : voir `13` §6 ; rien n'est dépensé tant que tu n'as pas validé.
- Le rendu dans le vrai atlas du jeu (mipmaps) : **non vérifié**, à contrôler à l'intégration (`14` §0).
