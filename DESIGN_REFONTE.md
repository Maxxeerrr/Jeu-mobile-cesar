# DESIGN_REFONTE.md — nuit 3 : la refonte visuelle

> Écrit en R0 de la nuit 3 (2026-11-09), avant toute ligne de code. C'est la bible de la nuit :
> l'interface et l'ambiance se déduisent de ce fichier. Les valeurs vont dans `godot/game/affichage.gd`
> (et `godot/game/theme_hud.gd` pour la fabrication). Rien ici ne touche une règle du jeu.

## 0. Point de départ : les références de Max

- **ref1** (`docs/references/ref1_taille_hud_pas_les_couleurs.png`) : le HUD occupe ~15 % de l'écran.
  Haut : un emblème rond, 4 pastilles de ressources (icône + chiffre + variation), groupe de boutons
  ronds et vitesses à droite, date et compte à rebours dessous. Gauche : une colonne d'outils. Bas
  gauche : mini-carte avec 4 boutons ronds. Bas : une rangée d'icônes rondes. Droite : objectifs
  repliables. **On garde la taille et la discrétion, on refuse le blanc, le bleu clair et le cyan vif.**
  Les îlots sont **aérés** : jardins, arbres, chemins lisibles entre les bâtiments.
- **ref2** (`docs/references/ref2_style_du_jeu.png`) : **la matière**. Ardoise sombre bleu-vert, métal
  patiné, cadres fins à coins ouvragés, accents turquoise, or chaud pour les ressources et les lampes.
  Onglets à icône + nom, plateau de miniatures avec noms et flèches, objectifs à pastilles de statut,
  mini-carte encadrée. La ville est éclairée **par ses propres lampes** (or chaud + turquoise) dans
  une nuit bleu-vert, avec des halos qui débordent sur le sol.

## 1. Le verdict de Max, résumé
Les bâtiments Scenario restent. Tout le reste est terne : interface hors thème (rectangles gris de
logiciel), bâtiments collés en murs, une seule couleur (gris-vert + turquoise), ville immobile.
Il veut ouvrir le jeu et croire à **un autre jeu**.

## 2. Direction d'ambiance

**En trois mots : nocturne, lumineuse, habitée.**

