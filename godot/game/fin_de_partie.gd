class_name FinDePartie
extends Control
## L'écran de victoire ou de défaite (REGLES.md, section 13.5).
##
## Il couvre tout l'écran et arrête la souris : on ne peut plus rien toucher
## dessous. Il ne décide rien : il lit la ville et met en mots.

## Le joueur choisit de continuer à jouer après une victoire.
signal continuer_demande
signal nouvelle_partie_demandee

const LARGEUR_BOITE: float = 440.0
const HAUTEUR_DU_CONSEIL: float = 50.0

var _fond: ColorRect
var _boite: Panel
var _titre: Label
var _raison: Label
var _chiffres: Label
## Après une défaite : un conseil pour la prochaine partie.
var _conseil: Label
## Mission 2 : la frise des sceaux du règne (une pastille par décret jugé), et son compte.
var _frise: FriseDesSceaux
var _texte_de_la_frise: Label
var _bulle: Infobulle
## Mission 2 : la courbe du règne (les âmes à la fin de chaque année), et sa légende.
var _courbe: CourbeDuRegne
var _texte_de_la_courbe: Label
const HAUTEUR_DE_LA_COURBE: float = 44.0
const HAUTEUR_DE_LA_FRISE: float = 26.0
var _bouton_continuer: Bouton
var _bouton_nouvelle_partie: Bouton
## Nuit 3 : l'image d'accroche en fond (assombrie), l'emblème du Roi Sans-Tête au-dessus du titre,
## et un titre qui luit (or pour la victoire, braise pour la défaite).
var _accroche: TextureRect
var _embleme: TextureRect
var _gagne := false
var _temps := 0.0
## Des lueurs qui montent derrière la boîte : or pour la victoire, braises pour la défaite.
var _lueurs: CPUParticles2D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	if ResourceLoader.exists(EcranTitre.IMAGE_D_ACCROCHE):
		_accroche = TextureRect.new()
		_accroche.texture = load(EcranTitre.IMAGE_D_ACCROCHE)
		_accroche.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_accroche.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_accroche.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_accroche.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_accroche.modulate = Color(0.55, 0.6, 0.62)
		add_child(_accroche)
	_fond = ColorRect.new()
	_fond.color = Color(0.01, 0.03, 0.04, 0.55)
	_fond.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_fond)

	_lueurs = CPUParticles2D.new()
	_lueurs.amount = 50
	_lueurs.lifetime = 6.0
	_lueurs.preprocess = 6.0
	_lueurs.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_lueurs.direction = Vector2(0, -1)
	_lueurs.spread = 30.0
	_lueurs.gravity = Vector2(0, -4.0)
	_lueurs.initial_velocity_min = 6.0
	_lueurs.initial_velocity_max = 16.0
	_lueurs.scale_amount_min = 0.15
	_lueurs.scale_amount_max = 0.45
	_lueurs.texture = Affichage.disque_flou(16)
	_lueurs.material = Affichage.materiau_additif()
	add_child(_lueurs)
	_boite = Panel.new()
	_boite.add_theme_stylebox_override("panel", ThemeHud.panneau(true))
	add_child(_boite)

	_embleme = ThemeHud.image_d_icone("sacrifice", 44.0)
	_boite.add_child(_embleme)
	_titre = ThemeHud.texte(34)
	_titre.add_theme_constant_override("outline_size", 5)
	_titre.add_theme_constant_override("shadow_outline_size", 12)
	_titre.add_theme_constant_override("shadow_offset_x", 0)
	_titre.add_theme_constant_override("shadow_offset_y", 0)
	_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boite.add_child(_titre)

	_raison = ThemeHud.texte(Affichage.TEXTE_HUD + 2, Affichage.HUD_TEXTE)
	_raison.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_raison.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boite.add_child(_raison)

	_chiffres = ThemeHud.texte(Affichage.TEXTE_HUD + 1, Affichage.HUD_TEXTE_DISCRET)
	_chiffres.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boite.add_child(_chiffres)

	_texte_de_la_frise = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_OR)
	_texte_de_la_frise.name = "TexteDeLaFrise"
	_texte_de_la_frise.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_boite.add_child(_texte_de_la_frise)
	_frise = FriseDesSceaux.new()
	_frise.name = "FriseDesSceaux"
	_boite.add_child(_frise)
	_texte_de_la_courbe = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_OR)
	_texte_de_la_courbe.name = "TexteDeLaCourbe"
	_texte_de_la_courbe.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_boite.add_child(_texte_de_la_courbe)
	_courbe = CourbeDuRegne.new()
	_courbe.name = "CourbeDuRegne"
	_boite.add_child(_courbe)
	# Au survol, chaque pastille dit son année, son décret et son verdict (bulle propre à l'écran de fin,
	# qui passe par-dessus tout le reste).
	_bulle = Infobulle.new()
	_frise.activer_les_bulles("")
	_frise.survol_commence.connect(func(texte: String, rect: Rect2) -> void: _bulle.montrer_au_dessus(texte, rect))
	_frise.survol_fini.connect(_bulle.cacher)

	_conseil = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TITRE)
	_conseil.name = "Conseil"
	_conseil.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_conseil.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boite.add_child(_conseil)

	_bouton_continuer = Bouton.new("Continuer à jouer", func() -> void: continuer_demande.emit()).principal().accepter_le_clavier()
	_boite.add_child(_bouton_continuer)

	_bouton_nouvelle_partie = Bouton.new("Nouvelle partie", func() -> void: nouvelle_partie_demandee.emit()).accepter_le_clavier()
	_boite.add_child(_bouton_nouvelle_partie)
	add_child(_bulle)


