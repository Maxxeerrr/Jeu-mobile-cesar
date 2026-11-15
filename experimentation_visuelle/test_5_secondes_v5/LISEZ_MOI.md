# Test des 5 secondes, version 5 (C2-v5) — 15 novembre 2026

**Matériel préparé, aucun test lancé** (lancer un test auprès de personnes demande l'accord de Max).

La v5 reprend la v4 (`../test_5_secondes_v4/`, intacte, résultats et réponses inchangés) avec une seule différence :
**l'image** est refaite sur le vrai jeu après la fin de l'étape 3 (quatre familles de quartier, palais signatures,
images lointaines). Même outil (`godot/outils/capture_test_5s.gd`), même composition, même cadrage.

| | v4 | v5 |
|---|---|---|
| Image | jeu après l'étape 2 (maisons de l'ancienne architecture) | jeu après l'étape 3 (`image_du_test.png`) |
| Clé de correction | `cle_de_correction.json` | **copie exacte** : `donnees_cle.txt` est identique octet pour octet (mêmes maisons, mêmes états, mêmes positions) |
| Repère neutre | `repere_neutre.png` | copie exacte (mêmes positions) |
| Questions, durée, règle de note, critère de réussite | — | **inchangés** |
| Page du test | `lancer_le_test.html` | copie ; seuls changent le titre, `VERSION_PROTOCOLE = "C2-v5"` et les clés d'enregistrement (`test5s_v5_…`), pour ne jamais mêler les réponses aux réponses v4 |

Familles dans l'image (calculé sur les 417 habitations) : os 108, roc 114, cuivre 105, ardoise 90 : aucune n'est
favorisée. Réserve : dans le quartier servi (à l'est), le vert-de-gris est rare (7 maisons « vie » sur 119) : c'est
le tirage des quartiers de la carte, pas un choix ; changer la composition rendrait la v5 incomparable à la v4.

Pour l'envoyer : faire comme pour `envoi_testeurs/test_visuel_v4/` (non fait : l'envoi attend ta décision).
