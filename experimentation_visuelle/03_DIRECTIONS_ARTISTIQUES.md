# 03 — Trois directions artistiques pour Asphodèle

Écrit le 12 novembre 2026. Les images de comparaison sont dans `scenario/` (voir `04_BILAN_SCENARIO.md`).
Rien n'est intégré : ce sont des propositions.

## Ce que toute direction doit respecter

Relevé dans le projet (pas supposé) :

| Contrainte | Valeur réelle |
|---|---|
| Vue | Isométrique 2:1, façade à droite-avant, caméra fixe, zoom à la molette |
| Case | Losange de 32 × 16 unités ; à l'écran entre 16 et 72 pixels de large selon le zoom |
| Bâtiments | **Tous sur 1 case.** Image carrée de 256 × 256, fond transparent, bâtiment large de 65 % de l'image, pied centré en bas |
| Sol | Dessiné par le code (un shader), pas par des images |
| Moteur de rendu | Compatibilité (le plus simple de Godot 4) : pas de vraies lumières 2D coûteuses à prévoir |
| Écran | 1920 × 1080 de base |
| Production | Un développeur, images faites avec Scenario |

Et ce que l'audit demande de corriger en priorité : la ville finie en motif répété, l'absence
d'édifice dominant, le Roi invisible, la lumière qui ne dit rien, le monde sans lieu.

---

## Direction A — « L'Estampe royale »

**En une phrase** : le royaume des morts vu comme une grande estampe administrative, gravée à
l'encre, rehaussée de vert-de-gris et de feuille d'or. Le jeu garde son trait et gagne un monde.

| Sujet | Proposition |
|---|---|
| Univers | Un royaume bureaucratique et fastueux, imprimé comme les planches d'un vieux registre royal. La satire passe par le dessin : mains gantées, cachets, phylactères, comme dans les gravures du XIXᵉ siècle détournées |
| Palette | Encre noire `#111111` · os et papier `#e9e4d4` · ardoise `#35413f` · vert-de-gris turquoise `#3fcfc0` · ambre des foyers `#e89a3c` · **or du Roi** `#e6b85c` · violet du danger `#9b7be0` |
| Règle des couleurs | Turquoise = l'oubli et les âmes. Ambre = une habitation habitée. **Or = le Roi, et rien d'autre** (Colosse, cachets, lettres). Violet = danger |
| Architecture | Funéraire et monumentale, mais gravée : columbariums à niches, tours-ossuaires, tombeaux empilés, obélisques, coupoles de cuivre vert. Les folies du Roi sont absurdes : escaliers qui ne mènent nulle part, portes trop grandes |
| Bâtiments | Le trait actuel (contour noir épais, aplats, texture gravée) avec plus de contraste de valeur et un toit de couleur franche par service |
| Habitations | Cinq rangs qui diffèrent par la **forme**, plus par la taille : abri de toile, tombe à pignon, caveau voûté, mausolée à degrés, palais à flèches jumelles. Six variantes fortes du palais, trois matières de toit |
| Routes et terrain | Pavés sombres bordés de lampes, à la place du sable beige : la ville devient des lignes de lumière sur fond sombre. Bords de carte en falaises gravées, ruines d'une grandeur passée hors de la zone de jeu |
| Lumière et brume | La lumière couvre des **zones** : un quartier desservi est baigné d'ambre. Hors de la ville, une brume en hachures épaisses, qui recule quand on bâtit |
| Âmes | Petites silhouettes pâles portant une lanterne, en files sur les chemins. Elles se regroupent devant les services |
| Interface | La paperasse du Roi : parchemin, encre, cachets de cire, registres. Une police à empattements gravée. Les panneaux sont des documents, pas des vitres |
| Roi | Jamais de visage : un col vide surmonté d'une couronne qui flotte, deux mains gantées. Ses humeurs se lisent dans la cire (rouge, noire, or) et l'écriture |
| Colosse | Une statue du Roi **sans tête**, dorée à la feuille, seul objet en or de la carte. Le dernier étage est la couronne, qui flotte au-dessus du cou vide |

