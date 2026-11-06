class_name FicheDInformation
extends Panel
## La fiche d'info : toucher un bâtiment (sans outil en main) l'ouvre
## (traduction de src/game/FicheDInformation.ts).
##
## Pour une habitation, elle dit ce qui est présent et ce qui manque pour
## monter d'un niveau. Elle ne calcule rien : tout vient de la simulation
## (`diagnostic_de_la_maison`), elle ne fait que mettre en mots.
##
## Son fond arrête le doigt : un toucher sur la fiche ne vise pas la case
## cachée dessous.

signal fermee

const LARGEUR: float = 230.0
const MARGE_INTERNE: float = 8.0
const AUCUNE_CASE := Vector2i(-1, -1)

var _ville: Ville
var _texte: RichTextLabel
var _bouton_fermer: Bouton
var case_choisie := AUCUNE_CASE
var _haut: float = 0.0


func _init(ville: Ville) -> void:
	_ville = ville
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", Affichage.boite(Color(Affichage.COULEUR_FOND_BARRE, 0.94), Affichage.COULEUR_BORD_FICHE, 1))

	# Un texte riche : les « oui » en vert, les « non » et l'alerte de feu en rouge-orangé.
	_texte = RichTextLabel.new()
	_texte.bbcode_enabled = true
	_texte.fit_content = true
	_texte.scroll_active = false
	_texte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texte.add_theme_font_size_override("normal_font_size", 11)
	_texte.add_theme_color_override("default_color", Affichage.COULEUR_TEXTE)
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texte.position = Vector2(MARGE_INTERNE, MARGE_INTERNE)
	_texte.size.x = LARGEUR - MARGE_INTERNE * 2.0 - 30.0
	add_child(_texte)

	_bouton_fermer = Bouton.new("X", cacher)
	add_child(_bouton_fermer)

	visible = false


func est_ouverte() -> bool:
	return case_choisie != AUCUNE_CASE


## Ouvre la fiche sur une case. S'il n'y a rien à y voir (de l'herbe, de
## l'eau), elle se ferme : toucher le vide referme la fiche.
func montrer(x: int, y: int) -> void:
	if not ReglesCarte.est_dans_la_carte(_ville.carte, x, y) \
			or ReglesCarte.lire_case(_ville.carte, x, y).batiment == Case.AUCUN_BATIMENT:
		cacher()
		return

	case_choisie = Vector2i(x, y)
	rafraichir()


## Remet le texte à jour (un mois a passé, une construction a eu lieu…).
func rafraichir() -> void:
	if not est_ouverte():
		return

	var c := ReglesCarte.lire_case(_ville.carte, case_choisie.x, case_choisie.y)

	# Le bâtiment a pu disparaître (démolition, annulation, incendie).
	if c.batiment == Case.AUCUN_BATIMENT:
		cacher()
		return

	var diagnostic: Variant = ReglesMaisons.diagnostic_de_la_maison(_ville, case_choisie.x, case_choisie.y)
	var description := _decrire_une_habitation(diagnostic) if diagnostic != null else _decrire_un_batiment(c)
	var alerte := ("\n" + Affichage.coloree("EN FEU : posez des gardiens à portée avant le mois prochain !", Affichage.COULEUR_NON)) if c.en_feu else ""

	_texte.text = description + alerte
	visible = true
	_dimensionner()


func cacher() -> void:
	var etait_ouverte := est_ouverte()
	case_choisie = AUCUNE_CASE
	visible = false
	if etait_ouverte:
		fermee.emit()


## Place la fiche en haut à gauche, juste sous la barre du haut.
func placer(haut: float) -> void:
	_haut = haut
	_dimensionner()


func _dimensionner() -> void:
	# Le texte calcule sa hauteur d'après ses lignes.
	_texte.size.y = 0
	var hauteur := maxf(_texte.get_combined_minimum_size().y + MARGE_INTERNE * 2.0, 36.0)
	position = Vector2(4, _haut + 4)
	size = Vector2(LARGEUR, hauteur)
	_bouton_fermer.deplacer(LARGEUR - 30.0, 3, 26, 26)


