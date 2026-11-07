# Conception — G4 « Ambiances » (glow up n°2, chantier 4)

*Écrit le 2026-11-07, branche `pc-gravure`. Proposition de Claude ; Max : « il faut des jeux de
lumière » (lumière qui change), le reste validé.*

## Intention
Donner au royaume des morts une atmosphère vivante : un horizon au lieu du vide, une lumière
qui change au fil de l'année, une météo rare, et de petits signes de vie.

## Non-objectifs
- Aucune règle ne change ; `sim/` et `data/` ne bougent pas ; simulation identique.
- Aucun hasard de la simulation n'est utilisé : le décor a son propre hasard, tiré de la date
  (même date → même météo), sinon la partie changerait.
- Pas de son (G5), pas d'image Scenario.

## Anti-objectifs
- Une lumière qui empêche de lire la ville (bâtiments, chemins, alertes).
- Une météo qu'on confond avec un imprévu (G2).
- Une carte qui rame (référence 5,35 ms, carte pleine ; limite 10 ms).
- L'interface (barres, fiches) teintée par la lumière du monde.

## Ce qui est décidé
1. **Horizon** : fond en dégradé profond (plus de noir uni), aurore turquoise et violette qui
   ondule lentement au loin, âmes lointaines qui scintillent ; **cascade du fleuve** là où il
   touche le bord de la carte (chute laiteuse qui se perd dans le vide, brume au pied).
2. **Lumière de l'année (« marées de brume »)**, qui glisse en continu d'un mois à l'autre :
   - mois 1-3 *brume claire* (lumière pâle, un peu laiteuse) ;
   - mois 4-6 *crépuscule* (chaude, légèrement violette) ;
   - mois 7-9 *nuit des âmes* (la plus sombre ; les lueurs turquoise des bâtiments, des âmes et
     du fleuve ressortent fortement) ;
   - mois 10-12 *aube pâle* (froide, bleutée).
   Écart de luminosité doux (≈ 15 % au plus) ; les lueurs compensent dans le sombre. Avance avec
   le mois de jeu (figée en pause).
3. **Météo** (décor, rare : ≈ 1 mois sur 4) : pluie de cendres pâles, brume épaisse qui roule,
   éclairs turquoise silencieux sur l'horizon, averse de petits cristaux. Jamais un mois où un
   imprévu est montré.
4. **Vie** : une **barque de passeur** avec sa lanterne glisse de temps en temps sur le fleuve ;
   **les âmes arrivent du ciel** : quand la population augmente, des lueurs descendent vers les
   maisons (au plus 12 à la fois).

## Vérification
Captures des quatre lumières et des quatre météos (outil dédié), captures de la ville ; tests
des fonctions pures (lumière selon le mois, choix de la météo, nombre d'âmes qui arrivent) ;
simulation identique ; perf.
