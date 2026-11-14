# 14 — Résultats de l'étape 0 : valider la direction

Réalisée le 13 novembre 2026. **Rien n'a été modifié dans le jeu** (ni scènes, ni scripts, ni règles, ni `REGLES.md`,
`THEME_MORTS.md`, `ROADMAP.md`, `STYLE.md`). Aucun commit, aucun push. Tout est dans `experimentation_visuelle/`.
Je m'arrête ici : **la porte G0 attend ta décision**, je ne lance pas l'étape 1.

## 0. État de la porte G0 après la mission corrective (mise à jour)

Seuils fixés **avant** les mesures finales : C3 recouvrement des silhouettes rendues à l'échelle du jeu ≤ 0,60 ; C4 écart de luminosité grise ≥ 10 sur 255 entre deux états voisins. Détail et preuves : **§10**.

| Critère | Avant | **Maintenant** | Statut |
|---|---|---|---|
| **C1 Ambiance** (vue moyenne) | Tenu, « très sombre » à 34 % | Luminosité 57, très sombres **41 %**, très clairs 1 %, pierre beige 0 % | **Validé** |
| **C2 Test des 5 secondes** | Non fait | Protocole, page de test et dépouillement prêts ; **aucun participant testé** | **Non validé** (en attente de toi) |
| **C3 Silhouettes** | Non tenu (0,71 rendu, 0,83 forme seule) | **Mis à jour (§11)** : configuration **Ax** retenue par décision de direction ; seuils actés ≤ 0,70 (voisins) et ≤ 0,60 (non voisins), tenus : max 0,69 voisins, 0,60 non voisins | **Validé comme décision de direction artistique** ; intégration technique dans le jeu à faire plus tard (les valeurs « avant » sont historiques) |
| **C4 États en niveaux de gris** | 7,8 / 8,2 / 5,3 | **10,8 / 10,7 / 16,4** (total éteinte → allumée : 21 → 38) | **Validé** (de justesse pour 2 écarts) |
| **C5 Performance** | Tenu | 1,3 ms (vue large), 1,1 ms (moyenne), 1 237 nœuds | **Validé sur ce PC** ; PC modeste non mesuré |

**Il reste donc : C2 (toi), et un coup d'œil sur C3.** Les mipmaps du vrai atlas du jeu **ne sont pas validées** (le prototype utilise ses propres textures).

## 1. En bref (version initiale de l'étape 0)

| Critère de la porte G0 (`13` §4.3) | Résultat | Verdict |
|---|---|---|
| **C1 Ambiance** (vue moyenne, `02_vue_moyenne.png`) | Luminosité **58** (cible 55-70) ; pixels très sombres **34 %** (cible 38-50 %, **4 points sous la borne**) ; pierre beige 0 % (cible ≤ 8 %) ; très clairs 0 % (cible ≤ 8 %) | **Tenu**, sauf le « très sombre » juste en dessous : la brume a été éclaircie pour que les hachures ne forment plus un grillage |
| **C2 Test des 5 secondes** | Image prête, **non faite** : il faut trois personnes qui n'ont pas vu le jeu | **En attente de toi** (protocole en §7) |
| **C3 Silhouettes** | Les 5 rangs ne sont pas tous distincts : tombe-maison, caveau et mausolée se recouvrent à 74-83 % | **Non tenu** |
| **C4 Lisibilité des états** | Les 4 états se distinguent **en couleur** ; **en niveaux de gris** les écarts entre états voisins sont de 3 à 8 sur 255 | **Tenu à moitié** |
| **C5 Performance** | 1,2 ms par image en vue large, 0,9 ms en vue moyenne, carte pleine (RX 7800 XT) ; aucune mesure sur PC modeste | **Tenu** sur ton PC |

**Mon avis** : la direction tient. L'image la plus forte du projet est maintenant `captures/TEST_5_SECONDES.png`. Mais G0 n'est
**pas entièrement validée** : C3 échoue, C2 manque, C4 est faible. Les deux échecs se corrigent (voir §8), l'un d'eux demande des images neuves.

### Budget Scenario : 9 crédits sur 9 autorisés

| Image | Réglage | Coût | Job | Résultat |
|---|---|---|---|---|
| Abri de brume (rang 1) | Flare, 1024², transparent, moyenne | 3 | `job_UUAY6PAn6vFbMXmj1bB3FqVg` | Gardée |
| Sanctuaire 2 × 2 | Flare, 1536 × 1024, transparent, moyenne | 3 | `job_iTQkmow6gX2BnY3wysLxQwvS` | Gardée (une croix, voir §6) |
| Grand sanctuaire 3 × 3 | idem | 3 | `job_3dL44a89z7ZBBfULiwQUHZez` | Gardée (une croix) |
| **Total** | | **9** | | **Aucune reprise, aucun crédit hors budget** |

Compteur de consommation Scenario relevé avant ma première demande : **502** ; après : **511** (+ 9, vérifié sur le connecteur).
Le document `04` notait 474 : les 28 crédits d'écart ont été consommés **entre-temps, pas par cette session**.
Prompts : le bloc de style de la nuit, avec la pierre « gris-vert froid, pas de beige », 1 à 3 fenêtres allumées pour l'abri et 4 à 8 pour les
grands, aucune ombre au sol (règles de `13` §5). Images : `scenario/etape0/` (téléchargées par `godot/outils/telecharger_scenario.py`).

## 2. Ce qui a été construit

