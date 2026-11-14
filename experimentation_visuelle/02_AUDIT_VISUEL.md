# 02 — Audit visuel d'Asphodèle

Fait le 12 novembre 2026 sur des **captures prises cette nuit** (1920 × 1080), pas sur des souvenirs.
Toutes les images citées sont dans `captures/`.

| Dossier | Contenu | Comment |
|---|---|---|
| `captures/ville/` | Petite ville de démonstration, 3 distances | Outil existant `capture_belle_ville.gd` |
| `captures/grande_ville/` | **Carte pleine, ville de fin de partie**, 3 distances | Outil de cette nuit, hors du jeu (`outils/capture_grande_ville.gd`) |
| `captures/catalogue/` | Tous les bâtiments de près | Outil existant |
| `captures/interface/` | 55 écrans : titre, menus, fiches, journal, victoire, défaite | Outil existant |
| `captures/planche_A…D.jpg` | Les écrans d'interface regroupés par quatre | Assemblage |

Limite : la grande ville est composée par un outil. Elle est plus dense (41 100 âmes) que celle du
joueur automatique (22 560 au plus). Le défaut qu'elle montre existe aussi dans une vraie partie,
en moins serré.

## Le verdict en cinq lignes

1. **De près, le jeu est beau.** Les dessins en gravure, les contours noirs, les fenêtres turquoise
   et les arches d'os ont une vraie personnalité (`captures/ville/03_ville_rapprochee.png`).
2. **De loin et en fin de partie, il n'a plus d'image.** Une ville terminée est un tapis de
   centaines de palais identiques (`captures/grande_ville/02_ville_moyenne.png`). C'est le
   problème n°1.
3. **L'écran titre promet un jeu que la partie ne montre pas** : une cité en falaise, des tours,
   une cascade, une arche monumentale. En jeu : un losange plat posé dans le vide.
4. **L'interface est propre mais anonyme** : elle pourrait habiller n'importe quel jeu de gestion.
   Le Roi n'y apparaît nulle part.
5. **Aucun élément emblématique n'existe encore à l'écran** : ni le Roi, ni le Colosse, ni les âmes
   comme foule visible.

## 1. La ville

### Ce que j'ai mesuré

| Mesure | Vue large | Vue moyenne | Vue rapprochée | Référence de Max (`ref2`) |
|---|---|---|---|---|
| Pixels très sombres | 82 % | 62 % | 48 % | 32 % |
| Pixels turquoise | 12 % | 23 % | 15 % | 39 % |
| Pixels chauds (or, ambre) | 1 % | 5 % | 19 % | 4 % |
| Luminosité moyenne (sur 255) | 38 | 55 | 66 | 70 |

(Petite ville de démonstration. Classement des pixels par teinte, image réduite à 480 × 270.)

- En vue large, **plus de quatre cinquièmes de l'écran sont noirs**. La ville n'occupe presque rien.
- La chaleur n'existe que de près. De loin, la promesse « des lumières chaudes dans une brume froide » ne tient pas.

### Les bâtiments

| Point | Constat |
|---|---|
| Nombre | 45 images de bâtiments (256 × 256), 17 de décor, 1 personnage (le Passeur) |
| Diversité des services | **Bonne.** Tour de guet, fosse ronde, rotonde, flèche, pavillon : les silhouettes se distinguent (`captures/catalogue/02_catalogue_zoom.png`) |
| Diversité des habitations | **Faible.** Cinq rangs, mais la même pierre crème et la même ardoise. Seule la taille change |
| Architecture | Cohérente : pierre claire, ardoise, os, flamme turquoise. Mais c'est un **village**, pas un royaume monumental |
| Lisibilité de près | Très bonne (contour noir épais) |
| Lisibilité de loin | **Nulle.** En vue large on ne distingue aucun bâtiment |
| Proportions | Tous les bâtiments tiennent sur 1 case. Un palais, un marché et un puits ont la même emprise |
| Netteté | Au zoom maximal, les images de 256 px sont agrandies et deviennent molles |

### Les routes et le terrain

- **Les chemins d'ombre ne se lisent pas comme des rues.** Leur sable clair remplit tout l'espace
  entre les bâtiments : la ville est posée sur un tapis beige. On ne voit ni tracé, ni carrefour, ni place.
- Le sol sauvage est réussi : teintes variées, champignons, lanternes d'os, stèles. Mais il est
  **uniformément plat** : ni relief, ni falaise, ni niveau. La carte est une plaque.
- Le fleuve d'Oubli est l'élément naturel le plus fort. Sa forme laiteuse se lit à toutes les distances.
- Autour de la carte : un vide étoilé. Joli, mais la ville n'est **dans** aucun lieu.

### La densité et les quartiers

