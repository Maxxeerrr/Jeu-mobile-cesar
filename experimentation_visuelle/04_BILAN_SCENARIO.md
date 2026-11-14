# 04 — Bilan Scenario

Mission du 12 novembre 2026. Toutes les images sont dans `scenario/`. Le détail ligne par ligne
est dans `scenario/REGISTRE.md`.

## Le budget

| | Crédits |
|---|---|
| Budget au début (ton chiffre) | 1 119 |
| Compteur Scenario avant la mission | 381 consommés sur la période (1 500 − 381 = 1 119 : conforme) |
| Plafond de la mission | 250 |
| **Consommés pendant la mission** | **93** |
| Compteur Scenario après la mission | 474 (**vérifié** sur le connecteur, pas estimé) |
| **Restants** | **1 026** |
| Marge sous le plafond | 157 |

Le connecteur ne donne pas directement les crédits restants (il répond « illimité »). Je les
déduis du compteur de consommation et des 1 500 crédits de la période, qui collent à ton chiffre.

## Ce que le connecteur sait faire (vérifié, pas supposé)

| Capacité | Disponible ? | Détail relevé |
|---|---|---|
| Générer une image depuis un texte | Oui | Modèles GPT Image 2.5 « Flare » (rapide) et « Sunburst » (plus précis), même prix |
| Plusieurs variantes d'un même texte | Oui | 1 à 10 images par appel ; le prix se multiplie |
| Images de référence | Oui | Jusqu'à 16 ; **font monter le prix** ; non essayé cette nuit |
| Retouche d'une zone (masque) | Oui | Avec un PNG à transparence ; non essayé |
| Fond transparent | Oui | Sur Flare et Sunburst ; utilisé pour tous les bâtiments |
| Dimensions | 16 à 3 840 pixels, par pas de 16 | Utilisé : 1024 × 1024, 1536 × 1024, 1536 × 864 |
| Qualités et prix (1024 × 1024) | basse 2 · moyenne 3 · haute 12 · très haute 20 · maximale 45 | Moyenne et haute **relevées à blanc** avant de payer |
| Estimation avant de payer | Oui | Chaque réglage a été chiffré à blanc d'abord |
| Formats d'export | PNG, JPG, WebP, AVIF, TIFF | Utilisé : PNG |
| Entraîner un modèle à notre style | Oui (outil présent) | **Non essayé : coût inconnu.** C'est la piste pour tenir le style sur 45 bâtiments |
| Agrandir, détourer, vidéo, 3D, son | Oui (outils présents) | Non utilisés |

Limites rencontrées :
- **Deux images à la fois** au plus (forfait de base). Une troisième demande est refusée, sans frais.
- **Téléchargement** : les réglages du projet interdisent `curl`. J'ai utilisé l'outil prévu par
  le projet, `godot/outils/telecharger_scenario.py`, qui n'accepte que le serveur de Scenario.
- Chaque demande part d'un texte : le connecteur ne « voit » pas le jeu. Le style tient par le
  texte commun, pas par un modèle entraîné.

## Ce qui a été généré

16 images, **aucune à refaire**. Les prix sont ceux facturés.

| Lot | Fichier | Réglage | Coût | Nature |
|---|---|---|---|---|
| Ville, direction A | `A_ville_estampe_royale.png` | 1536 × 1024, haute | 12 | Référence artistique |
| Ville, direction B | `B_ville_necropole_peinte.png` | idem | 12 | Référence artistique |
| Ville, direction C | `C_ville_cite_d_albatre.png` | idem | 12 | Référence artistique |
| Habitation, rang 2 | `bat_tombe_maison.png` | 1024², transparent, moyenne | 3 | Asset expérimental |
| Habitation, rang 3 | `bat_caveau.png` | idem | 3 | Asset expérimental |
| Habitation, rang 4 | `bat_mausolee.png` | idem | 3 | Asset expérimental |
| Palais (4 variantes) | `bat_palais_fleches`, `_columbarium`, `_reliquaire`, `_degres` | idem | 12 | Assets expérimentaux |
| Service | `bat_bains.png` | idem | 3 | Asset expérimental |
| Production | `bat_jardin.png` | idem | 3 | Asset expérimental **à adapter** (trop large) |
| Colosse, six étapes | `colosse_six_etapes.png` | 1536 × 1024, transparent, haute | 12 | Planche de recherche |
| Décor, six objets | `decor_petits_objets.png` | 1536 × 1024, transparent, moyenne | 3 | Planche, découpée en assets expérimentaux |
| Décor, quatre ruines | `decor_ruines.png` | idem | 3 | Planche, découpée en assets expérimentaux |
| Interface | `interface_hud_et_fenetre.png` | 1536 × 864, haute | 12 | Concept |
| **Total** | | | **93** | |

Les fichiers `controle_*.jpg` sont des planches de vérification faites sur le PC (gratuites).

## Les trois villes : ce qu'elles montrent

