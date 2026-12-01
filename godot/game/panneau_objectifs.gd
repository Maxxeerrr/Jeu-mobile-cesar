class_name PanneauObjectifs
extends Panel
## Les objectifs (nuit 3, resserrés le 2026-11-18), repliables, sur le côté droit sous la barre du haut :
## l'objectif d'âmes (et l'an limite), le décret du Roi, le Colosse, le prochain sacrifice au Roi
## Sans-Tête, les travailleurs et l'entretien. Une ligne par sujet : le nom à gauche, le chiffre à droite,
## une pastille de couleur pour l'état (bon, attention, danger).
##
## Les menaces (mécontentement, disette, dette, feux, contagion) ne sont plus ici : la jauge de
## mécontentement est toujours dans la barre du haut, et les dangers en cours dans le bandeau des alertes.
## Le panneau ne descend jamais sous `bas_max` : au-delà, son contenu défile.
##
## Il ne calcule rien : la scène lui donne les chiffres (lus dans la simulation).

signal fermeture_demandee
## Le joueur clique sur sa déclaration d'âmes : il veut passer à la suivante.
signal declaration_suivante_demandee
## Le joueur veut bâtir l'étage suivant du Colosse (REGLES.md, 17.3).
signal etage_du_colosse_demande
## Session « jouable » : le joueur veut voir le quartier presque illuminé (case du milieu du quartier).
signal quartier_demande(case_: Vector2i)
## Mission 2 : la souris passe sur une pastille de la frise des sceaux (texte de la bulle, et où).
signal survol_commence(texte: String, rect: Rect2)
signal survol_fini
## 2026-12-01 : le panneau résumé veut ouvrir la fenêtre des objectifs (tout le détail).
signal tout_voir_demande
## Nouvelles terres : le joueur veut la fenêtre des terres du Roi.
signal terres_demandees

## 150 points (18 % de la largeur de l'écran) : à 102, chaque ligne se coupait en deux ou trois.
const LARGEUR: float = 150.0
const MARGE: float = 5.0
const HAUTEUR_TITRE: float = 16.0
const RETRAIT: int = 9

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


var _defilement: ScrollContainer
var _boite: VBoxContainer
var _titre: Label
var _bouton_fermer: Bouton
var _haut: float = 29.0
var _bas_max: float = 400.0
var _ecran := Vector2(853.33, 480)
## Refonte du HUD (2026-11-24, docs/HUD.md) : le panneau est compact par défaut, une ligne par sujet ; les
## explications en petit (notes discrètes) passent dans la bulle de leur ligne. Le bouton « + » les déplie
## toutes. Les notes en couleur (un risque, des bâtiments à l'arrêt) restent toujours visibles.
static var details_ouverts: bool = false
var _bouton_details: Bouton
## La ligne en cours (ses notes vont dans sa bulle), et si la souris est sur une ligne.
var _notes_de_la_ligne: Array[String] = []
var _ligne_en_cours: Control
var _ligne_survolee := false
## 2026-12-01 (Max : « toutes les infos sont à l'écran ») : le panneau du jeu est un **résumé** (habitants, ordre et
## demande du Roi, et ce qui attend un clic) ; « Tout voir » ouvre la fenêtre des objectifs, où le même panneau
## (`dans_une_fenetre`) montre tout, explications comprises.
var resume := false
## Plus large dans la fenêtre des objectifs.
var _largeur: float = LARGEUR
var dans_une_fenetre := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", ThemeHud.panneau(true))
	_defilement = ScrollContainer.new()
	_defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defilement.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	add_child(_defilement)
	_boite = VBoxContainer.new()
	_boite.add_theme_constant_override("separation", 1)
	_boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boite.custom_minimum_size = Vector2(_largeur - MARGE * 2.0, 0)
	_defilement.add_child(_boite)
	_titre = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TITRE)
	_titre.text = "Objectifs"
	add_child(_titre)
	_bouton_fermer = Bouton.new("", func() -> void: fermeture_demandee.emit()).en_rond("fermer")
	add_child(_bouton_fermer)
	_bouton_details = Bouton.new("", basculer_les_details).en_rond("moins" if details_ouverts else "plus")
	_bouton_details.name = "Details"
	_bouton_details.tooltip_text = "Déplier ou replier les explications"
	add_child(_bouton_details)
	_dernieres_donnees = {}


