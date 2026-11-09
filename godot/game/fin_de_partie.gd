class_name FinDePartie
extends Control
## L'écran de victoire ou de défaite (REGLES.md, section 13.5).
##
## Il couvre tout l'écran et arrête le doigt : on ne peut plus rien toucher
## dessous. Il ne décide rien : il lit la ville et met en mots.

## Le joueur choisit de continuer à jouer après une victoire.
signal continuer_demande
signal nouvelle_partie_demandee

const LARGEUR_BOITE: float = 440.0

var _fond: ColorRect
var _boite: Panel
var _titre: Label
var _raison: Label
var _chiffres: Label
var _bouton_continuer: Bouton
var _bouton_nouvelle_partie: Bouton


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	_fond = ColorRect.new()
	_fond.color = Color(0.01, 0.03, 0.04, 0.7)
	_fond.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_fond)

	_boite = Panel.new()
	_boite.add_theme_stylebox_override("panel", ThemeHud.panneau(true))
	add_child(_boite)

	_titre = ThemeHud.texte(32)
	_titre.add_theme_constant_override("outline_size", 5)
	_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boite.add_child(_titre)

	_raison = ThemeHud.texte(Affichage.TEXTE_HUD + 2, Affichage.HUD_TEXTE)
	_raison.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_raison.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boite.add_child(_raison)

	_chiffres = ThemeHud.texte(Affichage.TEXTE_HUD + 1, Affichage.HUD_TEXTE_DISCRET)
	_chiffres.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boite.add_child(_chiffres)

	_bouton_continuer = Bouton.new("Continuer à jouer", func() -> void: continuer_demande.emit()).principal().accepter_le_clavier()
	_boite.add_child(_bouton_continuer)

	_bouton_nouvelle_partie = Bouton.new("Nouvelle partie", func() -> void: nouvelle_partie_demandee.emit()).accepter_le_clavier()
	_boite.add_child(_bouton_nouvelle_partie)


## Couvre tout l'écran et centre la boîte.
func placer(ecran: Vector2) -> void:
	position = Vector2.ZERO
	size = ecran
	_fond.position = Vector2.ZERO
	_fond.size = ecran

	var hauteur := 284.0
	_boite.size = Vector2(LARGEUR_BOITE, hauteur)
	_boite.position = Vector2((ecran.x - LARGEUR_BOITE) / 2.0, maxf(8.0, (ecran.y - hauteur) / 2.0))

	_titre.position = Vector2(0, 14)
	_titre.size = Vector2(LARGEUR_BOITE, 40)
	_raison.position = Vector2(20, 62)
	_raison.size = Vector2(LARGEUR_BOITE - 40, 40)
	_chiffres.position = Vector2(20, 116)
	_chiffres.size = Vector2(LARGEUR_BOITE - 40, 100)

	var gagne := _bouton_continuer.visible
	var largeur_bouton := 190.0
	if gagne:
		_bouton_continuer.deplacer(20, hauteur - 52, largeur_bouton, 40)
		_bouton_nouvelle_partie.deplacer(LARGEUR_BOITE - 20 - largeur_bouton, hauteur - 52, largeur_bouton, 40)
	else:
		_bouton_nouvelle_partie.deplacer((LARGEUR_BOITE - largeur_bouton) / 2.0, hauteur - 52, largeur_bouton, 40)


## Montre la fin de cette ville (victoire ou défaite).
func montrer(ville: Ville, ecran: Vector2) -> void:
	var gagne := ville.fin == DonneesScenario.FIN_VICTOIRE

	_titre.text = "VICTOIRE !" if gagne else "DÉFAITE"
	_titre.add_theme_color_override("font_color", Affichage.HUD_OR if gagne else Affichage.ETAT_DANGER.lightened(0.15))
	_raison.text = texte_de_la_raison(ville)
	_chiffres.text = texte_des_chiffres(ville)
	_bouton_continuer.visible = gagne

	placer(ecran)
	visible = true


func cacher() -> void:
	visible = false


## Pourquoi la partie est finie, en une ou deux phrases.
static func texte_de_la_raison(ville: Ville) -> String:
	match ville.fin:
		DonneesScenario.FIN_VICTOIRE:
			return "Votre ville compte %s : l'objectif de %d est atteint." % [
				Affichage.ames(ReglesMaisons.population(ville)), DonneesScenario.OBJECTIF_DE_POPULATION]
		DonneesScenario.FIN_DEFAITE:
			match ville.raison_de_la_fin:
				DonneesScenario.RAISON_DETTE:
					return "Le trésor est resté négatif %d mois d'affilée : le Roi Sans-Tête vous retire la ville." % DonneesEconomie.MOIS_DE_DETTE_AVANT_DEFAITE
				DonneesScenario.RAISON_TEMPS:
					return "L'an %d est terminé sans avoir atteint %d âmes." % [
						DonneesScenario.AN_LIMITE, DonneesScenario.OBJECTIF_DE_POPULATION]
				DonneesScenario.RAISON_VILLE_VIDEE:
					return "La ville est vide : moins de %d âmes depuis %d mois." % [
						DonneesScenario.SEUIL_DE_VILLE_VIDE, DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE]
	return ""


## Les chiffres de la partie : date de la fin, habitants, record, trésor, bâtiments.
static func texte_des_chiffres(ville: Ville) -> String:
	var batiments := 0
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT:
			batiments += 1
	return "\n".join([
		"Fin : an %d, mois %d" % [ville.fin_an, ville.fin_mois],
		"Âmes : %d  (record : %d)" % [ReglesMaisons.population(ville), ville.population_max],
		"Trésor : %d oboles" % ville.tresor,
		"Bâtiments : %d" % batiments,
	])
