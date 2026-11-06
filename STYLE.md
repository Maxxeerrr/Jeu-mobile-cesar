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
- Codes couleur exacts : **À CONFIRMER** (à relever sur les images validées).

## 5. Taille d'une case et des sprites
- Règle V1 (`godot/data/donnees_batiments.gd`) : **tous les bâtiments occupent 1 case**.
- Emprise cible : **largeur 55 à 75 %** du cadre 1024×1024, pied centré (décalage < 5 %).
  Un bâtiment qui dépasse 75 % est à regénérer, pas à retoucher.
- Hauteur : les bâtiments sortent autour de 85 % du cadre, c'est accepté (ils débordent
  sur les cases de derrière, comme prévu en P5). Au-delà de 90 %, à regénérer.
- Taille de génération : 1024×1024. Taille finale dans le jeu : **À CONFIRMER** (P6).
- Le pied du bâtiment est centré en bas du losange de sa case.

## 6. Le sol
- **Dessiné par le code** (P5, décision de Max). Les textures de sol (herbe, eau,
  rocher, route, parcelle) seront refaites **en aplats gravés** (palette §4,
  même contour noir) par un script, pas par l'IA. Raccord garanti d'une case à l'autre.
- Le sol « terre des morts » : gris-vert éteint et brume pâle ; l'eau du fleuve
  d'Oubli : bleu-vert sombre avec reflets turquoise. **À CONFIRMER** au rendu.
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
