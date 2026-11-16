class_name PanneauObjectifs
extends Panel
## Les objectifs et les menaces (nuit 3), repliables, sur le côté droit sous la barre du haut :
## l'objectif d'âmes (et l'an limite), le prochain sacrifice au Roi Sans-Tête, les travailleurs,
## l'entretien, et les jauges des dangers qui montent (mécontentement, disette, dette).
## Une pastille de couleur dit l'état de chaque ligne (bon, attention, danger).
##
## Il ne calcule rien : la scène lui donne les chiffres (lus dans la simulation).

signal fermeture_demandee
## Le joueur clique sur sa déclaration d'âmes : il veut passer à la suivante.
signal declaration_suivante_demandee
## Le joueur veut bâtir l'étage suivant du Colosse (REGLES.md, 17.3).
signal etage_du_colosse_demande

## 102 points : 12 % de la largeur de l'écran (plafond de DESIGN_REFONTE.md §6).
const LARGEUR: float = 102.0
const MARGE: float = 5.0

## Une jauge : rainure creuse, remplissage ambre → rouge, marque de seuil en os.
class Jauge:
	extends Control
	var rapport: float = 0.0
	var seuil: float = -1.0
	## Couleur fixe du remplissage (transparente : de l'ambre au rouge selon le remplissage).
	var couleur := Color(0, 0, 0, 0)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Affichage.HUD_CREUX)
		var teinte := couleur if couleur.a > 0.0 else Affichage.ETAT_ATTENTION.lerp(Affichage.ETAT_DANGER, rapport)
		if rapport > 0.0:
			draw_rect(Rect2(r.position, Vector2(r.size.x * rapport, r.size.y)), teinte)
			draw_rect(Rect2(r.position, Vector2(r.size.x * rapport, r.size.y * 0.4)), Color(1, 1, 1, 0.18))
		if seuil >= 0.0:
			var x := r.size.x * seuil
			draw_line(Vector2(x, -1), Vector2(x, r.size.y + 1), Affichage.HUD_OS, 1.0)
		draw_rect(r, Affichage.HUD_METAL.darkened(0.2), false, 0.8)


var _boite: VBoxContainer
var _titre: Label
var _bouton_fermer: Bouton


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", ThemeHud.panneau(true))
	_boite = VBoxContainer.new()
	_boite.add_theme_constant_override("separation", 2)
	_boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boite.position = Vector2(MARGE, MARGE)
	add_child(_boite)
	_titre = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TITRE)
	_titre.text = "Objectifs"
	add_child(_titre)
	_bouton_fermer = Bouton.new("", func() -> void: fermeture_demandee.emit()).en_rond("fermer")
	add_child(_bouton_fermer)


