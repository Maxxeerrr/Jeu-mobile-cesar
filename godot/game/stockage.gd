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
		# Certains systèmes refusent de renommer par-dessus un fichier existant :
		# on écarte l'ancienne sauvegarde sans l'effacer, et on la remet à sa
		# place si le nouveau fichier ne peut pas la remplacer.
		var ancienne := chemin + ".ancien"
		DirAccess.remove_absolute(ancienne)
		DirAccess.rename_absolute(chemin, ancienne)
		if DirAccess.rename_absolute(temporaire, chemin) != OK:
			DirAccess.rename_absolute(ancienne, chemin)
			return false
		DirAccess.remove_absolute(ancienne)
	return true


## Lit la ville rangée, ou null s'il n'y a rien (première partie) ou si le
## fichier est abîmé : le jeu démarre alors une nouvelle partie.
static func lire(chemin: String = CHEMIN) -> Ville:
	if not FileAccess.file_exists(chemin):
		return null
	return Sauvegarde.depuis_texte(FileAccess.get_file_as_string(chemin))


## La copie gardée d'une sauvegarde que le jeu n'a pas su relire.
const CHEMIN_DE_LA_COPIE_ABIMEE: String = "user://sauvegarde_abimee.json"


## Y a-t-il un fichier de sauvegarde que le jeu ne sait pas relire (abîmé, ou
## d'une ancienne version) ? Si oui, on en garde une copie avant que la
## nouvelle partie l'écrase, et on renvoie true pour prévenir le joueur.
static func mettre_de_cote_si_illisible(chemin: String = CHEMIN, copie: String = CHEMIN_DE_LA_COPIE_ABIMEE) -> bool:
	if not FileAccess.file_exists(chemin):
		return false
	if Sauvegarde.depuis_texte(FileAccess.get_file_as_string(chemin)) != null:
		return false
	DirAccess.copy_absolute(chemin, copie)
	return true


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


## Le meilleur score (REGLES.md, 17.5), rangé à part de la partie : une nouvelle partie ne l'efface pas.
const CHEMIN_MEILLEUR_SCORE: String = "user://meilleur_score"


static func meilleur_score(chemin: String = CHEMIN_MEILLEUR_SCORE) -> int:
	if not FileAccess.file_exists(chemin):
		return 0
	var fichier := FileAccess.open(chemin, FileAccess.READ)
	if fichier == null:
		return 0
	var texte := fichier.get_as_text().strip_edges()
	fichier.close()
	return maxi(0, int(texte)) if texte.is_valid_int() else 0


## Retient ce score s'il bat le meilleur. Renvoie le meilleur score d'AVANT (pour dire « nouveau record »).
## Le fichier du meilleur score d'une carte (REGLES.md, 19.5) : la carte classique garde l'ancien fichier.
## Session « jouable » : un meilleur score par carte **et** par difficulté (REGLES.md, 21.1). « Normal » garde
## les anciens fichiers : les records d'avant restent lisibles.
static func chemin_du_meilleur_score(numero_de_carte: int, difficulte: String = DonneesDifficulte.NORMAL) -> String:
	var chemin := CHEMIN_MEILLEUR_SCORE if numero_de_carte == DonneesGeneration.NUMERO_CLASSIQUE else "%s_carte_%d" % [CHEMIN_MEILLEUR_SCORE, numero_de_carte]
	if ReglesDifficulte.difficulte_connue(difficulte) != DonneesDifficulte.NORMAL:
		chemin += "_" + ReglesDifficulte.difficulte_connue(difficulte)
	return chemin


static func retenir_le_score(score: int, chemin: String = CHEMIN_MEILLEUR_SCORE) -> int:
	var avant := meilleur_score(chemin)
	if score > avant:
		var fichier := FileAccess.open(chemin, FileAccess.WRITE)
		if fichier != null:
			fichier.store_string(str(score))
			fichier.close()
	return avant


## Le bilan des parties (pour le test des amis, J14) : une ligne par partie terminée, ajoutée à la fin du fichier.
## Le joueur peut l'envoyer tel quel ; rien n'est envoyé tout seul.
const CHEMIN_DES_BILANS: String = "user://bilan_des_parties.txt"


static func ligne_du_bilan(ville: Ville, minutes_jouees: int) -> String:
	return "%s | %s | fin : %s %s, an %d mois %d | score %d | rang %d | Colosse %d/%d | médailles %d | habitants %d (record %d) | trésor %d | %d min de jeu" % [
		Time.get_datetime_string_from_system(false, true), nom_de_la_carte(ville.numero_de_carte), ville.fin, ville.raison_de_la_fin, ville.fin_an, ville.fin_mois,
		ReglesScenario.score(ville), ville.palier, ville.etages_du_colosse, ReglesColosse.nombre_d_etages(), ville.sceaux,
		ReglesMaisons.population(ville), ville.population_max, ville.tresor, minutes_jouees]


static func ajouter_au_bilan(ligne: String, chemin: String = CHEMIN_DES_BILANS) -> void:
	var fichier := FileAccess.open(chemin, FileAccess.READ_WRITE) if FileAccess.file_exists(chemin) else FileAccess.open(chemin, FileAccess.WRITE)
	if fichier == null:
		return
	fichier.seek_end()
	fichier.store_line(ligne)
	fichier.close()


## « Carte classique » ou « Carte n° 4213 » (REGLES.md, 19.1).
static func nom_de_la_carte(numero: int) -> String:
	return "Carte classique" if numero == DonneesGeneration.NUMERO_CLASSIQUE else "Carte n° %d" % numero