Un projet Godot séparé, **`prototype_v2/`**, avec un seul script (`essais.gd`) : la ville d'essai de 36 × 36 cases (1 296 cases, environ 800
habitations, 17 services dont des 2 × 2 et 3 × 3, le Colosse sur une place), la brume, les lumières, le tri d'affichage local, et sept essais.
Aucune règle ni simulation : tout est écrit à la main. Les 61 Mo viennent surtout des captures et des images copiées.

```bash
cd experimentation_visuelle/prototype_v2
/c/Godot/Godot_v4.7.1-stable_win64_console.exe --path . --resolution 1920x1080 -- --essai ville --sortie captures
```
Essais : `planche` (E1), `ville` (E2 + 5 secondes), `etats` (E2), `silhouettes` (E3), `ordre` (E4), `colosse` (E5), `reduction` (E6), `interface` (E7).
Sans argument, la ville s'ouvre : molette = zoom, clic droit = déplacer, B = brume, L = lumières. Outils de mesure : `outils/mesurer_ambiance.py`, `outils/mesurer_pierre.py`.

## 3. Résultats essai par essai

### E1 — L'étalonnage froid : il doit être plus fort (`captures/E1_etalonnage_froid.png`)

Valeur moyenne de la pierre (HSV, hors contours, fenêtres et flammes). Cible de `10` §2 : 0,30 à 0,46 pour une habitation.

| Image | Brute | Réglage prévu (0,80 ; 0,90 ; 0,92) | **Réglage fort** (0,62 ; 0,76 ; 0,78, désat. 28 %, clarté 0,88) |
|---|---|---|---|
| Tombe-maison | 0,55 | 0,49 | **0,38** |
| Caveau | 0,62 | 0,54 | **0,43** |
| Mausolée | 0,52 | 0,46 | **0,37** |
| Palais (4 images) | 0,50 à 0,60 | 0,45 à 0,50 | **0,37 à 0,40** |
| Sprites actuels du jeu (`jeu_*`) | 0,49 à 0,62 | 0,44 à 0,54 | 0,38 à 0,44 |
| **Abri, sanctuaire 2 × 2, grand sanctuaire (nouveaux)** | **0,43 / 0,35 / 0,40** | n/a | n/a : **déjà dans la cible, sans étalonnage** |

