# G3 — Bâtiments : plan de réalisation

> **Pour les agents :** superpowers:executing-plans, tâche par tâche.

**But :** nouvelles silhouettes (7 bâtiments) et 7 variantes, générées avec Scenario, intégrées au jeu.
**Conception :** `docs/superpowers/specs/2026-11-07-g3-batiments-design.md`.

## Contraintes globales
- Rien dans `sim/` ni `data/`. Simulation identique, perf < 10 ms, tous les tests.
- Scenario par le connecteur MCP : modèle `model_openai-gpt-image-2-5-flare`, qualité low,
  1024×1024, fond transparent ; prompt = `commun` + `style` + objet (`prompts_gravure.json`).
- **Plafond dur : 45 images / 90 crédits** ; compteur tenu dans `JOURNAL_G3.md` et vérifié
  avec l'outil `usage` après chaque lot (départ : 136 crédits consommés).
- **Arrêt obligatoire** après la planche (tâche 3) : Max choisit. Rien n'est intégré avant.
- Commits en français + `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

### Tâche 1 : prompts
- Ajouter dans `godot/outils/prompts_gravure.json` (section `objets`) les 14 descriptions :
  `ecole`, `forum`, `vigiles`, `temple`, `grandTemple`, `arene`, `odeon` (remplacent les
  anciennes, anciennes gardées sous `<nom>_ancien`) et `fontaine_2`, `bassin_2`,
  `petitAutel_2`, `temple_2`, `thermes_2`, `ecole_2`, `theatre_2`.
- Vérifier chaque prompt complet avec `scenario_generer.py --dry-run`.

### Tâche 2 : génération (28 images)
- 2 images par objet, téléchargées dans `assets_ia/g3/<objet>_a.png` / `_b.png`.
- `traiter_sprites.py` sur le dossier : tableau largeur / hauteur / pied ; une image hors
  cible (largeur < 55 % ou > 75 %) compte comme ratée et peut être refaite (3e essai).

### Tâche 3 : planche et choix de Max — ARRÊT
- Planche à la taille du jeu : pour chaque objet, l'image actuelle puis les propositions.
- Présenter à Max, attendre son choix (une image par objet, ou « aucune » / « refaire »).

### Tâche 4 : intégration
- Copier les images choisies sous leur nom final dans `assets_ia/proposes/` (anciennes
  renommées `<nom>_avant_g3.png`), lancer `preparer_sprites.py` (adapté si besoin aux `_2`).
- `Affichage.VARIANTES` : ajouter les variantes retenues ; tests `test_variantes.gd` /
  `test_images.gd` adaptés (chaque variante déclarée a son image).
- `CREDITS.md`, `PROMPTS_IMAGES.md` mis à jour.

### Tâche 5 : vérification
- Tests, `--quit`, simulation identique, `mesure_perf.gd`.
- Captures `capture_belle_ville.gd` dans `docs/apercu/g3_apres/` (avant = `g1_apres/`).
- `JOURNAL_G3.md`, `STYLE.md` §13 ; relecture par un relecteur indépendant ; ne pas cocher
  G3 avant l'accord de Max.
