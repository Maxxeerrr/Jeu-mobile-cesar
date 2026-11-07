# Journal — G2 « aléas » (2026-11-07, branche `pc-gravure`)

Conception : `docs/superpowers/specs/2026-11-07-g2-aleas-design.md` ;
plan : `docs/superpowers/plans/2026-11-07-g2-aleas.md`. Rendu : `STYLE.md` §12.
Captures (12 étapes) : `docs/apercu/g2/`, refaites par `godot/outils/capture_aleas.gd`.

## Décisions prises en cours de route
- Les flammes du feu d'âme étaient additives : sur les façades claires elles saturaient en blanc.
  Elles sont en mélange normal, et la flamme-repère a été agrandie.
- Un jardin inondé occupe toute sa case : l'eau du fleuve, dessinée dessous, ne se voyait pas.
  Une nappe d'eau laiteuse recouvre maintenant son pied.
- Les ruines (losange noir, 20 s réelles) sont remplacées par des traces au sol en mois de jeu ;
  une révolte laisse des gravats.
- Pas de taches de moisissure peintes sur les jardins gâtés : la teinte et les spores suffisent.

## Mesures
- Tests GUT : 463 → **482**, tous passent.
- Joueur automatique : sortie **identique** à celle d'avant G1.
- Carte pleine (`mesure_perf.gd`) : **4,9 ms** par image ; année gâtée (`-- gatees`, spores sur
  tous les jardins) : **5,0 ms**.
- `mesure_perf.gd` suivait encore le calque d'inondation retiré en tâche 4 : corrigé (il suit
  maintenant le calque des traces).