**Verdict** : l'étalonnage prévu ne suffisait pas (il laissait la pierre crème). Le réglage fort la ramène à `#4d5d57` -`#5b6d6a`, sans perdre
les fenêtres ambre ni les toits vert-de-gris. **Et la règle de génération « pierre gris-vert froid » marche** : les trois images neuves sont dans la
cible telles quelles (leur appliquer l'étalonnage les rendrait trop sombres). Corrigé dans `10` §2.

### E2 — Quatre états de lumière et brume (`captures/E2_quatre_etats.png`, `04_quartier_froid.png`, `05_quartier_servi.png`)

| État | Luminosité mesurée du bâtiment (sur 255) |
|---|---|
| Éteinte | 49 |
| Froide | 55 |
| Tiède | 63 |
| Allumée | 66 |

En couleur, on lit la progression (bleu sombre, gris-bleu, gris clair, crème avec halo ambre). En niveaux de gris, l'écart entre états voisins est de 3 à 8 :
**la lumière par zone ne se lit pas sans la couleur**. Ce qui marche : la différence **quartier chaud / quartier froid** (écart de luminosité d'environ 12 entre
`04_quartier_froid` et `05_quartier_servi`), et la brume qui avance sur le quartier mal desservi. Ce qui ne marche pas encore :
- **Les halos ambre pèsent peu** : la luminosité moyenne de la ville est la même avec et sans halos (65 contre 64, captures 06 et 07, brume enlevée dans les deux). C'est la **teinte des bâtiments** qui porte la lumière, pas les flaques.
- **Les fenêtres ambre sont dessinées dans les images** : un bâtiment « froid » garde ses fenêtres allumées, en plus pâles.
- **Le premier modèle d'états était faux** : un abri, qui n'exige aucun service, aurait toujours été « allumé ». Corrigé : on compte les six services (froide 0-1, tiède 2-3, allumée 4 et plus), `10` §4.
- **Les hachures de la brume** : trois essais. Croisées : un grillage. Ondulées : de l'eau (le défaut déjà vu en v1). Droites, parallèles à un axe de la grille et coupées par le bruit : elles ressemblent enfin à une gravure. À affiner (épaisseur, irrégularité), c'est un chantier de l'étape 2, pas un blocage.

### E3 — Les silhouettes (`captures/E3_silhouettes_x1.png`, `E3_silhouettes_220px.png`)

| Rang | Hauteur / largeur mesurée | |
|---|---|---|
| Abri (neuf) | 0,69 | Bas, large : **se lit tout de suite** |
| Tombe-maison | 1,17 | |
| Caveau | 1,28 | |
| Mausolée | 1,55 | |
| Palais | 1,41 à 2,49 | Les deux **tours** (colombarium, flèches) à 2,5 : **se lisent tout de suite** |

Recouvrement des silhouettes à même largeur (0 = tout différent, 1 = identiques) : abri/palais-tour **0,23**, abri/mausolée 0,41, mais
**tombe/caveau 0,83, caveau/mausolée 0,74, tombe/mausolée 0,79**. Les rangs 2, 3 et 4 sont trop proches : ils se distinguent par le détail, pas par la forme.
Pour les services, les cinq silhouettes (marché, bains, sanctuaire 2 × 2, poste des gardiens, grand sanctuaire) sont toutes différentes à 220 px.
**Remède** (déjà noté dans `09`) : caveau plus bas et plus long, mausolée beaucoup plus haut. Cela demande de **nouveaux dessins** : c'est la seule chose de cette étape qui exigerait des crédits supplémentaires.

### E4 — Le tri d'affichage (`captures/E4_tri_par_diagonale.png`, `E4_tri_local.png`)

- Sur 8 objets dont un 2 × 2 et un 3 × 3 : 21 paires ont un ordre imposé ; le tri **par diagonale** (celui du jeu) en range **2 à l'envers**, le **tri local en range 0**.
- Les deux images sont **identiques au pixel près** : dans ce test, les deux sprites mal rangés ne se recouvrent pas. Le défaut est réel mais **discret**.
- **Correction de mon analyse** : le cas que j'avais donné (un 2 × 2 et une maison en (2,−1)) était faux, les deux sont côte à côte. **Un 2 × 2 est sûr** avec le tri actuel ; **les 3 × 3 et les rectangles ne le sont pas**. Corrigé dans `09` et `12`.
- Le tri local fonctionne sur la ville d'essai (environ 800 objets). Son temps n'a **pas été chronométré séparément** : il ne tourne que quand la ville change.

### E5 — Le Colosse révélé par étages (`captures/E5_colosse_six_etats.png`, `E5_colosse_etage_2_gros_plan.png`)

**Ça marche.** Une seule statue (`colosse_6.png`), découpée du bas vers le haut (coupes à 480, 420, 345, 275, 232 puis 150 pixels), plus un échafaudage
dessiné par le code (six poteaux, anneaux de bois, croix), en deux calques (derrière et devant la statue). L'échelle est **identique** à chaque étage :
le défaut de la nuit (échelles inégales entre étapes) disparaît. Mesure : **4,1 largeurs de case de haut, 1,4 fois la largeur du socle** (et non
« 5 cases » comme je l'avais écrit). Les limites : le **bord de découpe est une ligne droite** (l'échafaudage le masque en partie, un bord de blocs reste à dessiner), les étages 1 et 2 montrent de
la robe qui flotte sans corps, et le halo or est trop discret à l'étage 4.

### E6 — La réduction à vue large (`captures/E6_reduction_vue_large.png`)

Erreur moyenne (0 à 255) entre l'image affichée et la réduction idéale (Lanczos), le sanctuaire 3 × 3 à 117 px de large (une case ≈ 39 px sur 1080 p) :

| Méthode | 3 × 3 à 117 px | 2 × 2 à 78 px |
|---|---|---|
| **A. Atlas actuel du jeu (sans mipmaps)** | 20,7 | 22,3 |
| B. Avec mipmaps | 14,0 | 17,4 |
| C. Copie lointaine pré-réduite (¼) | **12,9** | **16,2** |

À l'œil, **A montre des points blancs sur tous les contours** (scintillement des traits noirs quand on bouge) ; B et C sont propres.
Comme l'atlas du jeu est créé sans mipmaps, **le jeu actuel a déjà ce défaut en vue large**, avec ses images de 256 px ; il s'aggrave avec de grandes images.
Remède : **copies lointaines** (C), qui règlent aussi la hauteur d'atlas (`12` §5). Caveat : mesuré sur des textures isolées ; dans un atlas, les mipmaps peuvent baver d'une image sur l'autre.

### E7 — L'interface (`captures/E7_A_papier_de_nuit.png`, `E7_B_panneaux_clairs.png`, `E7_C_lettre_du_roi_sur_papier_de_nuit.png`)

| Version | Luminosité moyenne de l'écran | Pixels très clairs | Pierre/beige |
|---|---|---|---|
| **A. Papier de nuit** (barre, fiche, décret, construction) | 54 | 0 % | 0 % |
| **B. Panneaux clairs** (comme le concept de Scenario) | 91 | **24 %** | **25 %** |

**Confirmé** : des panneaux clairs font sauter le budget d'ambiance (le quart de l'écran devient clair) et noient la hiérarchie : le médaillon du Colosse
et l'or du décret disparaissent. Le **papier de nuit** garde l'écran sombre, et l'or reste réservé au Roi. **La lettre sur papier clair (C) est l'objet le plus clair de l'écran**,
ce qui la met en valeur, comme prévu. Contrastes : texte sur papier de nuit 11,6 : 1 ; encre sur parchemin 11,3 : 1. Les pictogrammes d'empreinte (2 × 2, 3 × 3, 2 × 3) sur la barre de construction se lisent.
**Non testé** : les polices (Georgia a servi de remplaçante ; aucune police n'a été téléchargée, D8 n'étant pas validée), et la fiche réelle. Défaut du mock : la vignette de la fiche déborde sur la première ligne.

### Le test des 5 secondes, préparé (`captures/TEST_5_SECONDES.png`)