C'est le cœur du problème (`captures/grande_ville/01_ville_large.png` et `02_ville_moyenne.png`).

- Une ville terminée est faite du **même palais répété des centaines de fois**. À l'écran, cela
  devient une texture, comme un papier peint.
- Les services sont noyés : même taille que les habitations, placés au même rythme.
- **Aucun quartier ne se distingue d'un autre.** Rien ne dit « ici le quartier des bains, là celui
  du tribunal ». La couleur par catégorie (or, ambre, turquoise, violet, braise) existe dans le
  code, mais elle ne se voit plus quand tout est collé.
- La lumière turquoise disparaît sous le beige doré : la ville finie perd la couleur qui fait son identité.
- Cause de fond : la règle « tout fait 1 case » et un plan de ville unique qui gagne. Ce n'est pas
  un défaut de dessin : c'est un défaut d'échelle et de variété, que le dessin seul ne corrigera pas.

## 2. L'ambiance

| Élément | Ce qui existe | Constat |
|---|---|---|
| Lumière | Lueur sous chaque bâtiment, lampes le long des chemins, étalonnage de nuit qui change selon les mois | De près : réussi. De loin : des points, pas des zones. **La lumière ne dit rien du jeu** (une maison bien desservie brille comme une autre) |
| Brume | Deux nappes turquoise qui dérivent, frange au bord du fleuve | Trop discrète pour être un personnage. Elle ne cache rien, ne recule devant rien |
| Ombres | Ombres douces au sol, courtes | Correctes, sans rôle |
| Contraste | Fort de près, écrasé de loin | Le noir domine (82 % en vue large) |
| Effets | Fumées, encens, cendres, éclairs, cristaux, cascade, chauves-souris | Nombreux et soignés. C'est du polish posé sur une image qui manque de structure |
| Feu | Flamme d'âme violette, fumée, braises | Bien identifiable, bonne couleur à part |
| Âmes | Petites silhouettes sur les chemins, âmes du fleuve, arrivées par le ciel | **Presque invisibles** à la distance de jeu. On ne sent pas une population |
| Ville et décor | La ville tranche par sa couleur de sable | C'est le sable qui la détache, pas sa lumière |

Réponses à tes quatre questions :
- **La lumière doit-elle être plus présente ?** Oui, mais surtout **plus utile**. Elle devrait
  couvrir des zones (un quartier desservi est éclairé) au lieu de piquer des points.
- **La brume doit-elle être plus dense ?** Oui, hors de la ville. Aujourd'hui le sol sauvage est
  aussi net que la ville. Une brume épaisse qui recule quand on bâtit donnerait un avant et un après.
- **Les quartiers doivent-ils avoir une identité lumineuse ?** Oui. C'est le moyen le moins cher de
  distinguer des quartiers sans changer une règle.
- **Les bâtiments doivent-ils produire leurs effets ?** Quelques-uns seulement (bains, sanctuaire,
  fosse, poste des gardiens). Si tout fume et scintille, plus rien ne ressort.

## 3. L'interface

| Élément | Constat | Gravité |
|---|---|---|
| Barre du haut | Compacte et lisible. Quatre pastilles, date, vitesses. Aucune hiérarchie : l'obole pèse autant que la balance des impôts | Important |
| Police | **Police par défaut de Godot** (aucun fichier de police dans le projet). C'est elle qui donne le plus l'air « prototype » | Critique, et peu coûteux |
| Panneau des objectifs | Une liste de texte. L'objectif principal et l'entretien ont le même poids. Pas de place prévue pour un décret en cours | Important |
| Menu de construction | Six onglets en bas, miniatures des bâtiments. Fonctionnel. Petits, collés au bord | Secondaire |
| Fiche de bâtiment | Une petite carte de texte en haut à gauche, sans image du bâtiment | Important |
| Infobulles | Claires et courtes | Bon |
| Journal | Pastilles colorées par gravité. Lisible | Bon |
| Notifications | Petites, en bas à droite, mêlées au journal. Un événement grave ne se remarque pas plus qu'un banal | Important |
| Mini-carte | Utile, discrète | Bon |
| Menus (pause, options) | Sobres, cohérents | Bon |
| Victoire, défaite | Un panneau de texte avec une couronne. Dix ans de partie se terminent sur une fiche | Important |
| Écran titre | **La meilleure image du jeu** | À garder |
| Courrier du Roi, décrets, Colosse | N'existent pas en jeu (une maquette HTML existe depuis ce matin) | À créer |

Diagnostic : l'interface est une **bonne interface de travail**. Elle n'a pas de défaut de
confort. Elle a un défaut de caractère : matière ardoise + liseré turquoise, sans objet, sans
personnage, sans rapport avec un royaume administratif. Ajouter des bordures gothiques ne changerait rien.
Ce qui lui manque : une police, une hiérarchie, et la **paperasse du Roi** (cachets, registres,
lettres) comme matière.

