# STYLE.md — bible de style du jeu : gravure du royaume des morts

> Décidé par Max le 2026-11-06, après trois tours de tests sur Scenario
> (voir `JOURNAL_SCENARIO.md`). Le monde et le vocabulaire sont dans `THEME_MORTS.md`.
> Ce fichier est la référence que Claude Code lit avant toute génération d'image.
> Ce qui est marqué **À CONFIRMER** sera fixé après le tour 4 (temple, marché, ferme).

## 1. Ton général
- **Gravure sur linoléum** (linocut) : contours noirs épais, aplats de couleur, texture
  gravée visible, aspect légèrement imparfait « imprimé à la main ».
- Ambiance : sombre mais **calme et cosy**, avec de l'ironie administrative. Ni gore,
  ni « enfer ». Pas de crânes sur les murs : les os servent de **matière de construction**
  (poutres, côtes de toit, arches), pas de décoration.
- Plus aucune référence à Rome ou à la Grèce antique : **pas de colonnes, pas de fronton,
  pas de terre cuite, pas de frise grecque** (la v1 « colonnes » du test est écartée).

## 2. Angle de vue
- Isométrique **2:1** (losange deux fois plus large que haut), comme le code de P5.
- Tous les bâtiments sont vus du même côté : façade principale à droite-avant.

## 3. Lumière
- Douce, venant du haut à gauche. Pas d'ombre portée au sol dans l'image (le sol et
  les ombres sont gérés par le jeu).
- La seule « lumière » active est la **flamme turquoise** des ouvertures (portes, fenêtres).

## 4. Palette
- Matières : **os pâle / crème**, **pierre claire**, **gris ardoise** (toits : ardoise
  **claire**, pas noire, pour rester lisible en petit), **gris charbon**.
- **Une seule couleur vive : le turquoise** des flammes et des lueurs d'esprits.
- Accents rares autorisés : vert olive terne, ocre pâle.
- Contour : **noir épais**, partout, y compris à petite taille.
- Codes couleur du **sol** (mesurés la nuit du 2026-11-06, constantes de `game/affichage.gd`) :
  terre des morts `#5e6659` (traits `#4d5548`), fleuve d'Oubli `#1f4a52` (reflets `#3fcfc0`),
  rocher `#8d9190` (dessous `#5b5f5f`), chemin d'ombre `#d9d1bb` (traits `#bfb59b`),
  terrain nu `#8c8670` (traits `#77715d`), contour `#111111`.
- Codes couleur des **bâtiments** : à relever sur les images validées par Max (non fait la nuit).

## 5. Taille d'une case et des sprites
- Règle V1 (`godot/data/donnees_batiments.gd`) : **tous les bâtiments occupent 1 case**.
- Emprise cible : **largeur 55 à 75 %** du cadre 1024×1024, pied centré (décalage < 5 %).
  Un bâtiment qui dépasse 75 % est à regénérer, pas à retoucher.
- Hauteur : les bâtiments sortent autour de 85 % du cadre, c'est accepté (ils débordent
  sur les cases de derrière, comme prévu en P5). Au-delà de 90 %, à regénérer.
- Taille de génération : 1024×1024. Taille finale dans le jeu : **256 × 256** (mesuré la nuit du
  2026-11-06, `godot/outils/preparer_sprites.py`) ; le bâtiment est mis à l'échelle pour que sa largeur vaille 65 % de l'image (sauf les tours très hautes,
  limitées à 95 % de hauteur), centré, avec son pied sur la dernière ligne ; le jeu l'affiche dans un carré de `Affichage.COTE_DU_SPRITE` (≈ 49 unités,
  pour que 65 % de la largeur de l'image = la largeur du losange de la case).
- Le pied du bâtiment est centré en bas du losange de sa case.

## 6. Le sol
- **Dessiné par le code** (P5, décision de Max). Les textures de sol (herbe, eau,
  rocher, route, parcelle) seront refaites **en aplats gravés** (palette §4,
  même contour noir) par un script, pas par l'IA. Raccord garanti d'une case à l'autre.