## Couvre tout l'écran et centre la boîte.
func placer(ecran: Vector2) -> void:
	position = Vector2.ZERO
	size = ecran
	_fond.position = Vector2.ZERO
	_fond.size = ecran
	if _accroche != null:
		_accroche.position = Vector2.ZERO
		_accroche.size = ecran
	_lueurs.position = Vector2(ecran.x / 2.0, ecran.y * 0.95)
	_lueurs.emission_rect_extents = Vector2(ecran.x * 0.45, ecran.y * 0.08)

	# Le conseil d'une défaite prend trois lignes de plus.
	var hauteur := 326.0 + (HAUTEUR_DU_CONSEIL if _conseil.text != "" else 0.0) + (HAUTEUR_DE_LA_FRISE if _frise.visible else 0.0) \
			+ (HAUTEUR_DE_LA_COURBE if _courbe.visible else 0.0)
	_boite.size = Vector2(LARGEUR_BOITE, hauteur)
	_boite.position = Vector2((ecran.x - LARGEUR_BOITE) / 2.0, maxf(8.0, (ecran.y - hauteur) / 2.0)).round()

	_embleme.position = Vector2((LARGEUR_BOITE - 44.0) / 2.0, 10)
	_embleme.size = Vector2(44, 44)
	_titre.position = Vector2(0, 54)
	_titre.size = Vector2(LARGEUR_BOITE, 44)
	_raison.position = Vector2(24, 112)
	_raison.size = Vector2(LARGEUR_BOITE - 48, 40)
	_chiffres.position = Vector2(24, 158)
	_chiffres.size = Vector2(LARGEUR_BOITE - 48, 104)
	# La frise sous les chiffres : « Décrets du Roi : 6 tenus sur 9 » puis les pastilles, centrées ensemble.
	var y_frise := 266.0
	var largeur_frise := FriseDesSceaux.nombre_d_annees() * 16.0
	_texte_de_la_frise.position = Vector2(24, y_frise)
	_texte_de_la_frise.size = Vector2(LARGEUR_BOITE / 2.0 - 24.0 - 4.0, 16)
	_frise.position = Vector2(LARGEUR_BOITE / 2.0 + 4.0, y_frise + 1.0)
	_frise.size = Vector2(largeur_frise, 15)
	# La courbe du règne sous la frise : sa légende à gauche, la courbe à droite.
	var y_courbe := y_frise + (HAUTEUR_DE_LA_FRISE if _frise.visible else 0.0)
	_texte_de_la_courbe.position = Vector2(24, y_courbe + 12.0)
	_texte_de_la_courbe.size = Vector2(LARGEUR_BOITE / 2.0 - 24.0 - 4.0, 16)
	_courbe.position = Vector2(LARGEUR_BOITE / 2.0 + 4.0, y_courbe)
	_courbe.size = Vector2(largeur_frise, HAUTEUR_DE_LA_COURBE - 6.0)
	_conseil.position = Vector2(24, y_courbe + (HAUTEUR_DE_LA_COURBE if _courbe.visible else 0.0))
	_conseil.size = Vector2(LARGEUR_BOITE - 48, HAUTEUR_DU_CONSEIL)

	var gagne := _bouton_continuer.visible
	var largeur_bouton := 180.0
	var y := hauteur - 44.0
	if gagne:
		_bouton_continuer.deplacer(24, y, largeur_bouton, 28)
		_bouton_nouvelle_partie.deplacer(LARGEUR_BOITE - 24 - largeur_bouton, y, largeur_bouton, 28)
	else:
		_bouton_nouvelle_partie.deplacer((LARGEUR_BOITE - largeur_bouton) / 2.0, y, largeur_bouton, 28)
	_boite.queue_redraw()


