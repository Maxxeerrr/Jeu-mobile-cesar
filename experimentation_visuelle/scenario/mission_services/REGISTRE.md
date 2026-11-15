# Registre Scenario : étape 5, essai des 5 petits services 1 × 1 (15 novembre 2026)

Accord de Max : « Essai 15 crédits ». Modèle GPT Image 2.5 Flare, 1024², transparent, qualité moyenne, 3 crédits par image.
Compteur Scenario (projet, depuis le 1er novembre) : **703 → 718 : 15 crédits** (vérifié). Cumul des missions :
156 + 36 + 15 = **207 / 300** ; restant : **93**. Textes : `prompts.py` (services BAS, pierre neutre, lueurs turquoise).

| Image | Retenue | Intégrée comme |
|---|---|---|
| puits (puits d'oubli bas, sans arche) | oui | `puits_3`, **seul dessin affiché** (`Affichage.DESSIN_UNIQUE`) |
| bassin | oui | `bassin_3` (variante) |
| petitAutel | oui | `petitAutel_3` (variante) |
| odeon (salle des murmures) | oui | `odeon_2` (variante) |
| vigiles (poste des gardiens) | oui | `vigiles_3` (variante) |

5 générées, 5 retenues, 5 intégrées. Les anciens dessins sont conservés (fichiers et atlas). Retour arrière du puits :
retirer la ligne `DESSIN_UNIQUE` de `game/affichage.gd`. Préparation : `godot/outils/preparer_services.py`.
Pourquoi le puits est seul : avec trois dessins, le puits bas n'apparaissait qu'une fois sur trois ; les deux autres, à grande arche d'os,
continuaient de masquer le pied des monuments (mesuré en vue moyenne). Les autres services restent en variantes.
