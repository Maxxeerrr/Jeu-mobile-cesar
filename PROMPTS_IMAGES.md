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

---

# Banc d'essai P4 — style lisse et peint (texte seulement, rien n'a été généré)

> Ajouté le 2026-11-05 (P3 bis). Quand Max aura un outil de génération d'images,
> il lance ces 8 images, les compare côte à côte, et remplit la « Décision » du
> checkpoint 🔸 P4 de `ROADMAP.md` ainsi que `STYLE.md`. Les sections PixelLab
> plus haut sont l'ancien style (pixel art) : elles ne servent plus.
> Réglages de départ : 1:1 (1024×1024), qualité basse, **fond transparent**,
> 1 image par appel (voir `BRIEF_SCENARIO.md`).

## Bloc de prompt commun (à coller au début de chaque prompt)
`Isometric game sprite for a city-builder, ancient Roman setting, smooth clean stylized painterly look, soft light from the top-left, warm sand stone walls, terracotta roof tiles, true isometric 2:1 angle, ONE small building that fits entirely inside ONE isometric diamond tile, compact footprint, no extra base slab, no annexes, no side buildings, no ground, no scenery, no text, no people, isolated on transparent background,`

## Les 8 images (même point de vue pour toutes)

1. **herbe** : sol, pas un bâtiment. Ne pas utiliser le bloc commun ; à la place :
   `Seamless flat isometric diamond ground tile, grass texture, edge-to-edge, no thickness, no border, no dirt edge, perfectly flat top-down diamond, transparent outside the diamond`
2. **route** : sol aussi.
   `Seamless flat isometric diamond ground tile, ancient Roman paved road of light stone slabs, straight section running along the diamond, edge-to-edge, no thickness, no border, no grass edge, perfectly flat, transparent outside the diamond`
3. **tente** :
   `… a small humble tent dwelling made of brown cloth stretched over wooden poles, very low and compact, same footprint as a small house`
4. **maison** :
   `… a small simple roman house, sand-colored walls, terracotta roof, one door and one small window, compact, simplified`
5. **villa** :
   `… a roman villa that is nicer than the house but still compact and small, same footprint as a small house, sand walls, terracotta roof, a tiny columned porch, simplified`
6. **temple** :
   `… a small roman temple: a few white marble columns at the front and a triangular pediment, terracotta roof, compact, simplified`
7. **marche** :
   `… a small roman market stall building: striped awning in red and cream, crates of fruit and wheat, compact, same footprint as a small house`
8. **ferme** :
   `… a small roman farm: a modest farmhouse with a terracotta roof and a few golden wheat sheaves at its foot, compact, same footprint as a small house`

## Ce qu'il faut regarder à l'arrivée
- Le style est-il le même sur les 8 images ?
- Chaque bâtiment tient-il dans un losange (pas de socle, d'annexe) ?
- Le sol se raccorde-t-il de case en case (herbe, route) ?
- Le fond est-il réellement transparent ?
