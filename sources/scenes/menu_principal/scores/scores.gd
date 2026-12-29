extends Control

const TOP_N := 5
var parent_id = []
var liste_medailles = []

func _ready() -> void:
	parent_id = [
			$Classement/Top1/Top1,
			$Classement/TopN/Top2,
			$Classement/TopN/Top3,
			$Classement/TopN/Top4,
			$Classement/TopN/Top5
		]
	liste_medailles = [
		"res://art/ui/scores/medaille_rang_1_72x88_transparente.png",
		"res://art/ui/scores/medaille_rang_2_58x58.png",
		"res://art/ui/scores/medaille_rang_3_58x58.png",
		"res://art/ui/scores/medaille_rang_4_58x58.png",
		"res://art/ui/scores/medaille_rang_5_58x58.png"
	]
	for ligne in parent_id:
		ligne.pressed.connect(_on_ligne_pressed.bind(ligne))
	_build_ranking(SauvegardeTableauDesScoresService.retourner_classement())

func _build_ranking(classement: Array) -> void:
	for index in range(TOP_N):
		var item: Dictionary = classement[index] if index < classement.size() else {}
		var returned_rank := int(item.get("rang", index + 1))
		var visual_rank := clampi(returned_rank, 1, TOP_N)
		_build_row(index, visual_rank, item)

func _build_row(index: int, rank: int, item: Dictionary) -> void:
	var parent : Button = parent_id[index]

	# Personnaliser la medaille
	var medaille : TextureRect = parent.get_node('Medaille')
	var medaille_filename : String = liste_medailles[rank-1]
	medaille.texture = load(medaille_filename)

	# Personnaliser le nom
	var nom : Label = parent.get_node('Nom')
	var nom_joueur : String = str(item.get("nom", ""))
	parent.set_meta("nom_joueur", nom_joueur)
	parent.disabled = nom_joueur.is_empty()
	nom.text = _format_name(nom_joueur)

	# Personnaliser le score (0x00A0 = no break space)
	var score : Label = parent.get_node('Score')
	score.text = item.get("score_txt", "").replace(".", String.chr(0x00A0))

func _on_ligne_pressed(ligne: Button) -> void:
	var nom_joueur: String = ligne.get_meta("nom_joueur")
	if ProgressionCampagneService.choisir_le_joueur_pour_la_campagne(nom_joueur):
		AudioService.son_menu_click()
		VibrationService.vibration_click()
		StatsService.definir_scene_retour_statistiques(StatsService.RETOUR_TOP_SCORE)
		get_tree().change_scene_to_file("res://scenes/menu_principal/campagne/statistiques/statistiques.tscn")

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
