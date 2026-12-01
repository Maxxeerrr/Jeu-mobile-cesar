class_name FenetreDesAlertes
extends Fenetre
## 2026-12-01 (Max : « toutes les infos sont à l'écran ») : à l'écran, seules les 2 alertes les plus graves ; le
## bouton « +N » du bandeau ouvre cette fenêtre, qui les montre toutes, chacune avec son explication, « Voir »
## (l'endroit sur la carte) et son bouton d'action s'il y en a un (par exemple « Reconstruire… »).
## Elle ne décide rien : la scène lui donne la liste (TableauDeBord.alertes).

signal case_demandee(case_: Vector2i)
signal action_demandee(cle: String)
signal alerte_regardee(cle: String, secondes: float)

const LARGEUR: float = 460.0
const HAUTEUR_MAX_DE_LA_LISTE: float = 300.0

## Pour « Voir » : la prochaine case de chaque alerte (un clic de plus montre la suivante).
var _prochaine_case: Dictionary = {}


func _init() -> void:
	super._init("Alertes", LARGEUR)
	retour_demande.connect(fermer)


func remplir(alertes: Array[Dictionary]) -> void:
	for enfant in contenu.get_children():
		contenu.remove_child(enfant)
		enfant.queue_free()
	if alertes.is_empty():
		ajouter_un_texte("Aucun danger en ce moment.", Affichage.TEXTE_HUD, Affichage.HUD_TEXTE_DISCRET)
	var defilement := ScrollContainer.new()
	defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 6)
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defilement.add_child(liste)
	for a in alertes:
		liste.add_child(_alerte(a))
	if not alertes.is_empty():
		contenu.add_child(defilement)
		defilement.custom_minimum_size.y = minf(liste.get_combined_minimum_size().y, HAUTEUR_MAX_DE_LA_LISTE)
	ajouter_un_espace(2)
	bouton_du_focus = ajouter_un_bouton("Fermer (Échap)", fermer, true)
	if visible:
		placer(size)


func _alerte(a: Dictionary) -> Control:
	var couleur := Journal.couleur_de(String(a["gravite"]))
	var cadre := MarginContainer.new()
	cadre.add_theme_constant_override("margin_left", 8)
	cadre.name = "Alerte_" + String(a["cle"])
	cadre.draw.connect(func() -> void: cadre.draw_rect(Rect2(0, 2, 3, cadre.size.y - 4), couleur))
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 2)
	cadre.add_child(colonne)
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 6)
	colonne.add_child(rangee)
	var titre := ThemeHud.texte(Affichage.TEXTE_HUD, couleur.lightened(0.45))
	titre.text = String(a["texte"])
	titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rangee.add_child(titre)
	var cases: Array = a.get("cases", [])
	var cle := String(a["cle"])
	if not cases.is_empty():
		var voir := Bouton.new("Voir", func() -> void:
			var k: int = int(_prochaine_case.get(cle, 0)) % cases.size()
			_prochaine_case[cle] = k + 1
			alerte_regardee.emit(cle, 10.0)
			case_demandee.emit(cases[k]))
		voir.custom_minimum_size = Vector2(52, 19)
		rangee.add_child(voir)
	var action := String(a.get("action", ""))
	if action != "":
		var bouton := Bouton.new(action, func() -> void: action_demandee.emit(cle))
		bouton.name = "Action"
		bouton.clip_text = false
		bouton.custom_minimum_size = Vector2(bouton.get_theme_font("font").get_string_size(action, HORIZONTAL_ALIGNMENT_LEFT, -1, Affichage.TEXTE_HUD).x + 16.0, 19)
		rangee.add_child(bouton)
	# « Clic : aller voir… » vaut pour le bandeau ; ici, le bouton « Voir » est à côté.
	var gardees: Array[String] = []
	for ligne in String(a.get("details", "")).split("\n"):
		if not ligne.begins_with("Clic"):
			gardees.append(ligne)
	var details := "\n".join(gardees).strip_edges()
	if details != "":
		var explication := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
		explication.text = details
		explication.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		explication.custom_minimum_size.x = LARGEUR - 50.0
		colonne.add_child(explication)
	return cadre
