# Journal du banc d'essai des images (P4)

## Tour 2 — 2026-11-05
- Images générées par Max (l'après-midi, hors de cette session), données à Claude
  dans la conversation, rangées dans `assets_ia/tour2/` (dossier ignoré par git).
- Crédits dépensés : non connus de Claude (générées par Max).
- Contrôle : `python godot/outils/traiter_sprites.py assets_ia/tour2`
  → planches `assets_ia/tour2/planches/planche_grande.png` et `planche_taille_jeu.png`.

| Image | Taille | Transparente | Largeur | Hauteur | Pied (décalage) | Verdict |
|---|---|---|---|---|---|---|
| ferme | 1024×1024 | oui | 92 % | 70 % | -2.8 % | trop large (> 75 %) |
| maison | 1024×1024 | oui | 68 % | 67 % | -1.6 % | ok |
| marche | 1024×1024 | oui | 89 % | 75 % | +2.4 % | trop large (> 75 %) |
| temple | 1024×1024 | oui | 76 % | 81 % | +2.3 % | trop large (> 75 %) |
| tente | 1024×1024 | oui | 63 % | 67 % | +1.3 % | ok |
| villa | 1024×1024 | oui | 94 % | 77 % | -5.5 % | trop large (> 75 %), pied décalé |
| herbe | 1024×1024 | oui | 84 % | 58 % | +0.1 % | sol (largeur non jugée) |
| route | 1024×1024 | oui | 90 % | 57 % | +0.0 % | sol (largeur non jugée) |

### Observations (avis de Claude, la décision reste à Max)
- **Style :** cohérent sur les 8 images (peint, lisse, lumière chaude en haut à gauche,
  sable et terre cuite).
- **Emprise :** maison et tente dans la cible ; temple juste au-dessus (socle à
  marches) ; ferme, marché et villa sont des petits domaines (champ et clôture,
  étals et dallage, jardin et cyprès) qui ne tiennent pas dans une case.
- **Sol :** herbe et route sont des dalles avec épaisseur (tranche de terre sous
  l'herbe, bord épais de la route), et plus « rondes » qu'un losange 2:1
  (rapport largeur/hauteur ≈ 1,5 au lieu de 2). Elles ne se raccorderaient pas.

### Décision de Max
- **Style validé, à recadrer** (2026-11-05) : ferme, marché, villa et temple à regénérer plus compacts (1 case) ; le sol sera dessiné par le code ou regénéré plat. Recopié dans `ROADMAP.md` (🔸 P4) et `STYLE.md`.

## Tour 3 — 2026-11-06 : trois styles, une seule maison
- Images générées par Max (GPT Image 2.5 Flare, 1:1, Low, transparent), données à Claude
  dans la conversation. Crédits dépensés : non connus de Claude.
- Même bloc commun « 1 case, sans socle ni sol », trois blocs de style, objet : une maison.
- Contrôle : `traiter_sprites.py` (cible 55 à 75 % de large).

| Style | Largeur | Hauteur | Pied (décalage) | Verdict |
|---|---|---|---|---|
| A papier / feutre | 69 % | 84 % | -4,1 % | ok (pied presque à la limite) |
| B gravure | 66 % | 85 % | +0,8 % | ok |
| C argile | 67 % | 81 % | +2,0 % | ok |

### Observations (avis de Claude)
- Le bloc commun a **réglé le problème d'emprise** du tour 1 (toutes dans la cible).
- **B gravure** : la plus identifiable, la plus lisible à 130 px (contour noir), et la seule
  dont le sol pourra être reproduit par le code (aplats + contour). Retenue.
- A papier : très joli mais style « cosy » courant. C argile : lisible mais « jeu pour enfants ».
- Aucune ne faisait « antique » : cheminée, volets, auvent d'un village italien moderne.

## Tour 3b — 2026-11-06 : la maison, dans le royaume des morts
- Décision de Max : **quitter Rome**, faire le **royaume des morts** (`THEME_MORTS.md`).

| Version | Largeur | Hauteur | Pied (décalage) | Verdict |
|---|---|---|---|---|
| morts v1 « colonnes » (fronton à trident, frise grecque) | 70 % | 87 % | +1,6 % | ok, mais reste de l'architecture antique |
| morts v2 « os » (côtes en os sur ardoise, porte turquoise) | 80 % | 87 % | +0,1 % | **trop large** (> 75 %) |

### Observations (avis de Claude)
- v1 : plus lisible à 130 px, mais colonnes + fronton + frise = Grèce antique. Écartée du style.
- v2 : la plus riche en ambiance (os, ardoise, flamme turquoise), toit en demi-cylindre qui
  déborde des murs et élargit la silhouette ; toit trop sombre en petit. À recadrer :
  toit qui ne dépasse pas des murs, ardoise **claire**, côtes d'os posées à plat.
- Le trident du fronton de v1 est un symbole de Poséidon, pas des morts : à ne pas reprendre.

### Décision de Max
- **Style validé : gravure du royaume des morts** (2026-11-06). Image de référence de
  trait et de palette : `assets_ia/valides/reference_maison_os.png` (v2, à recadrer).
- Prochaine étape : **tour 4** (maison recadrée, temple, marché, ferme), voir
  `BRIEF_SCENARIO.md`. Copié dans `STYLE.md` §9 et `ROADMAP.md`.
