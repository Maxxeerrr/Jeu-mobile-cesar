extends SceneTree
## Outil de contrôle (nuit 3, pas une partie du jeu) : pose sur un écran tous les composants du
## kit d'interface (DESIGN_REFONTE.md §5) et les cinq états d'un bouton, puis enregistre une capture.
## Sert de preuve pour la « porte HUD ».
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_kit.gd -- <dossier>

var _dossier: String
var _images: int = 0


func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures"
	DirAccess.make_dir_recursive_absolute(_dossier)
	root.content_scale_factor = Affichage.ECHELLE_INTERFACE
	RenderingServer.set_default_clear_color(Color("1c2b2c"))
	var planche := Control.new()
	planche.size = Vector2(853, 480)
	root.add_child(planche)
	_remplir(planche)


func _titre(parent: Control, texte: String, ou: Vector2) -> void:
	var t := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_OR)
	t.text = texte
	t.position = ou
	parent.add_child(t)


func _remplir(p: Control) -> void:
	# 1. Les cinq états d'un bouton, plus « actif » et « principal ».
	_titre(p, "Bouton : normal · survol · appuyé · désactivé · focus · actif · principal", Vector2(12, 6))
	var etats := ThemeHud.etats_du_bouton(false)
	var x := 12.0
	for nom in ["normal", "hover", "pressed", "disabled"]:
		var plaque := Panel.new()
		plaque.add_theme_stylebox_override("panel", etats[nom])
		plaque.position = Vector2(x, 22)
		plaque.size = Vector2(84, 22)
		p.add_child(plaque)
		var t := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE_DISCRET if nom == "disabled" else Affichage.HUD_TEXTE)
		t.text = {"normal": "Normal", "hover": "Survol", "pressed": "Appuyé", "disabled": "Désactivé"}[nom]
		t.position = Vector2(x, 22)
		t.size = Vector2(84, 22)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(t)
		x += 92.0
	var focus := Bouton.new("Focus").accepter_le_clavier()
	focus.deplacer(x, 22, 84, 22)
	p.add_child(focus)
	focus.call_deferred("grab_focus")
	x += 92.0
	var actif := Bouton.new("Actif")
	actif.marquer_choisi(true)
	actif.deplacer(x, 22, 84, 22)
	p.add_child(actif)
	x += 92.0
	var principal := Bouton.new("Principal").principal()
	principal.deplacer(x, 22, 84, 22)
	p.add_child(principal)

	# 2. Boutons ronds : pictogrammes du code et icônes gravées.
	_titre(p, "Boutons ronds (pictogrammes du code, icônes gravées)", Vector2(12, 52))
	x = 12.0
	for g in Bouton.GLYPHES:
		var b := Bouton.new("").en_rond(g)
		b.deplacer(x, 68, 21, 21)
		p.add_child(b)
		x += 26.0
	for nom in ["objectifs", "journal", "aide", "centrer", "vues", "reglages"]:
		var b := Bouton.new("").en_rond(ThemeHud.icone(nom))
		b.deplacer(x, 68, 21, 21)
		if nom == "journal":
			b.marquer_choisi(true)
		p.add_child(b)
		x += 26.0

	# 3. Onglets (inactif, actif) et cartes du plateau.
	_titre(p, "Onglets et plateau", Vector2(12, 98))
	x = 12.0
	for cat in ["base", "vivres", "sante"]:
		var o := Bouton.new(DonneesBatiments.NOM_DE_LA_CATEGORIE[cat]).onglet().icone_a_gauche(ThemeHud.icone(cat), 14)
		p.add_child(o)
		o.deplacer(x, 114, 74, 17)
		o.marquer_choisi(cat == "vivres")
		x += 77.0
	var barre := BarreDeConstruction.new()
	p.add_child(barre)
	barre.placer(Vector2(853, 480))
	barre._ouvrir_la_categorie("sante")
	barre.position = Vector2(-140, -270)
	barre.marquer_les_prix(200)
	barre._choisir("fontaine")

	# 4. Panneaux : objectifs, fiche, infobulle, journal.
	var objectifs := PanneauObjectifs.new()
	p.add_child(objectifs)
	objectifs.mettre_a_jour({"ames": 412, "objectif": 1500, "an_limite": 10, "partie_libre": false, "sacrifice_mois": 2,
			"sacrifice_montant": 225, "travailleurs_utilises": 40, "travailleurs_disponibles": 37, "a_l_arret": 2, "entretien": 31,
			"menaces": [{"nom": "Mécontentement", "valeur": 65, "maximum": 100, "seuil": 80}, {"nom": "Dette", "valeur": 2, "maximum": 6, "seuil": -1}]})
	objectifs.position = Vector2(730, 98)
	var bulle := Infobulle.new()
	p.add_child(bulle)
	bulle.montrer_pres_du_curseur("Une infobulle : elle informe,\nelle n'agit jamais.", Vector2(250, 100))
	var journal := Journal.new()
	p.add_child(journal)
	journal.placer(Vector2(720, 480), 30, 470)
	journal.ajouter("Flamme errante : 2 bâtiment(s) en feu.", Journal.GRAVITE_DANGER, "An 3, mois 4")
	journal.ajouter("Débordement du fleuve : 1 jardin inondé.", Journal.GRAVITE_ATTENTION, "An 3, mois 4")
	journal.ajouter("Sacrifice au Roi Sans-Tête payé : 225 oboles.", Journal.GRAVITE_INFO, "An 3, mois 4")
	journal.ajouter("4 habitations montent en rang.", Journal.GRAVITE_BON, "An 3, mois 4")

	# 5. Barre du haut, mini-carte, curseur de volume, fenêtre.
	var haut := BarreDuHaut.new()
	p.add_child(haut)
	haut.mettre_a_jour({"oboles": 2840, "ames": 412, "offrandes": 96, "date": "An 3, mois 4", "sacrifice": "Sacrifice dans 2 mois",
			"sacrifice_proche": true, "impot": "Haut", "avec_variations": true, "oboles_var": 125, "ames_var": 18, "offrandes_var": -6})
	haut.placer(853)
	haut.position = Vector2(0, 440)
	haut.marquer_la_vitesse("x2")
	var ville := ReglesVille.creer_ville()
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	for xx in range(10, 20):
		ReglesVille.construire(ville, "route", xx, 15)
	var carte := MiniCarte.new(ville)
	p.add_child(carte)
	carte.placer(Vector2(853, 480))
	carte.position = Vector2(-0, -40)
	var curseur := Menus.curseur_de_volume()
	curseur.value = 0.65
	curseur.position = Vector2(270, 160)
	curseur.size = Vector2(150, 18)
	p.add_child(curseur)
	var fenetre := Menus.confirmation("Effacer la partie en cours ?", "Une fenêtre : voile, panneau, titre, filet d'or.",
			"Effacer", func() -> void: pass, "Garder", func() -> void: pass)
	p.add_child(fenetre)
	fenetre.visible = true
	fenetre.placer(Vector2(853, 480))
	fenetre.voile.visible = false
	fenetre.panneau.position = Vector2(450, 150)


func _process(_delta: float) -> bool:
	_images += 1
	if _images == 40:
		var image := root.get_texture().get_image()
		image.save_png(_dossier + "/kit_d_interface.png")
		print("Capture : ", _dossier + "/kit_d_interface.png")
		quit()
	return false
