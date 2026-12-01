class_name FenetreDesRuines
extends Fenetre
## 2026-12-01 : les bâtiments détruits, triés par sorte. Max : « ne pas proposer la reconstruction de TOUS, mais
## ouvrir un menu et trier les bâtiments par catégorie : 8 maisons détruites, reconstruire ? 100 or ».
##
## Une ligne par sorte de bâtiment (le plus urgent en haut) : combien, « Voir » (montre où), « Reconstruire » (le
## prix). En bas, « Tout reconstruire ». Elle ne décide rien : elle lit la ville et dit à la scène ce que le joueur
## a choisi (signaux).

signal sorte_a_reconstruire(batiment: String)
signal tout_reconstruire
signal case_demandee(case_: Vector2i)

const LARGEUR: float = 400.0
const HAUTEUR_LIGNE: float = 21.0
## Au-delà, les lignes défilent (la fenêtre doit tenir dans un écran 1280 × 720).
const LIGNES_VISIBLES: int = 9
## Nourriture, eau, pompiers d'abord : c'est aussi l'ordre de « Tout reconstruire » quand l'or manque.
const URGENTS: Array[String] = ["ferme", "grenier", "marche", "puits", "fontaine", "bassin", "vigiles"]

## Pour « Voir » : la prochaine case montrée de chaque sorte (un clic de plus montre la suivante).
var _prochaine_case: Dictionary = {}


func _init() -> void:
	super._init("Bâtiments détruits", LARGEUR)
	retour_demande.connect(fermer)


## Les ruines de la ville rangées par sorte : [{ batiment, nom, cases, cout }], les plus urgentes d'abord, puis les
## plus nombreuses.
static func par_sorte(ville: Ville) -> Array[Dictionary]:
	var sortes := {}
	for p: Vector2i in ville.ruines:
		var id := String(ville.ruines[p])
		if not sortes.has(id):
			sortes[id] = {"batiment": id, "nom": String(DonneesBatiments.BATIMENTS[id]["nom"]), "cases": [] as Array[Vector2i], "cout": 0}
		(sortes[id]["cases"] as Array[Vector2i]).append(p)
		sortes[id]["cout"] = int(sortes[id]["cout"]) + ReglesVille.cout_de(id)
	var liste: Array[Dictionary] = []
	for id in sortes:
		liste.append(sortes[id])
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := URGENTS.find(String(a["batiment"]))
		var rb := URGENTS.find(String(b["batiment"]))
		ra = ra if ra >= 0 else 99
		rb = rb if rb >= 0 else 99
		if ra != rb:
			return ra < rb
		return (a["cases"] as Array).size() > (b["cases"] as Array).size())
	return liste


func remplir(ville: Ville) -> void:
	for enfant in contenu.get_children():
		contenu.remove_child(enfant)
		enfant.queue_free()
	var sortes := par_sorte(ville)
	if sortes.is_empty():
		ajouter_un_texte("Tout est reconstruit.", Affichage.TEXTE_HUD, Affichage.HUD_TEXTE_DISCRET)
	var lignes := VBoxContainer.new()
	lignes.add_theme_constant_override("separation", 3)
	if sortes.size() > LIGNES_VISIBLES:
		var defilement := ScrollContainer.new()
		defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		defilement.custom_minimum_size.y = LIGNES_VISIBLES * (HAUTEUR_LIGNE + 3.0)
		lignes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		defilement.add_child(lignes)
		contenu.add_child(defilement)
	elif not sortes.is_empty():
		contenu.add_child(lignes)
	var total := 0
	for s in sortes:
		total += int(s["cout"])
		_ligne(lignes, s, ville.tresor >= int(s["cout"]))
	if not sortes.is_empty():
		var note := ajouter_un_texte("Or au trésor : %s. « Voir » montre où ils étaient sur la carte." % Aide._milliers(ville.tresor),
				Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ajouter_un_espace(2)
		if sortes.size() > 1:
			var tout := ajouter_un_bouton("Tout reconstruire : %s or" % Aide._milliers(total), func() -> void: tout_reconstruire.emit())
			# Avec moins d'or, il rebâtit quand même ce qu'il peut, le plus urgent d'abord.
			tout.rendre_disponible(ville.tresor > 0)
	bouton_du_focus = ajouter_un_bouton("Fermer (Échap)", fermer, true)
	if visible:
		placer(size)


func _ligne(parent: VBoxContainer, sorte: Dictionary, abordable: bool) -> void:
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 6)
	var nombre := (sorte["cases"] as Array).size()
	var nom := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	nom.text = String(sorte["nom"])
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rangee.add_child(nom)
	var combien := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.ETAT_DANGER.lightened(0.3))
	combien.text = "× %d" % nombre
	combien.custom_minimum_size.x = 40
	rangee.add_child(combien)
	var cases: Array[Vector2i] = sorte["cases"]
	var id := String(sorte["batiment"])
	var voir := Bouton.new("Voir", func() -> void:
		var k: int = int(_prochaine_case.get(id, 0)) % cases.size()
		_prochaine_case[id] = k + 1
		case_demandee.emit(cases[k]))
	voir.custom_minimum_size = Vector2(52, HAUTEUR_LIGNE)
	rangee.add_child(voir)
	var bouton := Bouton.new("Reconstruire : %s or" % Aide._milliers(int(sorte["cout"])), func() -> void: sorte_a_reconstruire.emit(id))
	bouton.name = "Reconstruire_" + id
	bouton.custom_minimum_size = Vector2(150, HAUTEUR_LIGNE)
	bouton.rendre_disponible(abordable)
	rangee.add_child(bouton)
	parent.add_child(rangee)
