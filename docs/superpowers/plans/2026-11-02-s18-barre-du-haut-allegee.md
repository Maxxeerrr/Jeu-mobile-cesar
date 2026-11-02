# S18 — Barre du haut allégée : plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal :** une barre du haut d'une seule ligne (date · deniers · habitants/objectif · vitesse · Menu), et des pré-alertes / alertes qui ne s'affichent que lorsqu'il le faut.

**Architecture :** les conditions de pré-alerte et d'alerte sont calculées dans `godot/sim/regles_alertes.gd` (testées), à partir de règles qui existent déjà. `godot/game/` les met en mots : `barre_du_haut.gd` (une ligne + ligne d'alertes), nouveau `menu_du_jeu.gd` (Impôt, Retour, Aide, Détails du mois), `scene_jeu.gd` qui relie le tout.

**Tech Stack :** Godot 4.7.1, GDScript typé, GUT 9.7.1.

**Spec :** `docs/superpowers/specs/2026-11-02-ecran-plus-simple-design.md` (Partie 2, pré-alertes, REGLES à adapter).

## Global Constraints

- Règle n°1 (CLAUDE.md) : `sim/` sans affichage ; `game/` ne décide rien.
- **Aucune nouvelle valeur de jeu** : chaque condition reprend une règle existante.
- La police par défaut n'a pas ☰ ni ▶ : le bouton s'appelle **« Menu »** ; la vitesse s'écrit **« Pause » / « ×1 » / « ×2 »** (comme aujourd'hui).
- Tout au doigt, rien au survol. Boutons au moins aussi grands qu'aujourd'hui (`Affichage.HAUTEUR_LIGNE_BOUTONS`).
- Commandes : voir le plan S17 (`$G`, tests, `-gselect`).

## Review Focus