## Montre la fin de cette ville (victoire ou défaite).
## `meilleur_avant` : le meilleur score d'avant cette partie (-1 : ne pas en parler).
func montrer(ville: Ville, ecran: Vector2, meilleur_avant: int = -1) -> void:
	var gagne := ville.fin == DonneesScenario.FIN_VICTOIRE

	_gagne = gagne
	var teinte := Affichage.HUD_OR if gagne else Affichage.ETAT_DANGER
	var rampe := Gradient.new()
	rampe.set_color(0, Color(teinte, 0.0))
	rampe.set_color(1, Color(teinte, 0.0))
	rampe.add_point(0.25, Color(teinte.lightened(0.2), 0.9))
	rampe.add_point(0.7, Color(teinte, 0.5))
	_lueurs.color_ramp = rampe
	_titre.text = "Fin du règne" if gagne else "Défaite"
	_titre.add_theme_color_override("font_color", Affichage.HUD_OR.lightened(0.15) if gagne else Affichage.ETAT_DANGER.lightened(0.2))
	_titre.add_theme_color_override("font_shadow_color", Color(Affichage.HUD_OR if gagne else Affichage.ETAT_DANGER, 0.5))
	_bouton_nouvelle_partie.principal(not gagne)
	_raison.text = texte_de_la_raison(ville)
	_chiffres.text = texte_des_chiffres(ville) + texte_du_record(ReglesScenario.score(ville), meilleur_avant)
	_frise.lire(ville.jugements, ville.date.an, false)
	# Le dernier décret est jugé le mois même où le règne finit (sans carte d'annonce) : sa pastille luit.
	_frise.an_mis_en_valeur = int(ville.jugements[-1]["an"]) if not ville.jugements.is_empty() else 0
	var compte := _frise.compte()
	_frise.visible = compte.y > 0
	_texte_de_la_frise.visible = _frise.visible
	_texte_de_la_frise.text = texte_de_la_frise(compte.x, compte.y)
	_courbe.lire(ville.ames_par_an)
	_courbe.visible = _courbe.a_une_courbe()
	_texte_de_la_courbe.visible = _courbe.visible
	_texte_de_la_courbe.text = texte_de_la_courbe(ville.ames_par_an, ville.date.an - 1)
	_conseil.text = texte_du_conseil(ville)
	_conseil.visible = _conseil.text != ""
	_bouton_continuer.visible = gagne

	placer(ecran)
	visible = true
	# Un fondu d'entrée : la ville s'efface derrière, la boîte apparaît.
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.6).set_ease(Tween.EASE_OUT)
	(_bouton_continuer if gagne else _bouton_nouvelle_partie).grab_focus()


func _ready() -> void:
	_boite.draw.connect(func() -> void:
		# Un filet d'or sous le titre, avec un losange au milieu.
		var y := 104.0
		var milieu := LARGEUR_BOITE / 2.0
		_boite.draw_line(Vector2(60, y), Vector2(LARGEUR_BOITE - 60, y), Color(Affichage.HUD_OR, 0.55), 0.8, true)
		var c := Vector2(milieu, y)
		_boite.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -2.4), c + Vector2(2.4, 0), c + Vector2(0, 2.4), c + Vector2(-2.4, 0)]), Affichage.HUD_OR))


func cacher() -> void:
	visible = false


## Pourquoi la partie est finie, en une ou deux phrases.
static func texte_de_la_raison(ville: Ville) -> String:
	match ville.fin:
		DonneesScenario.FIN_VICTOIRE:
			return "Les %d ans du règne sont achevés. Votre score : %s." % [DonneesScenario.AN_LIMITE, Aide._milliers(ReglesScenario.score(ville))]
		DonneesScenario.FIN_DEFAITE:
			match ville.raison_de_la_fin:
				DonneesScenario.RAISON_DETTE:
					return "Le trésor est resté négatif %d mois d'affilée : le Roi Sans-Tête vous retire la ville." % DonneesEconomie.MOIS_DE_DETTE_AVANT_DEFAITE
				DonneesScenario.RAISON_VILLE_VIDEE:
					return "La ville est vide : moins de %d habitants depuis %d mois." % [
						DonneesScenario.SEUIL_DE_VILLE_VIDE, DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE]
	return ""


