extends Control

const TOP_N := 5
var parent_id = []
var liste_medailles = []
var joueurs_par_ligne: Array[String] = []

func _ready() -> void:
	parent_id = [
			$Classement/Top1/Top1,
			$Classement/TopN/Top2,
			$Classement/TopN/Top3,
			$Classement/TopN/Top4,
			$Classement/TopN/Top5
		]
	joueurs_par_ligne = ["", "", "", "", ""]
	liste_medailles = [
		"res://art/ui/scores/medaille_rang_1_72x88_transparente.png",
		"res://art/ui/scores/medaille_rang_2_58x58.png",
		"res://art/ui/scores/medaille_rang_3_58x58.png",
		"res://art/ui/scores/medaille_rang_4_58x58.png",
		"res://art/ui/scores/medaille_rang_5_58x58.png"
	]
	for index in range(TOP_N):
		var ligne: Control = parent_id[index]
		ligne.mouse_filter = Control.MOUSE_FILTER_STOP
		ligne.gui_input.connect(_on_ligne_gui_input.bind(index))
	_build_ranking(SauvegardeTableauDesScoresService.retourner_classement())

func _build_ranking(classement: Array) -> void:
	for index in range(TOP_N):
		var item: Dictionary = classement[index] if index < classement.size() else {}
		var returned_rank := int(item.get("rang", index + 1))
		var visual_rank := clampi(returned_rank, 1, TOP_N)
		_build_row(index, visual_rank, item)

func _build_row(index: int, rank: int, item: Dictionary) -> void:
	var parent : Control = parent_id[index]
	joueurs_par_ligne[index] = str(item.get("nom", ""))

	# Personnaliser la medaille
	var medaille : TextureRect = parent.get_node('Medaille')
	var medaille_filename : String = liste_medailles[rank-1]
	medaille.texture = load(medaille_filename)

	# Personnaliser le nom
	var nom : Label = parent.get_node('Nom')
	var nom_joueur : String = joueurs_par_ligne[index]
	nom_joueur = _format_name(nom_joueur)
	nom.text = nom_joueur

	# Personnaliser le score (0x00A0 = no break space)
	var score : Label = parent.get_node('Score')
	score.text = item.get("score_txt", "").replace(".", String.chr(0x00A0))

func _format_name(nom_joueur: String) -> String:
	if len(nom_joueur) > 8:
		# Coupe le nom sur un espace, trait d'union ou souligné
		var pos_space = nom_joueur.rfind(' ', 9)
		var pos_trait_union = nom_joueur.rfind('-', 9)
		var pos_souligne = nom_joueur.rfind('_', 9)
		var pos_max = max(pos_space, pos_trait_union, pos_souligne)
		if pos_max != -1:
			nom_joueur[pos_max] = '\n'
		else:
			# Sinon, coupe brutalement au neuvieme caractere.
			nom_joueur = nom_joueur.insert(8,'\n')
	return nom_joueur

func _on_retour_pressed() -> void:
	AudioService.son_menu_click()
	VibrationService.vibration_click()
	get_tree().change_scene_to_file("res://scenes/menu_principal/menu_principal.tscn")

func _on_ligne_gui_input(event: InputEvent, index: int) -> void:
	if not event is InputEventMouseButton:
		return
	var click: InputEventMouseButton = event
	if click.button_index != MOUSE_BUTTON_LEFT or not click.pressed:
		return
	var nom_joueur := joueurs_par_ligne[index].strip_edges()
	if nom_joueur.is_empty():
		return
	_ouvrir_statistiques_joueur(nom_joueur)

func _ouvrir_statistiques_joueur(nom_joueur: String) -> void:
	var nom_canonique := _retourner_nom_joueur_canonique(nom_joueur)
	if nom_canonique.is_empty():
		return
	var fichier_sauvegarde := SauvegardeListeJoueursService.retourner_le_fichier_de_sauvegarde(nom_canonique)
	if fichier_sauvegarde.is_empty():
		return
	if not SauvegardeBddJoueursService.choisir_le_joueur(nom_canonique, fichier_sauvegarde):
		return
	AudioService.son_menu_click()
	VibrationService.vibration_click()
	StatsService.definir_source_retour_statistiques(StatsService.SOURCE_RETOUR_TOP_SCORE)
	get_tree().change_scene_to_file("res://scenes/menu_principal/campagne/statistiques/statistiques.tscn")

func _retourner_nom_joueur_canonique(nom_joueur: String) -> String:
	var nom_recherche := nom_joueur.strip_edges().to_lower()
	if nom_recherche.is_empty():
		return ""
	for nom in SauvegardeListeJoueursService.retourner_la_liste_des_joueurs():
		var nom_candidat := str(nom)
		if nom_candidat.strip_edges().to_lower() == nom_recherche:
			return nom_candidat
	return ""