| Image | Ce qui marche | Ce qui ne marche pas |
|---|---|---|
| **A. Estampe royale** | Reconnaissable tout de suite. Rues sombres bordées de lampes, files d'âmes, dômes vert-de-gris, Colosse doré seul objet en or. Les bâtiments restent de petits volumes simples : **proche de ce que le jeu peut afficher** | Elle triche encore un peu : quelques bâtiments de 2 × 2 cases et des terrasses |
| **B. Nécropole peinte** | La plus spectaculaire. C'est ta référence | Ponts, falaises, cathédrales de 20 cases : rien de cela ne tient sur une case. Style déjà vu partout |
| **C. Cité d'albâtre** | La plus originale, très élégante | Colonnes et frontons (l'Antiquité, que tu as écartée). Sortie en rendu réaliste et non en lavis : le style demandé n'a pas tenu. Aucune couleur du jeu actuel |

Mon avis après les avoir vues : A confirme la recommandation de `03_DIRECTIONS_ARTISTIQUES.md`.
C'est la seule dont le prototype a pu reprendre l'image presque telle quelle.

## Contrôle technique des bâtiments

Mêmes mesures que `STYLE.md` §5 (cible : largeur 55 à 75 % de l'image, hauteur 95 % au plus, pied centré).

| Image | Largeur | Hauteur | Décalage du pied | Verdict |
|---|---|---|---|---|
| `bat_tombe_maison` | 67 % | 79 % | 0,0 % | Dans la cible |
| `bat_caveau` | 68 % | 88 % | +0,1 % | Dans la cible |
| `bat_mausolee` | 61 % | 94 % | 0,0 % | Dans la cible |
| `bat_palais_degres` | 64 % | 96 % | 0,0 % | Dans la cible (hauteur à la limite) |
| `bat_palais_reliquaire` | 70 % | 98 % | 0,0 % | Hauteur un peu forte : recadré par l'outil |
| `bat_palais_fleches` | 38 % | 95 % | 0,0 % | Tour : limitée par la hauteur, comme les tours actuelles |
| `bat_palais_columbarium` | 38 % | 93 % | 0,0 % | Tour, idem |
| `bat_bains` | 53 % | 95 % | 0,0 % | Un peu étroit, acceptable |
| `bat_jardin` | **90 %** | 81 % | 0,0 % | **Trop large** selon la règle ; recadré par l'outil, à regénérer pour le jeu |

- Toutes ont un vrai fond transparent, une vue isométrique 2:1 et la façade à droite-avant.
- Aucune n'a été essayée **dans le jeu**. Elles sont recadrées (`outils/preparer_prototype.py`) en
  512 × 512 et en 256 × 256, la taille du jeu, puis affichées dans le prototype avec la règle
  d'échelle du jeu. « Intégrable » reste donc à vérifier.

## Défauts connus des images

- **Colosse** : les six étapes sont très proches, mais la statue de l'étape 5 est un peu plus
  grande que celle de l'étape 6, et l'étape 3 est décalée. Pour le jeu, il faudra partir de la
  statue finale, pas générer six statues. J'ai essayé une découpe simple (couper la statue par une
  ligne horizontale) : **raté**, car en vue isométrique la statue recouvre le dessus du socle.
  La bonne voie est la retouche par masque de Scenario (non essayée) ou un échafaudage dessiné devant.
- **Interface** : tous les textes français sont justes. Mais l'image contient des crânes (cachet,
  icône de l'oubli) et un temple à colonnes pour « Base », que `STYLE.md` interdit. C'est un concept
  de mise en page, pas un modèle à recopier.
- **Jardin** : trop large (voir plus haut).

## Les textes utilisés

Bloc commun (repris de `PROMPTS_IMAGES.md`, validé le 6 novembre) puis bloc de style nouveau :

```
Linocut print style, bold dark ink outlines, flat limited colors (bone white stone, cream, slate grey,
charcoal, verdigris green oxidized copper), visible carved hatching texture, slightly imperfect
hand-printed look. Funerary monumental architecture of a realm of the dead: old, grand, slightly absurd.
Light from the upper left, main facade facing front-right. The roof does not overhang the walls.
No classical columns, no pediment, no chimney, no skulls, no terracotta, no cast shadow on the ground.
```

Deux règles ajoutées par rapport au style actuel : **toits en cuivre vert-de-gris**, et
**fenêtres ambre pour les habitations** (le turquoise reste aux services).
Aucun nom du jeu ni de personne n'a été envoyé à Scenario.

## Ce que je retiens pour la suite

1. **3 crédits par bâtiment** en qualité moyenne suffisent : le rendu est plus net que les images
   actuelles (faites en qualité basse).
2. Refaire les 45 bâtiments coûterait environ **135 crédits**, 200 avec les reprises. Les 1 026
   crédits restants couvrent largement toute la refonte.
3. Le style tient d'une image à l'autre **par le texte seul** : 16 images, 16 cohérentes.
4. Les planches (plusieurs objets dans une image) divisent le prix du décor par quatre à six.
5. À ne pas faire sans toi : entraîner un modèle (coût inconnu).
