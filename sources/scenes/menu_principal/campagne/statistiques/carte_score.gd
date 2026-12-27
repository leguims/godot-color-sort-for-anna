extends Control

var _scores_absolus := {}
var _doigt_actif := -1

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_MOUSE_EXIT and _doigt_actif == -1 and is_node_ready():
		$Infobulle.hide()

func _on_visibility_changed() -> void:
	if not is_visible_in_tree() and is_node_ready():
		$Infobulle.hide()
		_doigt_actif = -1

## Met à jour les valeurs affichées dans les infobulles de répartition.
func scores_absolus(detail: Dictionary) -> void:
	_scores_absolus = {
		"Rapidite": detail.get("rapidite", 0),
		"Reussite": detail.get("reussite", 0),
		"Niveau": detail.get("niveau", 0),
		"Parfait": detail.get("niveau_parfait", 0),
		"Campagne": detail.get("campagne_reussite", 0) + detail.get("campagne_completion", 0),
	}

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		$Infobulle.hide()
		_doigt_actif = -1
		return
	if event is InputEventScreenTouch:
		if event.pressed and _doigt_actif == -1:
			if _item_a_la_position(event.position) != null:
				_doigt_actif = event.index
				_afficher_infobulle(event.position)
		elif not event.pressed and event.index == _doigt_actif:
			_doigt_actif = -1
			$Infobulle.hide()
	elif event is InputEventScreenDrag and event.index == _doigt_actif:
		_afficher_infobulle(event.position)
	elif event is InputEventMouseMotion and _doigt_actif == -1:
		_afficher_infobulle(event.position)

func _item_a_la_position(position_ecran: Vector2) -> Control:
	var parent := get_parent()
	while parent != null:
		if parent is Control and parent.clip_contents:
			var position_locale: Vector2 = parent.get_global_transform_with_canvas().affine_inverse() * position_ecran
			if not Rect2(Vector2.ZERO, parent.size).has_point(position_locale):
				return null
		parent = parent.get_parent()
	for item in [$Rapidite, $Reussite, $Niveau, $Parfait, $Campagne]:
		var position_locale: Vector2 = item.get_global_transform_with_canvas().affine_inverse() * position_ecran
		if Rect2(Vector2.ZERO, item.size).has_point(position_locale):
			return item
	return null

func _afficher_infobulle(position_ecran: Vector2) -> void:
	var item := _item_a_la_position(position_ecran)
	if item == null:
		$Infobulle.hide()
		return
	$Infobulle/Valeur.text = str(_scores_absolus.get(item.name, 0))
	$Infobulle.reset_size()
	$Infobulle.position = Vector2(
		clampf(item.position.x + (item.size.x - $Infobulle.size.x) / 2.0, 0.0, maxf(0.0, size.x - $Infobulle.size.x)),
		item.position.y - $Infobulle.size.y - 16.0
	)
	$Infobulle.show()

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
