extends Control

const ITEMS_REPARTITION := ["Rapidite", "Reussite", "Niveau", "Parfait", "Campagne"]

var _scores_absolus := {
	"Rapidite": "",
	"Reussite": "",
	"Niveau": "",
	"Parfait": "",
	"Campagne": ""
}

func _ready() -> void:
	$Tips.hide()
	for nom_item in ITEMS_REPARTITION:
		var item: Control = get_node(nom_item)
		item.mouse_entered.connect(_on_item_score_selectionne.bind(nom_item))
		item.mouse_exited.connect(_on_item_score_deselectionne)
		item.gui_input.connect(_on_item_score_gui_input.bind(nom_item))

func scores_absolus(rapidite_score: String, reussite_score: String, niveau_score: String, parfait_score: String, campagne_score: String) -> void:
	_scores_absolus["Rapidite"] = rapidite_score
	_scores_absolus["Reussite"] = reussite_score
	_scores_absolus["Niveau"] = niveau_score
	_scores_absolus["Parfait"] = parfait_score
	_scores_absolus["Campagne"] = campagne_score

func _on_item_score_selectionne(nom_item: String) -> void:
	_afficher_tips_score(nom_item)

func _on_item_score_deselectionne() -> void:
	$Tips.hide()

func _on_item_score_gui_input(event: InputEvent, nom_item: String) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_afficher_tips_score(nom_item)
		else:
			$Tips.hide()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_afficher_tips_score(nom_item)
		else:
			$Tips.hide()

func _afficher_tips_score(nom_item: String) -> void:
	var item: Control = get_node(nom_item)
	var valeur: String = _scores_absolus.get(nom_item, "")
	if valeur == "":
		valeur = item.get_node("Valeur").text

	$Tips/Valeur.text = valeur
	var largeur: float = maxf(66.0, $Tips/Valeur.get_combined_minimum_size().x + 16.0)
	$Tips.size = Vector2(largeur, 26.0)
	$Tips.position = Vector2(item.position.x + (item.size.x - $Tips.size.x) / 2.0, item.position.y - $Tips.size.y - 6.0)
	$Tips.show()

func medaille(nom : String) -> void:
	_couleur_fond(Color('fcebda'))
	_couleur_lisere(Color('efc49f'))
	_couleur_texte_sombre(Color('102b50'))
	_couleur_texte_clair(Color('df8000'))
	_image_laurier('res://art/ui/statistiques/laurier_score_gauche.png')
	if nom.to_lower() == 'bronze':
		_image_grade('res://art/ui/icons/grades/medaille_bronze_60.png')
		_nom_grade(nom)
		_couleur_fond(Color('f5dfbd'))
		_couleur_fond_sombre(Color('f7dfb8'))
		_couleur_lisere(Color('b57645'))
		_couleur_texte_sombre(Color('24463a'))
		_couleur_texte_clair(Color('76513b'))
		_image_laurier('res://art/ui/statistiques/laurier_score_gauche_bronze.png')
	if nom.to_lower() == 'argent':
		_image_grade('res://art/ui/icons/grades/medaille_argent_60.png')
		_nom_grade(nom)
		_couleur_fond(Color('eaf2f7'))
		_couleur_fond_sombre(Color('e0f2fc'))
		_couleur_lisere(Color('9fb2c0'))
		_couleur_texte_sombre(Color('243848'))
		_couleur_texte_clair(Color('596e7e'))
		_image_laurier('res://art/ui/statistiques/laurier_score_gauche_argent.png')
	if nom.to_lower() == 'or':
		_image_grade('res://art/ui/icons/grades/medaille_or_60.png')
		_nom_grade(nom)
		_couleur_fond(Color('e0b865'))
		_couleur_fond_sombre(Color('e6b85a'))
		_couleur_lisere(Color('ad7e47'))
		_couleur_texte_sombre(Color('39212d'))
		_couleur_texte_clair(Color('532118'))
		_image_laurier('res://art/ui/statistiques/laurier_score_gauche_or.png')
	if nom.to_lower() == 'diamant':
		_image_grade('res://art/ui/icons/grades/medaille_diamant_60.png')
		_nom_grade(nom)
		_couleur_fond(Color('eff4fe'))
		_couleur_fond_sombre(Color('eaf0fe'))
		_couleur_lisere(Color('4c78a2'))
		_couleur_texte_sombre(Color('2f5478'))
		_couleur_texte_clair(Color('437db6'))
		_image_laurier('res://art/ui/statistiques/laurier_score_gauche_diamant.png')

