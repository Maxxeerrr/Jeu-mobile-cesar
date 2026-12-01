class_name FenetreDesTerres
extends Fenetre
## Nouvelles terres (REGLES.md, 23 ; décision de Max le 2026-12-01) : les 4 terres autour de la ville, leur état
## (achetée, à vendre, pas encore), « Voir » (la caméra y va) et « Acheter » (le prix de la prochaine terre).
## Elle ne décide rien : elle lit la ville et dit à la scène ce que le joueur a choisi (signaux).

signal achat_demande(terre: String)
signal terre_a_voir(terre: String)

const LARGEUR: float = 420.0
const HAUTEUR_LIGNE: float = 21.0


func _init() -> void:
	super._init("Terres du Roi", LARGEUR)
	retour_demande.connect(fermer)


func remplir(ville: Ville) -> void:
	for enfant in contenu.get_children():
		contenu.remove_child(enfant)
		enfant.queue_free()
	var prix := ReglesTerres.prix_de_la_prochaine(ville)
	var intro := ajouter_un_texte(texte_d_introduction(ville), Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ajouter_un_espace(2)
	for terre in DonneesTerres.TERRES:
		_ligne(ville, terre, prix)
	ajouter_un_espace(2)
	bouton_du_focus = ajouter_un_bouton("Fermer (Échap)", fermer, true)
	if visible:
		placer(size)


## Ce que dit le haut de la fenêtre : la règle, et où l'on en est.
static func texte_d_introduction(ville: Ville) -> String:
	var lignes: Array[String] = ["Le Roi vend les terres sous la brume, autour de la ville : une dès l'an %d, puis une de plus chaque année. Une terre achetée s'ouvre à la construction." % DonneesTerres.PREMIER_AN]
	var prix := ReglesTerres.prix_de_la_prochaine(ville)
	if prix < 0:
		lignes.append("Toutes les terres sont à vous.")
	elif ville.terres_achetees.size() < ReglesTerres.nombre_permis(ville):
		lignes.append("Prochaine terre : %s or (vous en avez %s)." % [Aide._milliers(prix), Aide._milliers(ville.tresor)])
	else:
		var an := ReglesTerres.an_de_la_prochaine_permission(ville)
		lignes.append("Prochaine terre : %s or, à partir de l'an %d." % [Aide._milliers(prix), an])
	return "\n".join(lignes)


## L'état d'une terre en quelques mots.
static func etat_de_la_terre(ville: Ville, terre: String) -> String:
	if ville.terres_achetees.has(terre):
		return "à vous"
	match ReglesTerres.raison_du_refus(ville, terre):
		ReglesTerres.ACHAT_POSSIBLE:
			return "à vendre"
		ReglesTerres.PAS_ASSEZ_D_OR:
			return "à vendre (pas assez d'or)"
		ReglesTerres.PAS_ENCORE:
			var an := ReglesTerres.an_de_la_prochaine_permission(ville)
			return "à partir de l'an %d" % an if an > 0 else "pas encore"
	return ""


func _ligne(ville: Ville, terre: String, prix: int) -> void:
	var rangee := HBoxContainer.new()
	rangee.name = "Terre_" + terre
	rangee.add_theme_constant_override("separation", 6)
	var nom := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	nom.text = String(DonneesTerres.NOM_DE_LA_TERRE[terre])
	nom.custom_minimum_size.x = 120
	rangee.add_child(nom)
	var achetee := ville.terres_achetees.has(terre)
	var etat := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.ETAT_BON if achetee else Affichage.HUD_TEXTE_DISCRET)
	etat.text = etat_de_la_terre(ville, terre)
	etat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rangee.add_child(etat)
	var voir := Bouton.new("Voir", func() -> void: terre_a_voir.emit(terre))
	voir.custom_minimum_size = Vector2(52, HAUTEUR_LIGNE)
	rangee.add_child(voir)
	if not achetee:
		var acheter := Bouton.new("Acheter : %s or" % Aide._milliers(prix), func() -> void: achat_demande.emit(terre))
		acheter.name = "Acheter"
		acheter.clip_text = false
		acheter.custom_minimum_size = Vector2(130, HAUTEUR_LIGNE)
		acheter.rendre_disponible(ReglesTerres.raison_du_refus(ville, terre) == ReglesTerres.ACHAT_POSSIBLE)
		rangee.add_child(acheter)
	contenu.add_child(rangee)
