# G4 — Ambiances : plan de réalisation

> **Pour les agents :** superpowers:executing-plans, tâche par tâche, TDD.

**Conception :** `docs/superpowers/specs/2026-11-07-g4-ambiances-design.md`.

## Contraintes globales
- Rien dans `sim/` ni `data/` ; simulation identique ; `mesure_perf.gd` < 10 ms ; tous les tests.
- Hasard du décor : `RandomNumberGenerator` à graine tirée de la date (`hash(an, mois)`), jamais
  `scene.hasard` (celui de la simulation).
- L'interface ne doit pas être teintée : la lumière s'applique au monde seulement
  (`CanvasModulate` dans le même canevas que la carte, ou `modulate` du nœud de la carte).
- Commits en français + `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

### Tâche 1 : la lumière de l'année
- `game/lumiere_du_royaume.gd` (`class_name LumiereDuRoyaume`, RefCounted) :
  `static func teinte(mois_de_l_annee: float) -> Color` (mois 1..13 continu, 13 = 1 de l'an suivant ;
  points clés au milieu de chaque saison, interpolation douce) et
  `static func force_des_lueurs(mois_de_l_annee: float) -> float` (1,0 en brume claire → ~1,6 en nuit des âmes).
- Appliquée chaque image à la carte (teinte du monde, lueurs, halo des âmes) à partir de la date
  et de `effets.avancement_du_mois`.
- Tests : luminance de la nuit < luminance de la brume claire, écart ≤ 15 % ; continuité (pas de
  saut entre 12,99 et 1,0) ; lueurs plus fortes la nuit ; l'interface n'est pas teintée.

### Tâche 2 : horizon et cascade
- `game/horizon.gd` (fond derrière la carte : dégradé, aurore animée par shader, âmes lointaines).
- Cascade : pour chaque case d'eau au bord de la carte (côtés visibles du bas), une chute laiteuse
  animée sous le bord de la falaise, brume au pied. Fonction pure testée :
  `cases_de_cascade(carte) -> Array[Vector2i]`.

### Tâche 3 : météo
- `game/meteo.gd` : `static func meteo_du_mois(an, mois, imprevu_montre: bool) -> String`
  ("" | "cendres" | "brume" | "eclairs" | "cristaux"), ≈ 1 mois sur 4, "" si un imprévu est montré.
- Effets : particules (cendres, cristaux), voile de brume renforcé, éclairs = flash bref de
  l'horizon + trait lumineux lointain.
- Tests : déterministe pour une date ; jamais avec un imprévu ; fréquence entre 15 et 35 % sur 100 ans.

### Tâche 4 : barque du passeur et âmes qui arrivent
- `game/passeur.gd` : une barque suit le fleuve (chemin calculé sur les cases d'eau), passe toutes
  les 40 à 90 s. Test : son chemin ne quitte pas l'eau.
- Âmes qui arrivent : quand la population augmente au rafraîchissement, `min(12, gain / 5)` lueurs
  descendent du haut de l'écran vers des maisons occupées. Tests : nombre borné, rien quand la
  population baisse.

### Tâche 5 : vérification
- Outil `outils/capture_ambiances.gd` : 4 lumières (mois 2, 5, 8, 11) et 4 météos, plus la
  cascade et la barque ; captures dans `docs/apercu/g4/`.
- Tests, `--quit`, simulation identique, perf ; `STYLE.md` §14, `JOURNAL_G4.md` ; relecture
  indépendante ; ne pas cocher G4 avant l'accord de Max.
