# 05 — Le prototype graphique

Un petit projet Godot **séparé du jeu**, dans `prototype/`. Il n'utilise aucun script, aucune scène
et aucune règle du jeu. Il répond à une seule question :

> Est-ce que cette direction (« L'Estampe royale ») pourrait vraiment transformer Asphodèle ?

**Ma réponse : oui pour l'image, à trois conditions** (détaillées plus bas). Regarde d'abord
`prototype/avant_apres.jpg` : à gauche le jeu d'aujourd'hui, à droite le prototype, mêmes distances.

## Le voir toi-même

1. Ouvre Godot 4.7.1, « Importer », choisis `experimentation_visuelle/prototype/project.godot`.
2. Appuie sur F5.
3. Molette : zoom. Clic droit maintenu ou flèches : se déplacer.
4. Touches : **B** brume · **L** lumière · **R** routes pavées ou sable · **V** variété des palais ·
   **A** âmes · **I** interface · **1 à 6** étapes du Colosse · Échap pour quitter.

Sans l'ouvrir : les 15 captures sont dans `prototype/captures/`, et trois planches résument tout :
`avant_apres.jpg`, `leviers.jpg`, `colosse_etapes.jpg`.

## Ce que j'ai vérifié dans le vrai jeu avant de dessiner

| Point | Valeur relevée dans le jeu | Dans le prototype |
|---|---|---|
| Caméra | Fixe, zoom à la molette, déplacement au clic droit | Pareil |
| Perspective | Isométrique 2:1 (case de 32 × 16 unités) | 2:1 (case de 128 × 64 pixels) |
| Emprise d'un bâtiment | 1 case, toujours | 1 case, toujours |
| Taille des images | 256 × 256, PNG transparent | 512 × 512 (une version 256 est fournie à côté) |
| Échelle d'affichage | 65 % de la largeur de l'image = 85 % de la largeur du losange | **La même règle** |
| Ancrage | Pied du bâtiment au bas du losange | Pareil |
| Taille selon le rang | 0,60 · 0,72 · 0,84 · 0,95 · 1,0 | Pareil |
| Sol | Dessiné par le code, pas par des images | Pareil (plus simple que celui du jeu) |
| Rendu | Compatibilité, 1920 × 1080 | Pareil |
| Animations | Faites par le code (pas de feuilles d'animation) | Pareil |

Le Colosse est le seul objet de plus d'une case : il occupe un site fixe de 3 × 3 cases, comme prévu
dans l'état de référence.

## Ce que le prototype contient

| Élément | D'où il vient | Nature |
|---|---|---|
| 9 bâtiments nouveaux | Scenario, cette nuit | Assets expérimentaux |
| 15 bâtiments actuels (fontaine, marché, tour, puits…) | **Copies** des images du jeu | Pour montrer que l'ancien et le nouveau vont ensemble |
| Colosse, 6 étapes | Scenario | Asset expérimental à adapter |
| Lampe, cyprès, obélisque, 2 âmes, 4 ruines | Scenario | Assets expérimentaux |
| Sol, routes, fleuve, place | Code | Maquette |
| Flaques de lumière, brume, hachures | Code (un shader de 25 lignes) | Maquette |
| Interface en papier | Code, police du système (aucun fichier ajouté) | Maquette |

La ville fait 27 × 25 cases : environ 500 habitations, 34 services, 90 âmes en 18 files.

## Ce qu'on y voit

### 1. La ville a enfin une silhouette (`captures/02_vue_moyenne.png`)
Le Colosse doré domine tout. L'œil a un centre. C'est le changement le plus fort, et il ne
demande aucune règle nouvelle au-delà du Colosse déjà décidé.

### 2. Les quartiers se distinguent
Chaque quartier a un palais dominant (tours à niches ici, palais-reliquaires là). On repère où
l'on est. C'est du pur affichage : le choix du dessin se fait case par case, comme les variantes actuelles.

### 3. La lumière raconte le jeu (`captures/05_quartier_mal_desservi.png`)
Le quartier sans services, au nord, est sombre, froid, et la brume y entre. On voit le problème
sans ouvrir un seul panneau. C'est l'image qui illustre le mieux le pilier « lumière et vie ».

### 4. Le monde est un lieu
La brume gravée entoure la ville au lieu du vide étoilé. Une main géante, une couronne renversée,
une arche et un escalier qui ne mène nulle part en émergent : la « grandeur passée », pour quatre
images et aucune règle.

### 5. Les âmes existent
Des files de silhouettes pâles, lanterne à la main, sur les chemins. Visibles à la distance de jeu.

### 6. L'ancien et le nouveau vont ensemble (`captures/04_vue_rapprochee.png`)
Fontaine, tour de guet, puits et marché actuels côtoient les nouveaux palais sans jurer. **La
refonte peut donc se faire bâtiment par bâtiment**, pas d'un bloc.

## Ce que les leviers montrent, un par un (`leviers.jpg`)

| Vue | Constat |
|---|---|
| Sans brume | La ville redevient une plaque posée sur un damier |
| Sans brume ni lumière | Tout s'aplatit ; les services ne ressortent plus |
| Routes de sable | Le « tapis beige » du jeu actuel revient |
| **Un seul dessin de palais** | **Le motif répété revient aussitôt, même dans le nouveau style** |

La dernière ligne est la plus importante : **le style ne suffit pas**. Ce qui casse le motif, c'est
la variété (quatre palais ici) et le Colosse. Avec un seul palais, la plus belle gravure du monde
redevient un papier peint.

## Ce que j'ai mesuré

| Mesure | Jeu actuel, carte pleine | Prototype |
|---|---|---|
| Vue large : pixels très sombres | 62 % | 46 % |
| Vue large : pixels turquoise | 8 % | 36 % |
| Vue large : pixels chauds | 16 % | 11 % |
| Vue moyenne : pixels chauds | 45 % | 44 % |
| Vue moyenne : pixels turquoise | 13 % | 18 % |

À retenir : en vue moyenne, **les parts de couleur sont presque les mêmes**. Ce qui change l'image,
ce n'est pas la palette, c'est la structure (un centre, des quartiers, des rues, un bord).

Charge, toute la carte à l'écran : **1,9 milliseconde par image**, 976 appels de dessin, 1 625 nœuds
(un nœud par bâtiment, par lampe, par flaque de lumière). Mesuré sur ta carte graphique, qui est
puissante : sur un PC modeste, compte plusieurs fois plus. Le jeu réel dessine déjà ses bâtiments
autrement (par lots) ; il faudrait y cuire les flaques de lumière avec le sol plutôt que d'ajouter
850 nœuds.

## Ce que le prototype ne prouve pas

- **Ce n'est pas le jeu.** Pas de construction, pas de simulation, pas de sauvegarde. La ville est
  écrite à la main dans le script.
- **Le sol est bien plus pauvre** que celui du jeu (qui a un shader soigné, sans grille). Dans une
  vraie intégration, c'est le sol du jeu qu'on garderait, en changeant ses couleurs de chemin.
- **Les hachures de la brume** ressemblent un peu à de l'eau en vue rapprochée. À régler.
- **Le Colosse** : les six étapes n'ont pas exactement la même échelle (l'étape 5 est plus grande
  que la 6, l'étape 3 est décalée). À refaire à partir de la statue finale. Une découpe simple
  de la statue finale, essayée cette nuit, ne suffit pas (voir `04_BILAN_SCENARIO.md`).
- **Les rangs bas** (abri de brume) utilisent encore l'image actuelle, aux fenêtres turquoise.
- **L'interface** n'est qu'un habillage : aucune vraie mise en page de fiche, de journal ou de lettre.
- **Quatre palais** suffisent pour une capture, pas pour dix heures de jeu : il en faudra six à huit.
- Les images en 512 pixels sont nettes au zoom maximal ; je n'ai **pas vérifié** que le jeu les
  accepte telles quelles (mémoire, atlas des images).

## Mes trois conditions

1. **La variété avant la beauté.** Six à huit palais et trois à quatre dessins par rang. Sans cela,
   rien d'autre ne tient.
2. **Le Colosse tôt.** C'est lui qui donne l'image du jeu. Il vaut mieux l'avoir, même provisoire,
   avant de refaire les bâtiments.
3. **Les routes et la lumière dans le sol du jeu**, pas en nœuds ajoutés : pour la charge, et parce
   que le sol actuel est meilleur que celui du prototype.

## Fichiers

| Fichier | Rôle |
|---|---|
| `prototype/project.godot`, `principal.tscn`, `prototype.gd` | Le projet (un seul script, 730 lignes) |
| `prototype/images/` | Les images préparées ; `jeu_*.png` sont des copies du jeu |
| `prototype/captures/` | 15 captures en 1920 × 1080 |
| `prototype/avant_apres.jpg`, `leviers.jpg`, `colosse_etapes.jpg` | Planches de synthèse |
| `outils/preparer_prototype.py` | Recadre les images Scenario selon la règle du jeu et découpe les planches |
| `outils/corriger_prototype_1.py` | Trace de la première passe de corrections (déjà appliquée) |
| `outils/capture_grande_ville.gd` | L'outil qui a composé la ville de fin de partie du jeu actuel |

Pour refaire les captures : depuis `prototype/`,
`Godot_v4.7.1-stable_win64_console.exe --path . --resolution 1920x1080 -- --captures <dossier>`.