var _dernieres_donnees: Dictionary = {}


## Pour la fenêtre des objectifs : tout montrer, plus large, sans titre ni boutons à soi.
func mettre_dans_une_fenetre(largeur_voulue: float) -> void:
	dans_une_fenetre = true
	_largeur = largeur_voulue
	_boite.custom_minimum_size = Vector2(_largeur - MARGE * 2.0, 0)
	remove_theme_stylebox_override("panel")
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())


## Déplie ou replie les explications de toutes les lignes.
func basculer_les_details() -> void:
	details_ouverts = not details_ouverts
	_bouton_details.glyphe = "moins" if details_ouverts else "plus"
	_bouton_details.queue_redraw()
	if not _dernieres_donnees.is_empty():
		mettre_a_jour(_dernieres_donnees)


## `d` : ames, objectif, an_limite, partie_libre, sacrifice_mois, sacrifice_montant,
## travailleurs_utilises, travailleurs_disponibles, a_l_arret, entretien (et, s'ils y sont : score,
## carte, decret, colosse_*, declaration_*, palier_*). Une clé `menaces` est ignorée (voir plus haut).
func mettre_a_jour(d: Dictionary) -> void:
	_dernieres_donnees = d
	# La frise survolée va être refaite : sa bulle s'efface (sinon elle resterait affichée sans pastille dessous).
	var frise_avant := _boite.find_child("FriseDesSceaux", true, false) as FriseDesSceaux
	if (frise_avant != null and frise_avant.est_survolee()) or _ligne_survolee:
		_ligne_survolee = false
		survol_fini.emit()
	_ligne_en_cours = null
	_notes_de_la_ligne = []
	for enfant in _boite.get_children():
		_boite.remove_child(enfant)
		enfant.queue_free()

	# Session « jouable » (REGLES.md 21.7) : le prochain petit objectif, en tête et toujours visible, tant qu'il en reste.
	var premier_pas := String(d.get("premier_pas", ""))
	if premier_pas != "":
		_ligne("Premiers pas", "%d / %d" % [d.get("premiers_pas_faits", 0), d.get("premiers_pas_total", 0)], Affichage.ETAT_ATTENTION)
		_note("→ %s" % premier_pas, Affichage.HUD_ACTIF)
		_note("Chaque premier pas rapporte un peu d'or. Ensuite : grandir jusqu'au rang « Hameau ».")

	var ames: int = d["ames"]
	var objectif: int = d["objectif"]
	if d["partie_libre"]:
		_ligne("Partie libre", Affichage.ames(ames), Affichage.ETAT_BON)
	else:
		var etat := Affichage.ETAT_BON if ames >= objectif else (Affichage.ETAT_DANGER if d.get("objectif_en_alerte", false) else Affichage.ETAT_ATTENTION)
		_ligne("Habitants", "%s / %s" % [Aide._milliers(ames), Aide._milliers(objectif)], etat)
		var barre := Jauge.new()
		barre.custom_minimum_size = Vector2(_largeur - MARGE * 2.0 - RETRAIT - 2.0, 4.0)
		barre.rapport = clampf(float(ames) / float(maxi(objectif, 1)), 0.0, 1.0)
		# La jauge de l'objectif se remplit en turquoise, pas en couleur de danger.
		barre.couleur = Affichage.HUD_ACTIF
		_en_retrait(barre)
		var suivant := String(d.get("palier_suivant_nom", ""))
		# 2026-11-22 : « Âmes 0 / 1500 » se lisait comme un objectif à atteindre pour gagner ; c'est le prochain palier.
		if suivant != "":
			_note("Prochain rang : « %s »" % suivant)
		else:
			_note("Rang : « %s »" % String(d.get("palier_nom", "")))
		_note("Fin du règne : an %d" % d["an_limite"])
	if d.has("score") and not resume:
		_ligne("Score", Aide._milliers(int(d["score"])), Affichage.ETAT_BON)
		# Session « jouable » (G12) : chaque ligne a sa phrase d'explication (bulle au survol, ou panneau déplié).
		_note("Compté à la fin de l'an %d : habitants + %s par rang + %s par étage du Colosse + %s par quartier illuminé." % [
				DonneesScenario.AN_LIMITE, Aide._milliers(DonneesScenario.POINTS_PAR_PALIER),
				Aide._milliers(DonneesScenario.POINTS_PAR_ETAGE_DU_COLOSSE), Aide._milliers(DonneesQuartiers.POINTS_PAR_QUARTIER)])

	# Session « jouable » : les quartiers illuminés (REGLES.md, 21.5), dès qu'il y en a un ou presque.
	var illumines: int = d.get("quartiers_illumines", 0)
	var conseil := String(d.get("quartier_conseil", ""))
	if (illumines > 0 or conseil != "") and not resume:
		_ligne("Quartiers illuminés", "%d" % illumines, Affichage.ETAT_BON if illumines > 0 else Affichage.ETAT_ATTENTION)
		_note("Un carré de %d × %d cases dont toutes les maisons (%d au moins) sont allumées : 4 services ou plus." % [
				DonneesQuartiers.COTE, DonneesQuartiers.COTE, DonneesQuartiers.HABITATIONS_MINIMUM])
		_note("Chacun : +%d %% d'impôt sur ses habitants, +%d points au score." % [roundi(DonneesQuartiers.BONUS_D_IMPOT * 100.0), DonneesQuartiers.POINTS_PAR_QUARTIER])
		if conseil != "":
			_note(conseil, Affichage.HUD_OR)
			var quartier: Vector2i = d.get("quartier_presque", Vector2i(-1, -1))
			if quartier.x >= 0:
				var milieu := quartier * DonneesQuartiers.COTE + Vector2i.ONE * (DonneesQuartiers.COTE / 2)
				var voir := _petit_bouton("Voir le quartier", func() -> void: quartier_demande.emit(milieu))
				voir.name = "VoirLeQuartier"

	# Le décret du Roi de l'année (section 15) : nom, condition, avancée, mois du jugement.
	var decret: Dictionary = d.get("decret", {})
	if not decret.is_empty():
		# Mission 2 : un décret qui interdit (cible 0) est « rompu », pas « 1 / 0 ».
		var avancee := "%s / %s" % [Aide._milliers(int(decret["valeur"])), Aide._milliers(int(decret["cible"]))] if int(decret["cible"]) > 0 else "rompu"
		# « Garder de l'or » : la jauge est en or (en milliers, sinon le chiffre déborde).
		if String(decret.get("genre", "")) == "or_garde":
			avancee = "%s / %s" % [Aide._milliers(int(decret["valeur"])), Aide._milliers(int(decret["cible"]))]
		# Refonte du HUD : le nom du décret sous la ligne, toujours visible (« Décret : Grande ville » était coupé).
		_ligne("Ordre du Roi", "tenu" if decret["rempli"] else avancee,
				Affichage.ETAT_BON if decret["rempli"] else Affichage.ETAT_ATTENTION)
		_note("« %s »" % decret["nom"], Affichage.HUD_TEXTE)
		# 2026-11-22 : la condition, puis ce qu'on gagne et ce qu'on risque, sans le mot « sceau » (expliqué dans l'Aide).
		_note("%s, d'ici le mois %d" % [String(decret["condition"]), decret["mois"]])
		_note("Tenu : un étage du Colosse à bâtir · raté : −%d %% du trésor" % int(decret.get("penalite", roundi(DonneesDecrets.PENALITE_PART_DU_TRESOR * 100.0))))
		# Session « jouable » : « Deuil » dit quel lieu démolir pour faire le moins de mal, et montre où il est.
		var lieu: Vector2i = decret.get("conseil", Vector2i(-1, -1))
		if lieu.x >= 0:
			_note("Conseil : ce « %s » prive le moins de maisons" % String(decret.get("nom_du_conseil", "")), Affichage.HUD_OR)
			var voir := _petit_bouton("Voir ce lieu", func() -> void: quartier_demande.emit(lieu))
			voir.name = "VoirLeLieuDuDeuil"

	# Nuit 5 : la demande du Roi en cours (REGLES.md, 22).
	if String(d.get("demande_texte", "")) != "":
		_ligne("Caprice du Roi", "tenu" if d["demande_remplie"] else "mois %d" % DonneesDemandes.MOIS_DU_VERDICT,
				Affichage.ETAT_BON if d["demande_remplie"] else Affichage.ETAT_ATTENTION)
		_note(String(d["demande_texte"]), Affichage.HUD_TEXTE)

	# Nouvelles terres (REGLES.md, 23) : une terre à vendre que l'on peut payer attend un clic (même dans le résumé).
	if int(d.get("terre_a_vendre", -1)) > 0:
		_ligne("Terre à vendre", "%s or" % Aide._milliers(int(d["terre_a_vendre"])), Affichage.ETAT_BON)
		var voir_les_terres := _petit_bouton("Voir les terres (T)", func() -> void: terres_demandees.emit())
		voir_les_terres.name = "VoirLesTerres"

	# Le Colosse (17.3) : étages bâtis, et le bouton quand un sceau attend son étage.
	if d.has("colosse_etages") and resume:
		# Résumé : le Colosse n'apparaît que quand un étage attend un clic.
		if d.get("colosse_en_attente", false) and d.get("colosse_possible", false):
			_ligne("Colosse", "%d / %d" % [d["colosse_etages"], d["colosse_total"]], Affichage.ETAT_BON)
			var bouton_resume := _petit_bouton("Bâtir : %s or" % Aide._milliers(int(d["colosse_cout"])), func() -> void: etage_du_colosse_demande.emit())
			bouton_resume.name = "EtageDuColosse"
			if bouton_resume.is_inside_tree():
				bouton_resume.surligner(true)
	elif d.has("colosse_etages"):
		_ligne("Colosse", "%d / %d" % [d["colosse_etages"], d["colosse_total"]], Affichage.ETAT_BON)
		_note("La statue du Roi : chaque ordre tenu permet d'en bâtir un étage, payé en or. Un étage : un petit bonus et %s points." % Aide._milliers(DonneesScenario.POINTS_PAR_ETAGE_DU_COLOSSE))
		if decret.is_empty() and d["colosse_etages"] == 0:
			_note("un étage à chaque ordre du Roi tenu (dès l'an %d)" % DonneesDecrets.PREMIER_AN)
		# Mission 2 : la frise des sceaux du règne, dès le premier décret.
		if int(d.get("an", 1)) >= DonneesDecrets.PREMIER_AN and d.has("jugements"):
			var frise := FriseDesSceaux.new()
			frise.name = "FriseDesSceaux"
			frise.lire(d["jugements"], int(d["an"]), bool(d.get("decret_en_cours", false)))
			frise.activer_les_bulles(String(decret.get("nom", "")))
			frise.survol_commence.connect(func(texte: String, rect: Rect2) -> void: survol_commence.emit(texte, rect))
			frise.survol_fini.connect(func() -> void: survol_fini.emit())
			frise.custom_minimum_size = Vector2(_largeur - MARGE * 2.0 - RETRAIT - 2.0, 11.0)
			_en_retrait(frise)
		if d.get("colosse_en_attente", false):
			# Mission 2 : « Bâtir l'étage : 12000 oboles » était coupé dans le bouton ; le prix est écrit en milliers.
			var bouton_etage := _petit_bouton("Bâtir : %s or" % Aide._milliers(int(d["colosse_cout"])), func() -> void: etage_du_colosse_demande.emit())
			bouton_etage.name = "EtageDuColosse"
			bouton_etage.disabled = not d.get("colosse_possible", false)
			# Mission 2 : un sceau attend son étage et le trésor suffit : le bouton pulse (comme les guides du tutoriel),
			# pour qu'un débutant ne laisse pas dormir son sceau.
			if d.get("colosse_possible", false) and bouton_etage.is_inside_tree():
				bouton_etage.surligner(true)
			bouton_etage.tooltip_text = "%s du Colosse, %s or. Bonus : %s." % [d["colosse_nom"], Aide._milliers(int(d["colosse_cout"])), d["colosse_bonus"]]
			_note("bonus : %s" % d["colosse_bonus"])
			if d.get("colosse_risque", false):
				_note("attention : il ne resterait pas de quoi payer la taxe du Roi", Affichage.ETAT_ATTENTION)

	var mois: int = d["sacrifice_mois"]
	# Nuit 5 : la taxe ne prend place ici que quand elle approche (tout est dans la fenêtre Finances).
	if mois <= DonneesEconomie.MOIS_D_AVERTISSEMENT_DU_TRIBUT and (not resume or mois <= 1):
		_ligne("Taxe du Roi", "ce mois-ci" if mois == 0 else "dans %d mois" % mois, Affichage.ETAT_ATTENTION if mois <= 2 else Affichage.ETAT_BON)
		# 2026-11-22 : « 0 oboles » seul ne disait pas ce que c'est ; on dit comment le sacrifice se calcule.
		# Mission 2 : le détail suit la déclaration et le bonus du Colosse (TableauDeBord.detail_du_sacrifice).
		_note("%s or" % Aide._milliers(int(d["sacrifice_montant"])))
		if String(d.get("sacrifice_detail", "")) != "":
			_note(String(d["sacrifice_detail"]))
	# L'audit : pendant les mois d'avertissement, un clic change la déclaration.
	if d.get("declaration_possible", false) and not resume:
		var bouton := _petit_bouton(String(d["declaration_nom"]), func() -> void: declaration_suivante_demandee.emit())
		bouton.name = "Declaration"
		bouton.tooltip_text = "Votre déclaration d'habitants au Roi Sans-Tête. Clic : changer."
		var controle: int = d["declaration_controle"]
		_note("aucun contrôle" if controle == 0 else "contrôle : %d %% · amende : %d" % [controle, d["declaration_amende"]])

	var arret: int = d["a_l_arret"]
	# Rien à dire tant que rien n'est bâti : pas de « Travailleurs 0 / 0 » ni d'« Entretien 0 / mois ».
	if (d["travailleurs_disponibles"] == 0 and d["travailleurs_utilises"] == 0 and d["entretien"] == 0 and arret == 0) \
			or (resume and arret == 0):
		_finir()
		return
	_ligne("Travailleurs", "%s / %s" % [Aide._milliers(int(d["travailleurs_utilises"])), Aide._milliers(int(d["travailleurs_disponibles"]))], Affichage.ETAT_DANGER if arret > 0 else Affichage.ETAT_BON)
	_note("La moitié des habitants travaille. Un bâtiment sans assez de travailleurs s'arrête.")
	if arret > 0:
		_note("%d bâtiment%s à l'arrêt" % [arret, "s" if arret > 1 else ""], Affichage.ETAT_DANGER.lightened(0.3))
	_finir()


