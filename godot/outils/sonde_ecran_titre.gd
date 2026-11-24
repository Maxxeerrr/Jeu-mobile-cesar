extends SceneTree
## Outil de contrôle (pas une partie du jeu) : ouvre le menu principal, promène une souris simulée
## sur les boutons (va-et-vient rapide au bord d'un bouton, puis traversée de la colonne) et note,
## image par image, ce qui bouge : position de l'image d'accroche, échelle de chaque bouton,
## position de la brume. Sert à trouver la cause des « micro-glitchs » liés à la souris.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1280x720 -s outils/sonde_ecran_titre.gd

var _images := 0
var _scene: Node
var _menu: EcranTitre
var _precedent: Dictionary = {}
var _sauts_d_echelle := 0
var _sauts_de_brume := 0
var _sous_pixels := 0


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)


func _bouger(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	root.push_input(e, true)


func _process(_delta: float) -> bool:
	_images += 1
	if _images == 30:
		_scene._au_dessus(_scene.ecran_titre)
		_menu = _scene.ecran_titre
		_menu.montrer(true, root.get_visible_rect().size, "An 3, mois 7\n412 âmes · 1280 oboles")
	if _menu == null or _images < 80:
		return false
	var b: Bouton = _menu._bouton_tutoriel
	var haut := b.global_position.y
	# 80 → 200 : la souris tremble au bord haut d'un bouton (dedans / dehors une image sur deux).
	if _images < 200:
		_bouger(Vector2(b.global_position.x + 40.0, haut + (1.0 if (_images / 6) % 2 == 0 else -1.0)))
	# 200 → 400 : elle descend lentement toute la colonne.
	elif _images < 400:
		var t := (_images - 200) / 200.0
		_bouger(Vector2(b.global_position.x + 60.0, lerpf(_menu._bouton_continuer.global_position.y, _menu._bouton_quitter.global_position.y + 30.0, t)))
	_mesurer()
	if _images % 20 == 0 and _images < 420:
		print("image ", _images, " : tutoriel ", snappedf(_menu._bouton_tutoriel.scale.x, 0.001), " survolé=", _menu._bouton_tutoriel.is_hovered(),
				" · tweens actifs ", get_processed_tweens().size())
	if _images >= 1300:
		print("Sauts d'échelle d'un bouton (aller-retour dans la même image) : ", _sauts_d_echelle)
		print("Sauts de la brume (> 3 points en une image) : ", _sauts_de_brume)
		print("Images où l'accroche est à une position non entière : ", _sous_pixels, " / ", _images - 80)
		return true
	return false


func _mesurer() -> void:
	var etat := {}
	for nom in ["_bouton_continuer", "_bouton_nouvelle_partie", "_bouton_tutoriel", "_bouton_comment_jouer", "_bouton_options", "_bouton_credits", "_bouton_quitter"]:
		etat[nom] = (_menu.get(nom) as Bouton).scale.x
	etat["brume"] = _menu._brume.position.x
	var p: Vector2 = _menu._accroche.position
	if absf(p.x - roundf(p.x)) > 0.01 or absf(p.y - roundf(p.y)) > 0.01:
		_sous_pixels += 1
	if not _precedent.is_empty():
		for nom in etat:
			if nom == "brume":
				if absf(float(etat[nom]) - float(_precedent[nom])) > 3.0:
					_sauts_de_brume += 1
					print("image ", _images, " : la brume saute de ", snappedf(float(etat[nom]) - float(_precedent[nom]), 0.1), " points")
			elif _precedent.has("_avant_" + nom):
				# Un aller-retour : monte puis redescend (ou l'inverse) d'une image à l'autre.
				var d1: float = float(_precedent[nom]) - float(_precedent["_avant_" + nom])
				var d2: float = float(etat[nom]) - float(_precedent[nom])
				if d1 * d2 < -0.000001:
					_sauts_d_echelle += 1
	for nom in etat.keys():
		if nom != "brume":
			etat["_avant_" + nom] = _precedent.get(nom, etat[nom])
	_precedent = etat