## `d` : ames, objectif, an_limite, partie_libre, sacrifice_mois, sacrifice_montant,
## travailleurs_utilises, travailleurs_disponibles, a_l_arret, entretien, et `menaces`
## (liste de { nom, valeur, maximum, seuil }).
func mettre_a_jour(d: Dictionary) -> void:
	for enfant in _boite.get_children():
		_boite.remove_child(enfant)
		enfant.queue_free()
	_boite.add_child(_espace(14.0))

	var ames: int = d["ames"]
	var objectif: int = d["objectif"]
	if d["partie_libre"]:
		_ligne("Partie libre", Affichage.ETAT_BON)
		_note(Affichage.ames(ames))
	else:
		var etat := Affichage.ETAT_BON if ames >= objectif else (Affichage.ETAT_DANGER if d.get("objectif_en_alerte", false) else Affichage.ETAT_ATTENTION)
		_ligne("Âmes %d/%d" % [ames, objectif], etat)
		var barre := Jauge.new()
		barre.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0 - 13.0, 5.0)
		barre.rapport = clampf(float(ames) / float(maxi(objectif, 1)), 0.0, 1.0)
		var marge := MarginContainer.new()
		marge.add_theme_constant_override("margin_left", 10)
		marge.add_child(barre)
		marge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_boite.add_child(marge)
		# La jauge de l'objectif se remplit en turquoise, pas en couleur de danger.
		barre.couleur = Affichage.HUD_ACTIF
		var suivant := String(d.get("palier_suivant_nom", ""))
		_note(("vers : %s" % suivant) if suivant != "" else String(d.get("palier_nom", "")))
		_note("fin : an %d" % d["an_limite"])
	if d.has("score"):
		_ligne("Score %d" % d["score"], Affichage.ETAT_BON)
		if d.has("carte"):
			_note(String(d["carte"]))

	# Le décret du Roi de l'année (section 15) : nom, condition, avancée, mois du jugement.
	var decret: Dictionary = d.get("decret", {})
	if not decret.is_empty():
		_ligne("Décret : %s" % decret["nom"], Affichage.ETAT_BON if decret["rempli"] else Affichage.ETAT_ATTENTION)
		_note(String(decret["condition"]))
		_note("%s · jugé au mois %d" % ["tenu" if decret["rempli"] else "%d / %d" % [decret["valeur"], decret["cible"]], decret["mois"]])

	# Le Colosse (17.3) : étages bâtis, et le bouton quand un sceau attend son étage.
	if d.has("colosse_etages"):
		_ligne("Colosse %d/%d" % [d["colosse_etages"], d["colosse_total"]], Affichage.ETAT_BON)
		if d.get("colosse_en_attente", false):
			var bouton_etage := Bouton.new("Bâtir : %d" % d["colosse_cout"], func() -> void: etage_du_colosse_demande.emit()).serre()
			bouton_etage.name = "EtageDuColosse"
			bouton_etage.disabled = not d.get("colosse_possible", false)
			bouton_etage.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD_MIN)
			bouton_etage.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0 - 12.0, 13.0)
			bouton_etage.tooltip_text = "%s du Colosse, %d oboles. Bonus : %s." % [d["colosse_nom"], d["colosse_cout"], d["colosse_bonus"]]
			var marge_de_l_etage := MarginContainer.new()
			marge_de_l_etage.add_theme_constant_override("margin_left", 10)
			marge_de_l_etage.mouse_filter = Control.MOUSE_FILTER_IGNORE
			marge_de_l_etage.add_child(bouton_etage)
			_boite.add_child(marge_de_l_etage)
			_note("bonus : %s" % d["colosse_bonus"])
			if d.get("colosse_risque", false):
				_note("attention : il ne resterait pas de quoi payer le sacrifice")

	var mois: int = d["sacrifice_mois"]
	_ligne("Sacrifice", Affichage.ETAT_ATTENTION if mois <= 2 else Affichage.ETAT_BON)
	_note("ce mois-ci" if mois == 0 else "dans %d mois" % mois)
	_note("%d oboles" % d["sacrifice_montant"])
	# L'audit : pendant les mois d'avertissement, un clic change la déclaration.
	if d.get("declaration_possible", false):
		var bouton := Bouton.new(String(d["declaration_nom"]), func() -> void: declaration_suivante_demandee.emit()).serre()
		bouton.name = "Declaration"
		bouton.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD_MIN)
		bouton.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0 - 12.0, 13.0)
		bouton.tooltip_text = "Votre déclaration d'âmes au Roi Sans-Tête. Clic : changer."
		var marge_du_bouton := MarginContainer.new()
		marge_du_bouton.add_theme_constant_override("margin_left", 10)
		marge_du_bouton.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marge_du_bouton.add_child(bouton)
		_boite.add_child(marge_du_bouton)
		var controle: int = d["declaration_controle"]
		_note("aucun contrôle" if controle == 0 else "contrôle : %d %%" % controle)
		if controle > 0:
			_note("amende : %d" % d["declaration_amende"])

	var arret: int = d["a_l_arret"]
	_ligne("Travailleurs", Affichage.ETAT_DANGER if arret > 0 else Affichage.ETAT_BON)
	_note("%d / %d" % [d["travailleurs_utilises"], d["travailleurs_disponibles"]])
	if arret > 0:
		_note("%d bâtiment%s à l'arrêt" % [arret, "s" if arret > 1 else ""])
	_ligne("Entretien", Affichage.HUD_TEXTE_DISCRET)
	_note("%d oboles / mois" % d["entretien"])

	var menaces: Array = d["menaces"].filter(func(m: Dictionary) -> bool: return m["valeur"] > 0)
	_boite.add_child(_espace(2.0))
	if menaces.is_empty():
		_ligne("Aucune menace", Affichage.ETAT_BON)
	for m in menaces:
		var rapport := clampf(float(m["valeur"]) / float(m["maximum"]), 0.0, 1.0)
		# Le nom d'une menace prend toute la largeur (sa jauge dit déjà son état) : « Mécontentement »
		# tient ainsi sur une ligne.
		var nom := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.ETAT_ATTENTION.lerp(Affichage.ETAT_DANGER, rapport).lightened(0.25))
		nom.text = String(m["nom"])
		nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nom.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0, 0)
		_boite.add_child(nom)
		var jauge := Jauge.new()
		jauge.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0 - 13.0, 5.0)
		jauge.rapport = rapport
		jauge.seuil = float(m["seuil"]) / float(m["maximum"]) if m["seuil"] >= 0 else -1.0
		var marge := MarginContainer.new()
		marge.add_theme_constant_override("margin_left", 10)
		marge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marge.add_child(jauge)
		_boite.add_child(marge)
	_dimensionner()


func _espace(hauteur: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(1, hauteur)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Une ligne : une pastille d'état, puis le texte.
func _ligne(texte: String, etat: Color) -> void:
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 3)
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pastille := Control.new()
	pastille.custom_minimum_size = Vector2(6, 12)
	pastille.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pastille.draw.connect(func() -> void:
		var c := Vector2(3, 6.5)
		pastille.draw_circle(c, 3.2, Affichage.HUD_CREUX)
		pastille.draw_circle(c, 2.3, etat)
		pastille.draw_circle(c + Vector2(-0.7, -0.8), 0.8, Color(1, 1, 1, 0.35)))
	ligne.add_child(pastille)
	var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
	etiquette.text = texte
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0 - 9.0, 0)
	ligne.add_child(etiquette)
	_boite.add_child(ligne)


## Une précision en petit, sous la ligne d'avant.
func _note(texte: String) -> void:
	var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	etiquette.text = texte
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0 - 9.0, 0)
	var marge := MarginContainer.new()
	marge.add_theme_constant_override("margin_left", 10)
	marge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marge.add_child(etiquette)
	_boite.add_child(marge)


func _dimensionner() -> void:
	_boite.size = Vector2.ZERO
	var hauteur := _boite.get_combined_minimum_size().y + MARGE * 2.0
	size = Vector2(LARGEUR, hauteur)
	_titre.position = Vector2(MARGE + 2.0, MARGE - 2.0)
	_titre.size = Vector2(LARGEUR - 30.0, 14.0)
	_bouton_fermer.deplacer(LARGEUR - 18.0, 3.0, 15.0, 15.0)


## À droite, juste sous la barre du haut.
func placer(ecran: Vector2, haut: float) -> void:
	_dimensionner()
	position = Vector2(ecran.x - LARGEUR - 3.0, haut + 3.0)
