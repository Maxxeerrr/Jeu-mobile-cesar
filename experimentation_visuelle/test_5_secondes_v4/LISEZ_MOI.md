# Test des 5 secondes, version 4 (C2-v4) — 14 novembre 2026

Refaire le test C2 sur le **vrai jeu** après l'étape 2 de la refonte (la lumière raconte l'état des quartiers).
La version 3 (et les résultats de P1 et P2) reste intacte dans `../test_5_secondes/`.

## Ce qui change par rapport à la v3 (décisions de Max, 14/11)

| | v3 | v4 |
|---|---|---|
| Image | prototype isolé (configuration Ax) | **capture du jeu** (`godot/outils/capture_test_5s.gd`) ; la statue du Roi, absente du jeu, est l'image du prototype **posée pour la photo seulement** |
| Question 1 | « ce qui a attiré votre regard en premier ; plusieurs endroits possibles » (1 à 4 marques), notée sur la statue | **Q1 : un seul endroit** (noté sur la statue) ; **Q1b : d'autres endroits ensuite, facultatif, NON noté** (mission 0.4) |
| Repère pour pointer | flou ou neutre (deux zips) | **neutre seulement** (décision T1) |

Inchangés : Q0, Q0b, Q2, Q3, durée de 5 s, règle de la clé (60 % ; 20 habitations ; cases de la statue retirées),
règle de note (au moins la moitié des marques justes), **critère de réussite : au moins 2 participants sur 3 à 3/3**.

## La clé (`cle_de_correction.json`, fabriquée par `outils/fabriquer_cle_test5s_v4.py`)

- Statue : D2, E2 (Q1 se note au pixel : rectangle de la statue élargi de 40 px).
- Le plus de vie (Q2) : **E3, F2, F3** (la même chose qu'en v3).
- Le plus délaissé (Q3) : D1, E1, B2, C2, C3, D3.
- Chance de réussir au hasard : Q1 4 %, Q2 8 %, Q3 20 %, les trois à la fois 0,06 % (v3 : 0,08 %).

## Envoi

- Zip : `../envoi_testeurs/test_visuel_v4.zip` (4 fichiers), le même pour tous.
- SHA-256 : `868d334a572d8ec3701f1d433be6bc8fe5823d71cf52621505381824d591515c`.
- **Trois testeurs nouveaux**, qui n'ont vu ni le jeu ni l'image du premier test (P1 et P2 l'ont vue : ils ne peuvent pas repasser).
- Codes : **P4, P5, P6** (ne jamais réutiliser P1, P2, P3).

## Lecture

`python -I outils/rapport_test5s.py <dossier contenant resultats_P4.json, resultats_P5.json, resultats_P6.json>`
Les outils lisent la version dans le fichier (`"protocole": "C2-v4"`) et prennent la clé de ce dossier.

## Vérifié avant l'envoi

- Un passage complet en mode testeur (code ESSAI_V4, ignoré par le dépouillement) dans le navigateur intégré : Q1 refuse un
  second clic, Q1b accepte « Aucun autre endroit », le fichier de résultats est produit, scellé, et se dépouille sans
  avertissement d'intégrité.
- Le dépouillement de la v3 (P1, P2) donne exactement le même verdict qu'avant ; `outils/repetition_test5s.py` : tout est OK.
- Non vérifié : le passage sur l'ordinateur d'un vrai testeur (Chrome ou Edge) ; la durée d'image exacte n'a pas pu être
  mesurée dans le navigateur intégré (fenêtre masquée : 8 images seulement, ce que la page signale bien).
