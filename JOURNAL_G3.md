# Journal — G3 « bâtiments » (2026-11-07, branche `pc-gravure`)

Conception : `docs/superpowers/specs/2026-11-07-g3-batiments-design.md` ; plan :
`docs/superpowers/plans/2026-11-07-g3-batiments.md`. Rendu : `STYLE.md` §13.

## Scenario
- 14 générations de 2 images (GPT Image 2.5 Flare, low, 1024², transparent) : **28 images,
  42 crédits** (3 crédits par lot de 2). Consommation totale du mois : environ 178 / 600.
- L'offre « basic » ne lance que 2 générations à la fois.
- Téléchargement : `godot/outils/telecharger_scenario.py` (n'accepte que cdn.cloud.scenario.com),
  autorisé par une règle locale de Max (`.claude/settings.local.json`).
- Planche : `assets_ia/g3/_planche.png` (hors git, comme les 28 propositions). Choix de Max :
  les recommandations de Claude (ecole A, forum B, vigiles B, temple B, grandTemple B, arene B,
  odeon B, fontaine_2 A, bassin_2 B, petitAutel_2 A, temple_2 A, thermes_2 B, ecole_2 B, theatre_2 A).

## Mesures
- Tests : **486**, tous passent. Simulation identique. Carte pleine : 5,35 ms par image.
- Captures : `docs/apercu/g3_apres/`.

## À regarder par Max
- `vigiles_2` (l'ancienne variante, en forme de maison) reste : le poste des gardiens a donc une
  tour et une maison. À remplacer par une 2e tour si ça gêne (3 crédits).
