# Audit de la clé de correction (test des 5 secondes, v3)

Fait le 14 novembre 2026, sans participant. Reproductible : `outils/auditer_cle_test5s.py` lit `outils/donnees_audit_cle_test5s.txt` (844 habitations, position en pixels de l'image et état), produit par `prototype_v2/essais_Ax_cle.gd` (copie de `essais_Ax.gd`, l'original est intact).

## 1. Le doute : un repère de calcul différent de l'image

La clé v2 avait été calculée dans un repère « 1920 × 1080, centre en (960, 540), cases de 240 × 270 ». L'image du test, elle, fait 1920 × 1061. **Mesuré** : la zone logique visible du prototype est de 1954 × 1080 (le mode d'étirement du projet élargit la largeur), puis réduite à 1920 × 1061 pixels. Les cases de la clé n'étaient donc pas exactement celles de la grille 8 × 4 de l'image : décalage horizontal de 0 à 17 px selon la colonne, cases un peu plus étroites (235,8 px au lieu de 240), verticalement l'écart est nul.

## 2. Verdict : la clé est juste, aucune case ne change

| Calcul | Cases « vie » | Cases « mal » |
|---|---|---|
| Clé enregistrée (v2) | E3, F2, F3 | B2, B3, C2, C3, D1, D3, D4, E1, E4, G2, G3 |
| Recalcul dans l'ancien repère (contrôle de la méthode) | identique | identique |
| **Recalcul dans les vrais pixels de l'image** | **identique** | **identique** |

La règle (au moins 60 % de la catégorie, au moins 20 habitations, cases de la statue retirées) donne les mêmes cases. **Décaler la grille de 20 px en x et 10 px en y (6 combinaisons) ne change aucune case** : une marque posée près d'une limite ne peut pas fausser la note. **`cle_de_correction.json` n'est pas modifiée** (sauf une mention de cet audit).

Part d'habitations chaudes par case (vrais pixels) : E2 80 %, F2 90 %, E3 84 %, F3 64 %, et au plus 29 % partout ailleurs. L'écart entre le quartier servi et le reste est net.

Une seule case est proche de la limite : **F3 (64 % chaudes sur 70 habitations, marge d'environ 3 habitations)**. Si elle basculait, E3 et F2 resteraient « vie ». Pas d'action.

La capture de cette exécution est quasi identique à `image_du_test.png` (mêmes positions ; écart maximal de 16 sur 255, dû à la brume animée), donc les positions mesurées valent pour l'image envoyée.

## 3. Le test est-il assez sélectif ?

Chance de réussir **au hasard** (règle « au moins la moitié des marques justes », 100 000 tirages) :

| Marques autorisées | Q1 (statue) | Q2 (vie) | Q3 (délaissé) | Les trois |
|---|---|---|---|---|
| 1 | 2,8 % | 9,3 % | 34,4 % | 0,10 % |
| 2 | 4,0 % | 13,5 % | 45,4 % | 0,25 % |
| 3 | 2,8 % | 9,9 % | 39,9 % | 0,12 % |
| **4 (retenu)** | **2,2 %** | **8,6 %** | **40,4 %** | **0,07 %** |

Pour quelqu'un qui **pointe seulement dans la ville construite** (16 cases sur 32) mais au hasard dedans :

| Marques | Q1 | Q2 | Q3 | Les trois |
|---|---|---|---|---|
| 1 | 5,4 % | 18,7 % | 68,8 % | 0,66 % |
| 4 | 4,7 % | 19,6 % | 81,7 % | 0,71 % |

**Lecture** : le critère « 2 participants sur 3 à 3/3 » reste très difficile à obtenir par hasard (moins de 1 %). Mais **Q3 ne mesure presque rien à elle seule** : 11 des 16 cases construites sont « mal », donc quelqu'un qui montre « la ville » a 70 à 80 % de chances d'avoir juste. La sélection repose sur **Q1 et Q2**. Q3 reste utile pour la lecture qualitative (les participants désignent-ils les quartiers froids ou les quartiers de lande ?).

## 4. Options, **non appliquées** (le critère de réussite reste celui validé)

1. **Ne rien changer** (recommandé pour cette première série) : le risque de faux positif est sous 1 %.
2. Ajouter à l'analyse, **sans changer le verdict**, le score de Q3 « strict » : juste seulement si au moins 2 marques sont des cases « mal » *et* aucune n'est sur E2, E3, F2, F3.
3. Pour un éventuel second test : rendre Q3 plus sélective en ne comptant « juste » que les cases les plus froides (0 à 3 % d'habitations chaudes, mesurées : B2, D1, E1, D4, E4) ; les autres cases « mal » (C2, C3, B3, D3, G2, G3, de 8 à 29 % de chaudes) deviendraient « défendable ».
