class_name FicheDInformation
extends Panel
## La fiche d'info : cliquer un bâtiment (sans outil en main) l'ouvre
## (traduction de src/game/FicheDInformation.ts).
##
## Pour une habitation, elle dit ce qui est présent et ce qui manque pour
## monter d'un niveau. Elle ne calcule rien : tout vient de la simulation
## (`diagnostic_de_la_maison`), elle ne fait que mettre en mots.
##
## Son fond arrête la souris : un clic sur la fiche ne vise pas la case
## cachée dessous.

signal fermee
## REGLES.md, section 20 (nuit 4) : le joueur a cliqué « Mettre au repos » ou « Réveiller » sur la case choisie.
signal repos_demande(case_: Vector2i)

const LARGEUR: float = 196.0
const MARGE_INTERNE: float = 8.0
## La miniature du bâtiment, à gauche du titre.
const COTE_MINIATURE: float = 30.0
const AUCUNE_CASE := Vector2i(-1, -1)

var _ville: Ville
var _texte: RichTextLabel
var _bouton_fermer: Bouton
var _bouton_repos: Bouton
const HAUTEUR_DU_BOUTON_REPOS: float = 22.0
var _miniature: TextureRect
var _titre: Label
var case_choisie := AUCUNE_CASE
var _haut: float = 0.0


func _init(ville: Ville) -> void:
	_ville = ville
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", ThemeHud.panneau(true))

	_miniature = ThemeHud.image_d_icone(null, COTE_MINIATURE)
	_miniature.position = Vector2(MARGE_INTERNE, MARGE_INTERNE - 2.0)
	add_child(_miniature)
	_titre = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TITRE)
	_titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_titre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_titre)

	# Un texte riche : coches vertes, croix rouges, et l'alerte de feu en rouge-orangé.
	_texte = RichTextLabel.new()
	_texte.bbcode_enabled = true
	_texte.fit_content = true
	_texte.scroll_active = false
	_texte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texte.add_theme_font_size_override("normal_font_size", Affichage.TEXTE_HUD_MIN)
	_texte.add_theme_color_override("default_color", Affichage.HUD_TEXTE)
	_texte.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.05, 0.8))
	_texte.add_theme_constant_override("outline_size", 2)
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texte.position = Vector2(MARGE_INTERNE, MARGE_INTERNE + COTE_MINIATURE + 2.0)
	_texte.size.x = LARGEUR - MARGE_INTERNE * 2.0
	add_child(_texte)

	_bouton_fermer = Bouton.new("", cacher).en_rond("fermer")
	add_child(_bouton_fermer)
	_bouton_repos = Bouton.new("", func() -> void: repos_demande.emit(case_choisie))
	_bouton_repos.visible = false
	add_child(_bouton_repos)

	visible = false


func est_ouverte() -> bool:
	return case_choisie != AUCUNE_CASE


## Ouvre la fiche sur une case. S'il n'y a rien à y voir (de l'herbe, de
## l'eau), elle se ferme : cliquer le vide referme la fiche (le clic droit et Échap aussi).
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
	var alerte := ("\n" + Affichage.coloree("EN FEU : posez des pompiers à portée avant le mois prochain !", Affichage.COULEUR_NON)) if c.en_feu else ""

	# La première ligne (le nom) devient le titre, à côté de la miniature.
	var lignes := (description + alerte).split("\n")
	_titre.text = lignes[0]
	lignes.remove_at(0)
	_texte.text = "\n".join(lignes)
	var nom_image := c.maison.niveau if c.maison != null else c.batiment
	var dessin := Affichage.image(Affichage.dessin(nom_image, case_choisie.x, case_choisie.y)) \
			if Affichage.IMAGES_DE_BATIMENTS.has(nom_image) else null
	_miniature.texture = dessin if dessin != null else Affichage.miniature_du_menu(nom_image)
	_bouton_repos.visible = ReglesVille.peut_mettre_au_repos(_ville, case_choisie.x, case_choisie.y)
	_bouton_repos.text = "Relancer" if c.au_repos else "Mettre en pause"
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
	var hauteur := maxf(_texte.get_combined_minimum_size().y + MARGE_INTERNE * 2.0 + COTE_MINIATURE + 2.0, 50.0)
	if _bouton_repos.visible:
		_bouton_repos.deplacer(MARGE_INTERNE, hauteur - MARGE_INTERNE + 2.0, LARGEUR - MARGE_INTERNE * 2.0, HAUTEUR_DU_BOUTON_REPOS)
		hauteur += HAUTEUR_DU_BOUTON_REPOS + 4.0
	position = Vector2(3, _haut + 3)
	size = Vector2(LARGEUR, hauteur)
	_titre.position = Vector2(MARGE_INTERNE + COTE_MINIATURE + 4.0, MARGE_INTERNE - 2.0)
	_titre.size = Vector2(LARGEUR - MARGE_INTERNE * 2.0 - COTE_MINIATURE - 24.0, COTE_MINIATURE)
	_bouton_fermer.deplacer(LARGEUR - 19.0, 4, 15, 15)


