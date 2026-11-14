# 06 — Plan de refonte visuelle

Écrit le 12 novembre 2026. Il suppose que tu retiens la direction A, « L'Estampe royale »
(`03_DIRECTIONS_ARTISTIQUES.md`). Rien n'est commencé : c'est un plan.

Une « session » = une soirée de travail avec moi, une seule tâche, tests à la fin (règles de `CLAUDE.md`).
Les durées et les crédits sont **estimés**, à partir de ce que la nuit a coûté (3 crédits par
bâtiment, 12 par grande image).

## Partie 1 — Traduire les mécaniques en images

Aucune mécanique ne change. Ce sont des façons de montrer ce qui existe déjà ou ce qui est décidé.

### La lumière
| Question | Proposition |
|---|---|
| Zones desservies plus chaudes ? | Oui. Une habitation occupée **et** desservie pose une flaque ambre au sol. Les flaques voisines se fondent : un quartier sain est une nappe chaude |
| Quartiers mal desservis ? | Bâtiments refroidis (teinte bleu-gris), pas de flaque, la brume y entre. Montré dans `prototype/captures/05_quartier_mal_desservi.png` |
| Lisibilité ? | Une seule information par couleur : ambre = habité et servi ; turquoise = un service ; or = le Roi ; violet = danger. Le détail (quel service manque) reste dans la vue des besoins et les fiches, comme aujourd'hui |
| Risque | Si on ajoute des lumières « pour faire joli », le code couleur ne veut plus rien dire. À tenir strictement |

