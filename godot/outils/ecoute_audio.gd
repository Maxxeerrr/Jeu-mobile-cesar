extends Control
## Scène d'écoute (mission audio) : écouter et comparer tous les sons sans jouer une partie.
## Lancer : ouvrir `outils/ecoute_audio.tscn` dans Godot puis F6, ou
##   C:\Godot\Godot_v4.7.1-stable_win64_console.exe res://outils/ecoute_audio.tscn  (depuis godot/)
## Utilise le vrai lecteur du jeu (`Sons`, `Musique`, `AmbianceSonore`) : ce qu'on entend ici est ce
## que le jeu joue, avec les mêmes bus, fondus, tirages et variations.

var sons: Sons
var _etat: Label
var _lecteur_direct: AudioStreamPlayer


func _ready() -> void:
	sons = Sons.new()
	add_child(sons)
	_lecteur_direct = AudioStreamPlayer.new()
	_lecteur_direct.bus = Sons.BUS_MUSIQUE
	add_child(_lecteur_direct)

	var fond := ColorRect.new()
	fond.color = Color("101716")
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	var defile := ScrollContainer.new()
	defile.set_anchors_preset(Control.PRESET_FULL_RECT)
	defile.offset_left = 24
	defile.offset_top = 16
	defile.offset_right = -24
	add_child(defile)
	var colonne := VBoxContainer.new()
	colonne.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonne.add_theme_constant_override("separation", 10)
	defile.add_child(colonne)

	_titre(colonne, "Asphodèle — écoute des sons")
	_etat = Label.new()
	_etat.text = "Choisis un thème : la musique se compose toute seule (lit + phrases au hasard)."
	colonne.add_child(_etat)

	_titre(colonne, "Volumes (comme dans les Options)")
	for v in [["Musique", "volume_musique"], ["Effets", "volume_effets"], ["Ambiance", "volume_ambiance"]]:
		var ligne := HBoxContainer.new()
		var nom := Label.new()
		nom.text = v[0]
		nom.custom_minimum_size = Vector2(110, 0)
		ligne.add_child(nom)
		var curseur := HSlider.new()
		curseur.min_value = 0.0
		curseur.max_value = 1.0
		curseur.step = 0.05
		curseur.value = float(sons.get(v[1]))
		curseur.custom_minimum_size = Vector2(320, 20)
		var cle: String = v[1]
		curseur.value_changed.connect(func(valeur: float) -> void:
			sons.set(cle, valeur)
			sons.regler_les_volumes(sons.volume_effets, sons.volume_ambiance, sons.volume_musique)
			sons.jouer("curseur", 0.8 + 0.4 * valeur))
		ligne.add_child(curseur)
		colonne.add_child(ligne)

	_titre(colonne, "Musique en jeu (les morceaux changent avec la ville)")
	_rangee(colonne, [
		["Écran titre", func() -> void: _theme(Musique.THEME_TITRE)],
		["Ville : calme", func() -> void: _humeur(Musique.HUMEUR_CALME)],
		["Ville : vie", func() -> void: _humeur(Musique.HUMEUR_VIE)],
		["Ville : crise", func() -> void: _humeur(Musique.HUMEUR_CRISE)],
		["Motif du Roi", func() -> void: _motif("roi")],
		["Motif du Colosse", func() -> void: _motif("colosse")],
	])

	_titre(colonne, "Ambiance : le vent et le fleuve tournent en fond ; événements rares")
	var evenements: Array = []
	for nom: String in AmbianceSonore.EVENEMENTS:
		evenements.append([nom, _direct.bind("res://assets/sons/ambiance/evt_%s.wav" % nom)])
	evenements.append(["ambiance on / off", func() -> void:
		var actif := sons._ambiance != null and not sons._ambiance.is_processing()
		if sons._ambiance != null:
			sons._ambiance.activer(actif)
		_etat.text = "Ambiance : %s" % ("en marche" if actif else "arrêtée")])
	_rangee(colonne, evenements)

	_titre(colonne, "Bruitages (jeu) — les 12 de G5 en premier, puis les nouveaux")
	var effets: Array = []
	for nom: String in Sons.BRUITAGES:
		effets.append([nom, func() -> void:
			sons.jouer(nom)
			_etat.text = "Bruitage : %s%s" % [nom, " (hauteur variée à chaque fois)" if Sons.VARIES.has(nom) else ""]])
	_rangee(colonne, effets)

	_titre(colonne, "Comparer : l'ancienne ambiance (nuit 3)")
	_rangee(colonne, [["ancienne musique (lit ville)", _direct.bind("res://assets/sons/musique/lit_ville.wav")], ["ancienne ambiance.wav", _direct.bind("res://assets/sons/ambiance.wav")], ["■ arrêter", func() -> void: _lecteur_direct.stop()]])


func _theme(theme: String) -> void:
	sons.jouer_le_theme(theme)
	_etat.text = "Thème « %s » : fondu de 4 s." % theme


## Comme en jeu : l'humeur change ; la crise arrive tout de suite, le reste à la fin du morceau.
## Ici on force l'enchaînement pour écouter sans attendre.
func _humeur(humeur: String) -> void:
	sons.jouer_le_theme(Musique.THEME_VILLE)
	sons.regler_l_humeur(humeur)
	if sons._musique != null:
		sons._musique._enchainer(Musique.piste_pour(Musique.THEME_VILLE, humeur))
	_etat.text = "Ville, humeur « %s » (en jeu : la crise coupe tout de suite, le reste attend la fin du morceau)." % humeur


func _motif(nom: String) -> void:
	sons.jouer_un_motif(nom)
	_etat.text = "Motif « %s » : le lit baisse pendant le motif puis remonte." % nom


func _direct(chemin: String) -> void:
	_lecteur_direct.stream = load(chemin)
	_lecteur_direct.play()
	_etat.text = "Fichier seul : %s" % chemin.get_file()


func _titre(parent: Control, texte: String) -> void:
	var l := Label.new()
	l.text = texte
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color("5fd3c8"))
	parent.add_child(l)


func _rangee(parent: Control, boutons: Array) -> void:
	var grille := HFlowContainer.new()
	grille.add_theme_constant_override("h_separation", 6)
	grille.add_theme_constant_override("v_separation", 6)
	for b: Array in boutons:
		var bouton := Button.new()
		bouton.text = b[0]
		bouton.pressed.connect(b[1])
		grille.add_child(bouton)
	parent.add_child(grille)


func _exit_tree() -> void:
	# Comme dans le jeu : un flux qui joue encore à la fermeture resterait gardé par le moteur.
	_lecteur_direct.stop()
	_lecteur_direct.stream = null
