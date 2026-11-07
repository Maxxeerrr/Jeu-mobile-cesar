# Aperçu du jeu

Captures du jeu **sur la branche `pc-gravure`**, d'une ville composée par un outil
(`godot/outils/capture_belle_ville.gd`, jeu en pause), en 1920 × 1080 : vue large, moyenne,
rapprochée, et (depuis G1) pendant la pose d'un puits.

- `01_…` à `03_…` (racine) : nuit du 6 au 7 novembre 2026 (les trois vues étaient identiques :
  l'outil zoomait déjà au maximum, corrigé en G1).
- `g1_avant/` et `g1_apres/` : le chantier G1 « moins de cubes » (2026-11-07), avant / après.
- `g3_apres/` : le chantier G3 « bâtiments » (2026-11-07), mêmes vues que `g1_apres/`.
- `g4/` : le chantier G4 « ambiances » (lumières, météos, barque, âmes qui arrivent ; outil `godot/outils/capture_ambiances.gd`).
- `g2/` : le chantier G2 « aléas » (2026-11-07), chaque imprévu étape par étape
  (outil `godot/outils/capture_aleas.gd`, même façon de le lancer).

Pour les refaire : depuis `godot/`, avec une fenêtre (pas en `--headless`) :

```
Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_belle_ville.gd -- ../docs/apercu/<dossier>
```

Les sprites de bâtiments sont des **propositions** à valider par Max (`JOURNAL_NUIT_2.md`).
