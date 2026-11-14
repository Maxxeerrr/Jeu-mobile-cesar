# 09 — Architecture des bâtiments : familles, empreintes, silhouettes

Écrit le 13 novembre 2026. Rien n'est modifié dans le jeu. Les empreintes proposées sont des **pistes** :
tout ce qui touche à la taille d'un bâtiment est une décision de règles (voir `13`, décisions D1 à D3).

## 1. Le principe : la taille dit l'importance

Aujourd'hui tout fait 1 case (`data/donnees_batiments.gd`). Une ville pleine est donc un papier peint
(constat de l'audit). La proposition : **l'empreinte au sol et la hauteur d'un bâtiment suivent son
importance dans le jeu**, mesurée par ce que le jeu sait déjà (coût, rayon, nombre de travailleurs).

| Importance | Repère dans les données | Empreinte |
|---|---|---|
| Mobilier de service | rayon ≤ 3, ou poste des gardiens | 1 × 1 |
| Service courant | rayon 4 à 5, ou production (jardin, entrepôt) | 1 × 2 ou 2 × 2 |
| Grand service | rayon 6 à 7, coût 380 à 450 | 2 × 3 |
| Monument | rayon 8 à 10, coût 650 à 800 | 3 × 3 |
| Colosse | le but de la partie | 3 × 3 de socle, environ 4 largeurs de case de haut, site fixe |

Les habitations **restent 1 × 1** (raison au §3). Elles varient par la **hauteur et la forme**, pas par l'emprise.

## 2. Les sept familles

Légende du risque : 🟢 images seulement · 🟠 change la densité de la ville · 🔴 change l'équilibre ou demande de la simulation.

| Famille | Empreinte | Bâtiments (nom du jeu) | Statut proposé |
|---|---|---|---|
| **F0 Sol** | 1 × 1, à plat | Chemin d'ombre, Terrain | Inchangé 🟢 |
| **F1 Fond de ville** | 1 × 1 | Les 5 rangs d'habitation ; Puits d'oubli, Bassin d'oubli, Autel du souvenir, Salle des murmures, Poste des gardiens | Inchangé côté règles 🟢 |
| **F2 Longs** | 1 × 2 | Entrepôt d'offrandes, Marché des oboles, Salle des registres | Phase 2, **demande la rotation** 🟠 |
| **F3 Places** | 2 × 2 | Fontaine d'oubli, Bains de flamme froide, Sanctuaire, Jardin d'asphodèles | Première vague multi-cases 🟠/🔴 |
| **F4 Grands** | 2 × 3 | Théâtre d'ombres, Grands bains de brume | Phase 2, **demande la rotation** 🟠 |
| **F5 Monuments** | 3 × 3 | Grand sanctuaire, Fosse des spectres, Tribunal des âmes | Première vague 🟠 |
| **F6 Colosse** | 3 × 3 + très haut | Le Colosse du Roi | Site fixe ; dépend des décrets 🔴 |

Compte : 5 + 3 + 4 + 2 + 3 = 17 bâtiments non-sol, tous placés. Le **Jardin d'asphodèles** est la seule
affectation à risque d'équilibre (c'est la production de vivres) : en cas de doute, le garder 1 × 1 et
repousser (`13`, D2).

**Recommandation : n'activer d'abord que les carrés** (1 × 1, 2 × 2, 3 × 3). Un carré n'a qu'une orientation :
pas de rotation à coder, pas de bouton, pas d'état en plus dans la sauvegarde. Les rectangles (F2, F4)
viennent ensuite, avec la rotation.

## 3. Fiche par famille

### F1 — Fond de ville (1 × 1)

