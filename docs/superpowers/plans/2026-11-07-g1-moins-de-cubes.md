# G1 — Moins de cubes : plan de réalisation

> **Pour les agents :** sous-compétence requise : superpowers:subagent-driven-development (recommandé) ou superpowers:executing-plans, tâche par tâche. Les étapes se cochent (`- [ ]`).

**But :** la ville a l'air organique : plus de quadrillage (sauf pendant la pose), chemins en sable des âmes, fleuve laiteux à berge arrondie, parcelles en terre retournée avec stèle, maisons dont la taille suit le niveau, âmes errantes avec traînée.

**Architecture :** tout est dans `godot/game/`. Une petite image « masque » (1 pixel par case : chemin / eau / terre retournée) est lue par deux shaders, agrandie avec un lissage bilinéaire et déformée par du bruit : les bords s'arrondissent seuls. Le sol (terre, sable, terre retournée) reste **cuit** dans la texture existante ; seul le fleuve est animé. La taille des maisons est un facteur d'échelle par niveau dans `Affichage`.

**Outils :** Godot 4.7.1 standard, GDScript typé, shaders `canvas_item` écrits en chaînes GDScript (comme `SHADER_EAU`), GUT 9.7.1.

**Conception :** `docs/superpowers/specs/2026-11-07-moins-de-cubes-design.md` (à lire avec ce plan).

## Contraintes globales