## Après une défaite, un conseil pour la prochaine partie, selon ce qui a fait perdre.
## Rien après une victoire. Les chiffres viennent de data/.
static func texte_du_conseil(ville: Ville) -> String:
	if ville.fin != DonneesScenario.FIN_DEFAITE:
		return ""
	match ville.raison_de_la_fin:
		DonneesScenario.RAISON_DETTE:
			return "Conseil : avant de bâtir, gardez de quoi payer les frais de plusieurs mois et la taxe du Roi du mois %d." % DonneesEconomie.MOIS_DU_TRIBUT
		DonneesScenario.RAISON_VILLE_VIDEE:
			return "Conseil : la famine et la maladie vident les habitations. Prévoyez assez de potagers, un grenier, et l'hygiène dans les quartiers serrés."
	return ""


## Les chiffres de la partie : score, rang, Colosse, carte, difficulté, date de la fin, habitants, record, trésor,
## habitations et quartiers illuminés.
static func texte_des_chiffres(ville: Ville) -> String:
	var habitations := 0
	var plus_haut_rang := -1
	var plus_haut_niveau := ""
	for c in ville.carte.cases:
		if c.maison != null and c.maison.niveau != DonneesMaisons.NIVEAU_LE_PLUS_BAS:
			habitations += 1
			var rang := ReglesMaisons.rang_de(c.maison.niveau)
			if rang > plus_haut_rang:
				plus_haut_rang = rang
				plus_haut_niveau = c.maison.niveau
	var ligne_des_habitations := "Habitations : %d" % habitations
	if plus_haut_niveau != "":
		ligne_des_habitations += "  (plus haut rang : %s)" % DonneesMaisons.NOM_DU_NIVEAU[plus_haut_niveau]
	return "\n".join([
		# Quatre lignes, cinq avec celle du record : la boîte ne grandit pas (les boutons sont dessous).
		# Session « jouable » : quatre lignes qui tiennent dans la boîte (les médailles sont sur la frise, dessous).
		"Score : %s   Rang : %s   Colosse : %d / %d" % [Aide._milliers(ReglesScenario.score(ville)),
				"aucun" if ville.palier == 0 else ReglesScenario.nom_du_palier(ville.palier),
				ville.etages_du_colosse, ReglesColosse.nombre_d_etages()],
		"%s   Difficulté : %s   Fin : an %d, mois %d" % [Stockage.nom_de_la_carte(ville.numero_de_carte),
				ReglesDifficulte.nom(ville.difficulte), ville.fin_an, ville.fin_mois],
		"Habitants : %s  (record : %s)   Trésor : %s or" % [Aide._milliers(ReglesMaisons.population(ville)),
				Aide._milliers(ville.population_max), Aide._milliers(ville.tresor)],
		ligne_des_habitations + "   Quartiers illuminés : %d" % ville.quartiers_illumines,
		# Nuit 5 : les demandes du Roi tenues (REGLES.md, 22), qui comptent dans le score.
		"Demandes du Roi tenues : %d  (+%s au score)" % [ville.demandes_tenues, Aide._milliers(ville.demandes_tenues * DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE)],
	])


## La légende de la courbe du règne : « Âmes, an 1 → an 10 : 12 → 5 994 ». `dernier_an` : la dernière année finie (la
## courbe d'une partie reprise d'une ancienne sauvegarde ne commence pas à l'an 1 : on compte à rebours depuis elle).
static func texte_de_la_courbe(ames_par_an: Array[int], dernier_an: int) -> String:
	if ames_par_an.size() < 2:
		return ""
	return "Habitants, an %d → an %d : %s → %s" % [dernier_an - ames_par_an.size() + 1, dernier_an,
			Aide._milliers(ames_par_an[0]), Aide._milliers(ames_par_an[-1])]


## « Décrets du Roi : 6 tenus sur 9 » (mission 2, au-dessus de la frise des sceaux).
static func texte_de_la_frise(tenus: int, juges: int) -> String:
	return "Ordres du Roi : %d tenu%s sur %d" % [tenus, "s" if tenus > 1 else "", juges]


## « Nouveau record ! » ou « Meilleur score : N » ; rien quand on ne connaît pas le meilleur score.
static func texte_du_record(score: int, meilleur_avant: int) -> String:
	if meilleur_avant < 0:
		return ""
	if score > meilleur_avant:
		return ("\nNouveau record ! (ancien : %d)" % meilleur_avant) if meilleur_avant > 0 else "\nPremier score enregistré."
	return "\nMeilleur score : %d" % meilleur_avant