func _finir() -> void:
	if resume:
		var tout := _petit_bouton("Tout voir", func() -> void: tout_voir_demande.emit())
		tout.name = "ToutVoir"
		(tout.get_parent() as MarginContainer).add_theme_constant_override("margin_left", 0)
		tout.custom_minimum_size.x = _largeur - MARGE * 2.0 - 2.0
	_dimensionner()


func _en_retrait(controle: Control) -> void:
	var marge := MarginContainer.new()
	marge.add_theme_constant_override("margin_left", RETRAIT)
	marge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marge.add_child(controle)
	_boite.add_child(marge)


func _petit_bouton(texte: String, action: Callable) -> Bouton:
	var bouton := Bouton.new(texte, action).serre()
	bouton.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD_MIN)
	bouton.custom_minimum_size = Vector2(_largeur - MARGE * 2.0 - RETRAIT - 2.0, 14.0)
	_en_retrait(bouton)
	return bouton


## Une ligne : une pastille d'état, le nom, puis le chiffre serré à droite.
func _ligne(texte: String, valeur: String, etat: Color) -> void:
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 3)
	# La souris passe (pour faire défiler le panneau) et montre les explications de la ligne dans une bulle.
	ligne.mouse_filter = Control.MOUSE_FILTER_PASS
	var notes: Array[String] = []
	_notes_de_la_ligne = notes
	_ligne_en_cours = ligne
	ligne.mouse_entered.connect(func() -> void:
		if notes.is_empty():
			return
		_ligne_survolee = true
		survol_commence.emit("%s\n%s" % [texte, "\n".join(notes)], ligne.get_global_rect()))
	ligne.mouse_exited.connect(func() -> void:
		if _ligne_survolee:
			_ligne_survolee = false
			survol_fini.emit())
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
	etiquette.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	etiquette.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	etiquette.clip_text = true
	ligne.add_child(etiquette)
	var chiffre := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TITRE)
	chiffre.text = valeur
	chiffre.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ligne.add_child(chiffre)
	_boite.add_child(ligne)


