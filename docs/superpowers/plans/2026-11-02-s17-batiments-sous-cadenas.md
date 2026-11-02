# S17 — Bâtiments sous cadenas : plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal :** au début d'une partie, seuls Route et Maison sont posables ; les autres bâtiments s'ouvrent par paliers selon le plus haut niveau d'habitation atteint.

**Architecture :** une table de paliers dans `godot/data/donnees_ouverture.gd` ; la règle dans `godot/sim/regles_ouverture.gd` (palier atteint retenu dans `Ville.palier_ouvert`, mis à jour à chaque construction et à chaque mois, sauvegardé) ; `ReglesVille.peut_construire` refuse un bâtiment fermé ; `godot/game/` grise les boutons fermés, explique au toucher et annonce les ouvertures.

**Tech Stack :** Godot 4.7.1, GDScript typé, GUT 9.7.1.

**Spec :** `docs/superpowers/specs/2026-11-02-ecran-plus-simple-design.md` (Partie 1).

## Global Constraints

- Règle n°1 (CLAUDE.md) : `sim/` et `data/` sans nœud ni affichage ; `game/` ne décide rien.
- Aucune valeur de jeu en dur hors de `godot/data/` ; la règle est d'abord écrite dans `REGLES.md`.
- Pas de nouvelle dépendance. Tout au doigt, rien au survol.
- La police par défaut de Godot n'a pas les symboles 🔒 ☰ ▶ (voir ROADMAP M9) : on écrit des **mots** (« Fermé »).
- Commandes (depuis `godot/`) — `$G` = `C:\Godot\Godot_v4.7.1-stable_win64_console.exe` :
  tests `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit` ;
  un seul fichier : ajouter `-gselect=test_ouverture.gd`.

## Review Focus

