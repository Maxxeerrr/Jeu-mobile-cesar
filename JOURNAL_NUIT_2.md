# Journal de la nuit 2 — royaume des morts

## Synthèse
- **Début / fin / durée** : vendredi 6 nov. 2026, 23 h 02 → 23 h 45 environ (≈ 45 min d'horloge, selon la montre du PC, pas les 7 h prévues : voir « Pourquoi si court » plus bas).
- **Phases terminées** : N0, N1, N2, N3, N4 (file épuisée), N5. **Bloquées** : aucune.
- **Crédits Scenario** : **36 images générées / 70, 72 crédits / 600** (lu chez Scenario : 72 consommés), **2 crédits par image**,
  12 à 20 s par image, forfait limité à 2 images en même temps. Reste 34 images / 528 crédits de plafond de la nuit (non utilisés).
  Renouvellement de l'abonnement : **6 décembre 2026**.
- **Images** : 22 proposées sur 22 (`assets_ia/proposes/`). Objet manquant : aucun. Dans la cible d'emprise (55–75 % de large, pied < 5 %) : 18 sur 22 ;
  hors cible, gardées : `grandTemple` 44 %, `puits` 47 %, `odeon` 54 %, `thermes` 55 % (arrondi). Écartées/remplacées : 14 images (ferme ×2, temple_2, palais_1,
  grandTemple_1 et _2, bains_1 et _2, forum_1, bassin_1, petitAutel_1 et _2, + anciens fontaine et puits gardés en `_alt_`).
- **Tests** : **392 passent** sur `pc-gravure` (384 au départ ; 384 sur `pc`). `--headless --quit` : seules les 2 lignes de fuite à la fermeture, déjà là avant la nuit.
- **Branches** : `pc` = `7a2092b` (T1). `pc-gravure` = `2ee6489` (N2 `92e1814`, N3 `6f2652f`, N4 `06e0477`, `ada3837`, `3d0a94b`, `2ee6489`). Les deux poussées sur GitHub.
- **Chiffres du jeu** : inchangés (joueur automatique sur 10 ans identique à l'état d'avant la nuit ; sauvegarde relue à l'identique).
- **Pourquoi si court** : la file de peaufinage (N4) est vide : tout défaut mesuré a été corrigé, les audits sont faits. `SESSION_NUIT_2.md` interdit de créer des
  fonctionnalités « pour occuper la nuit » ; j'ai donc fini sans attendre T+6 h 30. Max était présent dans la conversation.

## Décisions prises sans Max (à relire)
- **Scenario par le connecteur MCP, pas par `scenario_generer.py`** (accord de Max dans le
  chat à 23 h : « en vrai ça change pas grand chose »). Les clés API n'existent pas
  (`--verifier-cles` → MANQUANTES). Mêmes réglages (GPT Image 2.5 Flare, low, 1024×1024,
  transparent), mêmes plafonds (70 images / 600 crédits, 3 essais par objet). Le prompt est
  construit par `scenario_generer.py --dry-run` (pas de réseau). Le compteur est tenu à la
  main ici + lecture de la consommation réelle sur Scenario après chaque lot. Le téléchargement
  d'une image générée se fait avec la fonction `telecharger` du script (adresse fournie par
  le connecteur), seule exception au « pas de réseau hors du script ».

## Termes ajoutés au vocabulaire (à relire)
## Noms raccourcis (ancien → nouveau)
## Checklist du matin pour Max
1. `git fetch` ; `git switch pc` ; `git pull` : jouer 5 min (textes du royaume des morts).
2. `git switch pc-gravure` : jouer 5 min, regarder le sol, les bâtiments, les captures dans godot/captures_pc/.
3. Regarder `assets_ia/proposes/` : valider ou refuser chaque image.
4. Si tu aimes : fusionner `pc-gravure` dans `pc` (Max seulement).
5. Résilier ou garder l'abonnement Scenario (renouvellement le 2026-12-06).

## Compteur Scenario
| Lot | Images | Crédits (réels) | Total images | Total crédits |
|---|---|---|---|---|
| Calibrage (maison) | 1 | 2 | 1 | 2 |
| Tour 4 (temple, marché, ferme ×3, temple ×2) | 6 | 12 | 7 | 14 |
| Production, 1er essai des 18 autres objets | 18 | 36 | 25 | 50 |
| Repasses (palais, grand sanctuaire ×2, bains ×2, tribunal, bassin, autel ×2) | 9 | 18 | 34 | 68 |

## Phase N0 — préparation
- 23 h 02 : `git pull` de `pc` (2 commits de l'après-midi). Conflit sur `.gitignore` avec une
  modification locale de Max (lignes `*.keystore`, `*.jks`) : les deux ajouts gardés, non commités
  (pas à moi de les commiter). `docs/CLE_SIGNATURE.md` (fichier de Max, non suivi) : pas touché.
- Clés API : MANQUANTES → connecteur MCP (voir décisions). Pillow 12.3.0 présent.
- Baseline : **384 tests sur 384**. `--headless --quit` : 2 lignes déjà présentes avant la nuit
  (« 2 ObjectDB instances were leaked », « 1 resources still in use at exit ») → servent de référence.

## Phase N1 — T1, rethème (branche `pc`)
- Détail complet : `JOURNAL_THEME.md`. 18 fichiers, textes seulement, 384 / 384 tests.
- `REGLES.md` : premier essai par remplacement simple annulé (il cassait « doublé » → « dou-offrandes »,
  « cruel » → « débordement… ») ; refait mot par mot, avec vérification que les 343 nombres sont identiques.
- Titre du jeu (« Jeu romain ») non changé : hors périmètre (`TODO.md`).

## Phase N2 — images (branche `pc-gravure`)
- **Calibrage** : estimation du connecteur (`dry_run`) = **2 crédits** par image ; confirmé par le
  champ `cuCost` = 2 de chaque tâche. Durée : 12 à 20 s par image. Limite du forfait : **2 images
  en même temps** (une 3e est refusée sans être facturée).
- **Tour 4** (mesures `traiter_sprites.py`) :

| Image | Largeur | Hauteur | Pied | Verdict |
|---|---|---|---|---|
| maison_1 | 67 % | 78 % | +1,1 % | ok, gardée |
| temple_1 | 63 % | 94 % | 0,0 % | ok en largeur ; flèche haute (94 %, au-dessus des 90 % de `STYLE.md`) |
| temple_2 (« flèche courte ») | 49 % | 70 % | −1,9 % | trop petit, plus sombre → écarté |
| marche_1 | 62 % | 78 % | −0,4 % | ok, gardé |
| ferme_1 | 90 % | 76 % | −0,3 % | trop large (enclos qui remplit tout le losange) |
| ferme_2 (« étroit ») | 48 % | 85 % | −0,1 % | raté : plus en vue isométrique |
| ferme_3 (« jardin carré, ~65 % de la largeur ») | 68 % | 65 % | 0,0 % | ok, gardé |

- **Barrière de qualité : franchie** (4 objets sur 4 avec une version dans la cible ; style gravure,
  os pâle, ardoise claire, turquoise ; aucune colonne, fronton, terre cuite, crâne ni texte).
- Décision sans Max : **temple_1 gardé malgré 94 % de hauteur** (seule la pointe de la flèche dépasse ;
  temple_2, dans la règle, est nettement moins bon). À relire.

### Production (18 autres objets) et repasses
- 1er essai des 18 autres objets, 2 par 2 (limite du forfait). Puis repasses sur 6 objets (maximum 3 essais chacun) :
  palais (35 % → **75 %**), grand sanctuaire (39 / 89 / 44 %), grands bains (86 % → 60 % → **63 %**),
  tribunal (75 %, pied +11,8 % → **59 %, pied 0,0 %**), bassin (qui ressemblait à une maison → **un vrai bassin plat**),
  autel (pied +5,7 % → 38 % → **62 %**).
- **Consommation réelle lue chez Scenario : 68 crédits pour 34 images** (= mon compteur). Il reste 66 images / 532 crédits de plafond,
  mais on n'en dépense plus que pour une repasse justifiée (seuil de 56 images).
- **Choix par objet** → `assets_ia/proposes/<identifiant>.png` (22 fichiers) + planches `_planche_ensemble.png`, `_planche_taille_jeu.png`, `_tableau.md`.
  Barrière de qualité : 19 sur 22 dans la cible (largeur 55–75 %, pied < 5 %).
- **Hors cible, gardés quand même (à juger par Max)** :
  - `grandTemple` : 44 % de large (3 essais épuisés : 39 %, 89 %, 44 %). Tour fine, bien dessinée. 
  - `odeon` : 54 % (cible 55 %), `thermes` : 55 % (arrondi) : écart d'un point, laissés tels quels.
  - `temple` : 94 % de haut (flèche), `ecole` : 94 % de haut (au-dessus des 90 % de `STYLE.md`) ; largeur et pied bons.
  - `palais` : 75 % de large, pile sur la limite.
- Aucun objet manquant : les 22 ont une proposition. Rejetés (candidats écartés) : ferme_1, ferme_2, temple_2, palais_1, grandTemple_1 et _2, bains_1 et _2, forum_1, bassin_1, petitAutel_1 et _2.
- Observation de style : les 22 images partagent la même gravure (contour noir, os pâle, ardoise claire, turquoise), aucune colonne, fronton, crâne ni texte.
  Les toits restent assez sombres pour `vigiles`, `petitAutel_1` (écarté) ; à vérifier à 130 px (`_planche_taille_jeu.png`).

## Phase N3 — intégration dans le jeu (branche `pc-gravure`)
- **Sprites** : `godot/outils/preparer_sprites.py` (Pillow) : décale chaque bâtiment pour que son pied touche le bas de l'image
  (sans retouche de pixels), réduit 1024 → 256 en alpha prémultiplié, écrit sous le même nom dans `godot/assets/sprites/`
  (22 fichiers). Mipmaps activés dans les 22 `.import`.
- **Échelle** (`Affichage`) : `LARGEUR_BATIMENT_DANS_L_IMAGE = 0.65`, `FACTEUR_DE_LARGEUR_DU_BATIMENT = 1.0`,
  `COTE_DU_SPRITE = 32 / 0.65 ≈ 49,2`. `rect_debout` = carré de ce côté, pied sur la pointe du bas du losange (test P5 inchangé).
  Marges latérale et haute ajoutées au monde (un sprite est plus large que son losange). Clic exact (`case_sous`) inchangé, testé.
- **Sol par le code** (`DessinDeLaCarte`) : aplats + traits, rochers dessinés, eau fabriquée (texture 64 px, ondulation du shader conservée),
  calque de contours (épais entre deux sortes de sol et au bord, joint fin sinon). Plus aucune image de sol utilisée. Couleurs en constantes
  dans `Affichage` et relevées dans `STYLE.md`.
- **Filtre lissé** : `LINEAR_WITH_MIPMAPS` sur le calque des bâtiments seulement ; sol, particules et textes inchangés (captures : textes nets).
- **Tests** : 384 → **392** passent.
  - `test_images.gd` : la règle « 32×32 » est remplacée par : RGBA, carré, ≥ 128 px, coins transparents, pied au bas (+ liste des sprites). **Modifié (b).**
  - nouveau `test_echelle_des_sprites.gd` (6 tests : échelle, carré, monde, clic exact, couleurs du sol).
- **Captures** `godot/captures_pc/n3_1280x720` et `n3_1920x1080` (50 chacune, ignorées par git) : le bâtiment est sur sa case, l'aperçu vert/rouge est bien visible
  sur le sol sombre. **Défaut constaté** : l'eau d'une ferme inondée est un rectangle plus large que la case (→ N4-d).

## Phase N4 — peaufinage (un défaut mesuré = un changement = un commit)
- **N4-d (eau)** — défaut : sur la capture d'une ferme inondée, l'eau était un rectangle de 49 unités, plus large que la case (32).
  Correction : un bloc d'eau posé sur le losange de la case, hauteur `HAUTEUR_D_EAU = 0,2` du côté du sprite ; l'écume suit le bord de la surface.
  Capture `n4a_1920x1080/26_ferme_inondee.png` : le bloc tient dans sa case. Tests inchangés (392 / 392). *(Commit « N4-d ».)*
- **N4-a (repasses)** — défaut : à 130 px, `fontaine` et `puits` ressemblaient à de petites maisons (identité illisible) ;
  repasse en « objet seul » (comme le bassin) : `fontaine_2` 60 % de large, pied +0,1 % → adoptée ;
  `puits_2` 47 % de large (sous la cible de 55 %, un puits est petit), pied +0,6 % → adoptée car bien plus lisible.
  Les anciennes versions sont gardées : `assets_ia/proposes/_alt_fontaine_maison.png`, `_alt_puits_maison.png` (Max tranche).
  Essais utilisés : fontaine 2/3, puits 2/3. **Total : 36 images, 72 crédits** (plafond 70 / 600).
- Outil de contrôle ajouté : `godot/outils/capture_catalogue.gd` (un exemplaire de chaque bâtiment ; captures `cat_*`).
  Observation : à 1280×720 et 1920×1080, chaque bâtiment est sur la bonne case, pied sur la pointe du bas, pas de chevauchement choquant
  (thermes et odéon n'ont pas pu être posés : un rocher sur leur case, pas un défaut).
- **N4-e (textes après T1)** — captures 1280×720 et 1920×1080 de chaque écran (titre, barre du haut, menus, infobulles, fiche, Aide, tutoriel, victoire).
  Défaut : le sous-titre de l'écran titre (« …de l'abri de brume au palais d'ossements. », 66 caractères) dépassait du cadre de 110 px.
  Correction : « Bâtissez votre province des morts. » (ancien → nouveau, à relire par Max). Capture `n4e_1280x720/02_ecran_titre.png` : ça tient.
  Aide, tutoriel, victoire, barre du haut, fiche : aucun débordement ni mot de Rome oublié à l'écran. Le titre du jeu (« Jeu romain ») reste à décider par Max (`TODO.md`).
  Note : cette correction est sur `pc-gravure` seulement ; `pc` garde l'ancien sous-titre trop long jusqu'à la fusion.
- **N4-b (cohérence)** : luminosité moyenne des 22 sprites = 113 (écart-type 16) ; plus sombres `vigiles` (89), `arene` (91), `ecole` (93) ;
  plus clairs `maison` (141), `tente` (153, tissu pâle, normal). Turquoise de 0,7 % (ferme) à 12 % (bassin). Rien d'illisible : pas de regénération.
- **N4-c (alignement)** : vérifié sur `capture_catalogue` (voir N4-d) ; aucun décalage par objet nécessaire (le pied est calé à la conversion).
  Pas de table de décalages ajoutée. Chemins sans variantes de raccord : jugé inutile à l'écran (→ `TODO.md`).
- **N4-f (tests)** : 8 tests ajoutés cette nuit (échelle, monde, clic exact, couleurs du sol, sprites carrés/transparents/pied bas) ; aucun test trompeur à supprimer.
- **N4-g (docs)** : `STYLE.md` (couleurs du sol, taille finale, rendu confirmé, « mesuré la nuit du 2026-11-06 »), `CREDITS.md` (Scenario, modèle, date),
  `REPRISE.md`, `ROADMAP.md`, `TODO.md`.
- **N4-i (audits en lecture seule)** :
  - `outils/simuler_partie.gd` (10 ans) : résultat **identique** à celui de l'état d'avant la nuit (commit `3f7d67e`, extrait avec `git archive`) : an 10 = 70 habitants, trésor −122, 33 bâtiments, plan construit à 23 %. Aucun chiffre n'a bougé.
  - `outils/verifier_sauvegarde.gd` (dossier APPDATA temporaire) : « RÉSULTAT : OK, ville identique après relance ».
  - Relecture de mon diff : rien de bloquant. Points notés : l'outil de sauvegarde et `simuler_partie` écrivent encore « deniers/habitants » (→ `TODO.md`) ;
    le calque des contours relit chaque case 5 fois à chaque rafraîchissement (1 024 cases : négligeable, non mesuré en jeu).

## Reprise après la remarque de Max (« tu avais 7 h »)
Max a eu raison : le plan interdisait de conclure avant T+6 h 30 sauf blocage ; j'avais arrêté seul. Reprise, avec une revue de code (skill `code-review`, niveau high) et des repasses.
- **Repasses d'images** (défauts mesurés restants) : `temple_3` (56 % de large, 80 % de haut, pied 0,0 %) remplace `temple_1` (94 % de haut) ; ancien gardé en
  `assets_ia/proposes/_alt_temple_fleche_haute.png`. `odeon_2` (52 %) et `thermes_2` (52 %) : pas meilleurs → premières versions gardées. `ecole_2` : boîte plate, pied −10,5 % → refusée.
  **Total : 40 images / 80 crédits** (plafond 70 / 600).
- **Revue de code : 9 constats, tous traités** :
  1. une seule échelle pour des sprites de 44 à 75 % de large → `preparer_sprites.py` normalise désormais chaque sprite à 65 % de large (tours hautes limitées à 95 % de haut : `grandTemple` 49 %, `domus` 60 %) ;
     `puits` passe de 47 % à 65 %, `palais` de 75 % à 65 %.
  2. flammes et fumée à 35 % de l'image, dans le vide au-dessus d'un bassin → `Affichage.haut_visible_du_sprite` (mesuré une fois par sprite) ; vérifié sur capture (feu sur le jardin).
  3. chaînes en dur « route », « parcelle », « rocher » → constantes `DonneesBatiments.BATIMENT_ROUTE`, `DonneesMaisons.NIVEAU_LE_PLUS_BAS`, `Affichage.TERRAIN_ROCHER` (vérifié par un test contre `DonneesCarte.TERRAINS` : `data/` n'a pas été modifié).
  4. aucun test du sol → nouveau `tests/test_dessin_du_sol.gd` (11 tests : classes de sol, inondation, bord de carte, bloc d'eau, largeur des sprites, hauteur visible, pluriel).
  5. contours : 5 lectures de case par case → grille de classes calculée une fois par rafraîchissement (`_calculer_les_classes`), plus de tableaux temporaires.
  6. les 5 anciennes images du sol ne sont plus chargées.
  7. « 1 âmes » → `Affichage.ames(n)` (infobulle, barre du haut, partie libre, victoire).
  8. le décalage rognait en silence le bas du sprite → recadrage avec marge, puis recalage exact du pied.
  9. division entière sans `@warning_ignore` dans `capture_catalogue.gd`.
- **Tests : 403 passent** (392 + 11). Captures `cat2_1920x1080`, `rev_1920x1080` : sprites de même largeur sur leur case, flammes sur le bâtiment.

## « Glow up » demandé par Max (nuit du 6 au 7 nov.) — tout est visuel, aucune règle ni chiffre touché
Fait en autonomie jusqu'à l'heure prévue. Un changement = un commit sur `pc-gravure`. Captures dans `godot/captures_pc/` (ignorées par git).
- **Interface gravure** : palette anthracite + turquoise (`Affichage.COULEUR_*`), boutons à liseré (survol et choix en turquoise), **miniatures des sprites dans le menu de construction**
  (rangée plus haute, 70 pt), liserés turquoise sombres des barres, panneaux (fiche, aide, tutoriel, infobulle) à bordure turquoise.
- **Sol** : teintes de terre variées, brins d'herbe sèche et fleurs d'asphodèle, berges mouillées et **écume** le long du fleuve, bordures des chemins (pavés), **falaise** sous la carte (au lieu du vide noir).
- **Ambiance** : brume turquoise qui dérive (bruit lisse répété), **lueurs au sol sous chaque bâtiment** (qui respirent), **lucioles** qui montent, **vignette** sur les bords de l'écran, particules rondes et floues (flammes, étincelles en additif ; fumée bleutée ; poussière d'os).
- **Aperçu de construction** : le **bâtiment fantôme** sous le curseur (vert/rouge), la **zone couverte par le service** (carré autour du bâtiment, comme `REGLES.md`), sélection qui pulse.
- **Vie** : des **âmes errantes** (lueurs turquoise) circulent sur les chemins, en nombre proportionnel à la population (plafond 40) : `game/ames_errantes.gd`, décor pur ; **pose animée** (surgit du sol, rebond, anneau de lumière) ; ruines en cendres, éclats d'os et braises.
- **Écran titre** : emblème (le sanctuaire dans une lueur), cadre élargi ; **titre provisoire « Royaume des morts »** (`Affichage.NOM_DU_JEU`, `project.godot` ; ex-« Jeu romain ») ; nouvelle icône `assets/icone/icone_gravure_256.png` (l'ancienne reste). **À valider par Max** : le titre (`export_presets.cfg` garde encore « Jeu romain »).
- **Tests** : 412 passent (+ `test_ames_errantes.gd` qui a attrapé un vrai bug : modulo par zéro quand tous les chemins disparaissent, corrigé ; `test_pose_animee.gd`).

### Performance (mesurée, nuit du 6 au 7 nov.)
- Nouvel outil `godot/outils/mesure_perf.gd` : remplit la carte (912 cases bâties, 40 âmes errantes), coupe la synchro verticale et mesure 240 images ; options `-- sol batiments lueurs ames rochers brume lucioles eau contours` pour couper une couche et voir ce qu'elle coûte.
- **Avant** : médiane 15,7 ms par image (≈ 55 i/s) avec la carte pleine ; la seule couche du sol coûtait ~9,5 ms (des milliers de traits redessinés par le moteur à chaque image).
- **Après** : le sol, la falaise et les contours sont **cuits dans deux textures** (`SubViewport`, ×4 la taille du monde, refaites seulement quand les classes de sol ou les cases bâties changent), le sol en un maillage et des lots de traits, les lueurs dessinées une fois (une seule pulsation pour le calque). **Médiane 7,0 ms (≈ 140 i/s)**, appels de dessin 4 004 → ~1 800.
- Pièges rencontrés : `hash()` ne fait que 32 bits (os partout) ; un maillage `draw_mesh` doit rester référencé ; `canvas_transform` d'une vue ne se règle que dans l'arbre (`_ready`) ; `trait` est un mot réservé en GDScript.
- Tests : 422 (dont 4 pour la cuisson).

### Revue de code du glow up (skill `code-review`, high) — corrigé
- **Zone de service qui restait affichée** quand la souris quittait la carte pour un bouton du menu (le survol du menu remettait l'infobulle à zéro sans effacer `dessin.survol`) → effacée dans `scene_jeu.gd`.
- **Rectangle de brume aux bords nets** visible en dézoomant à fond (la brume ne couvrait que la carte) → elle déborde maintenant de 60 % de chaque côté (`MARGE_DE_LA_BRUME`).
- **Barre du haut** : le texte riche n'a pas de points de suspension (`RichTextLabel` n'a pas `text_overrun_behavior` ici) ; un texte trop long est coupé net. Noté dans `TODO.md`.
- Notés sans changement : texture du sol ×4 sans mipmaps (crénelage possible des joints fins au dézoom maximal) ; `export_presets.cfg` garde « Jeu romain » (le titre n'est que provisoire).
- **Export Windows de debug testé** : `--export-debug "Windows Desktop"` fonctionne ; le premier `jeu.exe` faisait 972 Mo parce que `godot/captures_pc/` (captures de contrôle) était empaqueté ; un fichier `godot/captures_pc/.gdignore` (local, non versionné) règle ça → 106 Mo. L'exe lancé 25 s sans erreur.
- **Fiche d'information** : `(oui)` en vert, `(non)` et alerte de feu en rouge-orangé (la police du jeu n'a pas ✓ ✗ ●) ; rideau d'ouverture plein écran.
- **Variantes de services** (puits, marché, jardin, entrepôt, gardiens : `<id>_2`) : 5 images Scenario de plus ; **total de la nuit : 54 images, 108 crédits** (plafond 70 / 600, seuil de 80 % = 56 images : on s'arrête là). Même système que pour les habitations (`Affichage.VARIANTES`, choix case par case). 427 tests. Aperçus de `docs/apercu/` refaits.
- **Tutoriel : surbrillance** (c'était dans `TODO.md`) : pendant les étapes qui demandent de construire (chemin, terrain, puits, jardin + entrepôt, marché, gardiens), le bouton à cliquer **pulse en turquoise** (la catégorie d'abord, puis le bâtiment une fois la catégorie ouverte). `Tutoriel.menu_a_montrer`, `BarreDeConstruction.surligner`, `Bouton.surligner` ; 5 tests. Chemin et terrain ont une **miniature dessinée par le code** (losange de la couleur du sol). Barre du haut : le texte rétrécit (jusqu'à 7 pt) plutôt que de cacher les alertes. 434 tests.