## Une précision en petit, sous la ligne d'avant.
func _note(texte: String, couleur: Color = Affichage.HUD_TEXTE_DISCRET) -> void:
	var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, couleur)
	etiquette.text = texte
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette.custom_minimum_size = Vector2(_largeur - MARGE * 2.0 - RETRAIT - 2.0, 0)
	_en_retrait(etiquette)
	# Une explication discrète va dans la bulle de sa ligne, et ne s'affiche que panneau déplié ; une note en
	# couleur (un risque) reste toujours visible.
	if couleur == Affichage.HUD_TEXTE_DISCRET:
		_notes_de_la_ligne.append(texte)
		etiquette.get_parent().visible = details_ouverts or dans_une_fenetre


func _dimensionner() -> void:
	_boite.size = Vector2.ZERO
	_bouton_details.visible = not resume and not dans_une_fenetre
	if dans_une_fenetre:
		# Dans la fenêtre des objectifs : pas de titre ni de boutons à soi, la fenêtre décide de la place.
		_titre.visible = false
		_bouton_fermer.visible = false
		var hauteur_du_contenu := _boite.get_combined_minimum_size().y
		_defilement.position = Vector2.ZERO
		_defilement.size = Vector2(_boite.custom_minimum_size.x + 4.0, minf(hauteur_du_contenu, 340.0))
		custom_minimum_size = _defilement.size
		size = custom_minimum_size
		return
	var contenu := _boite.get_combined_minimum_size().y
	var hauteur_max := maxf(_bas_max - _haut - 3.0, 60.0)
	var hauteur := minf(contenu + HAUTEUR_TITRE + MARGE * 2.0, hauteur_max)
	size = Vector2(_largeur, hauteur)
	_titre.position = Vector2(MARGE + 2.0, MARGE - 2.0)
	_titre.size = Vector2(_largeur - 42.0, 14.0)
	_bouton_fermer.deplacer(_largeur - 18.0, 3.0, 15.0, 15.0)
	_bouton_details.deplacer(_largeur - 35.0, 3.0, 15.0, 15.0)
	_defilement.position = Vector2(MARGE, MARGE + HAUTEUR_TITRE)
	_defilement.size = Vector2(_largeur - MARGE * 2.0 + 2.0, hauteur - HAUTEUR_TITRE - MARGE * 2.0)
	position = Vector2(_ecran.x - _largeur - 3.0, _haut + 3.0)


## À droite, juste sous la barre du haut ; jamais plus bas que `bas_max` (le haut de la barre du bas).
func placer(ecran: Vector2, haut: float, bas_max: float = -1.0) -> void:
	_ecran = ecran
	_haut = haut
	_bas_max = bas_max if bas_max > 0.0 else ecran.y - 6.0
	_dimensionner()