- **Avantages** : continuité (les 45 images actuelles restent utilisables et se remplacent une à une) ; style rare parmi les city-builders ; lisible en petit ; le trait masque bien les défauts des images faites par IA ; l'interface « paperasse » sert directement les décrets.
- **Inconvénients** : moins spectaculaire au premier coup d'œil qu'une peinture ; demande une vraie discipline de palette ; la gravure peut paraître plate sans le travail de lumière en jeu.
- **Difficulté dans Godot** : faible à moyenne. Routes et brume = le shader du sol existant à modifier. Zones de lumière = une texture de couverture déjà calculée par la simulation.
- **Potentiel commercial** : bon. Se reconnaît sur une vignette de 200 pixels. Risque : être pris pour un « petit jeu » si l'échelle reste celle d'un village.

---

## Direction B — « La Nécropole peinte »

**En une phrase** : une métropole funéraire peinte, dans une caverne, baignée de lueurs turquoise.
C'est la direction de ta référence `ref2_style_du_jeu.png`.

| Sujet | Proposition |
|---|---|
| Univers | Une cité souterraine immense, gothique et baroque, sous des stalactites, traversée de rayons de lumière |
| Palette | Bleu nuit `#0c1a24` · pierre gris-bleu `#5d6f7a` · turquoise lumineux `#3fe0d0` · fenêtres ambre `#f0b25a` · cuivre oxydé `#3d8f86` |
| Architecture | Cathédrales, dômes, arcades, aqueducs, statues géantes, terrasses |
| Bâtiments | Peinture numérique semi-réaliste, volumes modelés, lumière peinte dans l'image |
| Habitations | Hôtels particuliers funéraires de plus en plus riches, jardins, grilles |
| Routes et terrain | Dallages, ponts, terrasses à plusieurs niveaux, cascades |
| Lumière et brume | Rayons volumétriques, halos, brume lumineuse dans les creux |
| Âmes | Lueurs et silhouettes translucides, foules |
| Interface | Verre sombre, métal ciselé, icônes peintes (comme sur la référence) |
| Roi | Un personnage peint, majestueux et inquiétant |
| Colosse | Une statue géante peinte, éclairée par en dessous |

- **Avantages** : effet immédiat ; captures spectaculaires ; correspond à ton envie de départ.
- **Inconvénients** :
  - **Tout est à refaire** : les 45 bâtiments, le décor, le sol, l'interface, l'écran titre.
  - La référence montre des édifices de 4 à 20 cases. Sur **une case de 256 pixels**, une peinture réaliste devient une tache : la grandeur ne passe pas.
  - Une peinture porte sa propre lumière. Elle se contredit dès que le jeu change d'heure ou de saison.
  - L'IA tient mal un angle et un éclairage constants en style peint : beaucoup de rejets, donc de crédits.
  - C'est le style le plus répandu des jeux « dark fantasy » faits avec de l'IA. Risque fort d'être confondu, et de recevoir l'étiquette « art IA » sur Steam.