Vue large sans interface : le Colosse doré se lit en premier, la ville servie est le noyau lumineux, le quartier mal desservi se perd dans la brume à gauche.
**Une découverte** : dans ma première version, le Colosse était **invisible** (caché derrière des tours de 1,35 fois la hauteur courante) ; il a fallu lui ménager une **place** (rien à moins de 2 cases)
et plafonner le rang des habitations autour. C'est une règle d'urbanisme à retenir : **le Colosse n'est le roi de la ville que s'il a de la place** (site réservé, ou règle d'affichage).

## 4. Problèmes rencontrés

| # | Problème | Traitement |
|---|---|---|
| P1 | Premier modèle d'états de lumière faux (l'abri toujours allumé) | Corrigé, `10` §4 |
| P2 | Mon exemple de tri d'affichage (2 × 2) était faux | Corrigé, `09` §6 et `12` §4 |
| P3 | Rapports hauteur/largeur de `09` estimés à l'œil, écarts de 0,3 | Remplacés par les valeurs mesurées, `09` §3 |
| P4 | Colosse invisible au milieu des tours | Place dégagée + plafond de rang ; à décider en règle d'urbanisme |
| P5 | Hachures de brume : grillage puis vagues | Hachures droites coupées par le bruit ; à affiner |
| P6 | Mesure de 30 ms par image au premier essai | C'était la synchronisation verticale, pas la charge : 1,2 ms sans elle |
| P7 | Plusieurs erreurs de script (tableau typé, caméra) | Corrigées, tous les essais tournent sans erreur |
| P8 | (inchangé) La luminosité moyenne en **vue large** est de 47-48 (la cible de 55-70 vaut pour la vue moyenne) | À surveiller : la brume assombrit beaucoup quand on dézoome |
| P9 | (traité en §10.6) Le grand sanctuaire a **une croix latine**, le sanctuaire 2 × 2 aussi, plus un clocher : ils se lisent « église » | Interdit désormais dans `08` §6 ; à retirer par retouche ou nouvelle génération |
| P10 | La métrique « pierre beige » de `mesurer_ambiance.py` vaut 0 % partout, même avant étalonnage : elle est trop étroite | À élargir avant la porte G1 ; les mesures de pierre fiables sont celles de `mesurer_pierre.py` |

## 5. Ce que je n'ai pas fait

- **C2** : je n'ai montré le jeu à personne. Les trois personnes, c'est toi.
- Aucune mesure sur un **PC modeste**, aucune mesure dans le vrai jeu (l'atlas, les nœuds par bâtiment : le prototype en utilise 976, le jeu bat par lots).
- Aucune **police** essayée (D8 non validée, rien téléchargé).
- Les **lettres du Roi** n'ont qu'une maquette ; l'**étage payé d'avance** du Colosse n'est pas dessiné ; la **cérémonie d'étage** non plus.
- Les ruines et les cyprès sont posés, mais aucune **âme** n'a été animée.
- Aucune retouche des images (croix, rangs 2-4) : cela aurait dépassé les 9 crédits.

## 6. Corrections apportées aux documents 08 à 13

| Document | Correction |
|---|---|
| `08` | Hauteur du Colosse (4 largeurs de case) ; étalonnage plus fort ; **croix latine interdite** |
| `09` | Rapports hauteur/largeur mesurés ; cibles pour mieux séparer les rangs 2 à 4 ; cas de tri corrigé ; fenêtres : 1 à 3 allumées |
| `10` | Réglage d'étalonnage mesuré ; états de lumière sur six services |
| `12` | Cas de tri corrigé (3 × 3 et rectangles, pas 2 × 2) avec mesure |
| `13` | Mention de l'état de l'étape 0 |

## 7. Le test des 5 secondes (C2) : à toi de le faire

Montre `captures/TEST_5_SECONDES.png` pendant 5 secondes à **trois personnes qui ne connaissent pas le jeu**, puis cache-la et pose ces trois questions :
1. « Où est le roi (ou le personnage le plus important) ? »
2. « Où vivent des gens, où est-ce que ça marche bien ? »
3. « Où est-ce que ça va mal ? »

**Réussi** si au moins 2 personnes sur 3 répondent juste aux trois (Colosse ; noyau lumineux à droite et au centre ; zone sombre et brumeuse à gauche).
Note aussi ce qu'elles disent spontanément (« une église ? », « un jeu de zombies ? ») : c'est de l'information sur la direction.

## 8. Mes recommandations

**Je propose de considérer G0 comme « validée sous conditions »** (ce n'est pas mon choix, c'est le tien) :

| Condition | Coût |
|---|---|
| Faire C2 (5 minutes avec trois personnes) | 0 |
| Retirer les croix des deux sanctuaires et séparer les rangs 2-4 par la forme : **3 à 4 images** (retouche ou génération) | **9 à 12 crédits, à ton autorisation explicite** : je n'y ai pas touché |
| Décider le principe d'une **place du Colosse** (site réservé ou règle d'affichage) | 0 |
| Acter l'étalonnage fort et les copies lointaines (images pré-réduites) comme standard | 0 |

Si tu acceptes ces conditions, l'étape 1 (`13` §3) peut commencer sur ces bases. Sinon : dis-moi quel critère te gêne et je corrige **cet essai seulement**.

## 9. Fichiers créés

| Dossier | Contenu |
|---|---|
| `prototype_v2/` | Projet Godot isolé : `essais.gd`, `principal.tscn`, `project.godot`, `images/` (copies), `captures/` (22 captures) |
| `scenario/etape0/` | Les 3 images neuves (`bat_abri_de_brume`, `bat_sanctuaire_2x2`, `bat_grand_sanctuaire_3x3`) et `_adresses.txt` (liens qui expirent) |
| `outils/` | `mesurer_ambiance.py`, `mesurer_pierre.py` |
| `14_RESULTATS_ETAPE_0.md` | Ce document |

---

# 10. Mission corrective (13 novembre 2026, suite)