Moodboard en mots :
- **Lumière** : il fait nuit au royaume, mais la ville brille. Chaque bâtiment porte sa lampe (ambre
  pour les vivres, turquoise pour l'oubli, violet pour le souvenir, braise pour les gardiens) et ce
  halo **colore le sol autour**. Le sol est sombre et calme, les bâtiments ressortent.
- **Matières** : ardoise bleu-vert mouillée, fer et bronze patinés, os pâle poli, verre turquoise.
- **Couleurs** : un fond froid (bleu-vert profond), des lumières chaudes (or, ambre) et des lumières
  d'âme (turquoise, violet). Le contraste chaud / froid fait l'image.
- **Sons** : un bourdon grave continu, du vent, des souffles lointains, une clochette de temps en temps.
- **Rythme** : lent, respirant. Les lumières pulsent, la brume dérive, les âmes marchent, les barques
  glissent. Rien ne clignote vite sauf une alerte.

**Trois images-signatures** (ce dont Max se souviendra) :
1. **Le menu principal** : la ville de nuit en grand, la brume qui passe devant, le titre « Asphodèle »
   en lettres d'os lumineuses, une colonne de boutons d'ardoise à liseré d'or.
2. **La ville au crépuscule violet** : l'étalonnage passe au violet, les lampes ambrées s'allument
   plus fort, les halos colorent les chemins.
3. **La pose d'un bâtiment** : il surgit, son socle coloré s'allume, sa lampe s'éclaire, un « −150 »
   doré monte, un bruit sourd.

## 3. Principes (5)
1. **La ville d'abord** : HUD ≤ 20 % de la hauteur, flottant, sombre ; la carte va d'un bord à l'autre.
2. **Une seule matière** : tout panneau, bouton, bulle et fenêtre sort de la même fabrique (`ThemeHud`).
3. **Couleur = sens** : chaque teinte a un rôle (catégorie, ressource, état) ; aucune couleur décorative.
4. **Sombre dessous, lumière dessus** : sol et fonds sombres et calmes, tout ce qui compte s'allume.
5. **Rien d'inventé** : le HUD n'affiche que ce que la simulation sait, avec les mots de `THEME_MORTS.md`.

## 4. Palette v2

### Interface
| Rôle | Hex | Note |
|---|---|---|
| Encre (fond des panneaux, haut du dégradé) | `#1a262b` | ardoise bleu-vert, jamais noir pur |
| Encre profonde (bas du dégradé, fenêtres) | `#0f171a` | |
| Bord de métal patiné | `#6f6a58` | cadre extérieur, 1 pt |
| Reflet du métal / os | `#c9bd98` | coins ouvragés, arêtes hautes |
| Liseré intérieur turquoise | `#2c6f6a` | 1 pt à 2 pt du bord, discret |
| Texte (os pâle) | `#ece4cf` | |
| Texte discret | `#93a19b` | |
| Titres (turquoise clair) | `#a8ece1` | |
| Accent actif (turquoise) | `#3fcfc0` | sélection, focus, survol |
| Fond actif | `#1d5a5c` | bouton choisi |
| Or (oboles, lampes) | `#e6b85c` | |
| Or sombre | `#8a6a2c` | |
| État bon | `#7fd48a` | |
| État attention | `#e8b04a` | |
| État danger | `#e0564a` | |

### Ville (couleur par catégorie, socles et lampes)
| Catégorie | Couleur | Hex | Pourquoi |
|---|---|---|---|
| Base (chemins, terrains) | os / sable | `#cbbf9f` | neutre, ce qui relie |
| Habitations | lumière dorée pâle | `#f0d49a` | les âmes vivent derrière des fenêtres chaudes |
| Vivres (offrandes) | ambre | `#e89a3c` | lanternes, offrandes, chaleur |
| Santé (oubli, purification) | turquoise | `#3fcfc0` | l'eau du fleuve d'Oubli |
| Culture (souvenir, veillées, registres) | violet | `#9b7be0` | le souvenir, la religion |
| Sécurité (gardiens) | braise | `#d65a3a` | la vigilance, le Roi Sans-Tête |
| Maladie / oubli (états) | vert maladif | `#a3b84e` | contagion, offrandes gâtées |

Le sol passe **plus sombre** (`terre des morts` vers `#3a4440`) pour que tout ce qui précède ressorte.

## 5. Le kit d'interface (la bible)

Toute la matière sort de `game/theme_hud.gd`. Les tailles sont en points d'interface
(1 pt = 2,25 px à 1920×1080, 1,5 px à 1280×720) ; **texte ≥ 10 pt** (15 px à 1280×720).

| Composant | Matière | Couleurs | Liseré / coins | Texte | Icône | Fabrication |
|---|---|---|---|---|---|---|
| **Cadre de panneau** | ardoise en dégradé vertical + grain fin | `#1a262b` → `#0f171a`, opacité 0,94 | bord métal `#6f6a58` 1 pt, liseré intérieur `#2c6f6a`, 4 coins en losange d'os `#c9bd98`, ombre portée douce | — | — | code (`StyleBoxGravure`, une boîte de style dessinée) |
| **Bandeau / plaque** (pastilles du haut, date) | même ardoise, coins arrondis 3 pt | idem | bord métal, pas de coins ouvragés | 11 pt os | icône gravée 14 pt | code |
| **Bouton à 5 états** | plaque d'ardoise | normal `#22323a` ; survol `#2b4148` + bord turquoise ; appuyé `#163238`, décalé de 0,5 pt ; désactivé opacité 0,45, texte discret ; actif fond `#1d5a5c` + bord `#3fcfc0` + lueur | bord métal, focus clavier = 2ᵉ liseré turquoise | 10–12 pt os | facultative (gauche ou dessus) | code (`Bouton`, une seule classe) |
| **Bouton rond** (outils du haut, mini-carte) | médaillon d'ardoise | mêmes états | anneau métal, anneau turquoise si actif | — | icône 60 % du diamètre | code + icône |
| **Onglet de catégorie** | plaque à coins hauts | inactif ardoise, actif ardoise claire `#2b4148` reliée au plateau + barre turquoise dessous | bord métal | 10 pt | icône Scenario 14 pt à gauche du nom | code + icônes |
| **Carte de bâtiment** (plateau) | creux sombre `#0f171a` | survol bord turquoise, choisi fond actif | bord métal fin, coût en pastille d'or | nom 10 pt sur 2 lignes | miniature du sprite | code + sprite |
| **Flèches de défilement** | demi-médaillon | états du bouton | — | — | chevron dessiné | code |
| **Jauge** (menaces) | creux sombre | remplissage ambre → rouge, marque de seuil os | bord métal | nom 10 pt au-dessus | — | code |
| **Pastille d'état** | rond 6 pt | bon / attention / danger / neutre | anneau sombre | — | — | code |
| **Pastille de message** (journal) | plaque courte | barre de gravité à gauche (couleur d'état) | bord métal | 10 pt | — | code |
| **Infobulle** | petit cadre de panneau sans coins | encre 0,96 | bord métal + liseré | 10 pt | — | code |
| **Fenêtre** (aide, options, crédits, confirmation, fin, fiche) | cadre de panneau + barre de titre | idem | coins ouvragés, filet d'or sous le titre | titre 14–18 pt turquoise clair, corps 11 pt | croix de fermeture (bouton rond) | code |
| **Mini-carte** | losange de la carte sur fond d'encre, dans un cadre | sol, fleuve, chemins, bâtiments en couleur de catégorie ; cadre de la caméra en os | cadre de panneau | — | — | code (`MiniCarte`) |
| **Journal** | colonne de pastilles en bas à droite (5 au plus, s'effacent) + fenêtre complète | gravité : danger, attention, bon, info | — | 10 pt | — | code (`Journal`) |
| **Curseur (glissière)** | rainure creuse + pommeau d'os | remplissage turquoise | — | 10 pt | — | code (options) |
| **Case à cocher / bascule** | deux boutons « oui / non » côte à côte (état actif) | — | — | — | — | code |
| **Emblème** | médaillon rond du Roi Sans-Tête (couronne sur un col vide) | or et os sur ardoise | anneau métal | — | Scenario | Scenario + code |
| **Icônes** | gravure (os, or, turquoise, contour encre) | — | — | — | lisibles à 32 px (vérifié) | Scenario, planches de 6 découpées par `outils/decouper_planche.py` |

Icônes produites ou prévues : catégories (stèle, asphodèles, urne, cierge, lanterne, pioche — **essai
réussi au premier tirage**, lisibles à 32 et 48 px), ressources (obole, âme, offrandes, impôt, sacrifice),
boutons (aide, journal, objectifs, menu, retour, centrer, zoom). Pause / lecture / avance rapide, croix et
chevrons sont **dessinés par le code** (formes géométriques nettes, plus lisibles qu'une gravure).

## 6. Mise en page du HUD

Écran de travail : 853 × 480 pt (16:9). Plafonds : hauteur cumulée ≤ 96 pt (20 %), largeur latérale ≤ 102 pt (12 %).

**Variante A — « couronne et plateau » (choisie)**
```
[◉ emblème][obole][âmes][offrandes][impôt]        [objectifs][journal][?][≡]  [⏸][▶][⏩] [↶]
                                                                  An 3, mois 7 · Sacrifice dans 9 mois
                                                                         ┌ Objectifs ──────┐
                                                                         │ ◆ 412 / 1500 âmes│
                                                                         │ ◆ menaces (jauges)│
                                                                         └─────────────────┘
                                   (la ville)                                   [pastilles du journal]
┌mini-carte┐[⌂]       [Base][Vivres][Santé][Culture][Sécurité][Démolir]
│  ◇       │[+]   ‹ [carte][carte][carte][carte][carte][carte][carte][carte] ›
└──────────┘[−]
```
Haut 22 pt + bas 74 pt (onglets 18 + plateau 56) = **96 pt** quand une catégorie est ouverte, 40 pt sinon.
- ✅ fidèle aux deux références, la ville garde tout le milieu, tout est au clic.
- ❌ le plateau se replie quand aucune catégorie n'est ouverte (comme aujourd'hui) : un clic de plus.

**Variante B — « colonne gauche »** : catégories en colonne d'icônes à gauche (ref1), plateau qui
s'ouvre à droite de la colonne. ✅ bas de l'écran libre. ❌ largeur latérale > 12 % dès que le plateau
s'ouvre, noms de bâtiments trop serrés, s'éloigne de ref2 (la préférée de Max pour le style).

**Variante C — « tout en bas »** : une seule barre basse (ressources à gauche, onglets au centre,
vitesses à droite). ✅ un seul bloc. ❌ c'est le « logiciel » refusé de ref1, ressources loin de l'œil,
plus de 20 % de hauteur avec le plateau.

**Choix : A.** C'est la grammaire des deux références (haut : ressources / commandes ; bas : construire ;
coin : mini-carte ; côté : objectifs) et elle tient dans les plafonds. La colonne d'outils de ref1 n'a
pas d'équivalent utile dans notre jeu : ses outils deviennent les boutons ronds du haut.

Contenu réparti : l'objectif et les menaces (mécontentement, disette, dette) vont dans **Objectifs** ;
travailleurs, entretien et sacrifice prévu dans l'**infobulle des pastilles** ; les imprévus du mois
deviennent des **messages du journal** (plus de ligne de texte qui rétrécit).

## 7. Couleur des sprites : les deux voies
1. **Teinte et lueur par code** : socle coloré, lampe colorée, halo additif qui teinte le sol. Gratuit,
   immédiat, réversible, cohérent pour les 40 sprites et variantes.
2. **Nouvelles images Scenario** avec accents de couleur : ~70 crédits, risque de perdre la cohérence
   que Max a validée (« les bâtiments sont bons »), 3 essais par objet.

**Choix : la voie 1**, poussée fort (socles, lampes, halos, étalonnage), parce que Max a validé les
bâtiments tels quels et que la couleur viendra de la **lumière**, comme dans ref2. Les crédits vont
à l'interface (icônes, emblème) et à l'image d'accroche. Si la grille montre que les bâtiments restent
ternes après R2, quelques sprites-clés pourront recevoir des accents (plan B, budget restant).

## 8. Assets à produire
| Lot | Images | Crédits (≈ 2 / image) |
|---|---|---|
| Planches d'icônes (6 par planche) : catégories ✅, ressources, boutons | 3 à 6 | 6–12 |
| Emblème du Roi Sans-Tête (médaillon) | 1–3 | 2–6 |
| Décor entre les bâtiments (planches : lanternes, arbres morts, tombes, asphodèles, murets) | 3–6 | 6–12 |
| Image d'accroche 16:9 du menu principal | 1–3 | 4–12 (plus grande) |
| Textures (ardoise) si le grain par code ne suffit pas | 0–2 | 0–4 |
| **Total prévu** | **≈ 10–20** | **≈ 20–50** (plafond 120 / 400) |

## 9. Risques et plan B
- **Scenario indisponible** : icônes dessinées par le code (formes simples), le reste ne dépend pas d'images.
- **Étalonnage plein écran trop coûteux** (lecture de l'écran) : le faire par modulation des calques
  (teinte du monde) au lieu d'un shader d'écran.
- **Le clic exact** : la zone de la carte reste le rectangle entre le haut et le bas du HUD, et chaque
  panneau flottant déclare son rectangle (`zones_occupees`) ; un test vérifie qu'aucun clic ne traverse.
- **Tests d'affichage** liés aux anciens boutons (`_boutons_categorie`, `_boutons_batiment`) : on garde
  ces noms dans la nouvelle barre pour ne rien casser.
- **Temps** : si R1 déborde, R3 puis R4 sont réduits, jamais R1.

## 10. Ce qui a changé en route (fin de nuit, 2026-11-10)
- **Panneau latéral** : 102 pt (12 %) au lieu des 112 prévus ; les lignes y sont « nom, puis valeur dessous ».
- **Plateau** : cartes de 112 pt (miniature à gauche, nom sur deux lignes, prix en or qui rougit si le trésor ne
  suffit pas) au lieu de miniatures au-dessus du nom : plus lisible à 1280×720.
- **Vue d'information** : une seule, la vue des besoins des maisons (bouton œil), tirée du diagnostic de la
  simulation ; aucune autre donnée n'existait sans toucher `sim/`.
- **Couleur des sprites** : voie 1 confirmée (lumière, socles, reflet de 14 %) ; aucun sprite de bâtiment refait.
- **Décor** : 17 éléments (3 planches) au lieu des 6 prévus ; jardins devant les maisons modestes et décor
  sauvage clairsemé sur l'île, ajoutés pour le premier regard.
- **Couleurs** : sol `35413f` (plus sombre que prévu, contraste 0,30) ; encens gris lilas pour ne pas se confondre
  avec la flamme errante violette ; aperçu de pose aux couleurs d'état de la palette.