- **Difficulté dans Godot** : élevée. Le rendu Compatibilité n'a pas d'éclairage volumétrique : tout serait à simuler.
- **Potentiel commercial** : fort sur la première image, faible sur la durée si le jeu ne tient pas la promesse (bâtiments d'une case).

---

## Direction C — « La Cité d'albâtre »

**En une phrase** : l'inverse d'un jeu sombre. Une nécropole de marbre blanc sous un brouillard
pâle, éclairée de bougies, ponctuée de cyprès noirs.

| Sujet | Proposition |
|---|---|
| Univers | Un grand cimetière monumental à l'italienne, un matin sans soleil. Mélancolie plutôt que frisson |
| Palette | Ivoire `#eee8da` · gris cendre `#b9b7ae` · noir de cyprès `#1b211e` · flamme de bougie `#f2b44c` · bleu fumée `#9fb4bd` · or terni `#b89a52` |
| Architecture | Chapelles funéraires, galeries à arcades, statues voilées, escaliers, colonnades de marbre |
| Bâtiments | Volumes clairs, ombres bleutées douces, contour fin gris |
| Habitations | Du simple cénotaphe à la chapelle de famille, toutes en pierre blanche |
| Routes et terrain | Graviers clairs, allées bordées de cyprès, pelouses grises, bassins noirs |
| Lumière et brume | Brouillard blanc partout ; les bougies sont les seules taches chaudes. Le fleuve devient un miroir sombre |
| Âmes | Silhouettes sombres dans le brouillard (inversion : les morts sont l'encre, le monde est le papier) |
| Interface | Marbre veiné, lettres gravées dorées, cartons de faire-part |
| Roi | Une statue de marbre décapitée qui signe ses lettres |
| Colosse | Un colosse de marbre blanc, veiné de noir, coiffé d'or terni |

- **Avantages** : aucun autre city-builder gothique ne ressemble à cela ; lisibilité excellente (formes sombres sur fond clair) ; très mélancolique ; captures élégantes.
- **Inconvénients** :
  - Abandonne le turquoise et la nuit, donc l'écran titre et tout ce que le jeu a déjà construit.
  - « Des lumières chaudes dans une brume froide » marche moins bien de jour : une bougie ne brille pas sur du blanc.
  - Le marbre à colonnades ramène l'Antiquité, que tu as écartée (`STYLE.md` : pas de colonnes ni de frontons).
  - Le ton devient solennel : la satire du Roi ridicule s'y installe moins bien.
  - Tout est à refaire, comme pour B.
- **Difficulté dans Godot** : moyenne. Un brouillard clair est simple ; refaire le sol et l'étalonnage est long.
- **Potentiel commercial** : original, mais public plus étroit ; l'image « jeu contemplatif » peut desservir un jeu de gestion.

---

## Comparaison

Notes de 1 (faible) à 5 (fort). Pour le coût, 5 = peu cher.

| Critère | A. Estampe royale | B. Nécropole peinte | C. Cité d'albâtre |
|---|---|---|---|
| Identité visuelle | 5 | 3 | 5 |
| Lisibilité | 5 | 2 | 4 |
| Cohérence avec les mécaniques | 5 | 3 | 3 |
| Originalité | 4 | 2 | 5 |
| Potentiel commercial | 4 | 4 | 3 |
| Faisabilité technique | 5 | 2 | 3 |
| Coût de production (5 = bas) | 4 | 1 | 2 |
| Reproductible sur tous les bâtiments | 5 | 2 | 3 |
| **Total sur 40** | **37** | **19** | **28** |

Ces notes sont **mon jugement**, pas une mesure. Les images de `scenario/` servent à le vérifier.

## Ma recommandation : A, avec deux emprunts

**Retenir « L'Estampe royale »**, et lui ajouter :
- **de B, l'ambition de lumière et d'échelle** — mais faite par le jeu (zones de lumière, brume qui
  recule, falaises, Colosse), pas peinte dans chaque image ;
- **de C, la pierre claire** pour les plus hauts rangs d'habitation, afin de casser le beige uniforme.

Pourquoi :
1. Le trait de gravure est **déjà la chose la plus personnelle du jeu**. Le remplacer par de la
   peinture, c'est échanger une signature contre le style le plus commun du moment.
2. Les défauts relevés par l'audit ne viennent **pas** du trait. Ils viennent de l'échelle (tout sur
   une case), des routes en sable, de la lumière sans rôle et de l'absence du Roi. La direction A
   s'attaque à ces quatre points ; B et C les laissent entiers.
3. A est la seule qu'un développeur seul peut mener **par étapes**, en gardant un jeu jouable
   entre deux étapes.
4. L'interface « paperasse du Roi » sert directement les décrets, les sceaux et le Colosse.

## Là où je ne suis pas d'accord avec toi

- **Ta référence `ref2` n'est pas atteignable** avec les règles actuelles, quel que soit le style.
  Ce qui la rend impressionnante, ce sont des bâtiments de 4 à 20 cases, des terrasses et une
  caverne. Changer de style de dessin n'apportera pas cela. Si c'est vraiment cette image que tu
  veux, la décision à prendre n'est pas artistique : c'est d'autoriser des **bâtiments de plusieurs
  cases**, donc de rouvrir les règles et la simulation.
- **« Plus de lumière » ne suffit pas.** Une lumière partout est aussi illisible que pas de
  lumière. Je propose une lumière qui a un sens (ambre = habité et desservi).
- **Je ne recommande pas de viser « le plus beau possible » image par image.** Le jeu se juge
  sur la ville entière. Mieux vaut 45 images cohérentes et un peu simples que 10 superbes et 35
  qui ne vont pas avec.

## Ce que A ne règle pas tout seul

- La monotonie de fin de partie reste si un seul plan de ville gagne. Les mandats et les décrets
  doivent pousser à bâtir autrement : c'est du gameplay, pas de l'image.
- Sans bâtiments de plusieurs cases, la grandeur reposera sur trois leviers : le Colosse, le décor
  hors de la zone de jeu, et le regroupement visuel de plusieurs palais voisins en un seul grand dessin.