Même périmètre : prototype v2 seul, aucun changement dans le jeu ni dans les règles, aucun commit, **aucun crédit dépensé** (compteur inchangé à 511).
Outils ajoutés : `outils/analyser_silhouettes.py`, `outils/depouiller_test5s.py`. Options du prototype : `--ancien` (reprend l'étape 0), `--plaza`, `--cap`, `--colosse X,Y`, `--sans-loin`.

## 10.1 Silhouettes des rangs 2 à 4 (`prototype_v2/captures/R_rangs_avant_apres.png`)

**Méthode** : j'ai cherché, dans les images existantes, la combinaison de forme, de hauteur et d'échelle qui sépare le mieux les silhouettes (tombe-maison, caveau, mausolée, plus l'abri et la tour de palais), sans toucher aux couleurs.
Les substitutions d'images (autres images de la nuit, sprites du jeu) avec étirement ≤ 15 % plafonnaient à 0,67 en forme seule. Ce qui marche, **c'est l'échelle par rang et l'étirement vertical** :

| Rang | Avant (étape 0) | **Après** | Ce qui change |
|---|---|---|---|
| Tombe-maison | échelle 0,72, h/l 1,17 | **échelle 0,66, étirée à 85 % : h/l 0,99** | Plus petite et trapue : un cube à pignon |
| Caveau | échelle 0,84, h/l 1,28 | inchangé | Le long toit voûté, plus large que la tombe |
| Mausolée | échelle 0,95, h/l 1,55 | **échelle 1,0, étiré à 130 % : h/l 2,02** | Gradins hauts et obélisque : une tour étagée |
| Abri, palais-tour | | inchangés | |

Les éléments distinctifs déjà présents (pignon d'ardoise, voûte de cuivre avec os de faîte, gradins et obélisque, tour à niches) sont **gardés** : c'est la proportion qui change. L'étirement ne touche que des constantes d'affichage (`ECHELLE_DU_DESSIN` côté jeu) et les images, pas les règles.

Recouvrement des silhouettes (0 = tout différent, 1 = identiques), mesuré sur les silhouettes **réellement rendues** (`R_rangs_silhouettes.png`) :

| Paire | Avant | **Après** |
|---|---|---|
| tombe / caveau | 0,61 | **0,41** |
| tombe / mausolée | 0,53 | **0,23** |
| caveau / mausolée | 0,71 | **0,52** |
| mausolée / palais-tour | 0,68 | 0,58 |
| **Maximum des 10 paires** | **0,71** | **0,58** |
| Moyenne des 10 paires | 0,42 | 0,35 |

En forme seule (même largeur, comme à l'étape 0) : tombe/caveau 0,83 → **0,67**, caveau/mausolée 0,74 → 0,64, tombe/mausolée 0,79 → 0,46.
**Lecture honnête** : à l'échelle du jeu les cinq rangs se séparent (seuil 0,60 tenu), mais **la tombe et le caveau restent de même famille de forme** (0,67) ; ils se lisent par la taille et le toit (pignon contre voûte). Un étirement de 130 % déforme un peu le trait gravé (traits verticaux plus épais) : visible de près sur le mausolée.

**Images qui nécessiteraient réellement une nouvelle génération** (aucune n'est obligatoire pour atteindre le seuil) :
1. **Mausolée haut dessiné pour de vrai** (h/l ≈ 2) : supprime l'étirement de 130 %.
2. **Tombe-maison à profil distinct** (pignon plus aigu, ou toit en pyramide) : ferait tomber tombe/caveau de 0,67 vers 0,5 (estimation, non mesurée).
→ 2 images, 6 crédits, **non lancées, en attente de ton autorisation** (§10.7).

## 10.2 États de lumière en niveaux de gris (`E2_quatre_etats.png`, `E2_quatre_etats_ancien.png`)

**Ce qui a changé** (affichage seulement, aucune couleur « fluo ») : chaque état règle **la clarté de la pierre ET la lumière des fenêtres ambre** (le shader repère les pixels ambre et les éteint ou les renforce). Les fenêtres allumées sont des points lumineux : c'est ce qui se lit sans la couleur. Une lampe de fer s'ajoute près des habitations allumées, un halo ambre très faible aux tièdes.

| État | Clarté | Fenêtres | Luminosité grise (bâtiment + sol) | Points clairs |
|---|---|---|---|---|
| Éteinte | 0,34 | éteintes | 36,7 | 0 % |
| Froide | 0,64 | 25 % | 47,5 | 0 % |
| Tiède | 0,92 | 80 % | 58,1 | 5,6 % |
| Allumée | 1,22 | 140 % (ambre renforcé, saturation inchangée) | 74,5 | 12,6 % |

| Mesure (sur 255) | Avant | **Après** |
|---|---|---|
| Écarts entre états voisins, bâtiment + sol | 7,8 / 8,2 / 5,3 | **10,8 / 10,7 / 16,4** |
| Total éteinte → allumée, bâtiment + sol | 21,4 | **37,8** |
| Écarts, bâtiment seul (sans sol ni halos) | 15,9 / 24,4 / 7,0 | **25,0 / 30,3 / 35,2** |
| Total, bâtiment seul | 47,3 | **90,6** |

**Ambiance** : l'état « allumée » plafonne à 74,5 sur 255 : le bâtiment reste sombre. La ville d'essai complète reste dans le budget (§10.5). **Réserve** : l'état « éteinte » est presque noir ; sur une ville réelle ce sont des parcelles nues, mais si des habitations gardent cet aspect, elles ressembleront à des trous. À juger sur `E2_quatre_etats.png`.

## 10.3 Test des 5 secondes (dossier `test_5_secondes/`)

Prêt, **rien n'est testé**. Contenu : `PROTOCOLE.md`, `lancer_le_test.html` (affiche l'image 5 s, enregistre la durée réelle, pose les questions, exporte en JSON), `FEUILLE_DE_REPONSES.md` (papier), `cle_de_correction.json` (à ne pas ouvrir avant la fin), `image_du_test.png`, et `outils/depouiller_test5s.py`.

Choix pour que le bilan soit objectif :
- **Aucune explication préalable**, texte d'introduction imposé, examinateur muet, passages individuels, réponses libres recopiées mot pour mot.
- **Questions neutres** : « le plus important », « le plus vivant, le plus animé », « le plus abandonné ou le plus menacé ». Je n'y mets ni « ville », ni « roi », ni « jeu », qui souffleraient la réponse.
- **Pointage sur une grille 8 × 4 posée sur l'image floutée** : on désigne un lieu sans relire les détails.
- **Clé calculée, pas choisie à l'œil** : Colosse = cases D2 et E2 ; « vie » = E3, F2, F3 (au moins 60 % des habitations tièdes ou allumées) ; « mal » = B2, B3, C2, C3, D1, D3, D4, E1, E4, G2, G3 (au moins 60 % froides ou éteintes).
- **Verdict** : réussi si au moins 2 participants sur 3 ont 3/3 ; moins de 3 participants = incomplet. Le script a été essayé sur **une réponse fictive** (jamais enregistrée comme résultat).
- **Non vérifié** : je n'ai pas ouvert la page dans un navigateur (syntaxe JavaScript contrôlée seulement) ; fais un essai à vide avant le premier participant.

## 10.4 Le Colosse : un emplacement réservé (`captures/visibilite_colosse/`)

**Mesuré** (Colosse peint en magenta, même vue, comparé au Colosse seul ; part de ses pixels visibles) :

| Dégagement autour du socle 3 × 3 | Colosse visible (large / moyenne / proche) |
|---|---|
| Aucun, ou 0 case | 62 % / 60 % / 57 % |
| **1 case** (5 × 5 en tout) | **99 % / 100 % / 99 %** |
| **2 cases** (7 × 7, ce que j'avais retenu) | 99 % / 100 % / 99 % |
| 2 cases + plafond de rang à 5 cases | 99 % / 99 % / 99 % (le plafond n'apporte rien) |

→ **Une case de dégagement suffit pour la visibilité** ; deux donnent un parvis (halo, socle, de l'air). Le plafond de rang n'est pas nécessaire.

**Ce que le Colosse cache** (habitations dessinées avant lui, recouvertes à 30 % ou plus, sur environ 800) : au centre **14** (21 touchées), au sud ou à l'est 13, **au nord 2, à l'ouest 1**. Il cache peu (1,7 % de la ville), presque rien s'il est vers le fond de la carte.

**Proposition sur la carte réelle de 48 × 48** (lue dans `DESSIN_CARTE_DE_DEPART`, sans la modifier) : **socle en (20,18)-(22,20)**, le 3 × 3 le plus proche du centre (5 cases), avec 5 cases libres de tout fleuve ou rocher autour. Il est un peu au nord-ouest du centre (24,24) donc cache peu, et il est au cœur de la terre ferme entre les deux fleuves. Réserver **7 × 7 = 49 cases** (2,6 % des 1 912 cases de terre) ; 25 suffisent pour la seule visibilité.

**Conséquences techniques** (rien n'est fait) :
- **Règles** : la réservation **doit** être une règle (cases non constructibles autour du socle), sinon un joueur construit devant le roi. Option minimale côté données : un 4ᵉ terrain « site du Roi », non constructible comme le rocher, dessiné en parvis par le jeu. Cela touche `data/` et la simulation (terrains) : **à ouvrir en session d'ajustement ou d'emprise, avec ton accord**.
- **Image** : le parvis se dessine dans le sol cuit (un losange de pavés clairs) ; le Colosse devient un bâtiment 3 × 3 de l'atlas, trié avec ses voisins (tri local, `12` §4).
- **Autres** : le chemin d'ombre doit contourner le site ; la mini-carte y met son point d'or ; les cases réservées ne reçoivent ni décor ni habitation ; le joueur automatique ne doit pas y bâtir.

## 10.5 Standards visuels conservés dans le prototype

| Standard | Statut dans le prototype |
|---|---|
| **Étalonnage froid renforcé** (teinte 0,62 / 0,76 / 0,78, désat. 28 %, clarté 0,88 pour les anciennes images) | Appliqué à toute la ville |
| **Copies pré-réduites pour les vues lointaines** (texture au quart, échelle ×4 sous un zoom de 0,55) | Appliquées dans la ville d'essai (`LOD_vue_large_comparaison.png`). Dans la ville, la différence avec de simples mipmaps est faible (énergie de détail 38,1 contre 39,1) : l'essai chiffré qui compte est **E6** (atlas actuel 20,7 d'erreur, copie lointaine 12,9) |
| **Papier de nuit** | Appliqué à l'interface d'essai (`E7_A…`, luminosité 53, très sombres 52 %) |
| **Mipmaps du vrai atlas** | **Non validées**, non testées : le prototype n'utilise pas l'atlas du jeu |

Ambiance de la ville d'essai après ces changements : vue moyenne **57** de luminosité, **41 %** très sombre, 1 % très clair, 0 % beige ; vue large 48 / 48 % ; quartier froid 50 / 50 %, quartier servi 63 / 33 %.

## 10.6 Les croix des sanctuaires : retouche de secours

Pour ne pas dépenser de crédits, j'ai **effacé la croix latine** des deux sanctuaires et posé un **os de faîte** dessiné à la main (`prototype_v2/images/` ; originaux intacts dans `scenario/etape0/`). C'est provisoire : l'os est plus lisse que le reste de la gravure. Une regénération propre n'est pas nécessaire pour valider.

## 10.7 Budget Scenario : ce qu'il faudrait, rien n'est dépensé

| Image | Nécessaire ? | Justification | Coût |
|---|---|---|---|
| Mausolée haut (h/l ≈ 2) | **Recommandée** | Remplace l'étirement de 130 % qui déforme le trait ; rend le rang 4 propre | 3 |
| Tombe-maison à profil distinct | **Recommandée** | Tombe/caveau restent à 0,67 en forme seule | 3 |
| Sanctuaires sans croix (2) | Optionnelle | La retouche à la main suffit au prototype ; à regénérer seulement si la gravure te gêne | 6 |
| **Total recommandé** | **2 images** | | **6 crédits** |

**Aucune image n'est obligatoire pour valider G0.** Compteur Scenario : 511, inchangé. Aucune génération sans ton autorisation explicite.

## 10.8 Ce qui reste non vérifié ou fragile

- C2 : aucun participant ; la page de test n'a pas été essayée dans un navigateur. **Mis à jour le 14 novembre 2026 :** la page (version 3) a été essayée dans un vrai navigateur, passages complets en mode accompagné et en mode testeur seul, à plusieurs tailles de fenêtre ; le dépouillement est répété sur de faux passages et sur 150 fichiers abîmés (`outils/repetition_test5s.py`, `outils/fuzz_test5s.py`). **Toujours aucun participant humain.**
- C3 : validé par la mesure, pas par ton œil ; l'étirement est un expédient.
- Mipmaps de l'atlas réel, PC modeste : non mesurés.
- La visibilité du Colosse dépend de la vue et de la ville d'essai (36 × 36, 800 habitations) ; la carte réelle fait 48 × 48.
- Les hachures de la brume restent à affiner.

## 10.9 Fichiers ajoutés ou modifiés dans cette mission

`prototype_v2/essais.gd` (états, rangs, copies lointaines, visibilité), `prototype_v2/captures/` (R_rangs_*, E2_*, LOD_*, `visibilite_colosse/`), `prototype_v2/images/` (2 sanctuaires retouchés), `test_5_secondes/` (5 fichiers), `outils/analyser_silhouettes.py`, `outils/depouiller_test5s.py`. Rien hors de `experimentation_visuelle/`.

---

# 11. Décision C3 : la configuration Ax est la direction de référence (13 novembre 2026)

**Statut : décision de direction artistique acquise. Intégration technique dans le jeu : non faite, à réaliser plus tard. Aucun fichier du jeu, aucun asset définitif, aucune règle n'a été modifié ; aucun crédit Scenario dépensé pour cette décision.**

## 11.1 La configuration Ax (enregistrée)

| Rang | Image(s) | Échelle | Transformation |
|---|---|---|---|
| 1 | Abri de brume (`bat_abri_de_brume`, `jeu_tente`) | **0,60** | aucune |
| 2 | Tombe-maison (`bat_tombe_maison`, `jeu_maison`) | **0,66** | hauteur réduite à **85 %** |
| 3 | Caveau (`bat_caveau`), villa du jeu (`jeu_villa`) | **0,80** | aucune |
| 4 | Degrés, reliquaire, mausolée (`bat_palais_degres`, `bat_palais_reliquaire`, `bat_mausolee`) | **1,0** | aucune, **plus aucun étirement à 130 %** |
| 5 | Columbarium, flèches, palais du jeu (`bat_palais_columbarium`, `bat_palais_fleches`, `jeu_palais`) | **1,0** | **aucun étage ajouté** |
| Réserve | Domus du jeu (`jeu_domus`) | | conservée, non utilisée |

Reproductibilité : `prototype_v2/essais_Ax.gd` et `principal_Ax.tscn` (le prototype d'origine, `essais.gd`, est intact). Commande depuis `prototype_v2/` :
`Godot --path . --resolution 1920x1080 res://principal_Ax.tscn -- --essai ville --sortie <dossier> --propA --sans-etages`.
Reproduction vérifiée : 0,000 % de pixels différents de l'image candidate.

## 11.2 Critères C3 actés

| Critère | Valeur retenue |
|---|---|
| Recouvrement maximal entre rangs **voisins** | **≤ 0,70** |
| Recouvrement maximal entre rangs **non voisins** | **≤ 0,60** |
| Progression entre rangs | **Ne nécessite pas** une hauteur ou une masse croissantes |
| Critères qualitatifs | Distinction architecturale et reconnaissance des silhouettes |

Le seuil unique « 0,60 partout » (§0, mission corrective) est **remplacé** par ces deux seuils. Ils ont été fixés par le propriétaire du projet avant cette dernière mesure de Ax.

## 11.3 Mesures de Ax (pire cas sur toutes les variantes utilisées, silhouettes rendues à l'échelle du jeu)

| Paire | Voisins ? | Recouvrement | Seuil | Verdict |
|---|---|---|---|---|
| Rang 2 / 3 | oui | 0,53 | 0,70 | tenu |
| Rang 3 / 4 | oui | **0,68** (villa / degrés) | 0,70 | **tenu** (marge 0,02) |
| Rang 4 / 5 | oui | **0,69** (mausolée / columbarium et flèches) | 0,70 | **tenu** (marge 0,01) |
| Rang 2 / 4 | non | 0,37 | 0,60 | tenu |
| Rang 2 / 5 | non | 0,42 | 0,60 | tenu |
| Rang 3 / 5 | non | **0,60** (villa / flèches) | 0,60 | **tenu exactement** (marge nulle) |

Hauteurs rendues (unités de jeu) : rang 2 : 71 ; rang 3 : 105 à 111 ; rang 4 : 153 à 158 ; rang 5 : 158. Masses : 3 500 ; 6 600 ; 9 750 à 9 820 ; 6 070 à 8 170.

Occlusion, ville d'essai (762 maisons des rangs 1 à 4, mêmes positions pour les deux états) :

| Mesure | Ville actuelle (mausolée à 130 %) | **Ax** |
|---|---|---|
| Visibilité moyenne des maisons | 70,1 % | **76,9 %** |
| Maisons visibles à moins de 50 % | 201 | **157** |
| Maisons visibles à moins de 20 % | 67 | **20** |
| Maisons perdant ≥ 60 % de leurs pixels à cause d'une tour | 10 | **6** |
| Visibilité moyenne des tours (rang 5) | 54 % | **76 %** |

## 11.4 Bénéfices démontrés par les mesures

1. Fin de l'étirement à 130 % : plus aucune déformation du trait gravé sur le rang 4.
2. Occlusion réduite sur tous les indicateurs (tableau ci-dessus), surtout parce que le mausolée étiré ne cache plus les caveaux et les tombes.
3. Les cinq rangs se lisent par leur silhouette (abri trapu, tombe à pignon, caveau voûté, volume étagé, tour) ; tous les seuils actés sont tenus.
4. Aucune image nouvelle, aucun étage copié, donc aucune répétition artificielle (défaut de la proposition A).

## 11.5 Défauts : bloquants et acceptés

**Défaut bloquant : aucun** au regard des critères actés. Le défaut signalé dans le rapport précédent (le rang 5 ne dépasse pas le rang 4 en hauteur ni en masse) est **requalifié par décision de direction en caractéristique acceptée**, puisque la progression ne repose pas sur la hauteur ou la masse.

**Imperfections acceptées**
- Marges très faibles : rang 3/5 à 0,60 exactement (marge nulle), rang 4/5 à 0,69 et rang 3/4 à 0,68.
- Le rang 5 est aussi haut (158) que le rang 4 et moins massif (6 070 à 8 170 contre environ 9 800) : la progression se lit par la forme (tour mince contre bloc étagé), pas par la taille.
- Le rang 4 contient les deux bâtiments les plus ornés (degrés, reliquaire) : la richesse ornementale ne croît pas avec le rang.
- Trois modèles seulement au rang 5 et trois au rang 4 (domus en réserve).
- Le palais du jeu a une définition plus faible (256 px d'origine).
- Les maisons situées juste derrière une tour restent exposées (visibilité moyenne 44 %).
- La mesure est faite en pixels, pas en reconnaissance par des joueurs.

## 11.6 Dépendances techniques (relevées dans le code, rien n'est modifié)

Aucune dépendance bloquante. Tout est de l'affichage (`game/`) : constantes `ECHELLE_DU_DESSIN` (villa 0,84 → 0,80, domus 0,95 → 1,0, tente 0,60) et `VARIANTES` de `game/affichage.gd` ; préparation des images au format du jeu (256 px) par `outils/preparer_sprites.py` ; adaptation des tests `test_echelle_des_sprites.gd` et `test_variantes.gd` ; une règle de session à définir pour toucher `game/`. Les règles et `sim/` ne sont pas concernés. **Non vérifié** : le rendu dans le vrai atlas du jeu (mipmaps, hauteur de page), à contrôler à l'intégration.

## 11.7 Image du test C2 avec Ax (candidate, protocole inchangé)

| | |
|---|---|
| Fichier candidat | `prototype_v2/captures/C2_image_candidate_Ax.png` (2,06 Mo) |
| Fichier du protocole | `test_5_secondes/image_du_test.png` : **inchangé** (ancienne configuration) |
| Conditions | Même ville, même graine, même cadrage (vue large 0,38 centrée sur la case 18,18), même brume, mêmes lumières, même taille : **1920 × 1061**, RGBA |
| Contrôle de reproductibilité | La ville d'essai **sans** Ax, recomposée aujourd'hui, est identique à l'image du protocole : 0,000 % de pixels différents (écart maximal 3 sur 765) |
| Ce qui change | Seulement les images et les échelles des rangs 1 à 5 : 19,6 % des pixels diffèrent |
| Luminosité | Moyenne 47,7 (inchangée) ; pixels très sombres 67,7 % → 67,4 % |
| Colosse | Statue identique (0,2 % de pixels différents) ; le socle diffère de 16,9 % car des voisins plus hauts ou plus bas le recouvrent différemment |
| États des habitations par case | Identiques (24 cases comparées) : la clé de correction **reste valable sans modification** (Colosse D2 E2 ; vie E3 F2 F3 ; mal B2 B3 C2 C3 D1 D3 D4 E1 E4 G2 G3) |
| Luminosité des cases de la clé | Moyenne « vie » 66,7 contre « mal » 47,3 (ancienne : 66,2 contre 47,2) ; les quatre cases les plus claires restent E3, E2, F2, F3 ; seule E2 baisse de 4,2 points (77,4 → 73,2) |
| Exploitabilité | Oui sur ces critères. **Non testé** : l'image n'a pas été montrée à des participants. |

**Décision restante** : remplacer ou non `test_5_secondes/image_du_test.png` par l'image Ax. Je n'y ai pas touché.
