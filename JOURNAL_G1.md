# Journal — G1 « moins de cubes » (2026-11-07, branche `pc-gravure`)

Conception : `docs/superpowers/specs/2026-11-07-moins-de-cubes-design.md` ;
plan : `docs/superpowers/plans/2026-11-07-g1-moins-de-cubes.md`. Résumé du rendu : `STYLE.md` §11.
Captures : `docs/apercu/g1_avant/` et `docs/apercu/g1_apres/`.

## Mesures
- Tests GUT : 434 → **459**, tous passent.
- Joueur automatique (`outils/simuler_partie.gd`) : sortie **identique** avant / après.
- Carte pleine (`outils/mesure_perf.gd`, 912 cases bâties) : 5,54 ms → **5,18 ms** par image.
  (Un premier essai à 14,6 ms : la tache de terre au pied des bâtiments était redessinée avec
  eux ; elle est maintenant cuite avec le sol.)

## Décisions prises en cours de route
- L'outil de captures met le jeu en pause (sinon les maisons perdaient leurs niveaux pendant
  la capture) et dézoome à fond pour la vue large.
- Le contour noir ne reste qu'au bord de la carte.

## À regarder par Max
- La ville de l'outil de captures est surtout faite de maisons riches : l'effet « quartier
  pauvre aéré » s'y voit peu. En jeu, un quartier d'abris de brume le montre mieux.
- Les teintes (sable, terre retournée, fleuve) sont des premiers réglages, faciles à changer
  dans `godot/game/affichage.gd`.