## 4. Les éléments emblématiques

| Élément | État actuel | Potentiel |
|---|---|---|
| **Roi Sans-Tête** | Un nom dans des phrases. Une petite couronne dans l'emblème | Le plus fort du jeu : un roi sans visage est facile à reconnaître et peu cher à dessiner |
| **Colosse** | Rien | Le seul grand édifice possible sans changer les règles (site fixe). Doit porter la silhouette du jeu |
| **Âmes** | Minuscules, turquoise sur fond turquoise | À grossir et à faire circuler en files : c'est ce qui dit « royaume des morts » et pas « village » |
| **Jardins de berge** | Un jardin ordinaire posé près de l'eau | Peu lisibles. Un dessin propre à la berge aiderait deux décrets (Passeur, Bonnes Odeurs) |
| **Marchés** | Étal rayé vert et blanc : le seul bâtiment qui se repère de loin | Bon exemple à suivre : une couleur franche par service |
| **Services** | Silhouettes variées | Bons dessins, trop petits pour structurer la ville |
| **Habitations** | Cinq rangs trop semblables ; le palais est une tour à dôme | Le palais répété 400 fois est l'image de fin de partie : c'est lui qu'il faut varier en premier |
| **Le Passeur** | Une barque qui passe de temps en temps | Bon personnage secondaire, à garder |
| **Le fleuve** | Lisible partout | Le meilleur repère naturel |

## 5. Diagnostic classé

### Critiques — empêchent le jeu d'avoir une identité

1. **La ville finie est un motif répété**, sans silhouette, sans quartier, sans repère.
2. **Aucun édifice ne domine.** Il n'y a pas de « carte postale » d'Asphodèle prise en jeu.
3. **Le Roi est absent de l'image.** Le pilier n°1 du jeu n'a aucun visuel.
4. **La lumière et la brume ne racontent pas le jeu** : elles décorent, elles n'informent pas.
5. **Le monde n'est pas un lieu** : une plaque plate dans le vide, alors que l'écran titre montre des falaises.
6. **La police par défaut.**

### Importants — limitent la qualité perçue

7. Les chemins ne se lisent pas comme des rues.
8. Les cinq rangs d'habitation se ressemblent trop.
9. Les âmes sont invisibles à la distance de jeu.
10. L'interface n'a ni hiérarchie ni matière propre ; les fiches n'ont pas d'image.
11. Victoire et défaite sont des fiches de texte.
12. Les images de 256 px sont molles au zoom maximal.
13. Vue large : 82 % de noir, 1 % de couleur chaude.

### Secondaires — plus tard

14. Jardins de berge peu distincts.
15. Onglets de construction petits.
16. Notifications sans gradation.
17. Les effets d'ambiance pourraient être rattachés à des bâtiments précis.

### Ce qui marche et qu'il serait dommage de remplacer

- **Le trait de gravure** : contour noir, aplats, texture. C'est déjà une signature, et peu de city-builders l'ont.
- **Le turquoise comme seule couleur vive**, et le violet réservé au feu d'âme.
- **L'os comme matériau** (arches, lanternes) plutôt que comme décor macabre.
- **L'écran titre** et son arche.
- **Le fleuve laiteux** et le Passeur.
- **Le sol sans grille** (G1) et le décor sauvage.
- **Le confort de l'interface** : taille, infobulles, journal, mini-carte.
- **La mise en scène des cinq imprévus.**
- **La base technique** : 3 ms par image mesurés lors de l'audit du matin.

## 6. Un écart à regarder en face

Ta référence (`docs/references/ref2_style_du_jeu.png`) montre une métropole de grands édifices
sur des terrasses, dans une caverne, avec des ponts et des statues géantes. Le jeu ne peut pas
ressembler à cela tant que **tout tient sur une case**.

Trois façons d'y répondre, de la moins chère à la plus chère :

| Voie | Ce que ça change | Coût |
|---|---|---|
| A. Tricher par l'image | Varier fortement les palais, fusionner visuellement des groupes de cases en un seul grand dessin, décor monumental hors de la zone de jeu (falaises, ponts, statues) | Affichage seulement, aucune règle |
| B. Le Colosse et quelques sites fixes | Deux ou trois emplacements de la carte reçoivent un édifice géant | Déjà prévu pour le Colosse |
| C. Bâtiments de plusieurs cases | La vraie métropole | Change les règles, la simulation, les tests, l'équilibrage : **hors de portée de cette refonte** |

Je recommande A + B. La voie C est un autre projet.