- **Aucune modification** de `godot/sim/` ni de `godot/data/`. Les valeurs de ce plan sont de la présentation : elles vont dans `game/affichage.gd` (règle n°1, `test_architecture.gd`).
- Pas de nouvel addon. Vocabulaire affiché : `THEME_MORTS.md` seulement (ce chantier n'affiche aucun mot nouveau).
- Clic : la case visée se calcule toujours avec `Affichage.case_sous` (losange). Les bords organiques sont purement visuels.
- Le joueur automatique (`outils/simuler_partie.gd`) donne **exactement** la même sortie qu'avant le chantier.
- Carte pleine (`outils/mesure_perf.gd`) : sous **~10 ms par image** (aujourd'hui ~7 ms).
- Tailles des maisons (largeur, facteur sur l'actuelle) : `tente` 0,60 · `maison` 0,72 · `villa` 0,84 · `domus` 0,95 · `palais` 1,0. Les autres bâtiments : 1,0.
- Terre retournée : sous `parcelle` et `tente` seulement. Stèle : `parcelle` seulement.
- Quadrillage : seulement quand un outil est en main, autour de la case visée, rayon **4 cases**, qui s'estompe avec la distance.
- Godot : `$G` = `C:\Godot\Godot_v4.7.1-stable_win64_console.exe`, lancé depuis `godot/`.
- Commentaires et noms en français, comme le reste du code. Messages de commit en français, terminés par `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Points de vigilance (non couverts par les tests de rendu)

1. **Bruit pas prêt au moment de la cuisson** : `NoiseTexture2D` se génère dans un fil à part ; la vue cuite (`UPDATE_ONCE`) peut cuire un sol sans bruit. → Fabriquer le bruit en `Image` de façon synchrone (`FastNoiseLite.get_seamless_image`) puis `ImageTexture`. Test en tâche 3.
2. **Une maison qui monte de niveau `tente` → `maison`** ne change pas les « classes » du sol, donc le sol ne se recuit pas et la terre retournée resterait. → `_recuire_si_besoin` compare aussi le masque. Test en tâche 4.
3. **Un chemin ou de l'eau au bord de la carte** : le masque est lu en `repeat_disable` ; sans cela, le chemin de la case (0, y) « bave » sur le bord opposé. Vérifié sur capture en tâches 4 et 5 (la ville de `capture_belle_ville.gd` a de l'eau au bord ; y poser aussi un chemin qui touche le bord).
4. **Le fantôme d'une maison sous le curseur** : l'outil en main est `parcelle` (posée à plat), il n'a pas de fantôme ; rien à faire, mais ne pas casser `_dessiner_le_fantome` pour les services (échelle 1,0). Test en tâche 2.
5. **Flammes d'une petite maison en feu** : elles doivent sortir du toit réduit, pas flotter au-dessus. → `_haut_du_batiment` utilise le rectangle à l'échelle. Test en tâche 2.

---

### Tâche 1 : réparer l'outil de captures et prendre les captures « avant »

**Fichiers :**
- Modifier : `godot/outils/capture_belle_ville.gd` (`_initialize`, les étapes de molette)

Diagnostic : le zoom de départ vaut 44/32 ≈ 1,375 et le zoom maximal 60/32 = 1,875 ; deux crans vers le haut (×1,18²) atteignent déjà le maximum, donc les trois vues sont identiques.

- [ ] **Étape 1 :** remplacer les trois molettes par : vue large = **10 crans vers le bas** (le zoom minimal la cadre entière) ; vue moyenne = depuis la large, **5 crans vers le haut** ; vue rapprochée = **10 crans vers le haut** (bute sur le maximum).
- [ ] **Étape 2 :** lancer `$G --resolution 1920x1080 -s outils/capture_belle_ville.gd -- ../docs/apercu/g1_avant` et regarder les trois images : elles doivent être **différentes** (carte entière / quartier / quelques maisons).
- [ ] **Étape 3 :** enregistrer la sortie de référence du joueur automatique : `$G --headless -s outils/simuler_partie.gd > <scratchpad>/simulation_avant.txt`, et la mesure `$G --resolution 1920x1080 -s outils/mesure_perf.gd` (noter le temps moyen dans le journal de la tâche 8).
- [ ] **Étape 4 :** commit : `Outil de captures : les trois zooms sont vraiment différents ; captures avant G1`.

---

### Tâche 2 : la taille du dessin suit le niveau de la maison

**Fichiers :**
- Modifier : `godot/game/affichage.gd` (constantes, `rect_debout`)
- Modifier : `godot/game/dessin_de_la_carte.gd:655-705` (`_dessiner_les_batiments`)
- Modifier : `godot/game/effets_de_la_carte.gd:201-212` (`_haut_du_batiment`)
- Test : `godot/tests/test_echelle_des_sprites.gd`

**Interfaces :**
- Produit : `Affichage.ECHELLE_DU_DESSIN: Dictionary` (nom de niveau → float) ; `static func echelle_du_dessin(nom: String) -> float` (1,0 si absent) ; `static func echelle_de_la_case(c: Case) -> float` (niveau de la maison si `c.maison != null`, sinon le bâtiment) ; `static func rect_debout(x: int, y: int, echelle: float = 1.0) -> Rect2`.
- Règle de placement : le carré fait `COTE_DU_SPRITE * echelle` de côté, centré en x sur la case, et son **bas** est à `centre_sol(x, y).y + HAUTEUR_CASE / 2.0 * echelle` (à 1,0 : la pointe du bas, comme aujourd'hui ; plus petit : le pied rentre vers le milieu de la case, avec du sol autour).

- [ ] **Étape 1 : tests qui échouent**

```gdscript
func test_les_maisons_pauvres_sont_plus_petites_que_les_riches() -> void:
	var tailles := ["tente", "maison", "villa", "domus", "palais"].map(func(n: String) -> float: return Affichage.echelle_du_dessin(n))
	assert_eq(tailles, [0.60, 0.72, 0.84, 0.95, 1.0])

func test_un_service_garde_sa_taille() -> void:
	assert_eq(Affichage.echelle_du_dessin("puits"), 1.0)

func test_a_l_echelle_1_le_rect_est_celui_d_avant() -> void:
	assert_eq(Affichage.rect_debout(3, 4, 1.0), Affichage.rect_debout(3, 4))
	var c := Affichage.centre_sol(3, 4)
	assert_almost_eq(Affichage.rect_debout(3, 4).end.y, c.y + Affichage.HAUTEUR_CASE / 2.0, 0.001)

func test_une_petite_maison_est_centree_et_son_pied_rentre_dans_la_case() -> void:
	var r := Affichage.rect_debout(3, 4, 0.6)
	var c := Affichage.centre_sol(3, 4)
	assert_almost_eq(r.get_center().x, c.x, 0.001)
	assert_almost_eq(r.size.x, Affichage.COTE_DU_SPRITE * 0.6, 0.001)
	assert_almost_eq(r.end.y, c.y + Affichage.HAUTEUR_CASE * 0.3, 0.001)

func test_l_echelle_d_une_case_suit_le_niveau_de_sa_maison() -> void:
	var ville := ReglesVille.creer_ville()
	ville.tresor = 100000
	var p := AidesDeTest.premiere_case(ville.carte, "herbe")
	assert_true(ReglesVille.construire(ville, "parcelle", p.x, p.y).ok)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.maison.niveau = "tente"
	assert_eq(Affichage.echelle_de_la_case(c), 0.60)
```

- [ ] **Étape 2 :** lancer `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gselect=test_echelle_des_sprites -gexit` → ÉCHEC (fonctions absentes).
- [ ] **Étape 3 :** écrire les constantes et fonctions ci-dessus dans `affichage.gd`. Dans `_dessiner_les_batiments`, utiliser `rect_debout(x, y, echelle_de_la_case(c))` ; le rebond multiplie cette échelle (le pied reste au même point) ; l'ombre au sol (`t * 0.42`) est multipliée par l'échelle. Dans `_haut_du_batiment`, idem avec `echelle_de_la_case`. `_dessiner_le_fantome` garde l'échelle 1,0 (pas de maison debout en main).
- [ ] **Étape 4 :** test d'effet (point de vigilance 5), dans `test_echelle_des_sprites.gd` :

```gdscript
func test_les_flammes_d_une_petite_maison_partent_de_son_toit() -> void:
	# Le haut d'un abri de brume est plus bas que celui d'un palais sur la même case.
	var ville := ReglesVille.creer_ville()
	ville.tresor = 100000
	var p := AidesDeTest.premiere_case(ville.carte, "herbe")
	ReglesVille.construire(ville, "parcelle", p.x, p.y)
	var effets := EffetsDeLaCarte.new(ville)
	add_child_autofree(effets)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.maison.niveau = "tente"
	var haut_tente := effets._haut_du_batiment(p).y
	c.maison.niveau = "palais"
	assert_lt(effets._haut_du_batiment(p).y, haut_tente)
```

- [ ] **Étape 5 :** tous les tests passent (`$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`).
- [ ] **Étape 6 :** commit : `G1 : la taille du dessin d'une maison suit son niveau`.

---

### Tâche 3 : le masque du sol

**Fichiers :**
- Créer : `godot/game/masque_du_sol.gd` (`class_name MasqueDuSol`, `extends RefCounted`)
- Test : `godot/tests/test_masque_du_sol.gd`

**Interfaces :**
- Produit : `static func fabriquer(carte: Carte) -> Image` — image `FORMAT_RGBA8` de `carte.largeur × carte.hauteur` ; pixel (x, y) : **R = 1** si la case porte une route ; **G = 1** si terrain eau **ou** `mois_d_inondation > 0` ; **B = 1** si maison de niveau `parcelle` ou `tente` ; A = 1 ; 0 sinon.
- Produit : `static func bruit(cote: int, graine: int) -> ImageTexture` — bruit lisse **sans couture** fabriqué **de façon synchrone** (`FastNoiseLite` simplexe lisse, `get_seamless_image(cote, cote)`), niveaux de gris.
- Produit : `static func texture(image: Image) -> ImageTexture`.

- [ ] **Étape 1 : tests qui échouent** (`test_masque_du_sol.gd`)

```gdscript
func test_le_masque_a_un_pixel_par_case() -> void:
	var ville := ReglesVille.creer_ville()
	var m := MasqueDuSol.fabriquer(ville.carte)
	assert_eq(m.get_size(), Vector2i(ville.carte.largeur, ville.carte.hauteur))

func test_chemin_eau_et_terre_retournee_ont_chacun_leur_canal() -> void:
	# route → R, eau → G, parcelle → B ; l'herbe nue → noir.
	...construire une route sur une case d'herbe, une parcelle sur sa voisine...
	assert_eq(m.get_pixelv(route).r, 1.0); assert_eq(m.get_pixelv(route).b, 0.0)
	assert_eq(m.get_pixelv(eau).g, 1.0)
	assert_eq(m.get_pixelv(parcelle).b, 1.0)
	assert_eq(m.get_pixelv(herbe_nue), Color(0, 0, 0, 1))

func test_la_terre_retournee_disparait_quand_la_maison_depasse_l_abri() -> void:
	# niveau "tente" → B = 1 ; niveau "maison" → B = 0.

func test_une_case_inondee_est_de_l_eau_dans_le_masque() -> void:
	# mois_d_inondation = 2 → G = 1.

func test_le_bruit_est_pret_tout_de_suite() -> void:
	var t := MasqueDuSol.bruit(64, 1)
	var image := t.get_image()
	assert_eq(image.get_size(), Vector2i(64, 64))
	# Pas une image vide : le bruit varie.
	assert_ne(image.get_pixel(3, 5), image.get_pixel(40, 21))
```

- [ ] **Étape 2 :** lancer avec `-gselect=test_masque_du_sol` → ÉCHEC.
- [ ] **Étape 3 :** écrire `masque_du_sol.gd`.
- [ ] **Étape 4 :** tests → PASS ; `test_architecture.gd` passe toujours (le fichier est dans `game/`).
- [ ] **Étape 5 :** commit : `G1 : masque du sol (chemins, eau, terre retournée) et bruit prêt tout de suite`.

---

### Tâche 4 : sol organique — terre, sable des âmes, terre retournée, plus de quadrillage

**Fichiers :**
- Modifier : `godot/game/affichage.gd` (couleurs du sol, `miniature_du_menu`)
- Modifier : `godot/game/dessin_de_la_carte.gd` (`_init`, `_recuire_si_besoin`, `_dessiner_le_sol`, `_berges_et_bordures` supprimée, `_dessiner_les_contours`, `_dessiner_les_batiments` pour la stèle)
- Créer : `godot/game/shader_du_sol.gd` (`class_name ShaderDuSol`, une constante `CODE: String` et `static func materiau(masque: Texture2D, bruit: Texture2D, largeur: int, hauteur: int) -> ShaderMaterial`)
- Test : `godot/tests/test_dessin_du_sol.gd`, `godot/tests/test_echelle_des_sprites.gd`

**Interfaces :**
- Consomme : `MasqueDuSol.fabriquer`, `MasqueDuSol.bruit`, `MasqueDuSol.texture` (tâche 3).
- Produit : `DessinDeLaCarte._masque: Image` (le dernier masque cuit) ; `Affichage.COULEUR_SABLE`, `COULEUR_SABLE_GRAIN`, `COULEUR_TERRE_RETOURNEE`, `COULEUR_STELE` (couleurs à choisir selon la conception : sable sombre brun-gris ; terre retournée plus sombre que l'herbe, plus chaude que le sable). `COULEUR_CHEMIN*`, `COULEUR_TERRAIN_NU*`, `COULEUR_BORDURE_CHEMIN`, `COULEUR_RIVE`, `EPAISSEUR_JOINT_SOL` disparaissent s'ils ne servent plus.

**Ce qui change dans le dessin :**
- Dans la vue cuite du sol, entre la falaise et le décor : **un seul polygone** = le grand losange de la carte (coins : haut de (0,0), droite de (L-1,0), bas de (L-1,H-1), gauche de (0,H-1)), UV = `UV_DU_LOSANGE`, avec le matériau `ShaderDuSol`. (Passer une texture blanche 1×1 à `draw_colored_polygon` pour que les UV arrivent au shader.)
- Le shader : `uniform sampler2D masque : filter_linear, repeat_disable;` et `uniform sampler2D bruit : filter_linear, repeat_enable;`. Grandes lignes (le reste est au choix) :

```glsl
vec4 m = texture(masque, UV);              // bilinéaire entre les centres des cases → angles arrondis
float n = texture(bruit, UV * taille_carte / 5.0).r - 0.5;
float sable = smoothstep(0.40, 0.60, m.r + n * 0.35);   // bords qui ondulent et débordent un peu
float terre = smoothstep(0.45, 0.55, m.b + n * 0.12);   // un lot lisible, moins débordant
vec3 c = couleur_terre * (0.94 + 0.12 * texture(bruit, UV * taille_carte / 13.0).r);  // ton qui varie sans suivre les cases
c = mix(c, couleur_terre_retournee, terre);
c = mix(c, couleur_sable * (0.9 + 0.2 * grain), sable);   // grain = bruit à haute fréquence
COLOR = vec4(c, 1.0);
```

- `_dessiner_le_sol` ne dessine plus de losange de fond par case, ni de motif sur les chemins et parcelles ; il garde la végétation (herbe sans bâtiment, et **ni chemin ni terre retournée** d'après le masque), les rochers, et ajoute sur **une case de chemin sur ~12** (hachage de la case, comme le décor) un détail rare : visage effacé (deux creux et une bouche, à peine plus sombres que le sable), traces de pas, ou petit os.
- `_dessiner_les_contours` ne garde que le **contour épais du bord de la carte** (arêtes vers `CLASSE_DEHORS`) ; plus de joints fins, plus de traits entre sortes de sol, plus d'écume (le fleuve la remplace en tâche 5).
- `_recuire_si_besoin` : recuit aussi quand `MasqueDuSol.fabriquer(carte)` diffère de `_masque` (point de vigilance 2), et met à jour la texture du masque.
- **Stèle** : dans `_dessiner_les_batiments`, une case `parcelle` (posée à plat, aujourd'hui sautée) dessine une petite stèle vierge au fond du lot (dans l'ordre de profondeur des bâtiments, donc cachée par ce qui est devant). Formes dessinées par le code, contour noir fin comme la gravure.
- `miniature_du_menu` : chemin en sable, parcelle en terre retournée avec stèle (plus de losange à contour noir).

- [ ] **Étape 1 : tests qui échouent**, dans `test_dessin_du_sol.gd` :

```gdscript
func test_le_sol_se_recuit_quand_un_abri_devient_une_tombe_maison() -> void:
	# parcelle posée, niveau "tente" ; rafraichir ; niveau "maison" ; rafraichir
	assert_eq(dessin._masque.get_pixelv(p).b, 0.0)

func test_il_n_y_a_plus_de_joint_entre_deux_cases_d_herbe() -> void:
	# _aretes_du_contour() (extraite de _dessiner_les_contours, renvoie les segments épais)
	# ne contient que des arêtes du bord de la carte : 2 × (largeur + hauteur) segments.
	assert_eq(dessin._aretes_du_contour().size() / 2, 2 * (ville.carte.largeur + ville.carte.hauteur))
```

et dans `test_echelle_des_sprites.gd`, remplacer `test_les_couleurs_du_sol_sont_des_aplats_opaques` : couleurs nouvelles opaques ; `COULEUR_SABLE.get_luminance() < 0.4` (sable sombre) ; `COULEUR_TERRE_RETOURNEE.get_luminance() < COULEUR_TERRE_DES_MORTS.get_luminance()` (terre retournée plus sombre que l'herbe).
- [ ] **Étape 2 :** tests → ÉCHEC.
- [ ] **Étape 3 :** écrire `shader_du_sol.gd` et modifier `dessin_de_la_carte.gd` et `affichage.gd` comme décrit.
- [ ] **Étape 4 :** tous les tests passent ; `$G --headless --quit` sans erreur.
- [ ] **Étape 5 :** capture `capture_belle_ville.gd -- <scratchpad>/g1_t4` et regarder : plus de quadrillage, chemins en sable aux bords fondus, angles arrondis, parcelles en terre retournée avec stèle, maisons pauvres aérées. Régler les teintes et les seuils si besoin.
- [ ] **Étape 6 :** commit : `G1 : sol sans quadrillage, chemins en sable des âmes, parcelles en terre retournée avec stèle`.

---

### Tâche 5 : fleuve d'Oubli laiteux, berge arrondie, âmes perdues

**Fichiers :**
- Modifier : `godot/game/dessin_de_la_carte.gd` (`_dessiner_l_eau`, `_texture_du_fleuve`, `SHADER_EAU`)
- Modifier : `godot/game/affichage.gd` (`COULEUR_FLEUVE`, `COULEUR_FLEUVE_REFLET` → teintes laiteuses)
- Créer : `godot/game/ames_du_fleuve.gd` (`class_name AmesDuFleuve`, `extends Node2D`)
- Test : `godot/tests/test_ames_du_fleuve.gd`, `godot/tests/test_echelle_des_sprites.gd`

**Interfaces :**
- Consomme : `DessinDeLaCarte._masque` et la texture de bruit (tâche 4).
- Produit : `AmesDuFleuve.new(ville: Ville)`, `func rafraichir() -> void` (relit les cases d'eau), `func nombre_d_ames() -> int`, `func cases_d_eau() -> Array[Vector2i]`. Au plus **3** âmes perdues visibles à la fois ; une nouvelle remonte toutes les **4 à 9 s** sur une case d'eau au hasard (graine fixe, comme `AmesErrantes`), monte d'environ 4 points en ~3 s et se dissout. Rien sans eau.

**Ce qui change :**
- Le fleuve n'est plus dessiné case par case : **un seul polygone** (le grand losange, comme en tâche 4) dans le calque `_eau` (non cuit, animé), avec un shader qui lit `masque.g` : opacité = `smoothstep(0.42, 0.58, m.g + bruit_animé * 0.3)` ; couleur **laiteuse gris-turquoise pâle**, un peu plus sombre que les âmes errantes (cœur `(0.85, 1.0, 0.97)`), désaturée ; **volutes lentes** (deux lectures du bruit qui glissent dans des sens opposés avec `TIME`) ; **frange de brume** : sur la bande `0.30 < m.g < 0.50` côté terre, un voile clair semi-transparent.
- L'eau des débordements (bloc d'eau, `_dessiner_les_inondations`) garde sa forme et son animation mais prend la couleur laiteuse (`_texture_du_fleuve` refaite avec les nouvelles teintes).
- `AmesDuFleuve` est ajoutée juste au-dessus du calque de l'eau, en mode additif, et rafraîchie avec le reste dans `rafraichir()`.

- [ ] **Étape 1 : tests qui échouent** (`test_ames_du_fleuve.gd`) :

```gdscript
func test_les_ames_perdues_ne_remontent_que_dans_l_eau() -> void:
	# après rafraichir() et quelques _process(1.0), chaque âme est sur une case de cases_d_eau()

func test_jamais_plus_de_trois_ames_perdues() -> void:
	# _process(1.0) × 60 → nombre_d_ames() <= 3

func test_sans_eau_aucune_ame_perdue() -> void:
	# toutes les cases d'eau changées en herbe dans la carte de test → nombre_d_ames() == 0 après 30 s
```

et dans `test_echelle_des_sprites.gd` : `COULEUR_FLEUVE` est désaturée (`s < 0.35`) et plus claire qu'avant (`get_luminance() > 0.35`).
- [ ] **Étape 2 :** → ÉCHEC. **Étape 3 :** écrire. **Étape 4 :** tous les tests passent.
- [ ] **Étape 5 :** capture et regarder : berge arrondie, plus de marches, plus de bleu, frange de brume, une âme qui remonte de temps en temps (prendre 2 captures à quelques secondes d'écart).
- [ ] **Étape 6 :** commit : `G1 : fleuve d'Oubli laiteux, berge arrondie et frange de brume, âmes perdues qui remontent`.

---

### Tâche 6 : quadrillage pendant la pose, ancrage des bâtiments

**Fichiers :**
- Modifier : `godot/game/dessin_de_la_carte.gd` (`_dessiner_les_marques`, `_dessiner_les_batiments`)
- Modifier : `godot/game/affichage.gd` (`RAYON_DU_QUADRILLAGE: int = 4`, `static func tache_d_ancrage(centre: Vector2, rayon: float, graine: int) -> PackedVector2Array`)
- Test : `godot/tests/test_dessin_du_sol.gd`

**Interfaces :**
- Produit : `func aretes_du_quadrillage(centre: Vector2i) -> Array[Dictionary]` dans `DessinDeLaCarte`, chaque élément `{"de": Vector2, "a": Vector2, "force": float}` ; seulement les cases de la carte à distance (Tchebychev) ≤ `RAYON_DU_QUADRILLAGE` ; `force` = 1,0 sur la case visée, décroît jusqu'à ~0 au rayon ; dessinées en fines lignes claires (`COULEUR_TEXTE`, alpha `0.35 * force`).
- `tache_d_ancrage` : un polygone de ~10 points autour de `centre`, rayon variant de 0,8 à 1,1 × `rayon` selon `hash(graine, k)`, aplati ×0,5 en y (isométrie).

**Ce qui change :**
- Le quadrillage se dessine **seulement si** `case_visee.x >= 0 and outil_apercu != ""`.
- Sous chaque bâtiment debout (avant l'ombre) : la tache d'ancrage en terre sombre (`COULEUR_TERRE_RETOURNEE` assombrie), rayon `TAILLE_CASE * 0.45 * echelle_de_la_case(c)`, plus 2 ou 3 petits cailloux. Pas sous une case inondée.

- [ ] **Étape 1 : tests qui échouent :**

```gdscript
func test_pas_de_quadrillage_sans_outil() -> void:
	dessin.case_visee = Vector2i(5, 5); dessin.outil_apercu = ""
	assert_false(dessin._quadrillage_visible())

func test_le_quadrillage_entoure_la_case_visee_et_s_estompe() -> void:
	var aretes := dessin.aretes_du_quadrillage(Vector2i(10, 10))
	# (2r+1)² cases au plus, chacune ≤ 4 arêtes ; la plus forte est sur la case visée
	assert_true(aretes.all(func(a: Dictionary) -> bool: return a["force"] >= 0.0 and a["force"] <= 1.0))
	assert_almost_eq(aretes.map(func(a: Dictionary) -> float: return a["force"]).max(), 1.0, 0.001)

func test_le_quadrillage_s_arrete_au_bord_de_la_carte() -> void:
	# centre (0, 0) : aucune arête hors du monde (toutes les extrémités dans taille_du_monde)

func test_la_tache_d_ancrage_reste_autour_du_pied() -> void:
	var t := Affichage.tache_d_ancrage(Vector2(100, 50), 10.0, 7)
	assert_eq(t, Affichage.tache_d_ancrage(Vector2(100, 50), 10.0, 7))  # toujours la même pour une case
	for p in t:
		assert_lt(absf(p.x - 100.0), 11.01); assert_lt(absf(p.y - 50.0), 5.51)
```

- [ ] **Étape 2 :** → ÉCHEC. **Étape 3 :** écrire. **Étape 4 :** tous les tests passent.
- [ ] **Étape 5 :** capture **pendant la pose** : ajouter à `capture_belle_ville.gd` une dernière vue « pose » (choisir la Tombe-maison/parcelle ou un puits dans le menu, curseur sur une case libre, capturer). Vérifier : quadrillage autour du curseur seulement, bâtiments qui sortent du sol.
- [ ] **Étape 6 :** commit : `G1 : quadrillage seulement pendant la pose, bâtiments ancrés dans le sol`.

---

### Tâche 7 : âmes errantes avec traînée

**Fichiers :**
- Modifier : `godot/game/ames_errantes.gd` (`_process`, `_draw`)
- Test : `godot/tests/test_ames_errantes.gd`

**Interfaces :**
- Produit : `const LONGUEUR_DE_TRAINEE: int = 8`, `const PAS_DE_TRAINEE: float = 0.05` (secondes entre deux points) ; chaque âme a `ame["trainee"]: PackedVector2Array` (positions passées, la plus récente en dernier). Une âme replacée (`_placer`) repart avec une traînée vide.

**Ce qui change :** la traînée est dessinée avant l'âme : des disques flous de plus en plus petits et transparents (du plus récent au plus ancien), même turquoise que le halo.

- [ ] **Étape 1 : tests qui échouent :**

```gdscript
func test_une_ame_laisse_une_trainee_qui_ne_s_allonge_pas_sans_fin() -> void:
	# ville avec chemins et population ; ames.rafraichir() ; 40 × ames._process(0.05)
	for ame in ames._ames:
		assert_between(ame["trainee"].size(), 1, AmesErrantes.LONGUEUR_DE_TRAINEE)

func test_la_trainee_suit_l_ame() -> void:
	# les deux derniers points de la traînée sont différents (l'âme avance)
```

- [ ] **Étape 2 :** → ÉCHEC. **Étape 3 :** écrire. **Étape 4 :** tous les tests passent.
- [ ] **Étape 5 :** commit : `G1 : les âmes errantes laissent une traînée de fantôme`.

---

### Tâche 8 : vérification, captures « après », documentation

**Fichiers :**
- Créer : `docs/apercu/g1_apres/` (captures)
- Modifier : `STYLE.md` (une section « G1 : sol organique » : sable des âmes, fleuve laiteux, terre retournée, tailles par niveau, quadrillage à la pose), `JOURNAL_NUIT_2.md` ou un court `JOURNAL_G1.md` (mesures), `docs/apercu/LISEZ_MOI.md`, `TODO.md` si quelque chose est vu hors périmètre.

- [ ] **Étape 1 :** tous les tests GUT passent (434 + les nouveaux) ; `$G --headless --quit` sans erreur.
- [ ] **Étape 2 :** `$G --headless -s outils/simuler_partie.gd` → **identique** à `simulation_avant.txt` (`diff` sans aucune ligne).
- [ ] **Étape 3 :** `mesure_perf.gd` → temps moyen noté, **sous 10 ms**.
- [ ] **Étape 4 :** `capture_belle_ville.gd -- ../docs/apercu/g1_apres` (large, moyenne, rapprochée, pose) ; regarder chaque image contre la conception (section par section).
- [ ] **Étape 5 :** documentation ; commit : `G1 : captures après, mesures et documentation`.
- [ ] **Étape 6 :** montrer à Max les captures avant / après et la liste des réglages faits ; **ne pas cocher G1 dans `ROADMAP.md` avant son accord**.