1. **Le tutoriel joué avec les cadenas** : chaque bâtiment qu'il demande (puits, ferme, grenier, marché, vigiles) est ouvert au moment où il le demande → test dans la tâche 3.
2. **Ancienne sauvegarde sans `palier_ouvert`** : elle se charge, et le palier est recalculé d'après les habitations présentes (pas remis à 0) → test dans la tâche 2.
3. **« Retour » après la toute première maison** : le palier ne redescend pas → test dans la tâche 2.
4. **Démolir ou perdre toutes ses habitations** (incendie, épidémie) : le palier reste → test dans la tâche 2.
5. **Une maison saute un palier ?** Impossible (on monte d'un niveau à la fois), mais `mettre_a_jour` doit ouvrir **tous** les paliers atteints d'un coup (cas de l'ancienne sauvegarde avec une villa) → test dans la tâche 2.

---

### Task 1 : la règle écrite et la table des paliers

**Files :**
- Modify : `REGLES.md` (nouvelle section **14. Ouverture des bâtiments**, à la fin)
- Create : `godot/data/donnees_ouverture.gd`
- Test : `godot/tests/test_ouverture.gd`

**Interfaces :**
- Produces : `DonneesOuverture.PALIERS: Array` — chaque palier `{"niveau": String, "batiments": Array[String]}` ; `niveau` = niveau d'habitation à atteindre (`""` = dès le départ).

- [ ] **Step 1 : écrire la section 14 de REGLES.md** — recopier le tableau de la spec (5 paliers), plus : « ouvert = ouvert pour toute la partie », « Retour ne referme rien », « vaut aussi en partie libre », « 1ʳᵉ habitation posée = une parcelle posée, même sans route ».

- [ ] **Step 2 : écrire les tests qui échouent** dans `test_ouverture.gd` :

```gdscript
func test_chaque_batiment_est_dans_un_seul_palier() -> void:
	var vus: Array[String] = []
	for p in DonneesOuverture.PALIERS:
		for b in p["batiments"]:
			assert_false(vus.has(b), "%s en double" % b)
			vus.append(b)
	vus.sort()
	var tous := DonneesBatiments.IDENTIFIANTS_BATIMENTS.duplicate()
	tous.sort()
	assert_eq(vus, tous)

# Recopié de REGLES.md, section 14 : si les deux divergent, ce test doit sonner.
func test_les_paliers_sont_ceux_de_regles() -> void:
	var niveaux: Array = DonneesOuverture.PALIERS.map(func(p: Dictionary) -> String: return p["niveau"])
	assert_eq(niveaux, ["", "parcelle", "maison", "villa", "domus"])
	assert_eq(DonneesOuverture.PALIERS[0]["batiments"], ["route", "parcelle"])
	assert_eq(DonneesOuverture.PALIERS[4]["batiments"], ["ecole", "forum"])
```

- [ ] **Step 3 : lancer** `-gselect=test_ouverture.gd` → ÉCHEC (`DonneesOuverture` inconnu).
- [ ] **Step 4 : créer `donnees_ouverture.gd`** (`class_name DonneesOuverture extends RefCounted`), paliers 1 à 3 :
  - `"parcelle"` → puits, bassin, fontaine, ferme, grenier, marche, vigiles
  - `"maison"` → petitAutel, temple, odeon, theatre
  - `"villa"` → thermes, bains, grandTemple, arene
- [ ] **Step 5 : relancer** → SUCCÈS.
- [ ] **Step 6 : commit** `S17 : règle d'ouverture des bâtiments (REGLES 14) et table des paliers`

---

### Task 2 : la règle dans la simulation (+ sauvegarde)

**Files :**
- Create : `godot/sim/regles_ouverture.gd`
- Modify : `godot/sim/ville.gd`, `godot/sim/resultat.gd`, `godot/sim/regles_ville.gd` (`peut_construire`, `_construire`), `godot/sim/regles_temps.gd` (fin de `passer_un_mois`), `godot/sim/sauvegarde.gd`, `godot/tests/aides_de_test.gd`
- Test : `godot/tests/test_ouverture.gd`, `godot/tests/test_sauvegarde.gd`

**Interfaces :**
- Consumes : `DonneesOuverture.PALIERS`, `ReglesMaisons.rang_de`, `ReglesMaisons.maisons_de_la_ville`.
- Produces :
  - `Ville.palier_ouvert: int = 0` — indice du plus haut palier ouvert ;
  - `Ville.cadenas_ignores: bool = false` — **réservé aux tests et aux outils de capture**, comme `main_d_oeuvre_ignoree` ;
  - `ReglesOuverture.palier_merite(ville: Ville) -> int` — plus haut palier justifié par les habitations **présentes** (ne lit pas `palier_ouvert`) : le palier 0 (`niveau == ""`) est toujours mérité ; le palier i ≥ 1 l'est s'il existe une habitation avec `rang_de(etat.niveau) >= rang_de(PALIERS[i]["niveau"])` ;
  - `ReglesOuverture.mettre_a_jour(ville: Ville) -> void` — `palier_ouvert = maxi(palier_ouvert, palier_merite(ville))` ; ne baisse jamais ;
  - `ReglesOuverture.est_ouvert(ville: Ville, batiment: String) -> bool` — vrai si `cadenas_ignores` ou si le bâtiment est dans un palier ≤ `palier_ouvert` ;
  - `ReglesOuverture.palier_de(batiment: String) -> int` ;
  - `Resultat.BATIMENT_FERME = "batiment-ferme"`, message « Ce bâtiment n'est pas encore ouvert. ».

- [ ] **Step 1 : écrire les tests qui échouent** (dans `test_ouverture.gd`, sur `ReglesVille.creer_ville()`, cadenas **actifs**) :
  - `test_au_depart_seuls_route_et_maison_sont_ouverts` (route, parcelle ouverts ; puits, temple fermés ; `palier_ouvert == 0`) ;
  - `test_construire_un_batiment_ferme_est_refuse` (`construire(ville, "puits", …)` → `raison == Resultat.BATIMENT_FERME`, trésor inchangé) ;
  - `test_poser_une_parcelle_ouvre_le_palier_1` (après `construire(parcelle)` : `palier_ouvert == 1`, puits et vigiles ouverts, temple fermé) ;
  - `test_une_maison_au_niveau_maison_ouvre_le_palier_2` (régler `c.maison.niveau = "maison"` puis `mettre_a_jour` → 2) ;
  - `test_mettre_a_jour_ouvre_plusieurs_paliers_d_un_coup` (une villa → 3) ;
  - `test_le_palier_ne_redescend_pas_apres_demolition` ;
  - `test_retour_ne_referme_pas` (`construire(parcelle)` puis `annuler_la_derniere_action` → toujours 1) ;
  - `test_passer_un_mois_met_a_jour_le_palier` (une maison posée au niveau `"maison"` sans passer par `mettre_a_jour`, puis `ReglesTemps.passer_un_mois(ville, hasard_neutre)` → 2 ; prendre le hasard neutre qu'utilisent déjà `test_temps.gd`) ;
  - `test_cadenas_ignores_ouvre_tout`.
  Dans `test_sauvegarde.gd` :
  - `test_le_palier_survit_a_la_sauvegarde` ;
  - `test_une_ancienne_sauvegarde_recalcule_le_palier` (dictionnaire sans clé `palier_ouvert`, avec une villa → 3).
- [ ] **Step 2 : lancer** → ÉCHEC.
- [ ] **Step 3 : implémenter.**
  - `peut_construire` : le contrôle `est_ouvert` vient **après** `_peut_poser` et **avant** l'argent.
  - `_construire` : appeler `ReglesOuverture.mettre_a_jour(ville)` après la pose ; `_defaire` n'y touche pas.
  - `passer_un_mois` : appeler `mettre_a_jour` après l'évolution des maisons.
  - `sauvegarde.gd` : écrire `"palier_ouvert"` ; à la lecture, `int(donnees.get("palier_ouvert", 0))` puis `ReglesOuverture.mettre_a_jour(ville)` ; dans `_verifier`, refuser une valeur non numérique (même style que `tuto_etape`). `VERSION` reste 1.
  - `AidesDeTest.ville_d_essai` : `ville.cadenas_ignores = true` (et le dire dans son commentaire).
- [ ] **Step 4 : lancer toute la suite.** Les tests qui partent de `ReglesVille.creer_ville()` et posent un bâtiment fermé vont échouer : leur ajouter `ville.cadenas_ignores = true` dans `before_each`, **sauf** `test_ouverture.gd` et `test_tuto.gd` (qui doivent jouer avec les cadenas). Attendu : tout passe.
- [ ] **Step 5 : commit** `S17 : bâtiments fermés tant que la ville n'a pas atteint leur palier (sim + sauvegarde)`

---

### Task 3 : le tutoriel et le joueur automatique respectent les cadenas

**Files :**
- Modify : `godot/outils/simuler_partie.gd` (rien si son plan ne pose jamais un bâtiment fermé), `godot/outils/vitrine.gd`, `godot/outils/capture.gd` (si une capture pose un bâtiment fermé : `cadenas_ignores = true`, comme `main_d_oeuvre_ignoree`)
- Test : `godot/tests/test_tuto.gd`

**Interfaces :** Consumes `ReglesOuverture.est_ouvert`.

- [ ] **Step 1 : écrire le test** `test_chaque_batiment_demande_par_le_tuto_est_ouvert_a_temps` : sur `creer_ville()` avec tutoriel, poser 6 routes puis 6 parcelles (comme les tests existants), puis vérifier que `puits`, `ferme`, `grenier`, `marche`, `vigiles` sont `est_ouvert`.
- [ ] **Step 2 : lancer** → doit passer tout de suite (palier 1 dès la 1ʳᵉ parcelle) ; s'il échoue, la table de la tâche 1 est fausse : **ne pas** modifier le tutoriel, revenir à la spec.
- [ ] **Step 3 : équilibrage.** Noter le résultat **avant** (sur le commit de la tâche 1) puis **après** : `$G --headless -s outils/simuler_partie.gd`. Critère (spec) : il gagne encore, au plus 6 mois plus tard. Si le plan du joueur automatique pose un bâtiment fermé, le refus apparaît dans le détail : réordonner son plan **seulement** si c'est un ordre impossible ; sinon, noter dans `TODO.md` et prévenir Max.
- [ ] **Step 4 : lancer** `APPDATA=<dossier-temporaire> $G -s outils/verifier_sauvegarde.gd` → OK.
- [ ] **Step 5 : commit** `S17 : tutoriel et joueur automatique vérifiés avec les cadenas`

---

### Task 4 : l'affichage des cadenas et des annonces

**Files :**
- Modify : `godot/game/barre_de_construction.gd`, `godot/game/scene_jeu.gd`, `godot/game/affichage.gd` (une constante de durée), `godot/game/aide.gd` (une phrase)
- Pas de test GUT (game/) : vérification par `outils/capture.gd`.

**Interfaces :**
- Consumes : `ReglesOuverture.est_ouvert`, `ReglesOuverture.palier_de`, `DonneesOuverture.PALIERS`, `DonneesMaisons.NOM_DU_NIVEAU`, `Ville.palier_ouvert`.
- Produces :
  - `BarreDeConstruction.rafraichir_les_cadenas(ville: Ville) -> void` ;
  - `signal batiment_ferme_touche(batiment: String)` dans `BarreDeConstruction` ;
  - `Affichage.DUREE_ANNONCE: float = 4.0` (secondes, affichage pur).

- [ ] **Step 1 : barre de construction.**
  - Bouton de bâtiment fermé : `rendre_disponible(false)` et libellé `"%s\nFermé"` (au lieu du coût) ; le toucher émet `batiment_ferme_touche` au lieu de `_choisir`.
  - Catégorie sans aucun bâtiment ouvert : grisée, libellé `"%s (fermé)"` ; elle s'ouvre quand même au toucher (on voit ce qui viendra).
- [ ] **Step 2 : scène.**
  - `rafraichir_l_interface` appelle `barre.rafraichir_les_cadenas(ville)`.
  - Toucher un bâtiment fermé → afficher pendant `DUREE_ANNONCE` dans le texte de raison déjà utilisé (`_raison_apercu`) : palier 1 → « S'ouvre dès votre première habitation » ; sinon « S'ouvre quand une habitation atteint le niveau %s » (`NOM_DU_NIVEAU`).
  - Annonce : la scène retient `_palier_annonce: int` (= `ville.palier_ouvert` au chargement et à « Nouvelle partie », **sans** annonce). Quand `ville.palier_ouvert` dépasse `_palier_annonce`, afficher « Nouveau : » + noms des bâtiments des paliers nouvellement ouverts, jouer le son `"evolution"`, puis mettre à jour `_palier_annonce`.
- [ ] **Step 3 : aide.gd** : une phrase dans le texte du menu de construction : « Les bâtiments marqués Fermé s'ouvrent quand vos habitations montent de niveau. »
- [ ] **Step 4 : vérifier** : tests GUT + `$G --headless --quit` sans erreur ; `$G -s outils/capture.gd -- <dossier>` puis regarder qu'au départ les catégories sauf Base sont « (fermé) ».
- [ ] **Step 5 : commit** `S17 : cadenas affichés, explication au toucher, annonce des ouvertures`

---

### Task 5 : fin de session (CLAUDE.md)

- [ ] Tests GUT + projet qui s'ouvre sans erreur.
- [ ] Expliquer à Max en 3 à 5 étapes comment vérifier.
- [ ] Cocher S17 dans `ROADMAP.md` (ligne « Fait : … »).