| Sujet | Proposition |
|---|---|
| Fonction visuelle | Le tissu de la ville. On le lit **en masse** : quartier, rang, lumière |
| Richesse | Faible à moyenne. Simple, répétable, mais jamais deux voisins identiques |
| Hauteur / silhouette | Voir le tableau des rangs ci-dessous : du bas (abri) au tour (palais) |
| Variantes | 3 à 4 par rang pour les rangs 1 à 4 ; **6 à 8 pour le palais**. Le dessin se choisit **par quartier** (un palais dominant à 70 %, les autres à 30 %) |
| Routes | Inchangé : à partir de l'abri, une route doit toucher la case (`ROUTE_EXIGEE`) |
| Placement / desserte | Inchangé : pose en série au glisser, évolution case par case, rayons depuis la case |
| Pourquoi 1 × 1 | Les habitations se posent par dizaines au glisser et évoluent **chacune** selon ses services. Les fusionner changerait la règle la plus centrale du jeu. Un effet de « grand palais » reste possible **à l'affichage seul** (`13`, étape 9) |

**Les cinq rangs** (hauteur = hauteur du corps divisée par sa largeur, relevée sur les images de la nuit) :

| Rang | Nom du jeu | Âmes | Forme | Hauteur / largeur | Matière et toit | Fenêtres (allumées si servi) | Image de départ |
|---|---|---|---|---|---|---|---|
| 0 | Terrain nu | 0 | Terre retournée, piquets d'os ; pas de bâtiment | 0 | Sol dessiné par le code | Aucune | Code |
| 1 | Abri de brume | 5 | Toile tendue sur côtes d'os, une pièce | 0,7 (mesuré) | Toile gris-vert, os blanchi | 0 à 1, braise | Sprites actuels `tente`, à refroidir ; 2 nouveaux |
| 2 | Tombe-maison | 12 | Pignon simple, dalle, une porte | 1,2 (mesuré) | Ardoise sombre, pierre grise | 1 | `bat_tombe_maison` + 2 |
| 3 | Caveau | 25 | Voûte basse, grille, os de faîte | 1,3 (mesuré) | Cuivre vert-de-gris | 2 à 3 | `bat_caveau` + 2 |
| 4 | Mausolée | 40 | Deux niveaux en gradins, obélisque | 1,55 (mesuré) | Ardoise + liserés vert | 4 à 6 | `bat_mausolee` + 2 |
| 5 | Palais d'ossements | 60 | **Tours** à niches, flèches, escaliers : la hauteur est la vedette | 1,4 à 2,5 (mesuré) | Dôme ou flèches de cuivre, pierre pâle | 8 et plus | 4 faits (`columbarium`, `fleches`, `reliquaire`, `degres`) + 2 à 4 |

**Correction après l'étape 0** : les valeurs ci-dessus sont les rapports **mesurés** sur les images (les premières valeurs du document étaient des estimations à l'œil). Les rangs 2, 3 et 4 se ressemblent trop en silhouette (recouvrement 0,74 à 0,83). Cibles proposées pour les séparer : tombe-maison 1,0 (basse, large), caveau 0,9 (long, voûté, **plus bas** que la tombe), mausolée 1,9 et plus (gradins hauts, obélisque).

La **progression se lit à la forme** (couché → debout → tour), pas seulement à la taille. À 25 pixels
de large, un abri et un palais doivent déjà être différents.

### F1 bis — Mobilier de service (1 × 1)

Puits, bassin, autel, salle des murmures, poste des gardiens. Petits, souvent, partout. Ils portent la
**marque de leur catégorie** (voir §4) sur une coiffe visible : le joueur doit reconnaître un puits à 30 px.
Les images actuelles (256 px) restent valables après étalonnage froid ; 2 variantes chacun (déjà le cas).

### F2 — Longs (1 × 2) — *phase 2*