func _couleur_fond(couleur : Color) -> void:
	$Fond.get("theme_override_styles/panel").bg_color = couleur
	$Rapidite/Fond.get("theme_override_styles/panel").bg_color = couleur
	$Reussite/Fond.get("theme_override_styles/panel").bg_color = couleur
	$Niveau/Fond.get("theme_override_styles/panel").bg_color = couleur
	$Parfait/Fond.get("theme_override_styles/panel").bg_color = couleur
	$Campagne/Fond.get("theme_override_styles/panel").bg_color = couleur

func _couleur_fond_sombre(couleur : Color) -> void:
	$Rapidite/Fond.get("theme_override_styles/panel").bg_color = couleur
	$Reussite/Fond.get("theme_override_styles/panel").bg_color = couleur
	$Niveau/Fond.get("theme_override_styles/panel").bg_color = couleur
	$Parfait/Fond.get("theme_override_styles/panel").bg_color = couleur
	$Campagne/Fond.get("theme_override_styles/panel").bg_color = couleur

func _couleur_lisere(couleur : Color) -> void:
	$Fond.get("theme_override_styles/panel").border_color = couleur
	$GradeIdentite/Separateur/Line.color = couleur
	$Separateur.color = couleur
	$Rapidite/Fond.get("theme_override_styles/panel").border_color = couleur
	$Reussite/Fond.get("theme_override_styles/panel").border_color = couleur
	$Niveau/Fond.get("theme_override_styles/panel").border_color = couleur
	$Parfait/Fond.get("theme_override_styles/panel").border_color = couleur
	$Campagne/Fond.get("theme_override_styles/panel").border_color = couleur

func _couleur_texte_sombre(couleur : Color) -> void:
	$GradeIdentite/NomGrade.add_theme_color_override("font_color", couleur)
	$GradeIdentite/PlayerName.add_theme_color_override("font_color", couleur)
	$Rapidite/Titre.add_theme_color_override("font_color", couleur)
	$Reussite/Titre.add_theme_color_override("font_color", couleur)
	$Niveau/Titre.add_theme_color_override("font_color", couleur)
	$Parfait/Titre.add_theme_color_override("font_color", couleur)
	$Campagne/Titre.add_theme_color_override("font_color", couleur)

func _couleur_texte_clair(couleur : Color) -> void:
	$Score/Valeur.add_theme_color_override("font_color", couleur)
	$RepartitionDesPoints.add_theme_color_override("font_color", couleur)
	$Rapidite/Valeur.add_theme_color_override("font_color", couleur)
	$Reussite/Valeur.add_theme_color_override("font_color", couleur)
	$Niveau/Valeur.add_theme_color_override("font_color", couleur)
	$Parfait/Valeur.add_theme_color_override("font_color", couleur)
	$Campagne/Valeur.add_theme_color_override("font_color", couleur)

func _image_laurier(nom : String) -> void:
	$Score/LaurierGauche.texture = load(nom)
	$Score/LaurierDroit.texture = load(nom)

func _image_grade(nom : String) -> void:
	$GradeIdentite/Medaille.texture = load(nom)

func _nom_grade(nom : String) -> void:
	$GradeIdentite/NomGrade.text = nom.to_lower().capitalize()

func nom_joueur(nom : String) -> void:
	$GradeIdentite/PlayerName.text = nom

func score(valeur : String) -> void:
	$Score/Valeur.text = valeur

func rapidite(valeur : String) -> void:
	$Rapidite/Valeur.text = valeur

func reussite(valeur : String) -> void:
	$Reussite/Valeur.text = valeur

func niveau(valeur : String) -> void:
	$Niveau/Valeur.text = valeur

func parfait(valeur : String) -> void:
	$Parfait/Valeur.text = valeur

func campagne(valeur : String) -> void:
	$Campagne/Valeur.text = valeur
