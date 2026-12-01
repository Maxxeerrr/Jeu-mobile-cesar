class_name FenetreDesObjectifs
extends Fenetre
## 2026-12-01 (Max : « toutes les infos sont à l'écran, il faut plus de fenêtres ») : tous les objectifs, avec leurs
## explications. À l'écran, le panneau n'en garde qu'un résumé ; son bouton « Tout voir » ouvre cette fenêtre.
## Le contenu est le même panneau (PanneauObjectifs), déplié et élargi : rien n'est calculé deux fois.

const LARGEUR: float = 500.0

var panneau_complet: PanneauObjectifs


func _init() -> void:
	super._init("Objectifs", LARGEUR)
	retour_demande.connect(fermer)
	panneau_complet = PanneauObjectifs.new()
	panneau_complet.name = "PanneauComplet"
	panneau_complet.mettre_dans_une_fenetre(LARGEUR - 20.0)
	# Dans l'arbre dès le début : sinon, jamais ouverte, la fenêtre laisserait le panneau orphelin à la sortie.
	contenu.add_child(panneau_complet)


## `d` : les mêmes données que le panneau du jeu (TableauDeBord.objectifs).
func remplir(d: Dictionary) -> void:
	for enfant in contenu.get_children():
		if enfant != panneau_complet:
			contenu.remove_child(enfant)
			enfant.queue_free()
	panneau_complet.mettre_a_jour(d)
	ajouter_un_espace(2)
	bouton_du_focus = ajouter_un_bouton("Fermer (Échap)", fermer, true)
	if visible:
		placer(size)