- Le sol « terre des morts » : gris-vert éteint ; l'eau du fleuve d'Oubli : bleu-vert sombre avec
  reflets turquoise. **Confirmé au rendu** (nuit du 2026-11-06, captures `godot/captures_pc/n3_*`) :
  aplats + petits traits, contour noir de 0,9 unité entre deux sortes de sol (joint fin de 0,3 entre deux cases
  de même sorte).
- Variantes de chemin (ligne droite, virage, carrefour) : **À CONFIRMER**.

## 7. Réglages de génération (Scenario)
- Modèle **GPT Image 2.5 Flare**, 1:1 (1024×1024), qualité **Low**, fond
  **Transparent**, 1 image par appel, **sans image de référence** (pour l'instant).
- Prompt commun final : voir `PROMPTS_IMAGES.md` (bloc commun + bloc de style).
- Image de référence retenue : `assets_ia/valides/reference_maison_os.png` (trait,
  palette et matières ; à recadrer, elle fait 80 % de large).
- Abonnement : Scenario Starter (15 $ le mois, en **mensuel**), à prendre au
  moment de P6 seulement.

## 8. Ce qui est interdit
- Aucun texte, aucun personnage, aucun fond, aucune annexe ni socle autour du bâtiment.
- Aucun nom, image ou son issu de Caesar III ou d'un autre jeu existant.
- Pas de style « papier découpé » ni « argile » : testés et écartés (trop génériques).

## 9. Décision de style
- **Style retenu : gravure du royaume des morts** (Max, 2026-11-06).
- Test de référence : maison « os » (tour 3b), 80 % de large → à recadrer ; maison
  « colonnes » (70 %) et maison Rome gravure (66 %) en comparaison.
- À faire : tour 4 (temple, marché, ferme, maison recadrée) puis confirmation des
  champs **À CONFIRMER**.

## 10. L'interface et l'ambiance (glow up, nuit du 2026-11-06)
Mesuré et fixé la nuit du 6 au 7 novembre ; les constantes sont dans `godot/game/affichage.gd`.
- **Interface** : fond anthracite froid (`#101314`, barres `#1b2022`), texte os pâle (`#e9e4d4`), tout ce qui est actif en
  **turquoise** (`#3fcfc0`, sombre `#1d5a62`) ; boutons à liseré gris (`#48554f`), survol et choix en turquoise ; bordures des
  fiches `#4aa79c`. Ressources de la barre du haut : oboles `#f3d36b`, âmes `#8ff0e0`, offrandes `#c9d98a`.
- **Menu de construction** : chaque bouton montre la **miniature** du sprite.
- **Sol** : voir §4 et §6 ; en plus : teintes variées, herbe sèche, fleurs d'asphodèle, os oubliés, éclats de cristal turquoise,
  berges mouillées et écume le long du fleuve, bordures des chemins, falaise sous la carte, rochers flottants dans le vide.
- **Ambiance** : brume turquoise qui dérive, lueur douce sous chaque bâtiment, lucioles, vignette sur les bords, particules
  rondes et floues (flammes en additif). **Âmes errantes** sur les chemins (décor).
- **Aperçu de construction** : bâtiment fantôme, zone couverte par le service (aussi au survol d'un service), sélection qui pulse.
- **Animations** : pose (surgit du sol, rebond, anneau de lumière), ruines en cendres, éclats d'os et braises.
- **Variantes** des habitations : plusieurs dessins par niveau (`Affichage.VARIANTES`), choisis case par case.
- **Curseur** de souris : flèche d'os à lueur turquoise, dessinée par le code (`game/curseur.gd`).

## 11. G1 « moins de cubes » (2026-11-07)

Le sol ne montre plus la grille. Tout est de l'affichage (`godot/game/`), aucune règle ne change.
Conception : `docs/superpowers/specs/2026-11-07-moins-de-cubes-design.md`.

- **Sol** : un seul dessin pour toute la carte (`game/shader_du_sol.gd`), lu dans un masque d'un
  pixel par case (`game/masque_du_sol.gd`) agrandi avec un lissage et un bruit : angles arrondis,
  bords qui ondulent. Plus de contour de case ; seul le bord de la carte garde son trait noir.
- **Chemins d'ombre** : sable des âmes sombre et granuleux (`COULEUR_SABLE` 625a4f, grain
  4a433a), bords fondus ; une case sur douze porte un visage effacé, des traces de pas ou un os.
- **Fleuve d'Oubli** : eau laiteuse gris-turquoise (7a9995, profond 5a7774, volutes cfe9e4),
  berge arrondie, frange de brume côté terre ; de temps en temps une âme perdue remonte
  (`game/ames_du_fleuve.gd`, 3 au plus).
- **Parcelles** : terre retournée (2f2a24, sillons 4b4237) et petite stèle vierge ; la terre
  reste sous l'abri de brume.
- **Maisons** : la taille du dessin suit le niveau — abri 0,60 · tombe-maison 0,72 · caveau 0,84 ·
  mausolée 0,95 · palais 1,0 (`Affichage.ECHELLE_DU_DESSIN`). Une tache de terre et des cailloux
  ancrent chaque bâtiment (cuits avec le sol).
- **Quadrillage** : seulement pendant la pose, autour du curseur (4 cases), qui s'estompe.
- **Âmes errantes** : une petite traînée de fantôme derrière chacune.

## 12. G2 « aléas » (2026-11-07)

Les cinq imprévus ont leur mise en scène ; aucune règle ne change (`REGLES.md` §11).
Conception : `docs/superpowers/specs/2026-11-07-g2-aleas-design.md`. Captures : `docs/apercu/g2/`.

- **Flamme errante** : feu d'âme violet (`COULEUR_FLAMME_D_AME` c9b3ff → 7b52d6), en mélange
  normal (pas additif : il saturait en blanc). Il grandit pendant le mois de jeu et le bâtiment
  noircit ; une petite flamme-repère flotte au-dessus (taille fixe à l'écran). Fumée de cendres
  grises, flocons qui retombent. Éteint : brume turquoise. Détruit : le bâtiment s'enfonce, laisse
  une brûlure (braises violettes) ; étincelles vers le voisin qui prend feu.
- **Éboulement** : tremblement 0,5 s et fissures, chute 0,8 s, nuage de poussière, gravats.
- **Débordement** : nappe d'eau laiteuse sur le pied du jardin (dessin enfoncé), ronds dans
  l'eau, fleuve agité (uniforme `agitation`), âmes perdues 2× plus fréquentes ; terre mouillée
  quand l'eau se retire.
- **Offrandes gâtées** : jardins pâlis et brunis, bouffées de spores grises (4 particules).
- **Contagion d'oubli** : brume grise qui s'étend, maisons qui pâlissent et s'effacent, volutes
  d'âmes qui montent.
- **Cases touchées** : halo au sol qui pulse (couleur d'alerte), plus de losange jaune.
- Les traces au sol (brûlure, gravats, terre mouillée) s'effacent en **1 mois de jeu** : elles
  ne bougent pas pendant la pause.

## 13. G3 « bâtiments » (2026-11-07)

Tout reste dans une case (décision de Max). Nouvelles silhouettes : salle des registres (tour
d'archives), tribunal des âmes (balance sous des arches d'os), poste des gardiens (tour de guet),
sanctuaire et grand sanctuaire (flèches), fosse des spectres (arène ronde), salle des murmures
(rotonde). Les tours sont limitées par la hauteur (95 % de l'image) : elles n'occupent qu'un
tiers de la largeur de la case et laissent du sol autour. Variantes ajoutées : fontaine, bassin,
autel, sanctuaire, bains de flamme froide, salle des registres, théâtre d'ombres (18 variantes).

## 14. G4 « ambiances » (2026-11-07)

- **Lumière de l'année** (`game/lumiere_du_royaume.gd`) : brume claire (mois 1-3), crépuscule
  (4-6), nuit des âmes (7-9), aube pâle (10-12), en continu ; écart de luminosité ≤ 15 % ; les
  lueurs des bâtiments montent jusqu'à ×1,6 dans le sombre. Teinte la carte et l'horizon, jamais
  l'interface ; figée en pause.
- **Horizon** (`game/horizon.gd`) : dégradé profond, aurore turquoise et violette, âmes lointaines
  qui scintillent, éclairs. **Cascade** (`game/cascade.gd`) là où le fleuve touche un bord du bas.
- **Météo** (`game/meteo.gd`) : ≈ 1 mois sur 4, tirée de la date (jamais du hasard du jeu), jamais
  avec un imprévu : cendres, brume épaisse, éclairs, cristaux.
- **Vie** : barque du passeur (`game/passeur.gd`, toutes les 40 à 90 s) ; âmes qui descendent du
  ciel quand la ville gagne des habitants (`game/arrivee_des_ames.gd`, 12 au plus).

## 15. Refonte visuelle (nuit 3, 2026-11-09)

Conception complète : `DESIGN_REFONTE.md` ; déroulé et mesures : `JOURNAL_NUIT_3.md` ; images : `docs/refonte/`.
Aucune règle ne change (simulation 10 ans identique).

- **Direction** : « nocturne, lumineuse, habitée ». Il fait nuit au royaume, mais la ville brille de ses lampes.
- **Interface** : une seule matière (`game/theme_hud.gd`, `game/style_gravure.gd`) : ardoise bleu-vert en dégradé
  (`1a262b` → `0f171a`), grain fin, bord de métal patiné éclairé d'en haut (`6f6a58`), liseré turquoise (`2c6f6a`),
  coins en losange d'os (`c9bd98`). Texte os pâle `ece4cf`, discret `93a19b`, titres `a8ece1`, actif `3fcfc0`,
  or `e6b85c` (oboles, boutons principaux), états bon `7fd48a` / attention `e8b04a` / danger `eb6455`.
  Texte ≥ 10 pt (15 px à 1280×720). Bouton à cinq états + actif + principal (`game/bouton.gd`).
- **HUD compact** (≤ 20 % de la hauteur, ≤ 12 % de côté) : emblème + pastilles en haut à gauche ; date, vitesses,
  Retour, objectifs, journal, aide, menu en haut à droite ; onglets à icônes + plateau en bas ; mini-carte en bas
  à gauche ; objectifs repliables à droite ; journal en pastilles.
- **Icônes** : gravures Scenario (`godot/assets/interface/`), découpées par `outils/decouper_planche.py`.
- **Couleur par catégorie** (socle, lampe, flaque de lumière, reflet de 14 % sur le bâtiment) : maisons or pâle
  `f0d49a`, vivres ambre `e89a3c`, santé turquoise `3fcfc0`, culture ~~violet `9b7be0`~~ **blanc glacé `e6fafa`
  (étape 1, §16)**, sécurité braise `d65a3a`, chemins os `cbbf9f` ; vert maladif `a3b84e` pour la contagion.
- **Étalonnage** (`game/etalonnage.gd`) : courbe de nuit, ombres colorées, halo ; nuit turquoise → crépuscule
  violet → braises → aube bleue au fil des mois. Sol plus sombre `35413f` (relevé à `3e4d4a` à l'étape 1, §16).
- **Décor** (`game/decor_de_la_ville.gd`, `godot/assets/decor/`) : 11 éléments Scenario posés sur l'herbe voisine
  des bâtiments selon leur catégorie, jardins devant les maisons modestes, décor sauvage clairsemé ; déterministe,
  sans effet sur le jeu, jamais sur un chemin (une seule exception depuis l'étape 1 : la lampe d'un chemin habité, §16).
- **Vie** : lampes qui vacillent, deux brumes, fumées / encens / vapeur, pèlerins colorés, chauves-souris d'os,
  chiffres flottants, ambiance sonore en boucle (`outils/creer_sons.py --ambiance`).
- **Titre** : « Asphodèle » (provisoire), image d'accroche `godot/assets/interface/accroche.jpg` (Scenario).

## 16. Refonte visuelle, étape 1 : palette et sol (2026-11-14)

Branche `pc-refonte`. Décisions de Max : D5 (couleurs), D6 (lampes), D9 (cadre). Tout est de l'affichage
(`godot/game/`) ; aucune règle ni aucun chiffre ne change (simulation de 10 ans identique, mesurée).
Plan : `experimentation_visuelle/13_PLAN_PRODUCTION.md` et `16_PREPARATION_ETAPE_1.md`. Ce qui suit est ce qui
est **effectivement appliqué** ; les valeurs sont les constantes de `game/affichage.gd` sauf mention.

**Couleurs (D5, trois ajustements faits)**
- **Culture** : blanc glacé `e6fafa` (au lieu du violet `9b7be0`). Le violet est réservé à la malédiction. Choisi
  contre le turquoise blanchi `8fe0d6`, qui se confondait avec la santé `3fcfc0` (écart 7 pour un joueur daltonien,
  mesuré) : blanc glacé et turquoise se séparent par la clarté. Même couleur pour l'encens (`game/fumees.gd`, opacité 0,3).
- **Brume haute** : gris-bleu `6a8590` (0,42 ; 0,52 ; 0,56), opacité 0,11 inchangée (`game/dessin_de_la_carte.gd`).
- **Saisons** : chaque canal de la teinte reste entre 0,90 et 1,00 (la nuit des âmes passe de 1,0 / 0,84 / 0,79 à
  1,0 / 0,92 / 0,90) ; le poids des ombres teintées de l'étalonnage passe de 0,13 à 0,07 (`game/lumiere_du_royaume.gd`,
  `game/etalonnage.gd`).
- **Pas encore appliqué** : les autres sens de couleur de D5 (or réservé au Roi, ambre = vie servie…) ; ils relèvent des
  étapes suivantes.

**Sol**
- **Lande** : `3e4d4a` (motif `313d3a`). Relevée de `35413f` pour que la ville reste lisible : sur la vue moyenne,
  la part de pixels très sombres passe de 58 % (après S1) à 44 %, cible de la charte 38 à 50 %.
- **Chemins : routes pavées sombres** (plus de sable beige). Deux pavés par case, de ton variable : clair `4d5f59`
  (`COULEUR_SABLE`) et foncé `445650` (`COULEUR_SABLE_GRAIN`) ; joints `1c2a28` à 60 % ; liseré de bordure `545d4e`
  (`game/shader_du_sol.gd`, cuit avec le sol : aucun coût par image). Le pavé clair est plus clair que la valeur de la
  charte `3a4a46`, qui se confondait avec la lande (mesuré sur capture).
  Compromis accepté : une route isolée sur la lande vide reste discrète ; elle se lit bien dès qu'il y a des maisons.
- **Socles des bâtiments** : dalle neutre `1c2a28` ; seuls les services (santé, culture, sécurité) gardent un liseré
  de la couleur de leur catégorie (`Affichage.CATEGORIES_A_LISERE`).

**Lampes des chemins habités (D6)** (`game/decor_de_la_ville.gd`, `lampe_du_chemin`)
- Un chemin n'est éclairé que là où **une maison existe réellement** (`maison != null` sur un des huit voisins) ; une
  parcelle vide n'éclaire pas, une maison loin de toute route n'éclaire rien.
- Une lampe de fer (la lanterne ambrée du décor, `assets/decor/lanterne.png`, aucune nouvelle image) toutes les
  trois cases le long du chemin, posée au bord, du côté de la maison. Même système que le décor (flamme, flaque de
  lumière, vacillement) : pas de système parallèle.
- Recalculée à chaque rafraîchissement du décor : si la maison disparaît (démolition, ou destruction qui rase la case), la lampe disparaît.
- Les lanternes au hasard le long d'un chemin sans habitation sont **supprimées** (le décor « chemin » ne contient
  plus que des éléments sans lumière).
- Ambre = lumière de la vie : l'ambiance de la ville ne change pas (mesure : 44 % de pixels très sombres avant et
  après, sur la vue moyenne).

## 17. Refonte visuelle, étape 2 : la lumière raconte l'état de la ville (2026-11-14)

Problème mesuré au test des 5 secondes (C2) : on voyait l'ambiance et la statue, pas **quels quartiers vivent**.
Tout est de l'affichage (`godot/game/`) : la simulation n'est que **lue** (couverture des services déjà calculée),
aucune règle ni aucun chiffre ne change (simulation de 10 ans identique, mesurée). Captures avant / après :
`experimentation_visuelle/captures/etape2/`. Charte : `experimentation_visuelle/10_PALETTE_ET_ECLAIRAGE.md` §4 et §7.

**Les quatre états d'une habitation** (`game/carte_de_lumiere.gd`, définition de la charte §4, inchangée)

| État | Condition | Ce qu'on voit |
|---|---|---|
| Éteinte | terrain nu, sans âme | dessin presque noir (`5c6675`), aucune lampe, fenêtres sans aucune lumière, décor de stèles et d'arbres morts |
| Froide | habitée, 0 ou 1 service sur 6 | dessin bleu-gris (`667899`), fenêtres d'une lueur bleue blafarde (on y vit encore, mal), brume qui entre, lampes réduites à des braises, décor refroidi (stèles, bancs, lanternes bleuis) et sans aucune lumière |
| Tiède | 2 ou 3 services | dessin neutre, à peine chaud (`e6dec2`), **fenêtres ambre**, petite flaque ambre au pied |
| Allumée | 4 services ou plus | dessin chaud, **fenêtres ambre vives**, flaque ambre, lampe à la porte, une maison sur trois a un foyer qui fume, fleurs, bancs et lanternes autour |

**La carte de lumière** : une image d'un pixel par case (lumière, bâti, halo), floutée sur 2 à 3 cases, refaite quand
la ville change (≈ 7,6 ms sur une carte pleine). Elle est lue par :
- la **nappe** au sol (un seul polygone) : ambre `e89a3c` sur les quartiers vivants, bleu nuit `08121a` sur les quartiers
  bâtis mais sans lumière ; elle « respire » lentement ;
- la **brume basse** (gris-turquoise, ≤ 0,2) : elle recule devant les quartiers éclairés et entre dans les quartiers froids ;
- la **brume haute** (gris-bleu `6a8590`) : plus épaisse au loin (haut de la carte) et hors de la carte : la profondeur ;
- le **fleuve** : reflets ambrés qui tremblent là où un quartier vivant borde l'eau ;
- les **lampes du décor**, les **âmes errantes** (elles naissent de préférence sur les chemins éclairés et pâlissent
  dans le froid ; les pèlerins ne partent que des maisons tièdes ou allumées), les **lucioles** (elles naissent sur
  les cases éclairées), le **décor** (refroidi dans un quartier oublié) et la **mini-carte** (maisons froides en bleu).
- les **fumées** : une maison allumée sur trois a un foyer qui fume (volute grise, plus grande que les autres fumées).
Quand un quartier change d'état, sa lumière passe en **fondu** (1,6 s) ; les bâtiments aussi (le calque des bâtiments est redessiné pendant le fondu seulement : ≈ +2 ms par image sur une carte pleine).

**Les fenêtres** : dans les images, les ouvertures brillent en turquoise (la couleur des services, D5). Le calque des
bâtiments les recolore selon la teinte de chaque dessin : ambre pour une maison tiède ou allumée, bleu blafard pour
une maison froide, éteintes pour une maison éteinte ou un service à l'arrêt ; un service garde son turquoise. Détection : un turquoise très saturé
(mesuré sur les images : seulement fenêtres, portes et lanternes, jamais les toits).

**Fond du monde** : le ciel étoilé est remplacé par une brume dense qui roule (`0f1819` → `2c4642`, 10 §7), avec une
aurore turquoise lointaine (plus de violet), et de fines lignes de niveau qui suivent les volutes (le motif
« gravé » de la charte, réservé au fond du monde). Quatre ruines d'un royaume plus ancien (main, couronne, arche, escalier :
images de l'étape 0, aucune génération nouvelle) flottent sur des îlots dans les coins, refroidies.

**Essayé et écarté** : la brume en hachures gravées sur la carte (10 §7) : en jeu, les traits parallèles faisaient
des lignes de balayage, surtout sur le fleuve (remplacées par les lignes de niveau du fond du monde). Une rafale d'une douzaine d'images lentes (≈ 60 ms) au début de `outils/mesure_perf.gd`
existe aussi dans le jeu d'avant la refonte (mesuré) : elle ne vient pas de l'étape 2.

**Mesures** (vue moyenne, quatre quartiers côte à côte, capture `etats_moyenne`) : luminance allumé / froid
0,99 → 2,2 ; écart de chaleur (rouge − bleu) allumé +6 → +25, froid +12 → −20. Performance (carte pleine, 1 912 cases
bâties, avant et après mesurés à la suite dans les mêmes conditions) : médiane 4,05 → 4,2 ms par image, carte
graphique 2,6 → 2,63 ms, appels de dessin 651 → 672 ; un rafraîchissement complet de la carte (à chaque construction
et chaque mois) 36,5 → 53,5 ms.

## 18. Refonte visuelle, étape 3 (partielle) : l'architecture par quartier (mission de nuit, 14-15/11/2026)

Les habitations ne sont plus cinq dessins répétés : chaque **quartier** (bloc de 6 × 6 cases) a sa **famille
architecturale**, et 12 % des maisons viennent d'une autre famille (une ville bâtie, rebâtie, transformée).
Pur affichage (`game/affichage.gd`, `Affichage.dessin`), déterministe, aucune règle ne change.

| Famille | Silhouette | Matière |
|---|---|---|
| **Ossuaire** (`os`) | voûtes en berceau, côtes d'os en arcs, ouvertures arrondies | pierre gris pâle, liserés d'os |
| **Ardoise et fer** (`ardoise`) | pignons gothiques très pointus, flèches, ferronnerie noire | ardoise sombre (tons relevés, gamma 0,8, pour rester lisible dans le froid) |
| **Vert-de-gris** (`cuivre`) | dômes et toits arrondis de cuivre oxydé, oculus | pierre gris-vert, cuivre vert |
| **Taillé dans le roc** (`roc`) | monolithes, portes trapézoïdales, sommets en gradins, aiguille de roc pour le palais | roc gris-vert brut |

Chaque famille a les cinq rangs (abri, tombe-maison, caveau, mausolée, palais), 2 ou 3 dessins par rang :
**46 images** dans `godot/assets/sprites/familles/` (256 × 256, préparées par `outils/preparer_familles.py`).
Règle des ouvertures de la charte respectée : 1 à 3 fenêtres **ambre** (bougie), les autres noires. Le calque des
fenêtres (`CarteDeLumiere.CODE_DES_FENETRES`) rend ces bougies blafardes dans une maison froide et noires dans une
maison éteinte : les quatre états de l'étape 2 sont conservés.

**Quartiers oubliés** : six ruines (deux par famille os, ardoise, cuivre ; `assets/decor/ruine_*.png`) forment des
« lieux » de la lande (`DecorDeLaVille.LIEUX`) : la ville d'avant, sans aucune lumière.

**Non refait** : les services (puits, sanctuaires, marchés…) gardent leurs dessins : ils sont lisibles, portent le
turquoise des services (D5), et seront refaits au gabarit de l'étape 5.

Images Scenario : 52 générées (156 crédits, GPT Image 2.5 Flare, 1024², transparent, qualité moyenne), 52 retenues,
52 intégrées (46 maisons + 6 ruines). Registre : `experimentation_visuelle/scenario/mission_nuit/REGISTRE.md`.

## 19. Fin de l'étape 3 : palais signatures, images lointaines, ruines du roc (15/11/2026)

**Palais signatures.** Chaque famille a son monument, une architecture et non une maison agrandie :

| Famille | Monument | Silhouette |
|---|---|---|
| Ossuaire | grande halle voûtée, côtes d'os en arcs, petit dôme côtelé, portail en plein cintre | une bosse côtelée, large et basse |
| Ardoise et fer | donjon de pierre pâle à contreforts, **une seule** flèche d'ardoise prise dans une cage de fer | une base pâle et une lance noire, le plus haut de la ville |
| Vert-de-gris | grand dôme sur tambour à oculi, quatre petits dômes, rosace ambre | une grappe de dômes |
| Taillé dans le roc | montagne taillée en gradins, porte trapézoïdale entre deux piliers, deux aiguilles de roche | un cône massif à deux pointes |

Règle d'affichage (aucune règle de jeu) : dans chaque quartier, le palais **de la famille du quartier** le plus proche
du centre du quartier devient le monument ; les autres palais gardent leurs tours (`Affichage.designer_les_palais_signatures`,
appelé à chaque rafraîchissement de la carte). L'image est plus large (80 % de l'image au lieu de 65 %) et dessinée à
l'échelle **1,4** : le monument couvre environ une case et demie et dépasse les toits. Mesuré en jeu : à 1,2, il se
perdait derrière les maisons de devant. Images : `godot/assets/sprites/familles/<famille>_palais_signature.png`.

**Images lointaines.** L'atlas des bâtiments a trois pages de la même disposition : l'original (256 px), la moitié et
le quart, réduites une fois au lancement (Lanczos, `AtlasDesImages`). À chaque image, la carte choisit la plus petite
page encore 1,15 fois plus grande que le bâtiment à l'écran ; mesuré à 1080p : quart en vue large (bâtiment de 46 px),
original dès la vue moyenne (126 px). Résultat : en vue large, les hachures ne scintillent plus et les silhouettes
des quatre familles restent séparées (os pâle et côtelé, cuivre vert et rond, ardoise pointue, roc en gradins) ; voir
`experimentation_visuelle/captures/fin_etape_3/apres/palais/01` (avec) et `02` (sans). Pas de nouvelles images
dessinées : réduire proprement suffit, car les silhouettes des familles sont déjà franches.

**Ruines du roc.** Deux ruines (`assets/decor/ruine_roc_1.png` : façade fendue et porte trapézoïdale ;
`ruine_roc_2.png` : aiguille creusée penchée) et un septième lieu de la lande, `quartier_oublie_roc` (ruines, stèle,
arbre mort, asphodèles ; sans cairn, qui porte une flamme). Comme les autres quartiers oubliés : aucune lumière.

Inchangés : les quatre états de la lumière, les fenêtres ambre, les services, `godot/sim/`, `REGLES.md`. Images
Scenario : 12 générées, 6 retenues, 6 intégrées, 36 crédits (`experimentation_visuelle/scenario/mission_palais/REGISTRE.md`).

## 20. Nuit 4 (16-17/11/2026) : glow-up de l'environnement et fin des services

- **Tous les services** sont au gabarit de l'étape 5 (bas, pierre neutre gris-vert, seules lueurs turquoise), 13 d'entre eux
  avec deux dessins choisis case par case (`Affichage.DESSINS_ALTERNES`) ; les 4 grands services à 80 % de la case.
- **Sol** : taches de mousse `#2b4036` et de cendre `#5c696b`, grain fin, terre humide assombrie le long du fleuve (`shader_du_sol.gd`).
- **Fleuve** : masque lu flou (berges rondes), profondeur `#29474a` au milieu des bras, écume de berge.
- **Falaise** : 64 de haut, strates, pointes, racines (`DecorDuSol.falaise`) ; cascades de 150.
- **Rochers peints** sur les cases de roche (`DecorDeLaVille.rochers`), assombris à 78 % ; stèle redessinée ; trois décors de lande.
- **Îlot peint** (`assets/monde/ilot_1.png`) sous les ruines du fond, sous le Colosse et pour les petits rochers du vide.
- **Accroche** du menu : le Colosse y apparaît, plus de violet (D5).
Registre des images : `experimentation_visuelle/scenario/mission_nuit4/REGISTRE.md`. Bilan : `BILAN_NUIT_4.md`.
