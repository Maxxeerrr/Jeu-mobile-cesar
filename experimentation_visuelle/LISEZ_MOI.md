# Dossier `experimentation_visuelle/` : mode d'emploi

Hors du jeu (`godot/` ne l'importe pas). Tout ce qui concerne la refonte visuelle et le test des 5 secondes.

## Par où commencer
| Je veux… | Ouvrir |
|---|---|
| Savoir **ce que je dois décider** | `15_DECISIONS_A_PRENDRE.md` (dont **T1**, urgente) |
| Savoir **où on en est** de la porte G0 | `14_RESULTATS_ETAPE_0.md` §0 |
| Voir le **plan de la refonte** (10 étapes) | `13_PLAN_PRODUCTION.md` |
| Savoir **quoi changer dans le code** à l'étape 1 | `16_PREPARATION_ETAPE_1.md` |
| Lire la **charte artistique** | `08` à `12` |

## Le test des 5 secondes
| Je veux… | Faire |
|---|---|
| Envoyer le test à des amis | `envoi_testeurs/test_visuel_neutre.zip` (recommandé) **ou** `test_visuel.zip` (le même pour tous) + `envoi_testeurs/MESSAGE_DISCORD.md` |
| Refaire les deux zips (après un changement) | `python outils/fabriquer_zip_testeurs.py` |
| Lire les résultats | Mettre les fichiers reçus dans un dossier, puis `python outils/rapport_test5s.py <dossier>` → `rapport_test5s/rapport.md` |
| Le verdict seul | `python outils/depouiller_test5s.py <export.json>` |
| Vérifier que tout le dépouillement marche | `python outils/repetition_test5s.py` (12 cas, tous doivent être OK) |
| **Savoir quoi conclure** d'une combinaison de résultats | `test_5_secondes/LECTURE_DES_RESULTATS.md` |
| Comprendre la clé, les biais | `test_5_secondes/AUDIT_CLE.md`, `AUDIT_BIAIS.md`, `PROTOCOLE.md` |
| Passer le test **à côté** d'un participant | `test_5_secondes/lancer_le_test.html` + `CHECKLIST_SEANCE.md` |

## Outils de mesure (`outils/`)
`mesurer_ambiance.py` (ambiance d'une capture) · `mesurer_saillance_test5s.py` (où l'œil va) · `simuler_lumiere_test5s.py` (et si on renforçait la lumière) · `mesurer_biais_flou_test5s.py` (l'image floue trahit-elle la statue) · `auditer_cle_test5s.py` (la clé tient-elle) · `fabriquer_repere_neutre.py` (repérage sans indice) · `codage_libre_test5s.py` (aide au codage des réponses libres) · `mesurer_couleurs_d5.py` et `chercher_couleur_culture_d5.py` (couleurs de catégorie, décision D5) · `fuzz_test5s.py` (le dépouillement résiste-t-il à des fichiers abîmés).

## Ce qui n'est pas dans le dépôt
Les images, captures et caches Godot (≈ 365 Mo) : `captures/`, `prototype*/images`, `prototype_v2/.godot`, `scenario/`. Ils restent sur ton disque.
