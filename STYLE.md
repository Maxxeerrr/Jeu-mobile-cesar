# STYLE.md — bible de style du jeu (modèle à compléter par Max)

> Créé le 2026-11-05 (P3 bis). **Aucune image n'a été générée.** Les champs
> `À DÉCIDER PAR MAX` restent vides jusqu'au banc d'essai (checkpoint 🔸 P4 de
> `ROADMAP.md`). Ce qui est déjà marqué « Acquis » vient de `BRIEF_SCENARIO.md`
> (premier test de Max) ou du code ; à confirmer au banc d'essai.

## 1. Ton général
- Acquis : lisse, propre, antique, peint (fini le pixel art). Ancienne Rome, sans
  référence à un jeu existant (règle 8 de `CLAUDE.md`).
- Ambiance : **À DÉCIDER PAR MAX** (chaleureuse et solaire ? plus sobre ?)

## 2. Angle de vue
- Acquis (brief) : isométrique 2:1 (losange deux fois plus large que haut).
- Vue actuelle du jeu, en attendant P5 : « fausse 3/4 » (sol aplati à 0,75).
- Angle exact de la caméra : **À DÉCIDER PAR MAX**

## 3. Lumière
- Acquis (brief) : douce, venant du haut à gauche.
- Ombres portées (oui/non, longueur, couleur) : **À DÉCIDER PAR MAX**

## 4. Palette
- Acquis (brief) : murs en pierre sable chaud, toits en tuiles terre cuite, touches
  de bleu pour l'eau, herbe verte.
- Valeurs exactes (codes couleur) : **À DÉCIDER PAR MAX**
- Couleur du contour (aucun / sombre fin) : **À DÉCIDER PAR MAX**

## 5. Taille d'une case et des sprites
- Acquis (règle V1, `godot/data/donnees_batiments.gd`) : **tous les bâtiments
  occupent 1 case**.
- Ce qu'on a mesuré au premier test : maison et tente ≈ 65 % du cadre ; villa, marché,
  ferme, temple entre 76 et 94 % (socles et annexes en trop).
- Taille de l'image d'un sprite : brief = 1024×1024 pour la génération ; taille finale
  dans le jeu : **À DÉCIDER PAR MAX**
- Largeur cible d'un bâtiment dans le cadre (brief : entre 55 et 75 %) : **À DÉCIDER PAR MAX**
- Le pied du bâtiment est centré en bas du losange de sa case.

## 6. Le sol (herbe, eau, rocher, route)
- Acquis : cases plates, sans épaisseur, raccordables (aucune tranche de terre ni bordure).
- Si l'IA échoue 3 fois : sol dessiné par le code dans Godot, IA réservée aux bâtiments.
- Variantes de route (ligne droite, croisement, virage…) : **À DÉCIDER PAR MAX**

## 7. Réglages de génération (Scenario)
- Acquis (brief) : modèle GPT Image 2.5 Flare, 1:1, qualité Low, fond transparent,
  1 image par appel.
- Prompt commun final : **À DÉCIDER PAR MAX** (point de départ : bloc commun de
  `PROMPTS_IMAGES.md`, section « Banc d'essai P4 »)
- Images de référence retenues (nom des fichiers) : **À DÉCIDER PAR MAX**
- Modèle ou outil définitif : **À DÉCIDER PAR MAX** (Max n'a pas pris l'abonnement
  Scenario au 2026-11-05)

## 8. Ce qui est interdit
- Aucun texte, aucun personnage, aucun fond, aucune annexe autour du bâtiment.
- Aucun nom, image ou son issu de Caesar III ou d'un autre jeu existant.

## 9. Décision de style
- Style validé par Max : **oui, à recadrer** (ferme, marché, villa et temple à regénérer plus compacts, sur 1 case ; sol dessiné par le code ou regénéré plat). Images du tour 2 : `assets_ia/tour2/`.
- Date : 2026-11-05
