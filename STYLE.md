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
  `f0d49a`, vivres ambre `e89a3c`, santé turquoise `3fcfc0`, culture violet `9b7be0`, sécurité braise `d65a3a`,
  chemins os `cbbf9f` ; vert maladif `a3b84e` pour la contagion.
- **Étalonnage** (`game/etalonnage.gd`) : courbe de nuit, ombres colorées, halo ; nuit turquoise → crépuscule
  violet → braises → aube bleue au fil des mois. Sol plus sombre `35413f`.
- **Décor** (`game/decor_de_la_ville.gd`, `godot/assets/decor/`) : 11 éléments Scenario posés sur l'herbe voisine
  des bâtiments selon leur catégorie, jardins devant les maisons modestes, décor sauvage clairsemé ; déterministe,
  sans effet sur le jeu, jamais sur un chemin.
- **Vie** : lampes qui vacillent, deux brumes, fumées / encens / vapeur, pèlerins colorés, chauves-souris d'os,
  chiffres flottants, ambiance sonore en boucle (`outils/creer_sons.py --ambiance`).
- **Titre** : « Asphodèle » (provisoire), image d'accroche `godot/assets/interface/accroche.jpg` (Scenario).