func _decrire_une_habitation(d: Dictionary) -> String:
	var habitants: int = d["habitants"]
	var lignes: Array[String] = ["%s · %d habitant%s" % [DonneesMaisons.NOM_DU_NIVEAU[d["niveau"]], habitants, "" if habitants <= 1 else "s"]]

	if d["niveau_suivant"] == "":
		lignes.append("Niveau maximum atteint.")
	else:
		lignes.append("Pour devenir %s :" % String(DonneesMaisons.NOM_DU_NIVEAU[d["niveau_suivant"]]).to_lower())

		if d["route_exigee"]:
			lignes.append("%s Chemin à %d cases ou moins" % [_coche(d["touche_une_route"]), DonneesMaisons.DISTANCE_MAX_AU_CHEMIN])

		for besoin in d["besoins"]:
			var precision := ""
			if besoin["arrete_par_le_grenier"]:
				precision = " (grenier vide)"
			elif besoin["arrete_faute_de_travailleurs"]:
				precision = " (à l'arrêt : pas assez de travailleurs)"
			lignes.append("%s %s%s" % [_coche(besoin["couvert"]), String(DonneesServices.NOM_DU_SERVICE[besoin["service"]]).capitalize(), precision])

		if d["prete_pour_monter"]:
			lignes.append("Elle monte dans %d mois." % d["mois_avant_montee"])
		elif d["bloquee_par"] == "":
			lignes.append("Il manque ce qui est marqué d'une croix.")

	# Une nuisance passe avant tout le reste : c'est elle qui empêche de monter.
	if d["bloquee_par"] != "":
		lignes.append("BLOQUÉE au niveau %s : %s trop proche." % [
			DonneesMaisons.NOM_DU_NIVEAU[d["niveau_max"]],
			String(DonneesBatiments.BATIMENTS[d["bloquee_par"]]["nom"]).to_lower()])

	if d["va_redescendre"]:
		var manques := ce_qui_manque_au_niveau_actuel(_ville, case_choisie.x, case_choisie.y, d["niveau"])
		if manques.is_empty():
			lignes.append("Attention : un service du niveau actuel manque, elle va redescendre.")
		else:
			lignes.append("Attention : elle va redescendre. Il lui manque : %s." % ", ".join(manques))

	return "\n".join(lignes)


## Ce que le niveau actuel de l'habitation exige et qu'elle n'a plus : les noms à afficher
## (« chemin », « oubli »…). Ne décide rien : relit les exigences de data/ et la couverture.
static func ce_qui_manque_au_niveau_actuel(ville: Ville, x: int, y: int, niveau: String) -> Array[String]:
	var manques: Array[String] = []
	if not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
		return manques
	if DonneesMaisons.ROUTE_EXIGEE[niveau] and not ReglesMaisons.touche_une_route(ville, x, y):
		manques.append("chemin")
	var couverture := ReglesRayons.services_qui_couvrent(ville, x, y)
	for service: String in DonneesMaisons.SERVICES_EXIGES[niveau]:
		if not couverture[service]:
			manques.append(String(DonneesServices.NOM_DU_SERVICE[service]))
	return manques


func _decrire_un_batiment(c: Case) -> String:
	var definition: Dictionary = DonneesBatiments.BATIMENTS[c.batiment]
	var lignes: Array[String] = [definition["nom"]]

	if definition["service"] != null and definition["rayon"] != null:
		lignes.append("Service : %s" % DonneesServices.NOM_DU_SERVICE[definition["service"]])

	if definition["rayon"] != null:
		lignes.append("Rayon : %d cases" % definition["rayon"])

	# Les routes ne vieillissent pas : leur âge n'intéresse personne.
	if definition["entretien"] > 0:
		var vieux := " — vieux (plus de %d), il peut s'effondrer" % DonneesImprevus.DUREE_DE_VIE_EN_MOIS \
				if ReglesImprevus.est_vieux(c) else ""
		lignes.append("Âge : %d mois%s" % [c.age, vieux])

	if c.mois_d_inondation > 0:
		lignes.append("MAUDIT PAR LE PASSEUR : à l'arrêt encore %d mois (ses travailleurs sont libres), puis il repart seul." % c.mois_d_inondation)

	var travailleurs := ReglesMainDOeuvre.travailleurs_de(c.batiment)
	if c.au_repos:
		lignes.append("EN PAUSE : il ne sert plus personne, ses frais sont réduits de moitié et ses %d travailleur%s sont libres." % [
			travailleurs, "s" if travailleurs > 1 else ""])
	elif c.est_a_l_arret():
		lignes.append("À L'ARRÊT : il manque %d travailleur%s (sur %d)." % [
			c.travailleurs_manquants, "s" if c.travailleurs_manquants > 1 else "", travailleurs])
	elif travailleurs > 0:
		lignes.append("Travailleurs : %d" % travailleurs)

	if c.batiment == DonneesBatiments.BATIMENT_GRENIER:
		lignes.append("Nourriture de la ville : %d / %d" % [_ville.ble, ReglesVille.capacite_de_stockage(_ville)])

	return "\n".join(lignes)


## Les pastilles devant un besoin : coche verte (présent), croix rouge (manquant).
const IMAGE_OUI: String = "res://assets/interface/coche_oui.png"
const IMAGE_NON: String = "res://assets/interface/coche_non.png"
const COTE_DE_LA_COCHE: int = 9


## La pastille devant un besoin. (Les coches ✓ ✗ n'existent pas dans la police :
## ce sont deux petites images, lisibles aussi sans la couleur.)
func _coche(present: bool) -> String:
	return "[img=%dx%d]%s[/img]" % [COTE_DE_LA_COCHE, COTE_DE_LA_COCHE, IMAGE_OUI if present else IMAGE_NON]
