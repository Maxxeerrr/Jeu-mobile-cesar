# PROMPTS_PIXELLAB.md — Images à générer pour la S13

> Document de travail, hors session de code. Rien ici n'est lu par le jeu.
> Les prompts sont en **anglais** (PixelLab comprend mieux), les explications en français.

## Ce qui existe déjà (dans `godot/assets/sprites/`, 32 × 32)
herbe · route · parcelle · tente · maison

## Ce qu'il reste à faire : 16 images
`eau` · `rocher` · `villa` · `domus` · `palais` · `ferme` · `grenier` · `marche` · `puits` ·
`fontaine` · `thermes` · `temple` · `grandTemple` · `ecole` · `theatre` · `arene`

Les noms de fichier suivent les identifiants du code (`grandTemple.png`, sans accent).

---

## 1. Réglages communs (à appliquer à CHAQUE image)

| Réglage PixelLab | Valeur |
|---|---|
| Taille de l'image | **32 × 32** (la même que les 5 images existantes) |
| Vue (view) | **high top-down** (vue de dessus, légèrement inclinée) |
| Contour (outline) | **single color black outline** |
| Ombrage (shading) | **basic shading** (ou « flat » si le rendu est trop chargé) |
| Niveau de détail | **medium detail** |
| Fond | **transparent** (sauf `eau`, `rocher`, `herbe` qui couvrent la case) |

> Les noms exacts des réglages peuvent différer un peu selon la version de PixelLab :
> prends le réglage le plus proche.

### Bloc de style (à coller au début de chaque prompt)

```
pixel art, top-down city builder game tile, ancient Roman style, warm terracotta
orange roofs, cream and sandstone walls, soft earthy colors, single building
centered in the tile, small drop shadow on the bottom right, light comes from
the top left, clean readable silhouette, no text
```

> Pourquoi ce bloc : il garde la même lumière, les mêmes couleurs et le même
> style que `maison.png` et `tente.png`. Sans lui, chaque image aura son propre look.

### Astuce cohérence (important)
1. Génère d'abord **un seul** bâtiment (ex. `villa`).
2. Pour les suivants, utilise **`maison.png` comme image de style / référence**
   si PixelLab le propose (« style reference » ou « init image » à faible force, ~30 %).
3. Si une image sort trop différente des autres, relance-la au lieu de la garder.

---

## 2. Les maisons (3 images)

Elles doivent se lire comme une **progression** : de plus en plus grand, riche et clair.

### `villa.png` — niveau 3 (25 habitants)
```
[STYLE] a Roman villa, one floor, white plastered walls, terracotta tile roof,
small front garden with two green bushes, slightly larger than a simple house
```

### `domus.png` — niveau 4 (40 habitants)
```
[STYLE] a wealthy Roman domus townhouse, two floors, red tile roof, courtyard
with a small column porch, painted ochre walls, decorative details
```

### `palais.png` — niveau 5 (60 habitants)
```
[STYLE] a grand Roman palace residence, large building, golden accents, marble
white columns at the entrance, dark red roof, small garden with trees, the
richest and most impressive house of the set
```

---

## 3. Terrains (2 images)

Ces deux images **remplissent toute la case** (pas de bordure transparente).
Mets-les à côté de `herbe.png` pour vérifier que ça se raccorde bien.

### `eau.png`
```
pixel art, seamless top-down game tile, calm river water, blue and light blue,
soft ripples, no outline, fills the whole tile, no objects
```

### `rocher.png`
```
pixel art, top-down game tile, large grey rocks and boulders on green grass
background (same grass as the grass tile), dark outline on the rocks only,
fills the whole tile
```

---

## 4. Vivres (3 images)

### `ferme.png`
```
[STYLE] a small Roman wheat farm, golden wheat field with a small wooden barn
with a terracotta roof, a few haystacks
```

### `grenier.png`
```
[STYLE] a Roman granary, solid stone storage building, thick walls, tile roof,
a few sacks of grain next to the door, sturdy look
```

### `marche.png`
```
[STYLE] a Roman market, open-air stalls with red and cream striped awnings,
crates of fruit and vegetables, amphorae
```

---

## 5. Santé (3 images)

### `puits.png`
```
[STYLE] a small Roman stone well, round stone rim, wooden roof beam with a
bucket and rope, water visible inside, very small building
```

### `fontaine.png`
```
[STYLE] a Roman public fountain, round marble basin, central stone pillar,
light blue water splashing, white marble
```

### `thermes.png`
```
[STYLE] Roman public baths, large stone building with arched windows, a
rectangular blue pool visible, light steam, flat red roof
```

---

## 6. Culture (5 images)

### `temple.png`
```
[STYLE] a small Roman temple, white marble columns, triangular pediment,
short stairs at the front, red roof
```

### `grandTemple.png`
```
[STYLE] a large Roman temple, many white marble columns, big triangular
pediment with gold details, wide stairs, imposing, larger and richer than a
small temple
```

### `ecole.png`
```
[STYLE] a Roman school, simple building with an open columned courtyard,
a few scrolls and a wooden bench, tile roof
```

### `theatre.png`
```
[STYLE] a Roman theatre, semicircular stone seating (cavea) seen from above,
small stage at the flat side, warm sandstone color
```

### `arene.png`
```
[STYLE] a Roman arena amphitheatre, oval stone building seen from above,
two rings of arched openings, sand floor in the center, the biggest building
of the set
```

> `[STYLE]` = le bloc de style de la section 1, à coller tel quel.

---

## 7. Après la génération (pour chaque image)

1. Télécharge en **PNG**, nom exact comme ci-dessus (ex. `villa.png`).
2. Vérifie la taille : **32 × 32 pixels**.
3. Vérifie le fond : **transparent** autour des bâtiments (sauf `eau`, `rocher`).
4. Mets les fichiers dans `godot/assets/sprites/` (même dossier que `maison.png`).
5. Note dans `CREDITS.md` : outil = PixelLab, et **la licence / les conditions
   d'usage commercial** de ton abonnement (à vérifier sur leur site).

### Règles à ne pas oublier (CLAUDE.md)
- **Aucun bâtiment, nom ou image copié de Caesar III** ou d'un autre jeu : les
  prompts ci-dessus restent volontairement génériques (« Roman temple », etc.).
- Une image qui ressemble trop à un jeu existant → on la refait.
- Le code qui affiche ces images viendra **en session S13**, pas avant.

---

## 8. Prompt à me donner dans le navigateur (copier-coller)

```
Tu vas générer des images pour mon jeu de ville romaine sur PixelLab.
Lis d'abord PROMPTS_PIXELLAB.md dans mon dépôt (Maxxeerrr/Jeu-mobile-cesar).

Règles :
- Fais UNE image à la fois, dans l'ordre : villa, domus, palais, ferme,
  grenier, marche, puits, fontaine, thermes, temple, grandTemple, ecole,
  theatre, arene, eau, rocher.
- Applique les réglages communs (32 × 32, high top-down, outline noir,
  basic shading, medium detail, fond transparent).
- Après chaque image, montre-la-moi et attends mon OK avant de passer à la
  suivante. Si je dis « refais », relance avec le même prompt.
- Utilise maison.png comme référence de style quand c'est possible.
- N'écris rien dans le dépôt : je rangerai les fichiers moi-même.
- Réponds en français simple.
```
