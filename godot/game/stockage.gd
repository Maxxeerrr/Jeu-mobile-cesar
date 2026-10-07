class_name Stockage
extends RefCounted
## Où la partie est rangée (session S11) : un seul fichier dans user://, qui
## existe aussi sur le téléphone (dossier privé de l'appli).
##
## C'est la seule petite fonction qui touche aux fichiers : le reste du jeu ne
## sait pas où la sauvegarde vit.

const CHEMIN: String = "user://sauvegarde.json"


## Range la ville. Renvoie false si l'écriture a échoué.
## On écrit d'abord dans un fichier temporaire, puis on le renomme : si le
## téléphone s'éteint en plein milieu, l'ancienne sauvegarde reste intacte.
static func ecrire(ville: Ville, chemin: String = CHEMIN) -> bool:
	var temporaire := chemin + ".tmp"
	var fichier := FileAccess.open(temporaire, FileAccess.WRITE)
	if fichier == null:
		push_error("Impossible d'écrire la sauvegarde : %s" % error_string(FileAccess.get_open_error()))
		return false
	fichier.store_string(Sauvegarde.vers_texte(ville))
	fichier.close()

	if DirAccess.rename_absolute(temporaire, chemin) != OK:
		# Certains systèmes refusent de renommer par-dessus un fichier existant.
		DirAccess.remove_absolute(chemin)
		return DirAccess.rename_absolute(temporaire, chemin) == OK
	return true


## Lit la ville rangée, ou null s'il n'y a rien (première partie) ou si le
## fichier est abîmé : le jeu démarre alors une nouvelle partie.
static func lire(chemin: String = CHEMIN) -> Ville:
	if not FileAccess.file_exists(chemin):
		return null
	return Sauvegarde.depuis_texte(FileAccess.get_file_as_string(chemin))


## Le joueur a-t-il déjà vu (ou quitté) le tutoriel ? Rangé à part de la
## partie : une nouvelle partie ne le relance pas toute seule.
const CHEMIN_TUTO: String = "user://tutoriel_vu"


static func tuto_deja_vu(chemin: String = CHEMIN_TUTO) -> bool:
	return FileAccess.file_exists(chemin)


static func marquer_tuto_vu(chemin: String = CHEMIN_TUTO) -> void:
	var fichier := FileAccess.open(chemin, FileAccess.WRITE)
	if fichier != null:
		fichier.store_string("1")
		fichier.close()


static func oublier_le_tuto(chemin: String = CHEMIN_TUTO) -> void:
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(chemin)


## Efface la sauvegarde (nouvelle partie).
static func effacer(chemin: String = CHEMIN) -> void:
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(chemin)
