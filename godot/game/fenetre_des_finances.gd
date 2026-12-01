class_name FenetreDesFinances
extends Fenetre
## Nuit 5 (2026-11-30) : tout l'argent au même endroit. Max : « regrouper le choix de l'impôt et la déclaration de
## la taxe, avec les étages du Colosse, combien ça coûte, combien on a d'impôts chaque mois ».
##
## Deux colonnes : à gauche le bilan du mois et l'impôt (bas, normal, haut) ; à droite la taxe du Roi (et sa
## déclaration) et le Colosse. Elle ne décide rien : elle lit la ville, et dit à la scène ce que le joueur a
## choisi (signaux).

signal taux_choisi(taux: String)
signal declaration_choisie(declaration: String)
signal etage_demande
## Nouvelles terres (REGLES.md, 23) : le joueur veut la fenêtre des terres.
signal terres_demandees

const LARGEUR: float = 580.0
const LARGEUR_COLONNE: float = 272.0
const HAUTEUR_CHOIX: float = 21.0

var _ville: Ville
var _rapport: Dictionary = {}
## La colonne où les aides ci-dessous ajoutent leurs lignes.
var _cible: VBoxContainer


func _init() -> void:
	super._init("Finances", LARGEUR)
	retour_demande.connect(fermer)


## Relit la ville et refait le contenu ; `rapport` : le rapport du dernier mois (recettes et dépenses).
func remplir(ville: Ville, rapport: Dictionary) -> void:
	_ville = ville
	_rapport = rapport
	for enfant in contenu.get_children():
		contenu.remove_child(enfant)
		enfant.queue_free()
	var colonnes := HBoxContainer.new()
	colonnes.add_theme_constant_override("separation", 12)
	contenu.add_child(colonnes)
	_cible = _colonne(colonnes)
	_bilan()
	_impot()
	_terres()
	_cible = _colonne(colonnes)
	_taxe_du_roi()
	_colosse()
	ajouter_un_espace(2)
	bouton_du_focus = ajouter_un_bouton("Fermer (Échap)", fermer, true)
	if visible:
		placer(size)


func _colonne(parent: HBoxContainer) -> VBoxContainer:
	var colonne := VBoxContainer.new()
	colonne.custom_minimum_size.x = LARGEUR_COLONNE
	colonne.add_theme_constant_override("separation", 3)
	parent.add_child(colonne)
	return colonne


func _bilan() -> void:
	_titre_de_partie("Le mois dernier")
	var impots := int(_rapport.get("impots", 0))
	var bonus := int(_rapport.get("bonus_des_quartiers", 0))
	var entretien := int(_rapport.get("entretien", 0))
	if bool(_rapport.get("impot_refuse", false)):
		_ligne("Impôt payé", "0 or : refusé !", Affichage.ETAT_DANGER)
		_note("Trop de colère : les habitants ne paient plus. Baissez l'impôt.")
	else:
		_ligne("Impôt payé", "+%s or" % Aide._milliers(impots), Affichage.ETAT_BON)
		if bonus > 0:
			_ligne("· dont quartiers illuminés", "+%s or" % Aide._milliers(bonus), Affichage.ETAT_BON)
	_ligne("Entretien des bâtiments", "−%s or" % Aide._milliers(entretien), Affichage.ETAT_DANGER)
	var tribut := int(_rapport.get("tribut", 0)) + int(_rapport.get("amende", 0))
	if tribut > 0:
		_ligne("Taxe du Roi", "−%s or" % Aide._milliers(tribut), Affichage.ETAT_DANGER)
	var solde := impots - entretien - tribut
	_ligne("Bilan du mois", ("+%s or" if solde >= 0 else "−%s or") % Aide._milliers(absi(solde)),
			Affichage.ETAT_BON if solde >= 0 else Affichage.ETAT_DANGER)


func _impot() -> void:
	_titre_de_partie("Impôt (changez-le quand vous voulez)")
	var habitants := ReglesMaisons.population(_ville)
	for taux in DonneesEconomie.TAUX_D_IMPOT:
		var t: String = taux
		var estime := floori(ReglesDepenses.impot_pour(habitants, t) * ReglesColosse.facteur_de_l_impot(_ville))
		var colere := int(DonneesEconomie.MECONTENTEMENT_DU_TAUX[t])
		var effet := ("colère %s%d / mois" % ["+" if colere > 0 else "", colere]) if colere != 0 else "colère stable"
		_choix("%s : ≈ %s or / mois · %s" % [DonneesEconomie.NOM_DU_TAUX[t], Aide._milliers(estime), effet],
				_ville.taux_d_impot == t, true, func() -> void: taux_choisi.emit(t))


