# Journal — G4 « ambiances » (2026-11-07, branche `pc-gravure`)

Conception : `docs/superpowers/specs/2026-11-07-g4-ambiances-design.md` ; plan :
`docs/superpowers/plans/2026-11-07-g4-ambiances.md`. Rendu : `STYLE.md` §14.
Captures : `docs/apercu/g4/` (outil `godot/outils/capture_ambiances.gd`).

## Décisions et corrections en cours de route
- La cascade faisait une colonne par case : les chutes voisines sont fusionnées en une seule.
- La pluie (cendres, cristaux) ne suivait pas la carte (`local_coords`) et était trop fine :
  corrigée, plus de flocons, plus gros.
- La barque était trop petite et sa coque illisible : redessinée (amande aplatie, ×1,8).
- Les âmes qui arrivent sont plus lumineuses et partent plus tôt.

## Mesures
- Tests : **508**, tous passent. Simulation identique.
- Vitesse : la machine était plus chargée que le matin. Mesurée le même soir, la version
  d'avant G4 fait 8,4 à 9,7 ms par image, G4 8,3 à 8,6 ms : pas de perte due à G4 (< 10 ms).
  Avec cendres : 9,6 ms ; avec cristaux : 8,3 ms.
