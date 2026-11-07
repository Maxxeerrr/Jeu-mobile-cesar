# Journal — G1 « moins de cubes » (2026-11-07, branche `pc-gravure`)

Conception : `docs/superpowers/specs/2026-11-07-moins-de-cubes-design.md` ;
plan : `docs/superpowers/plans/2026-11-07-g1-moins-de-cubes.md`. Résumé du rendu : `STYLE.md` §11.
Captures : `docs/apercu/g1_avant/` et `docs/apercu/g1_apres/`.

## Mesures
- Tests GUT : 434 → **462**, tous passent.
- Joueur automatique (`outils/simuler_partie.gd`) : sortie **identique** avant / après.
- Carte pleine (`outils/mesure_perf.gd`, 912 cases bâties) : 5,54 ms → **5,0 ms** par image ; carte pleine de parcelles vides (`-- parcelles`) : **2,1 ms** (11,8 ms avant que la stèle soit cuite avec le sol).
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

## Relecture finale (relecteur indépendant) et corrections
- Le quadrillage s'éteignait pendant le tracé d'un chemin au glissé : il reste, centré sur la série.
- Deux chemins qui ne se touchent que par un coin semblaient reliés par un pont de sable : le
  shader garde maintenant chaque tache à part (le jeu ne relie les chemins qu'en 4 directions).
- La stèle des parcelles était redessinée à chaque image (11,8 ms sur une carte de parcelles) :
  elle est cuite avec le sol (2,1 ms).
- Laissés de côté (mineurs, à ton choix) : voir `TODO.md`.
