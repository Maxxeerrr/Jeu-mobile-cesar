# Prompts PixelLab — les 6 bâtiments qui n'ont pas encore d'image

Ces six bâtiments sont encore des carrés de couleur avec une lettre dans le jeu.
Les 19 autres ont déjà leur image (32 × 32, dossier `godot/assets/sprites/`).

## Réglages communs (à garder pour que tout reste homogène)
- Taille : **32 × 32**, fond **transparent**, bords nets (pas de flou).
- Vue : de **trois quarts plongeante** (on voit le toit et la façade de face),
  comme les bâtiments existants (thermes, temple, marché).
- Palette : murs beige/sable, toits terre cuite, pierre claire, touches de bleu
  pour l'eau. Contour sombre fin. Pas de texte, pas de personnage.
- Garde la **même graine / le même style de référence** : donne une image
  existante (par ex. `thermes.png` ou `temple.png`) comme référence de style.
- Rien qui rappelle un jeu existant : bâtiments antiques génériques.

## Début de prompt commun
`pixel art, 32x32, transparent background, 3/4 top-down view, ancient Roman style, terracotta roof, sand-colored walls, thin dark outline, clean pixels, no text, no characters,`

## Les 6 images

1. **petitAutel** (petit autel, `petitAutel.png`)
   `… a tiny roman roadside shrine: a small stone altar on a low square base with two short columns, a little flame on top, very small footprint`

2. **bassin** (bassin public, `bassin.png`)
   `… a small public water basin: a low rectangular stone pool with clear blue water, a simple stone rim, one small spout, flat and compact`

3. **bains** (bains publics, `bains.png`)
   `… a roman public bath house: wide building with a rounded domed roof, arched windows, light stone walls, a hint of steam above the roof, larger than the thermes`

4. **forum** (forum, `forum.png`)
   `… a roman forum: a paved square with a long portico of columns on one side and a small statue in the middle, light marble, imposing and open`

5. **odeon** (odéon, `odeon.png`)
   `… a small roman odeon: a compact half-round roofed theatre with stone steps visible, a few columns at the front, smaller and simpler than the big theatre`

6. **vigiles** (poste de vigiles, `vigiles.png`)
   `… a roman watch post for firefighters: a small sturdy stone barracks with a bright red door, a bucket and a ladder leaning on the wall, a small red banner`

## Une fois les images faites
- Dépose-les dans `godot/assets/sprites/` avec exactement ces noms.
- **Ne les branche pas tout de suite** : l'intégration fait partie de **S13** (graphismes), qui attend ton **checkpoint fun n°2** (ligne « Décision » à remplir dans `ROADMAP.md`).
- Vérifie la licence PixelLab pour `CREDITS.md`.