func _decrire_une_habitation(d: Dictionary) -> String:
	var habitants: int = d["habitants"]
	var lignes: Array[String] = ["%s · %d âme%s" % [DonneesMaisons.NOM_DU_NIVEAU[d["niveau"]], habitants, "" if habitants <= 1 else "s"]]

	if d["niveau_suivant"] == "":
		lignes.append("Niveau maximum atteint.")
	else:
		lignes.append("Pour devenir %s :" % String(DonneesMaisons.NOM_DU_NIVEAU[d["niveau_suivant"]]).to_lower())

		if d["route_exigee"]:
			lignes.append("%s Chemin à côté" % _coche(d["touche_une_route"]))

		for besoin in d["besoins"]:
			var precision := ""
			if besoin["arrete_par_le_grenier"]:
				precision = " (entrepôt vide)"
			elif besoin["arrete_faute_de_travailleurs"]:
				precision = " (à l'arrêt : pas assez de travailleurs)"
			lignes.append("%s %s%s" % [_coche(besoin["couvert"]), String(DonneesServices.NOM_DU_SERVICE[besoin["service"]]).capitalize(), precision])

		if d["prete_pour_monter"]:
			lignes.append("Elle monte dans %d mois." % d["mois_avant_montee"])
		elif d["bloquee_par"] == "":
			lignes.append("Il manque ce qui est marqué « non ».")

	# Une nuisance passe avant tout le reste : c'est elle qui empêche de monter.
	if d["bloquee_par"] != "":
		lignes.append("BLOQUÉE au niveau %s : %s trop proche." % [
			DonneesMaisons.NOM_DU_NIVEAU[d["niveau_max"]],
			String(DonneesBatiments.BATIMENTS[d["bloquee_par"]]["nom"]).to_lower()])

	if d["va_redescendre"]:
		lignes.append("Attention : un service du niveau actuel manque, elle va redescendre.")

	return "\n".join(lignes)


func _decrire_un_batiment(c: Case) -> String:
	var definition: Dictionary = DonneesBatiments.BATIMENTS[c.batiment]
	var lignes: Array[String] = [definition["nom"]]

	if definition["service"] != null and definition["rayon"] != null:
		lignes.append("Service : %s" % DonneesServices.NOM_DU_SERVICE[definition["service"]])

	if definition["rayon"] != null:
		lignes.append("Rayon : %d cases" % definition["rayon"])

	# Les routes ne vieillissent pas : leur âge n'intéresse personne.
	if definition["entretien"] > 0:
		var vieux := " — vieux (plus de %d), il peut s'ébouler" % DonneesImprevus.DUREE_DE_VIE_EN_MOIS \
				if ReglesImprevus.est_vieux(c) else ""
		lignes.append("Âge : %d mois%s" % [c.age, vieux])

	if c.mois_d_inondation > 0:
		lignes.append("Inondée : ne produit rien pendant encore %d mois" % c.mois_d_inondation)

	var travailleurs := ReglesMainDOeuvre.travailleurs_de(c.batiment)
	if c.est_a_l_arret():
		lignes.append("À L'ARRÊT : il manque %d travailleur%s (sur %d)." % [
			c.travailleurs_manquants, "s" if c.travailleurs_manquants > 1 else "", travailleurs])
	elif travailleurs > 0:
		lignes.append("Travailleurs : %d" % travailleurs)

	if c.batiment == DonneesBatiments.BATIMENT_GRENIER:
		lignes.append("Offrandes de la ville : %d / %d" % [_ville.ble, ReglesVille.capacite_de_stockage(_ville)])

	return "\n".join(lignes)


## « oui » ou « non » devant un besoin. (Les coches ✓ ✗ de la version web
## n'existent pas dans la police par défaut de Godot.)
func _coche(present: bool) -> String:
	if present:
		return Affichage.coloree("(oui)", Affichage.COULEUR_OUI)
	return Affichage.coloree("(non)", Affichage.COULEUR_NON)
