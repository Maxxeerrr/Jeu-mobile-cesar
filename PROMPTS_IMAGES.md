# PROMPTS_IMAGES.md — prompts Scenario du royaume des morts

> Mis à jour le 2026-11-06 : style **gravure du royaume des morts** (`STYLE.md`),
> monde dans `THEME_MORTS.md`. Les anciens prompts PixelLab (pixel art) et le banc
> d'essai « Rome » ont été retirés : ils sont dans l'historique git
> (avant le commit « Royaume des morts : documents »).
>
> Réglages Scenario : GPT Image 2.5 Flare, 1:1 (1024×1024), qualité **Low**,
> fond **Transparent**, 1 image par appel, **sans image de référence** (sauf mention).

## Comment assembler un prompt
**Prompt complet = BLOC COMMUN + BLOC DE STYLE + LIGNE DE L'OBJET.** Colle les trois
d'une traite, dans cet ordre, sans rien retirer.

### Bloc commun
```
Isometric game sprite for a city-builder, true isometric 2:1 angle, ONE small building that fits entirely inside ONE isometric diamond tile, compact footprint, no base slab, no ground, no annexes, no scenery, no text, no people, isolated on transparent background.
```

### Bloc de style
```
Linocut print style, bold dark ink outlines, flat limited colors (bone white, cream, light slate grey, charcoal, with strong glowing teal accents), visible carved texture, slightly imperfect hand-printed look. Eerie but calm and cozy mood. The roof does not overhang the walls. No columns, no pediment, no chimney, no skulls, no terracotta.
```

## Les lignes d'objets (même point de vue pour tous)
Le nom entre parenthèses est le nom affiché dans le jeu (`THEME_MORTS.md`) ;
le nom de fichier est l'identifiant interne.

### Niveaux d'habitation
| Fichier | Ligne à coller après les deux blocs |
|---|---|
| `tente.png` (Abri de brume) | `A tiny shelter for souls: a small tent-like hut of pale stretched cloth on bone poles, a wisp of teal mist at the entrance, very low and compact.` |
| `maison.png` (Tombe-maison) | `A small dwelling for souls: a squat house of pale bone-colored stone with a light slate roof, two or three bone ribs lying flat along the roof ridge, a rounded arched doorway glowing with teal flame, narrow windows with wisps of teal light.` |
| `villa.png` (Caveau) | `A slightly nicer vault-house for souls, same footprint as a small house: pale stone walls, a rounded light slate roof, two small arched windows with teal glow, a bone-framed door.` |
| `domus.png` (Mausolée) | `A small mausoleum-house, same footprint as a small house: two stacked stone levels, a rounded light slate dome roof, bone arches, teal lanterns by the door.` |
| `palais.png` (Palais d'ossements) | `A tall narrow palace of pale bone and stone, three levels, slim bone spires on the roof, many small teal-glowing windows, still a compact footprint.` |

### Vivres
| Fichier | Ligne |
|---|---|
| `ferme.png` (Jardin d'asphodèles) | `A small walled plot of pale asphodel flowers with a tiny stone hut at one corner, everything inside one tile, compact.` |
| `grenier.png` (Entrepôt d'offrandes) | `A round stone storehouse for offerings with a light slate conical roof, a few jars visible at the arched door, a teal glow inside.` |
| `marche.png` (Marché des oboles) | `A small market stall with a striped awning in cream and teal on bone posts, jars of coins and offerings on the counter, same footprint as a small house.` |

### Santé et eau
| Fichier | Ligne |
|---|---|
| `puits.png` (Puits d'oubli) | `A small stone well with a bone arch above it and a glowing teal water surface, very compact.` |
| `fontaine.png` (Fontaine d'oubli) | `A small stone fountain: a round basin with a bone spout pouring glowing teal water, compact.` |
| `bassin.png` (Bassin d'oubli) | `A low rectangular stone basin filled with glowing teal water, flat and compact, thin stone rim.` |
| `thermes.png` (Bains de flamme froide) | `A small bath house: a rounded stone building with a light slate dome, cold teal steam rising from the arched doorway.` |
| `bains.png` (Grands bains de brume) | `A larger bath house with the same footprint as a small house: a wide low stone building with two small light slate domes, teal flames and pale mist at the door.` |

### Culture et souvenir
| Fichier | Ligne |
|---|---|
| `petitAutel.png` (Autel du souvenir) | `A tiny memorial altar: a small stone block with a bone candle holder and one small teal flame, very small footprint.` |
| `temple.png` (Sanctuaire) | `A small sanctuary: a squat stone building with a large dark arched portal glowing with teal flame and a slim bone spire on the roof, no columns.` |
| `grandTemple.png` (Grand sanctuaire) | `A taller sanctuary: a stepped stone tower with a big teal-glowing arched portal and a bone spire, still a compact footprint.` |
| `ecole.png` (Salle des registres) | `A small archive hall: a stone building with narrow tall windows, a bone-framed door, rolled scrolls on a shelf visible at the entrance, one teal lantern.` |
| `forum.png` (Tribunal des âmes) | `A tribunal building: a stone hall with a wide arched opening, a bone balance scale hanging over the door, teal lanterns on both sides, compact footprint.` |
| `theatre.png` (Théâtre d'ombres) | `A shadow theatre: a half-round stone building whose stage opening glows teal with dark puppet silhouettes, compact.` |
| `odeon.png` (Salle des murmures) | `A small whisper hall: a small round stone building with an open arched front and a teal-glowing round sound hole above it.` |
| `arene.png` (Fosse des spectres) | `A pit arena: a round stone ring around a dark pit, teal flames along the rim, compact, same footprint as a small house.` |

### Sécurité
| Fichier | Ligne |
|---|---|
| `vigiles.png` (Poste des gardiens) | `A guard post: a small sturdy stone barracks with a bone-framed door, a hanging teal lantern and a bone halberd leaning by the door.` |

## Ce qui n'est PAS généré par l'IA
Le **sol** (terrain nu, chemin, eau du fleuve, rocher, herbe) est dessiné par le
code en aplats gravés (`STYLE.md` §6). Aucun prompt à faire pour ces cases.

## À regarder à l'arrivée de chaque image
1. Largeur entre 55 et 75 % du cadre, pied centré : lancer
   `python godot/outils/traiter_sprites.py assets_ia/<dossier>`.
2. Vraie transparence autour (aucun fond).
3. Lisible à 130 px (planche `planche_taille_jeu.png`), toit pas trop sombre.
4. Même palette et même trait que `reference_maison_os.png`.
5. Aucune colonne, aucun fronton, aucune terre cuite, aucun crâne, aucun texte.

## Corrections de prompt connues
- Bâtiment trop large : ajouter `The building is narrow and tall, not wide.`
- Toit trop sombre : `light slate grey roof (not black) so details stay readable.`
- Un crâne apparaît : répéter `absolutely no skull` en fin de prompt.
- Une cheminée apparaît : répéter `no chimney`.

## Une fois les images validées par Max
- Dépose-les dans `assets_ia/valides/`, puis (session P6) dans
  `godot/assets/sprites/` avec exactement le nom de fichier ci-dessus.
- Mets à jour `CREDITS.md` (outil Scenario, modèle, date).