| Sujet | Proposition |
|---|---|
| Fonction visuelle | Les bâtiments d'**activité** : on y entre, on y trie, on y vend |
| Richesse | Moyenne : une façade longue, une porte, un toit à deux pentes ou voûté |
| Hauteur | 0,8 à 1,2 fois la largeur de la façade : bas et allongés, ils font respirer la ville |
| Variantes | 2 par bâtiment, + une inversion (miroir) pour l'autre orientation |
| Routes | Aucune règle (un service n'exige pas de route). Visuel : la porte s'ouvre sur le côté le plus proche d'une route |
| Conséquences | **Orientation** (2 sens) à stocker et sauvegarder ; aperçu qui tourne (touche) ; mini-carte et zone de service depuis un rectangle |

### F3 — Places (2 × 2)

| Sujet | Proposition |
|---|---|
| Fonction visuelle | Les **lieux** : une place avec un bâtiment ou un bassin. Ils cassent le quadrillage et donnent des repères de quartier |
| Richesse | Haute : cour, mur bas, escaliers, mobilier (banc, lampe, cyprès) |
| Hauteur | 1,2 à 1,6 fois la largeur de la diagonale de base : plus bas que les tours du fond, ils laissent voir la place |
| Variantes | 2 par bâtiment (8 images au total) |
| Routes | Aucune règle. Visuel : une marche ou un portail face à la route |
| Conséquences | Les 4 cases sont libres, constructibles et réservées ; **zone de service mesurée depuis le bord** (§5) ; démolition en un clic sur n'importe quelle case |
| Affectations | Fontaine = place à bassin ; Bains de flamme froide = rotonde à dôme (`bat_bains` agrandi) ; Sanctuaire = chapelle à cour ; Jardin = enclos d'asphodèles (`bat_jardin` convient tel quel) |

### F4 — Grands (2 × 3) — *phase 2*

Théâtre d'ombres (scène à ciel ouvert, rideau de brume), Grands bains de brume (bassin long, vapeur).
Silhouette horizontale forte, 1 à 1,3 fois la largeur. 1 dessin chacun au début. Mêmes conséquences que F2
(orientation) et F3 (zone depuis le bord).

### F5 — Monuments (3 × 3)

| Sujet | Proposition |
|---|---|
| Fonction visuelle | Les **ancres de quartier**. Un grand sanctuaire donne son nom à tout ce qui l'entoure |
| Richesse | Maximale après le Colosse : escaliers, terrasses, mobilier, statues. C'est là que vont les « folies du Roi » (escalier qui ne mène nulle part, porte trop haute) |
| Hauteur | 1,5 à 2,5 fois la largeur : dômes, tours-lanternes, gradins |
| Variantes | 1 dessin chacun, très soigné ; une 2ᵉ variante plus tard |
| Routes | Aucune règle de simulation ; **ils découpent le plan** : les chemins doivent les contourner, ce qui crée de vrais blocs de ville |
| Conséquences | 9 cases réservées ; coût de pose élevé (déjà : 650 à 800) ; risque d'incendie et de ruine sur 9 cases ; image en ~768 px |
| Affectations | Grand sanctuaire = dôme de cuivre sur gradins ; Fosse des spectres = amphithéâtre creusé, bordé de lanternes ; Tribunal des âmes = grand escalier, porte monumentale, balance gravée (pas de colonnes) |

### F6 — Le Colosse

| Sujet | Proposition |
|---|---|
| Rôle | Signature du jeu. Seul objet doré. Visible de partout, jusque sur la mini-carte (un point d'or) |
| Empreinte | Socle 3 × 3 ; statue d'environ 4 largeurs de case de haut, soit 1,4 fois son socle (mesuré à l'étape 0). Site fixe, posé dès la première image (ruines autour, socle nu) |
| Étapes | Six états : **E0 socle nu**, puis les 5 étages (E1 pieds et robe, E2 robe, E3 torse, E4 statue complète sans couronne, E5 couronne). Un échafaudage **tant que l'étage n'est pas scellé** |
| Fabrication | Une seule statue, révélée par étages (`12`, §6) : l'échelle ne dérive jamais |
| Dépendance | Les règles (décrets, étages payés) ne sont pas encore codées : on peut tout préparer, on ne peut rien brancher avant |

## 4. L'anatomie d'un bâtiment (pour que 40 images se ressemblent)

Chaque dessin se décompose en cinq parties. Les règles de génération (`13`, §5) les imposent.

| Partie | Règle |
|---|---|
| **Socle** | Une assise de pierre sombre, plus large que le corps : le bâtiment sort du sol. Toujours présent |
| **Corps** | Pierre gris-vert (valeurs 3 à 4 aplats). Niches, arcades, gradins : jamais lisse |
| **Toit ou coiffe** | **La marque de la catégorie** : matière et couleur du toit (§ palette, `10`). C'est ce qu'on voit de loin |
| **Ouvertures** | Fenêtres et porte. **1 à 3 allumées** pour un 1 × 1, 4 à 8 pour un 2 × 2 ou plus, les autres noires ; l'état de lumière vient ensuite de l'étalonnage (`10`, §4) |
| **Signe** | Un détail propre : os de faîte, numéro, cachet, lanterne de fer. Un par bâtiment, pas plus |

Marque de catégorie, une seule lecture :

| Catégorie | Marque (toit / coiffe) |
|---|---|
| Habitation | Selon le rang (§3). Pierre grise, ouvertures ambre quand servie |
| Vivres | Toit ocre terne, étals, sacs, lanternes basses |
| Santé / oubli | **Dôme ou toit vert-de-gris**, porte turquoise |
| Culture | Toit bleu-ardoise, clocheton ou lanterne, niches |
| Sécurité | Fer noir, braise rouge dans une cage |

## 5. Ce que les empreintes changent pour le jeu

Tout ce qui suit est **à valider par toi avant toute ligne de code** : ce sont des règles.

| Sujet | Aujourd'hui | Avec des empreintes | Risque |
|---|---|---|---|
| Où poser | Une case libre et constructible | **Toutes** les cases de l'empreinte libres, constructibles, dans la carte | 🟠 Les grands bâtiments cherchent de la place |
| Zone de service | Carré de `rayon` cases autour de la case | Carré de `rayon` cases autour du **bord** de l'empreinte (le carré dessiné reste un carré) | 🟠 Un 2 × 2 de rayon 5 couvre 144 cases au lieu de 121 : +19 % |
| Travailleurs, entretien, coût | Par bâtiment | **Par bâtiment**, jamais par case | 🟢 si bien codé |
| Démolir | Un clic sur la case | Un clic sur **n'importe quelle** case rend tout le bâtiment | 🟢 |
| Incendie, ruine | Une case | Le bâtiment entier, comme aujourd'hui, mais sur N cases | 🟠 |
| Retour (annuler) | Rend la case | Rend toutes les cases | 🟢 |
| Routes | Seules les habitations en exigent | Inchangé | 🟢 |
| Équilibre | Mesuré par le joueur automatique | **À remesurer** : un service qui prend 4 cases est une ville plus chère | 🔴 Obligatoire avant d'élargir |

## 6. Quelques cas qui font mal si on les oublie

- **Tri d'affichage** : un grand bâtiment peut être dessiné avant un petit voisin qui devrait le cacher
  (cas mesuré à l'étape 0 : un 3 × 3 en (10,4) et une maison en (13,4) ou (10,7)). Le tri « par diagonale » les range à l'envers ; **un 2 × 2 n'a pas ce défaut**. Il faut un tri local (`12`, §4).
- **Sprites non carrés** : une tour de 2,6 de haut ne tient pas dans un carré de 256 px sans devenir
  minuscule. Le jeu doit accepter des images **en portrait**.
- **Âmes et pèlerins** : elles entrent aujourd'hui dans un service par sa case. Avec une empreinte, elles
  viennent à la porte (la case du bord la plus proche d'une route).
- **Joueur automatique** : son plan est écrit en coordonnées fixes (`outils/simuler_partie_prudente.gd`).
  Il faudra le recaler à chaque changement d'empreinte.

## 7. Résumé : ce qui est décidé ici, ce qui reste ouvert

| Décidé par cette charte | À décider par toi (`13`) |
|---|---|
| Les 7 familles et leur rôle visuel | D1 : les empreintes elles-mêmes (valeurs du §2) |
| Habitations toujours 1 × 1, rang = forme + hauteur | D2 : Jardin d'asphodèles 2 × 2 ou 1 × 1 |
| Carrés d'abord, rectangles ensuite | D3 : zone de service depuis le bord |
| Anatomie en cinq parties, marque de catégorie par le toit | D4 : rotation (rectangles) oui ou non |