## Nouvelles terres : où en sont les terres du Roi, et le bouton de leur fenêtre.
func _terres() -> void:
	if not ReglesTerres.a_des_terres(_ville):
		return
	_titre_de_partie("Terres du Roi : %d sur %d achetée%s" % [_ville.terres_achetees.size(), DonneesTerres.TERRES.size(),
			"s" if _ville.terres_achetees.size() > 1 else ""])
	var prix := ReglesTerres.prix_de_la_prochaine(_ville)
	if prix >= 0:
		var a_vendre := _ville.terres_achetees.size() < ReglesTerres.nombre_permis(_ville)
		_ligne("Prochaine terre", ("%s or" % Aide._milliers(prix)) if a_vendre else "an %d" % ReglesTerres.an_de_la_prochaine_permission(_ville),
				Affichage.HUD_OR if a_vendre else Affichage.HUD_TEXTE_DISCRET)
	var bouton := Bouton.new("Voir les terres (T)", func() -> void: terres_demandees.emit())
	bouton.name = "VoirLesTerres"
	bouton.custom_minimum_size = Vector2(LARGEUR_COLONNE, HAUTEUR_CHOIX)
	_cible.add_child(bouton)


func _taxe_du_roi() -> void:
	_titre_de_partie("Taxe du Roi (au mois %d)" % DonneesEconomie.MOIS_DU_TRIBUT)
	var mois := ReglesDepenses.mois_avant_le_tribut(_ville.date)
	var quand := "ce mois-ci" if mois == 0 else "dans %d mois" % mois
	var montant := ReglesDepenses.tribut_declare(_ville, _ville.declaration)
	_ligne("Prochaine taxe (%s)" % quand, "%s or" % Aide._milliers(montant),
			Affichage.ETAT_DANGER if montant > _ville.tresor else Affichage.HUD_TEXTE)
	var ouvert := ReglesDepenses.peut_declarer(_ville)
	for declaration in DonneesEconomie.DECLARATIONS:
		var d: String = declaration
		var info: Dictionary = DonneesEconomie.DECLARATION[d]
		var risque := int(roundf(float(info["controle"]) * 100.0))
		_choix("%s : paie %s or · %s" % [info["nom"], Aide._milliers(ReglesDepenses.tribut_declare(_ville, d)),
				"sans risque" if risque == 0 else "contrôle %d %%" % risque],
				_ville.declaration == d, ouvert, func() -> void: declaration_choisie.emit(d))
	if ouvert:
		_note("Mentir fait payer moins. Mais un contrôle coûte %d fois la somme cachée, et de la colère." % DonneesEconomie.AMENDE_PAR_OBOLE_CACHEE)
	else:
		_note("Vous pourrez choisir %d mois avant la taxe." % DonneesEconomie.MOIS_D_AVERTISSEMENT_DU_TRIBUT)


func _colosse() -> void:
	var total := ReglesColosse.nombre_d_etages()
	_titre_de_partie("Colosse du Roi : %d étage%s sur %d" % [_ville.etages_du_colosse, "s" if _ville.etages_du_colosse > 1 else "", total])
	if _ville.etages_du_colosse >= total:
		_note("Le Colosse est achevé. Le Roi est comblé.")
		return
	var cout := ReglesColosse.cout_du_prochain_etage(_ville)
	_ligne("Étage « %s »" % String(DonneesColosse.NOMS_DES_ETAGES[_ville.etages_du_colosse]), "%s or" % Aide._milliers(cout), Affichage.HUD_TEXTE)
	if ReglesColosse.peut_batir_l_etage(_ville):
		var bouton := Bouton.new("Bâtir l'étage : %s or" % Aide._milliers(cout), func() -> void: etage_demande.emit())
		bouton.principal()
		bouton.custom_minimum_size.y = HAUTEUR_CHOIX + 2.0
		_cible.add_child(bouton)
	elif ReglesColosse.a_un_sceau_en_attente(_ville):
		_note("Vous avez une médaille. Il manque %s or pour bâtir." % Aide._milliers(cout - _ville.tresor))
	else:
		_note("Tenez un ordre du Roi : il donne une médaille. Une médaille permet de bâtir un étage.")


func _titre_de_partie(texte: String) -> void:
	if _cible.get_child_count() > 0:
		var espace := Control.new()
		espace.custom_minimum_size.y = 4
		_cible.add_child(espace)
	var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_OR)
	etiquette.text = texte
	_cible.add_child(etiquette)


func _ligne(nom: String, valeur: String, couleur: Color) -> void:
	var rangee := HBoxContainer.new()
	var gauche := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE_DISCRET)
	gauche.text = nom
	gauche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rangee.add_child(gauche)
	var droite := ThemeHud.texte(Affichage.TEXTE_HUD, couleur)
	droite.text = valeur
	droite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rangee.add_child(droite)
	_cible.add_child(rangee)


## Un choix sur une ligne (taux d'impôt, déclaration) : le choix en cours est allumé.
func _choix(texte: String, choisi: bool, disponible: bool, au_clic: Callable) -> void:
	var bouton := Bouton.new(texte, au_clic)
	bouton.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bouton.custom_minimum_size = Vector2(LARGEUR_COLONNE, HAUTEUR_CHOIX)
	bouton.marquer_choisi(choisi)
	bouton.rendre_disponible(disponible)
	_cible.add_child(bouton)


func _note(texte: String) -> void:
	var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	etiquette.text = texte
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette.custom_minimum_size.x = LARGEUR_COLONNE
	_cible.add_child(etiquette)
