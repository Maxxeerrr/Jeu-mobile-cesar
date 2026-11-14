# 16 — Préparation de l'étape 1 (palette et sol) : où le code devra changer

Écrit le 14 novembre 2026, **en lecture seule** : aucun fichier de `godot/` n'a été modifié. Les numéros de ligne sont ceux d'aujourd'hui (à revérifier au début de la session). Cette page sert à ce que la session d'étape 1 démarre vite, une fois **D5, D6 et D9** validées (voir `15_DECISIONS_A_PRENDRE.md`) et le test des 5 secondes lu.

Rappels de cadre : étape **graphique seulement** (`game/`, `assets/`, `outils/`, documentation) ; **jamais** `godot/sim/`, `REGLES.md` ni un chiffre de jeu. Elle relève de l'exception de la règle 12 de `CLAUDE.md`, **à renouveler** pour la nouvelle série (D9). Plan d'abord, validation, un commit par session.

## 1. Les changements, un par un

| # | Changement (source : `10_PALETTE_ET_ECLAIRAGE.md`) | Où dans le code | Taille |
|---|---|---|---|
| 1 | **Culture : du violet au turquoise blanchi `#8fe0d6`** (D5, ajustement 1) | `game/affichage.gd:133` (`"culture": Color("9b7be0")`). Lu aussi par `mini_carte.gd:183`, `dessin_de_la_carte.gd:333` (lampes), `ames_errantes.gd:120` (portes des services) et les socles (`dessin_de_la_carte.gd:579-581`) | 1 ligne |
| 2 | **Brume haute : du violet au gris-bleu `#6a8590`** (D5, ajustement 2) | `game/dessin_de_la_carte.gd:195` : `_creer_la_brume(0.007, Color(0.55, 0.5, 0.85, 0.0), Color(0.62, 0.58, 0.9, 0.11), 41)` ; `#6a8590` = (0,42 ; 0,52 ; 0,56), l'opacité 0,11 ne change pas | 1 ligne |
| 3 | **Saisons ramenées à ±10 %** (D5, ajustement 3) | `game/lumiere_du_royaume.gd:10-15` (`SAISONS` : la « nuit des âmes » retire déjà 21 % de bleu) et `:40-45` (`ETALONNAGES` : ombres violettes `(0,42 ; 0,20 ; 0,58)` et rouges `(0,55 ; 0,16 ; 0,10)`) ; le poids des ombres est `0.13` dans `game/etalonnage.gd:47` | 3 à 10 lignes |
| 4 | **Routes pavées sombres** : `#3a4a46`, joints `#1c2a28`, bordure `#545d4e` (au lieu du sable beige `#625a4f`) | `game/affichage.gd:164-165` (`COULEUR_SABLE`, `COULEUR_SABLE_GRAIN`) et `game/shader_du_sol.gd` (le motif de pavés est à **dessiner dans le shader** : le sol est cuit une fois, donc sans coût par image) | 20 à 40 lignes |
| 5 | **Socles neutres** `#1c2a28`, liseré de couleur seulement pour les services | `game/dessin_de_la_carte.gd:577-581` : aujourd'hui une dalle à la couleur de la catégorie, assombrie de 62 % et 74 % | 5 lignes |
| 6 | **Lampes de fer le long des chemins habités seulement** (D6) | `game/decor_de_la_ville.gd:45` (le décor « chemin » contient déjà `lanterne` et `lanterne_os`, de loin en loin) ; il faut **lire** quelles cases de chemin touchent une habitation habitée (lecture de la carte seulement, dans `game/`) | 30 à 60 lignes |
| 7 | **Étalonnage froid des sprites** chauds (essai E1 de l'étape 0) | Hors du code du jeu : la préparation des images (`outils/preparer_sprites.py`, à relire) ; **à vérifier avant** : le résultat de E1 dans `14_RESULTATS_ETAPE_0.md` §3 | à mesurer |
| 8 | **`STYLE.md` mis à jour** après la porte G0 (palette §4, sol §6, lumière §3) | `STYLE.md` | rédaction |

Le terrain (`COULEUR_TERRE_DES_MORTS` `#35413f`) est déjà proche de la cible de la lande (`#2c3a37`) : à ne toucher qu'après mesure.

## 2. Deux risques trouvés en lisant le code (à trancher en séance)

1. **Santé et culture deviendraient presque la même couleur.** Santé = turquoise `#3fcfc0` (`affichage.gd:132`), culture = turquoise blanchi `#8fe0d6`. Le jeu actuel **lit la ville par catégorie grâce à la couleur** (lampes, socles, mini-carte). Avec D5, deux catégories deviennent très proches sur la carte, et pour un joueur daltonien presque identiques. **Mesuré** (`outils/mesurer_couleurs_d5.py`, écart ΔE en espace Lab, plus c'est grand mieux on distingue ; sous 10 la paire se confond en petit) :

| Paire santé / culture | Vision normale | Protanopie | Deutéranopie | Écart de luminance en gris (L*) |
|---|---|---|---|---|
| Palette actuelle (culture violette) | 88,4 | 55,7 | 42,6 | 17,2 |
| **Palette D5 (culture turquoise blanchi)** | **16,3** | **7,3** | **9,1** | **8,2** |

→ Avec D5, **santé et culture se confondent en petit pour un joueur daltonien** (ΔE 7 à 9) et ne se distinguent presque plus en niveaux de gris (L* 8 contre 17 aujourd'hui). La décision D5 doit donc **s'accompagner d'une séparation par la forme ou la taille de la lueur** (la charte le prévoit : `10` §1, « ne jamais compter sur la couleur seule »), ou d'un turquoise de culture nettement plus clair ou plus vert. Autre constat, **déjà vrai aujourd'hui** : `base` et `santé` ont le même niveau de gris (écart L* 1,8) ; `base` et `habitation` ont ΔE 13 à 17.
**Candidates chiffrées pour la culture** (`outils/chercher_couleur_culture_d5.py`, famille « froide, claire, blanchie », sans violet ; aucune n'est appliquée) :

| Candidate | Idée | Écart minimal contre les autres couleurs (normal + daltonismes) | Contre la santé `#3fcfc0` (daltonisme, clarté L*) | Réserve |
|---|---|---|---|---|
| `#e6fafa` | blanc glacé : « turquoise blanchi » poussé jusqu'au bout | 18,9 | 18,9 ; **L\* 21** | proche des os de l'interface `#ece4cf` (ΔE 14 à 16, L\* 6) : à ne pas utiliser pour du texte à côté |
| `#70a3cc` | bleu acier clair | 19,6 (contre le violet-signal) | 20,6 ; L\* 11 | sort de la famille turquoise : la culture devient « bleue » |
| `#8fe0d6` (D5 tel qu'écrit) | rappel | **7,3** | **7,3 ; L\* 8** | se confond avec la santé |
| `#b4befa` | lavande | 23,6 | — | **à écarter** : se lit comme du violet (= malédiction) |

Ma proposition à soumettre avec D5 : **`#e6fafa` pour la culture**, la santé gardant le turquoise franc : les deux se séparent par la **clarté** (L\* 21) même sans couleur. À confirmer par un coup d'œil sur la mini-carte et les lampes.

2. **« ±10 % » n'est pas défini.** Il faut dire ce qui est mesuré : l'écart de chaque canal de `SAISONS` par rapport à 1,0 ? La saturation des ombres ? Proposition : **chaque canal de `SAISONS` reste dans [0,90 ; 1,00]**, et le poids des ombres `0.13` passe à `0.07`. À valider avec toi, puis à vérifier par une capture par saison.

## 3. Tests existants touchés (rien à écrire pour la plupart)

| Test | Pourquoi | Attendu |
|---|---|---|
| `tests/test_hud.gd:83-92, 479, 546-553` | Lisent `COULEUR_DE_CATEGORIE` par clé, pas par valeur | Passent sans changement |
| `tests/test_echelle_des_sprites.gd:36-41` | `COULEUR_SABLE` doit rester sombre (luminance < 0,4) | `#3a4a46` a une luminance d'environ 0,27 : passe |
| `tests/test_lumiere_du_royaume.gd` | La nuit reste au moins à 85 % de la brume claire ; pas de saut d'un mois à l'autre | Passent (on réduit l'écart, on ne l'augmente pas) |
| `tests/test_dessin_du_sol.gd` | Cuisson du sol, classes de sol | À relancer ; un changement du motif de pavés ne doit pas casser la cuisson |

Tests à **ajouter** (sessions graphiques, mais mesurables) : écart de teinte santé / culture au moins égal à un seuil à fixer ; chaque canal de `SAISONS` dans [0,90 ; 1,00] ; un chemin sans habitation voisine n'a pas de lampe.

## 4. Mesures de référence à prendre **avant** de toucher quoi que ce soit

| Mesure | Comment |
|---|---|
| Tests | `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit` (590 tests aujourd'hui) |
| Projet sans erreur | `$G --headless --quit` |
| Joueur automatique identique | `$G --headless -s outils/simuler_partie.gd` (aucun changement attendu : étape purement graphique) |
| Captures de contrôle | `$G -s outils/capture.gd -- <dossier>` (fenêtre ouverte) ; à refaire **après**, mêmes vues |
| Ambiance | `experimentation_visuelle/outils/mesurer_ambiance.py` sur une capture de vue moyenne : cibles de la porte G1 (luminosité 55 à 70, très sombres 38 à 50 %, pierre beige ≤ 8 %) |
| Performance | Temps d'image en vue large, carte pleine : référence du prototype 1,3 ms ; budget 4 ms |

## 5. Découpage en sessions proposé (3 sessions, ≈ 0 crédit Scenario)

1. **S1 : couleurs.** Changements 1, 2, 3 ; capture par saison avant / après ; mesure santé / culture ; tests.
2. **S2 : sol.** Changements 4 et 5 (pavés, socles neutres) ; ambiance et performance mesurées sur une vraie partie (porte G1).
3. **S3 : lampes et `STYLE.md`.** Changement 6 (lampes des chemins habités) et 8 ; le 7 (étalonnage froid des sprites) seulement si E1 l'a confirmé nécessaire.

À chaque fin de session : la checklist de `CLAUDE.md` (tests, 3 à 5 étapes de vérification, message de commit, `ROADMAP.md`).

## 6. Code déjà écrit à reprendre (lu aujourd'hui, rien copié)

| Pour… | Où | Ce que ça fait |
|---|---|---|
| **Les pavés** (changement 4) | `prototype_v2/essais_Ax.gd:397-421` (`_dessiner_le_sol`) | Chaque case de chemin est un losange dont la couleur varie entre `#3a4a46` et `#2f3b38` selon un hasard fixe par case, avec deux traits de joint `#1c2a28` de 1,5 px (`draw_multiline`) ; sous un bâtiment `#1c2624`, la lande varie de `#1c2a28` à `#22302e`. Le bouton `_routes_pavees` (`:122`, `:865`) donne l'ancien sable pour comparer |
| | Dans le jeu | Le sol est **cuit** une fois dans une texture par le shader `game/shader_du_sol.gd` (masque d'un pixel par case, bords fondus, sans contour). Le prototype dessine des losanges, pas un masque lissé : **deux voies** à comparer en session S2 : (a) ajouter les joints et la variation de couleur dans le shader, bords lissés conservés ; (b) dessiner les pavés comme des polygones dans le décor cuit (`decor_du_sol.gd`). À trancher en mesurant le coût et le rendu |
| **Les lampes des chemins habités** (changement 6) | `game/decor_de_la_ville.gd:45, 50-51` | Aujourd'hui les lanternes sont du **décor posé sur l'herbe voisine d'un chemin** (14 chances sur 100, 2 choix sur 5 : `lanterne`, `lanterne_os`), pas sur le chemin lui-même, et sans lien avec les habitants |
| | `game/decor_de_la_ville.gd:60-67` (`categorie_de_la_case`) | Une case compte comme « habitation » si elle porte une maison **ou une parcelle** (`c.maison != null or c.batiment == "parcelle"`). **Question pour D6** : « habité » veut dire *une maison existe* ou *une parcelle suffit* ? Une parcelle vide éclairerait le chemin alors que personne n'y vit. Ma recommandation : **une maison existe** (`c.maison != null`) |

## 7. Ce que je ne sais pas encore

- Le rendu des pavés avec la brume et les lampes **dans le jeu réel** (le prototype v2 les a montrés dans son propre rendu, pas dans `game/`).
- Si les captures de référence du jeu actuel existent à jour : à refaire au début de S1.
- Le coût exact du motif de pavés dans le shader du sol : à mesurer (le sol est cuit une fois, donc le coût attendu est nul par image, mais la cuisson se refait quand la carte change).