1. **Début de partie** (aucun bâtiment à travailleurs, trésor plein, an 1) : **aucune** pré-alerte ne s'affiche → test dans la tâche 2.
2. **Tribut l'an 1** : jamais d'avertissement (le tribut commence l'an 2) → test dans la tâche 2.
3. **Partie libre** : pas d'alerte d'objectif, la ligne principale affiche les habitants sans « /1500 » → test (objectif) tâche 2, vérification à l'écran tâche 4.
4. **Écran étroit (640 px de large)** : la ligne principale ne déborde pas sur les boutons → capture tâche 4.
5. **Menu ouvert pendant que le temps tourne** : les Détails se mettent à jour à chaque mois, et toucher la carte ferme le menu sans poser de bâtiment → vérification tâche 4.

---

### Task 1 : REGLES.md réécrit (10.8, 12.3, 13.6)

**Files :** Modify `REGLES.md`.

- [ ] **Step 1** : réécrire **10.8** « Ce que le joueur doit voir à l'écran » : ligne unique (date, deniers, habitants/objectif, vitesse, Menu) ; Menu = Impôt, Retour, Aide, Détails du mois (entretien, tribut, travailleurs, blé, objectif) ; puis le **tableau des pré-alertes** de la spec (tribut, impôt/mécontentement, travailleurs, dépenses, objectif) ; la jauge de mécontentement reste.
- [ ] **Step 2** : **12.3** — « Travailleurs : utilisés / disponibles » passe dans Détails du mois ; sous la barre en pré-alerte quand il n'en reste aucun de libre, en alerte dès qu'un bâtiment est à l'arrêt. Le reste de 12.3 (grisé, fiches) ne change pas.
- [ ] **Step 3** : **13.6** — la ligne principale affiche « habitants / 1 500 » et passe en couleur d'alerte les 12 derniers mois ; en partie libre, seulement les habitants.
- [ ] **Step 4 : commit** `S18 : REGLES 10.8, 12.3 et 13.6 décrivent la barre allégée et les pré-alertes`

---

### Task 2 : les conditions de pré-alerte dans la simulation

**Files :**
- Create : `godot/sim/regles_alertes.gd`
- Test : `godot/tests/test_alertes.gd`

**Interfaces :**
- Consumes : `ReglesDepenses.tribut_en_approche(date)`, `ReglesDepenses.tribut_prevu(ville)`, `ReglesDepenses.entretien_du_mois(ville)`, `ReglesMecontentement.refus_de_l_impot(ville)`, `ReglesMainDOeuvre.bilan(ville)` (clés `utilises`, `disponibles`, `batiments_a_l_arret`), `ReglesScenario.objectif_en_alerte(ville)`.
- Produces (`class_name ReglesAlertes extends RefCounted`) :
  - `const AUCUNE := ""`, `const PRE := "pre"`, `const ALERTE := "alerte"` ;
  - `static func tribut(ville: Ville) -> String` — PRE si `tribut_en_approche` ; ALERTE si en plus `ville.tresor < tribut_prevu(ville)` ;
  - `static func impot(ville: Ville) -> String` — PRE si `mecontentement > 0` ; ALERTE si `refus_de_l_impot` ;
  - `static func travailleurs(ville: Ville) -> String` — ALERTE si `batiments_a_l_arret > 0` ; PRE si `utilises > 0 and utilises >= disponibles` ;
  - `static func depenses(ville: Ville) -> String` — ALERTE si `tresor < 0` ; PRE si `tresor < entretien_du_mois(ville)` ;
  - `static func objectif(ville: Ville) -> String` — ALERTE si `objectif_en_alerte`, sinon AUCUNE.

- [ ] **Step 1 : écrire les tests qui échouent**, un test par case du tableau, plus :
  - `test_une_ville_neuve_n_a_aucune_alerte` (les 5 fonctions → AUCUNE sur `ReglesVille.creer_ville()`) ;
  - `test_pas_de_tribut_annonce_l_an_1` (date an 1, mois 10 → AUCUNE) ;
  - `test_tribut_pre_alerte_3_mois_avant` (an 2, mois 9, trésor ≥ tribut prévu → PRE) et `…_alerte_si_le_tresor_ne_suffit_pas` ;
  - `test_mecontentement_1_donne_une_pre_alerte`, `test_mecontentement_80_donne_une_alerte` (valeur via `DonneesEconomie.SEUIL_DE_REFUS_DE_L_IMPOT`) ;
  - `test_travailleurs_tous_utilises_pre_alerte`, `test_batiment_a_l_arret_alerte` (ville d'essai **avec** main-d'œuvre : `AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)`) ;
  - `test_tresor_sous_l_entretien_pre_alerte`, `test_tresor_negatif_alerte` ;
  - `test_objectif_en_partie_libre_jamais_en_alerte`.
- [ ] **Step 2 : lancer** `-gselect=test_alertes.gd` → ÉCHEC.
- [ ] **Step 3 : implémenter** `regles_alertes.gd` (chaque fonction : ALERTE testée avant PRE).
- [ ] **Step 4 : lancer toute la suite** → SUCCÈS (dont `test_architecture.gd`).
- [ ] **Step 5 : commit** `S18 : conditions de pré-alerte et d'alerte (sim, testées)`

---

### Task 3 : la barre d'une ligne et le Menu

**Files :**
- Create : `godot/game/menu_du_jeu.gd`
- Modify : `godot/game/barre_du_haut.gd`, `godot/game/scene_jeu.gd`

**Interfaces :**
- `BarreDuHaut` garde les signaux `vitesse_choisie(vitesse: String)`, `taille_changee` ; **perd** `impot_change`, `defaire_demande`, `aide_demandee`, `ecrire_les_finances`, `ecrire_l_impot`, `rendre_le_defaire_disponible` ; **gagne** :
  - `signal menu_demande` ;
  - `signal impot_change` (re-émis par le bouton « Impôt » de la ligne d'alertes) ;
  - `ecrire(texte: String, alerte_objectif: bool) -> void` (ligne principale ; rouge si `alerte_objectif`) ;
  - `ecrire_les_alertes(messages: Array[Dictionary], impot_visible: bool, libelle_impot: String) -> void` — chaque message `{"texte": String, "niveau": String}` (niveau `ReglesAlertes.PRE` → `COULEUR_TEXTE`, `ALERTE` → `COULEUR_TEXTE_ALERTE`) ; la ligne d'alertes est cachée quand `messages` est vide et `impot_visible` faux.
- Un seul `Bouton` de vitesse : il affiche la vitesse en cours et, au toucher, émet `vitesse_choisie` avec la suivante dans `VITESSES_AFFICHEES` (Pause → ×1 → ×2 → Pause). `marquer_la_vitesse(vitesse)` met à jour son libellé.
- `MenuDuJeu extends Panel` : `signal impot_change`, `signal defaire_demande`, `signal aide_demandee` ; `ouvrir() / fermer() / est_ouvert() -> bool` ; `ecrire(libelle_impot: String, defaire_possible: bool, details: String) -> void` ; `placer(largeur_ecran: float, haut: float) -> void` (sous le bouton Menu, à droite). Son fond arrête le doigt. Toucher Impôt ne ferme pas le menu (on peut toucher plusieurs fois) ; Retour et Aide le ferment.

- [ ] **Step 1 : barre_du_haut.gd** selon l'interface ; supprimer le « toucher la date pour les détails » (remplacé par Menu → Détails du mois).
- [ ] **Step 2 : menu_du_jeu.gd** selon l'interface ; le texte des détails est un `Label` à plusieurs lignes.
- [ ] **Step 3 : scene_jeu.gd** :
  - brancher `barre_haut.menu_demande` → ouvrir/fermer le menu ; `menu.impot_change` et `barre_haut.impot_change` → `changer_l_impot` ; `menu.defaire_demande` → `defaire` ; `menu.aide_demandee` → `ouvrir_l_aide` ;
  - un toucher sur la carte quand le menu est ouvert le ferme et **ne fait rien d'autre** ;
  - ligne principale : `"An %d, mois %d · %d deniers · %d/%d hab."` (en partie libre : `"… · %d hab."`) ;
  - remplacer `_ecrire_les_finances` par `_ecrire_les_alertes()` : un message par information dont `ReglesAlertes.*` ≠ AUCUNE, avec les textes existants (tribut : « Tribut à Rome dans N mois : montant » / « ce mois-ci » ; travailleurs : « Travailleurs X/Y » + « (N bâtiment(s) à l'arrêt) » ; dépenses : « Entretien N/mois, trésor juste » en PRE, « Dette » en ALERTE ; impôt : pas de texte, seulement le bouton « Impôt : … » visible dès PRE, et « RÉVOLTE : impôt refusé » en ALERTE) ; puis, toujours en ALERTE, les messages du mois déjà existants (famine, émeute, imprévus de `_decrire_les_imprevus`) ;
  - `Détails du mois` : objectif, travailleurs, blé, entretien, tribut (le contenu actuel de la ligne 2, plus le blé) ;
  - les jauges de danger ne changent pas.
- [ ] **Step 4 : vérifier** tests GUT + `$G --headless --quit` sans erreur.
- [ ] **Step 5 : commit** `S18 : barre du haut sur une ligne, bouton de vitesse unique, menu`

---

### Task 4 : textes du tutoriel et de l'aide, captures

**Files :** Modify `godot/game/tutoriel.gd`, `godot/game/aide.gd`, `godot/outils/capture.gd` (si elle touche Pause/×1/×2/Retour/Impôt).

- [ ] **Step 1 : tutoriel.gd** : étape « maisons » → « Relancez le temps avec le bouton de vitesse (en haut à droite). » ; étape « patience » → « Les travailleurs s'affichent sous la barre quand il n'en reste plus de libres ; le détail est dans Menu → Détails du mois. » Garder les `%d` existants.
- [ ] **Step 2 : aide.gd** : réécrire le paragraphe « En haut : … » pour la nouvelle barre (ligne unique, bouton de vitesse, Menu, alertes qui apparaissent seules).
- [ ] **Step 3 : captures** : `$G -s outils/capture.gd -- <dossier>` ; regarder : début de partie (aucune alerte), largeur 640 px (rien ne se chevauche), Menu ouvert, une pré-alerte de tribut (an 2, mois 9). Adapter `capture.gd` si ses gestes visaient les anciens boutons.
- [ ] **Step 4 : commit** `S18 : tutoriel, aide et captures à jour pour la nouvelle barre`

---

### Task 5 : fin de session (CLAUDE.md)

- [ ] Tests GUT + projet qui s'ouvre sans erreur.
- [ ] Expliquer à Max en 3 à 5 étapes comment vérifier.
- [ ] Cocher S18 dans `ROADMAP.md`.
