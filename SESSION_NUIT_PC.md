# SESSION_NUIT_PC.md — Session autonome : pivot du jeu vers le PC

> À poser à la racine du dépôt. Écrit le 2026-11-05 pour une session Claude Code
> qui travaille **seule** pendant plusieurs heures. Max n'est pas là : personne
> ne répond aux questions.

## 0. Autorisation et règles du mode autonome

Max a validé ce plan à l'avance. **Pour cette session uniquement**, ce document
remplace trois règles de `CLAUDE.md` :

- règle 1 (une seule tâche par session) → tu enchaînes **P0, P1, P2, P3** puis la
  préparation de P4, dans cet ordre, et rien d'autre ;
- règle 3 (plan d'abord, attendre la validation) → le plan est celui-ci ; tu le
  suis sans attendre ;
- règle 7 (mobile d'abord) → le jeu devient **PC d'abord** (voir §1).

**Toutes les autres règles de `CLAUDE.md` restent en vigueur** : hors périmètre
= `TODO.md`, pas de nouvelle dépendance, `REGLES.md` fait foi, aucun nom ni image
de Caesar III, GDScript typé, explications en français simple.

### Comportement quand personne ne répond
1. **Ne pose aucune question.** Si un détail manque, prends l'option la plus
   prudente et la plus facile à défaire, et note-la dans `JOURNAL_NUIT.md`
   (rubrique « Décisions prises sans Max »).
2. **Trois essais maximum** par problème. Au-delà : annule les changements non
   commités de la phase (`git restore`), écris « BLOQUÉ » et la raison dans le
   journal, puis **arrête tout** (les phases se suivent, ne saute pas par-dessus).
3. **Un seul fil de travail.** Pas de sous-agents en parallèle sur les mêmes
   fichiers.
4. **Si ton contexte est compacté** : relis ce fichier et `JOURNAL_NUIT.md` avant
   de continuer. Le journal fait foi pour savoir où tu en es.

### Garde-fous (interdits pendant la nuit)
- Travailler ou committer sur `main`. Pousser sur `main`. `push --force`.
  `git reset --hard`, `git clean`, `rm -rf`.
- Modifier `godot/sim/`, `godot/data/` (sauf commentaires), `REGLES.md`,
  `godot/addons/`.
- Modifier `godot/tests/` : seulement si un test casse **uniquement** à cause
  d'une constante d'affichage ou d'un geste tactile remplacé, et alors au
  minimum, en le notant dans le journal. Jamais pour « faire passer » un test
  qui détecte une vraie régression.
- Ajouter une dépendance, un addon, utiliser le réseau, générer des images,
  dépenser de l'argent, appeler un service externe.
- Supprimer un fichier, sauf du code strictement tactile devenu inutile **et**
  isolé (sinon laisse-le et note-le dans `TODO.md`).
- Toucher à l'export Android existant : le preset reste tel quel.

### Avant chaque commit (obligatoire)
1. Tests GUT : `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
   (depuis `godot/`). **Tout doit passer.** Référence au départ : 225 tests.
2. `$G --headless --quit` sans erreur ni avertissement nouveau.
3. Commit sur la branche `pc`, message en français, une phase = un commit au moins.
4. `git push -u origin pc` (branche `pc` uniquement).
5. Ajouter l'entrée de la phase dans `JOURNAL_NUIT.md`.

(`$G` = `C:\Godot\Godot_v4.7.1-stable_win64_console.exe`, voir `CLAUDE.md`.)

## 1. Décisions déjà prises (ne les rouvre pas)

| Sujet | Décision |
|---|---|
| Plateforme | **Windows PC.** Android n'est plus maintenu (preset conservé, étiquette `mobile-final` pour retrouver l'état mobile). |
| Résolution | Base logique **1920 × 1080**. Fenêtre redimensionnable, démarre en 1280 × 720, plein écran possible (F11). Minimum 1280 × 720. |
| Rendu | `gl_compatibility` (2D, large compatibilité). Retirer la fonctionnalité « Mobile » et l'orientation paysage forcée. |
| Filtre des images | **Ne pas toucher** (reste « nearest » : les 27 images 32×32 sont du pixel art jusqu'à P6). Taille de case et sprites inchangés. |
| Vue | Inchangée (fausse 3/4). L'isométrie viendra en P5, **pas cette nuit**. |
| Souris | Clic gauche = action. Clic droit = annuler / désélectionner. Glisser avec clic droit ou clic molette = déplacer la carte. Molette = zoom autour du curseur. |
| Clavier | Flèches **et** touches physiques WASD (= ZQSD sur AZERTY) : déplacer. `+` / `-` : zoom. Espace : pause. `1` : ×1. `2` : ×2. Échap : annuler / fermer le panneau ouvert. F11 : plein écran. Ctrl+Z : « Retour ». |
| Poser un bâtiment | Plus de bouton « Valider » : un aperçu suit le curseur (vert/rouge), **un clic pose**. L'annulation « Retour » existante reste. |
| Tracer (routes, parcelles) | Plus de bouton « Tracer » : pour un bâtiment traçable, **glisser avec le clic gauche** trace (ligne ou rectangle comme aujourd'hui) ; un simple clic pose une case. |
| Survol | Autorisé (la règle « aucune action ne dépend du survol » disparaît), mais **toute action reste faisable au clic**. |
| Textes | « touchez » → « cliquez », « doigt » → « souris » dans l'aide et le tutoriel. |

## 2. Phases

### P0 — Cadrage (documents seulement)
**But :** repartir proprement et documenter.
1. Tu dois déjà être sur la branche `pc` (elle contient ce brief et
   `.claude/settings.json`) ; vérifie avec `git branch` et `git status` (propre).
   Si tu n'y es pas : `git switch pc`, jamais de travail sur `main`. Étiqueter l'état
   mobile : `git tag mobile-final origin/main`, puis `git push origin mobile-final`.
2. Lancer les tests : noter dans le journal le nombre de tests et d'éventuels échecs
   **avant** tout changement.
3. `CLAUDE.md` : titre « City-builder romain sur PC (Windows), inspiré de Caesar III » ;
   règle 7 devient « **PC d'abord** : écran 16:9 (1920×1080 de base), souris + clavier,
   toute action faisable au clic ; le survol est permis pour informer, jamais pour agir » ;
   remplacer « Export Android » par « Export Windows » dans la pile et les commandes
   (`$G --headless --export-debug "Windows Desktop" ../builds/jeu.exe`) ; garder la
   commande Android en note « ancien, non maintenu ».
4. `README.md`, `REPRISE.md` : ajouter un court paragraphe « Pivot PC en cours
   (branche `pc`) ». `REPRISE.md` est en retard (il annonce S10.3 comme prochaine
   session) : corrige son état d'après `ROADMAP.md`, `TODO.md` et `git log`, sans
   rien inventer. `ROADMAP.md` : ajouter une section « Pivot PC (P0 à P6) » avec le
   tableau du §3 de ce document, P0 cochée, et marquer **S16 — Appli Android** comme
   « mise de côté, remplacée par le pivot PC » (ne pas la supprimer).
   Les deux checkpoints 🔸 existants ont leur « Décision » remplie : la règle 9 ne
   bloque donc pas P0 à P3.
5. Créer `JOURNAL_NUIT.md` (format en §4).

**Terminé quand :** seuls des `.md` ont changé, les tests sont identiques à la référence.

### P1 — Projet PC
**But :** le jeu se lance et s'affiche correctement en 1920×1080 et 1280×720, avec
**la même mise en page qu'aujourd'hui** (rien de redessiné, tout est agrandi).
1. `godot/project.godot` : mettre les réglages du §1 (résolution de base, fenêtre,
   étirement `canvas_items`, rendu, fonctionnalités). Ne pas toucher au filtre.
2. L'interface a été dessinée pour 640×360. Introduire **une seule constante**
   d'échelle de l'interface dans `game/affichage.gd` (valeur initiale 3,0) et
   l'appliquer à toutes les tailles d'interface (textes, hauteurs de barres, marges,
   tailles de zones à cliquer…). Aucun nombre « magique » de taille ne doit rester
   dans `game/` : `grep` pour le vérifier. La taille des cases de la carte et le
   zoom suivent la même échelle pour que la carte garde la même apparence.
3. Ajouter un preset d'export « Windows Desktop » dans `export_presets.cfg`
   (sans toucher à « Android »). Essayer l'export debug vers `../builds/jeu.exe`.
   **S'il échoue parce que les modèles d'export Windows ne sont pas installés**,
   note-le dans le journal et continue : ce n'est pas bloquant.
4. `outils/capture.gd` : capturer à 1920×1080 puis 1280×720 dans
   `godot/captures_pc/` (dossier à ajouter à `.gitignore`).

**Terminé quand :** tests verts, captures OK aux deux tailles (écran titre, ville,
menu ouvert), mise en page identique à avant. Les captures sont listées dans le journal.

### P2 — Souris et clavier
**But :** le jeu se joue à la souris et au clavier selon le §1.
- Fichiers probables : `game/scene_jeu.gd` (gestion des évènements, actuellement
  « un doigt » avec la souris émulée), `game/commandes_de_camera.gd`,
  `game/barre_de_construction.gd`, `game/bouton.gd`.
- La souris est déjà traitée comme un doigt : **ne casse pas ce chemin avant que le
  nouveau fonctionne**. Remplace progressivement, puis retire le code strictement
  tactile (pincer, doigts multiples) seulement s'il est isolé.
- Définir les raccourcis comme des **actions nommées** (carte d'entrées Godot ou
  code), avec les touches **physiques** pour que WASD fonctionne en AZERTY.
- Adapter `outils/capture.gd` : il simule aujourd'hui des doigts ; il doit simuler
  clics, glissés, molette et touches, et rejouer le scénario : ouvrir une catégorie,
  choisir une route, la tracer par glissé, poser une maison d'un clic, refuser une
  case occupée, déplacer la carte, zoomer, mettre en pause, faire « Retour ».
- Tests GUT : ajouter des tests sur toute fonction pure nouvelle (calcul de zoom
  autour du curseur, limites de la carte…). L'affichage lui-même se vérifie par captures.

**Terminé quand :** tests verts ; le scénario de capture passe de bout en bout ;
captures de l'aperçu qui suit le curseur (vert et rouge) et de la pose en série.

### P3 — Interface PC
**But :** une interface qui profite de l'écran large, sans changer une règle du jeu.
1. **Barre du haut sur une seule ligne** : date, deniers, habitants, blé, tribut,
   alertes d'imprévus, vitesse (pause / ×1 / ×2). Le détail (objectif, mécontentement)
   s'ouvre au survol ou au clic sur la date.
2. **Menu de construction en panneau** (bas de l'écran) : catégories, puis bâtiments
   avec **nom et coût visibles** sans rien ouvrir de plus.
3. **Infobulles** : au survol d'un bâtiment du menu (coût, effet, rayon, tirés de
   `data/`, rien d'inventé) et au survol d'une case de la carte (ce qu'il y a dessus).
   La fiche d'information détaillée reste accessible au clic droit.
4. Ajuster la constante d'échelle de l'interface pour que le texte soit confortable
   à 1920×1080 **et** 1280×720 (probablement entre 2 et 2,5 ; décide sur captures).
5. Textes de `game/aide.gd` et `game/tutoriel.gd` mis à jour (souris, clavier,
   raccourcis listés dans l'aide).

**Terminé quand :** tests verts ; captures 1920×1080 et 1280×720 montrant la barre,
le panneau, une infobulle de menu et une infobulle de carte ; le journal liste les
raccourcis réellement implémentés.

### P3 bis — Préparer P4 (documents seulement, **aucune image générée**)
1. Créer `STYLE.md` : modèle de « bible de style » à compléter par Max (angle de vue,
   direction de la lumière, palette, taille d'une case, taille des sprites, ton :
   lisse, propre, antique) avec les champs vides marqués `À DÉCIDER PAR MAX`.
2. Dans `PROMPTS_IMAGES.md`, ajouter la section « Banc d'essai P4 » : 8 images à
   tester — herbe, route, tente, maison, villa, temple, marché, ferme — avec un bloc
   de prompt commun (style lisse et peint, vue de trois quarts plongeante, fond
   transparent, aucun texte, aucun personnage, aucune référence à un jeu existant)
   et un prompt par image. Texte seulement.
3. `ROADMAP.md` : cocher P1 à P3, ajouter la fiche « 🔸 P4 — Banc d'essai du style »
   avec une ligne « Décision : » **vide** (règle 9 : la suite reste bloquée tant que
   Max ne l'a pas remplie).
4. Écrire la synthèse finale en tête de `JOURNAL_NUIT.md` (§4).
5. **Arrête-toi.** N'entame ni P4, ni P5 (isométrie), ni P6.

## 3. Tableau du pivot (à recopier dans `ROADMAP.md`)

| # | Session | Contenu |
|---|---|---|
| P0 | Cadrage | Étiquette `mobile-final`, branche `pc`, docs |
| P1 | Projet PC | Résolution, rendu, échelle de l'interface, export Windows |
| P2 | Souris et clavier | Remplacer le tactile |
| P3 | Interface PC | Barre sur une ligne, panneau de construction, infobulles, raccourcis |
| P4 | 🔸 Banc d'essai du style | 6 à 8 images par IA côte à côte ; Max décide |
| P5 | Vraie isométrie | Grille ↔ écran, ordre de profondeur, clic sur la bonne case |
| P6 | Production des images | Les 27 images + les 6 manquantes ; filtre d'image lissé |

## 4. Format de `JOURNAL_NUIT.md`

```
# Journal de la nuit — pivot PC
## Synthèse (à remplir à la fin)
- Phases terminées : …   - Bloquée : …
- Tests : X passent / Y au départ   - Commits : …
- Captures : godot/captures_pc/…
## À relire par Max (décisions prises sans lui)
- …
## Phase Pn — [titre]
- Fait : …  - Tests : …  - Commit : …  - Problèmes : …  - Idées → TODO.md : …
```