### Le Roi
| Question | Proposition |
|---|---|
| Interventions mémorables ? | Le courrier arrive physiquement : une main gantée pose une lettre scellée au centre de l'écran, le temps s'arrête. Trois lettres en éventail, on en retourne une |
| Ses humeurs ? | « Dicte » : cire rouge, écriture droite. « S'impatiente » : cire noire, ratures, taches d'encre. « Délire » : cire dorée qui coule, lignes qui montent, notes dans la marge |
| Identité graphique des décrets ? | Une mise en page fixe : emblème gravé en haut, puis trois blocs (« Je vous accorde », « En échange », « J'exige »), cachet en bas. Dix emblèmes, lisibles à 48 pixels |
| Le personnage | Jamais de visage : un col vide, une couronne qui flotte et qui penche selon l'humeur, deux mains. Peu cher à dessiner, impossible à confondre |

### Le Colosse
| Question | Proposition |
|---|---|
| Progression visible ? | Six états sur le site : socle, quatre étages, couronne. Un échafaudage tant que l'étage n'est pas scellé |
| Donner de l'importance à chaque étage ? | Une courte cérémonie : la caméra s'y rend, l'échafaudage tombe, un anneau de lumière dorée passe sur la ville, les âmes de la place s'arrêtent. Le cachet de l'année s'incruste dans le socle |
| Impressionnant à toute distance ? | De près : la gravure et l'or. De loin : c'est le seul objet doré, avec un halo. Sur la mini-carte : un point d'or |
| Dépendance | Demande que les décrets et le Colosse soient d'abord dans les règles et la simulation. L'image peut être préparée avant |

### Les âmes
| Question | Proposition |
|---|---|
| Leur circulation ? | Des files sur les chemins, lanterne à la main. Elles vont des habitations vers les services |
| Les distinguer d'habitants ordinaires ? | Silhouette encapuchonnée sans visage, pas de jambes visibles, une lanterne. Elles arrivent par la barque du Passeur, pas par une route |
| De la vie sans surcharge ? | Un plafond (une centaine à l'écran), des groupes plutôt que des individus, rien en vue large |

### Les mandats
| Question | Proposition |
|---|---|
| Montrer l'exigence ? | Une carte de décret toujours visible à droite : nom, jauge, ce qui reste permis, échéance du mois 12. Montrée dans `prototype/captures/03_vue_moyenne_avec_interface.png` |
| La rendre satisfaisante ? | Au mois 12 : le cachet tombe sur la carte (rouge = sceau, noir = blâme), puis rejoint le socle du Colosse |
| Quand un décret parle d'un lieu | Bon air, berge, portée des postes : la zone s'affiche au sol tant que le décret court, avec le même dessin que l'aperçu de couverture actuel |

## Partie 2 — Les chantiers

Effort : **S** = 1 session · **M** = 2 à 3 · **L** = 4 à 6.

### Priorité 1 — Identité fondamentale

| # | Chantier | Travail | Fichiers concernés | Difficultés | Dépend de | Effort | Scenario | À la main dans Godot |
|---|---|---|---|---|---|---|---|---|
| 1.1 | Police de caractères | Choisir une police à empattements libre de droits, l'ajouter, régler les tailles | `game/theme_hud.gd`, `assets/` | **Ajouter un fichier de police = nouvelle dépendance : ton accord** (`CLAUDE.md` règle 5). Vérifier les accents | Ta décision | S | Non | Tout |
| 1.2 | Chemins pavés | Changer les couleurs et le grain du chemin dans le shader du sol ; lampes le long des chemins | `game/shader_du_sol.gd`, `affichage.gd`, `decor_de_la_ville.gd` | Garder les chemins lisibles la nuit ; ne pas casser les tests d'affichage | — | S | 1 lampe (faite) | Shader, couleurs |
| 1.3 | Variété des palais | 6 à 8 dessins de palais ; un dessin dominant par quartier | `assets/sprites/`, `Affichage.VARIANTES`, `outils/preparer_sprites.py` | Tenir le style ; hauteur des tours | — | M | 4 faits + 4 à faire (≈ 12 crédits) | Table des variantes, règle de quartier |
| 1.4 | Rangs par la forme | Refaire abri, tombe-maison, caveau, mausolée, 3 dessins chacun ; fenêtres ambre | `assets/sprites/` | L'abri de brume reste à dessiner | 1.3 | M | ≈ 12 images (≈ 36 crédits) | Recadrage, essais en jeu |
| 1.5 | Lumière par zones | Flaque ambre sous les habitations servies, cuite avec le sol ; bâtiments refroidis sinon | `game/dessin_de_la_carte.gd`, `masque_du_sol.gd`, `lumiere_du_royaume.gd` | Lire l'état de la simulation sans y toucher ; coût à l'écran | — | M | Non | Tout |
| 1.6 | Brume qui recule | Shader de brume par-dessus la carte, piloté par un masque d'une case par pixel | `game/` (nouveau fichier), `horizon.gd` | Lisibilité des hachures ; rester sous 16 ms par image sur un PC modeste | 1.5 | M | Non | Tout (le shader du prototype sert de base) |
| 1.7 | Le monde autour | Remplacer le vide étoilé : terre qui continue sous la brume, 4 à 6 grandes ruines hors de la carte | `game/horizon.gd`, `rochers_flottants.gd` | Ne rien poser sur une case jouable | 1.6 | S | 4 ruines faites + 2 (≈ 3 crédits) | Placement |
| 1.8 | Palette | Fixer les six couleurs et leur sens dans `STYLE.md` | `STYLE.md`, `affichage.gd` | Discipline | Ta décision | S | Non | Constantes |

### Priorité 2 — Présentation et immersion

| # | Chantier | Travail | Fichiers concernés | Difficultés | Dépend de | Effort | Scenario | À la main dans Godot |
|---|---|---|---|---|---|---|---|---|
| 2.1 | Colosse (image) | Statue finale, puis 5 étapes tirées d'elle | `assets/` | Échelle constante entre étapes (défaut vu cette nuit) ; une simple découpe horizontale ne marche pas (essayée) | — | M | 1 statue en haute qualité (12 crédits) + 5 retouches par masque (≈ 60 crédits, **non essayé**) | Ancrage, échafaudage devant |
| 2.2 | Colosse (en jeu) | L'afficher sur son site, cérémonie d'étage | `game/` | **Demande d'abord les règles** : `REGLES.md`, `sim/`, tests | Intégration des décrets | L | Non | Tout |
| 2.3 | Âmes en files | Remplacer les âmes errantes par des files à lanterne | `game/ames_errantes.gd`, `arrivee_des_ames.gd` | Plafond d'âmes ; pas de règle | 1.2 | M | 2 faites + 2 poses (≈ 3 crédits) | Trajets, animation par code |
| 2.4 | Services | Refaire les 19 services au nouveau réglage, un toit de couleur par catégorie | `assets/sprites/` | Les silhouettes actuelles sont bonnes : les garder | 1.8 | M | ≈ 25 images (≈ 75 crédits) | Recadrage |
| 2.5 | Effets rattachés | Vapeur des bains, encens du sanctuaire, braise des gardiens | `game/fumees.gd` | En garder peu | 2.4 | S | Non | Tout |
| 2.6 | Pose et démolition | Garder l'animation actuelle, y ajouter la poussière de pierre | `game/effets_de_la_carte.gd` | — | — | S | Non | Tout |
| 2.7 | Jardins de berge | Un dessin propre à la berge | `assets/sprites/` | Largeur (défaut vu cette nuit) | — | S | 2 images (6 crédits) | Choix du dessin selon la case |

### Priorité 3 — Interface

| # | Chantier | Travail | Fichiers concernés | Difficultés | Dépend de | Effort | Scenario | À la main dans Godot |
|---|---|---|---|---|---|---|---|---|
| 3.1 | Matière « papier » | Nouveau thème : parchemin, encre, filets ; remplace l'ardoise | `game/theme_hud.gd`, `style_gravure.gd`, `bouton.gd` | Contraste du texte (outil `mesurer_contraste.py`) | 1.1 | M | 1 texture de papier (3 crédits) | Tout |
| 3.2 | Barre du haut | Hiérarchie : oboles et âmes en grand, le reste en petit ; médaillon du Colosse | `game/barre_du_haut.gd` | Ne pas grossir le HUD (≤ 20 % de l'écran) | 3.1 | S | Non | Tout |
| 3.3 | Objectifs et décret | Carte de décret permanente ; objectifs secondaires repliés | `game/panneau_objectifs.gd` | Demande les décrets en jeu pour être vraie | Intégration des décrets | M | 10 emblèmes en 2 planches (6 crédits) | Tout |
| 3.4 | Fiche de bâtiment | Page de registre avec l'image du bâtiment et ses six services en cachets | `game/fiche_d_information.gd` | Longueur des textes | 3.1 | M | Non (elle réutilise les images des bâtiments) | Tout |
| 3.5 | Courrier du Roi | Lettres, trois humeurs, choix parmi trois | `game/` (nouveau) | La maquette HTML de ce matin sert de modèle | Intégration des décrets | L | Mains, cachets, papier (≈ 15 crédits) | Tout |
| 3.6 | Journal et notifications | Trois niveaux visibles : rumeur, avis, alerte | `game/journal.gd` | — | 3.1 | S | Non | Tout |
| 3.7 | Victoire et défaite | Une lettre du Roi et la ville derrière, à la place de la fiche | `game/fin_de_partie.gd` | — | 3.5 | S | 1 image (12 crédits) | Tout |
| 3.8 | Statistiques | Le tableau de bord en registre à colonnes | `game/tableau_de_bord.gd` | Beaucoup de chiffres | 3.1 | M | Non | Tout |

### Priorité 4 — Finitions

| # | Chantier | Effort | Scenario |
|---|---|---|---|
| 4.1 | Troisième et quatrième dessin par rang et par service | M | ≈ 40 images (≈ 120 crédits) |
| 4.2 | Regroupement visuel : quatre palais voisins dessinés comme un seul grand édifice (affichage seul) | M | 4 images (12 crédits) |
| 4.3 | Décor de quartier : statues, bancs, grilles selon la catégorie | S | 1 planche (3 crédits) |
| 4.4 | Images en 512 pixels au zoom fort (si la mémoire le permet) | S | Non |
| 4.5 | Écran titre accordé au nouveau monde (Colosse à l'horizon) | S | 1 image (12 crédits) |
| 4.6 | Réglage de la charge sur un PC modeste | S | Non |

## Partie 3 — L'ordre que je propose

| Étape | Chantiers | Pourquoi maintenant | Sessions | Crédits |
|---|---|---|---|---|
| 0 | Tes décisions (voir `07_BILAN_MISSION.md`) | Rien ne commence sans elles | — | — |
| 1 | 1.8, 1.1, 1.2 | Trois changements peu risqués qui se voient dès le premier soir | 2 à 3 | 0 |
| 2 | 1.3, 1.4 | Attaque le problème n°1 (le motif répété) | 4 à 5 | ≈ 50 |
| 3 | 1.5, 1.6, 1.7 | Donne un monde et un sens à la lumière | 5 à 6 | ≈ 3 |
| 4 | **Décrets et Colosse dans les règles** (chantier de gameplay, hors de ce plan) | Débloque 2.2, 3.3, 3.5 | à chiffrer à part | 0 |
| 5 | 2.1, 2.2, 2.3 | L'image du jeu : le Colosse et les âmes | 7 à 10 | ≈ 75 |
| 6 | 3.1 à 3.4, 3.6 | L'interface, une fois la matière fixée | 7 à 9 | ≈ 10 |
| 7 | 3.5, 3.7, 3.8 | Le Roi à l'écran | 6 à 8 | ≈ 30 |
| 8 | 2.4 à 2.7 | Le reste des bâtiments | 5 à 6 | ≈ 80 |
| 9 | Priorité 4 | Selon l'envie et le temps | 6 à 8 | ≈ 150 |

Total estimé : **40 à 57 sessions** et **environ 400 crédits** sur les 1 026 restants.
Les étapes 1 à 3 (une douzaine de sessions, 55 crédits) suffisent à changer l'image du jeu.

## Ce que je déconseille

- **Tout refaire d'un coup.** Le prototype montre que l'ancien et le nouveau cohabitent : avance par étapes.
- **Commencer par l'interface.** Elle dépend de la police, de la matière et des décrets. La refaire deux fois coûterait cher.
- **Les bâtiments de plusieurs cases** dans ce plan. C'est un chantier de règles, à décider à part.
- **Entraîner un modèle Scenario** maintenant. Le texte seul a tenu le style sur 16 images.
- **Ajouter des effets.** Le jeu en a déjà beaucoup ; il lui manque une structure.
