extends GutTest

const DOSSIER := "res://scenes/menu_principal/campagne/statistiques/"
const SCENE_CARTE_PLATEAU = preload(DOSSIER + "carte_plateau.tscn")
const SCENE_CARTE_MODE = preload(DOSSIER + "carte_mode.tscn")
const SCENE_CARTE_CAMPAGNE = preload(DOSSIER + "carte_campagne.tscn")
const SCENE_CARTE_NIVEAU = preload(DOSSIER + "carte_niveau.tscn")
const SCENE_CARTE_SCORE = preload(DOSSIER + "carte_score.tscn")

const CHAMPS_PLATEAUX := {
	"nb_reussis": "Reussis/Valeur",
	"nb_essais_reussis": "EssaisReussis/Valeur",
	"nb_passes": "Passes/Valeur",
	"nb_essais_passes": "EssaisPasses/Valeur",
	"temps_moyen": "TempsMoyen/Valeur",
	"taux_reussite": "Reussite/Valeur",
	"plus_rapide_temps": "Tableau/PlusRapide/Temps",
	"plus_rapide_niveau": "Tableau/PlusRapide/Niveau",
	"plus_lent_temps": "Tableau/PlusLent/Temps",
	"plus_lent_niveau": "Tableau/PlusLent/Niveau",
	"plus_galere_essais": "Tableau/PlusGalere/Essais",
	"plus_galere_niveau": "Tableau/PlusGalere/Niveau"
}

const CHAMPS_CAMPAGNE := {
	"completion": "Completion/Valeur",
	"temps": "Temps/Valeur",
	"serie_max": "SerieMax/Valeur",
	"reussite": "Reussite/Valeur"
}

const CHAMPS_NIVEAU := {
	"en_cours": "EnCours/Valeur",
	"completion": "Completion/Valeur",
	"taux_reussite_minimum": "Tableau/ReussiteMinimum/Pourcent",
	"difficulte_reussite_minimum": "Tableau/ReussiteMinimum/Difficulte",
	"taux_reussite_maximum": "Tableau/ReussiteMaximum/Pourcent",
	"difficulte_reussite_maximum": "Tableau/ReussiteMaximum/Difficulte"
}

const CHAMPS_SCORE := {
	"nom_joueur": "GradeIdentite/PlayerName",
	"score": "Score/Valeur",
	"rapidite": "Rapidite/Valeur",
	"reussite": "Reussite/Valeur",
	"niveau": "Niveau/Valeur",
	"parfait": "Parfait/Valeur",
	"campagne": "Campagne/Valeur"
}

func _verifier_champs_independants(carte: Control, champs: Dictionary) -> void:
	for methode in champs:
		carte.call(methode, "v_" + methode)

	for methode in champs:
		assert_eq(carte.get_node(champs[methode]).text, "v_" + methode, methode)

func test_carte_plateau_ecrit_chaque_champ_dans_son_propre_libelle() -> void:
	_verifier_champs_independants(add_child_autofree(SCENE_CARTE_PLATEAU.instantiate()), CHAMPS_PLATEAUX)

func test_carte_mode_ecrit_chaque_champ_dans_son_propre_libelle() -> void:
	_verifier_champs_independants(add_child_autofree(SCENE_CARTE_MODE.instantiate()), CHAMPS_PLATEAUX)

func test_carte_campagne_ecrit_chaque_champ_dans_son_propre_libelle() -> void:
	_verifier_champs_independants(add_child_autofree(SCENE_CARTE_CAMPAGNE.instantiate()), CHAMPS_CAMPAGNE)

func test_carte_niveau_ecrit_chaque_champ_dans_son_propre_libelle() -> void:
	_verifier_champs_independants(add_child_autofree(SCENE_CARTE_NIVEAU.instantiate()), CHAMPS_NIVEAU)

func test_carte_score_ecrit_chaque_champ_dans_son_propre_libelle() -> void:
	_verifier_champs_independants(add_child_autofree(SCENE_CARTE_SCORE.instantiate()), CHAMPS_SCORE)

func test_carte_plateau_et_carte_mode_remplacent_une_valeur_deja_ecrite() -> void:
	for scene in [SCENE_CARTE_PLATEAU, SCENE_CARTE_MODE]:
		var carte: Control = add_child_autofree(scene.instantiate())

		carte.nb_essais_reussis("12")
		carte.nb_essais_reussis("0")
		carte.nb_reussis("7")
		carte.nb_reussis("")

		assert_eq(carte.get_node("EssaisReussis/Valeur").text, "0")
		assert_eq(carte.get_node("Reussis/Valeur").text, "")

func test_carte_mode_a_le_titre_mode_par_defaut() -> void:
	var carte: Control = add_child_autofree(SCENE_CARTE_MODE.instantiate())

	assert_eq(carte.get_node("Titre").text, "Mode")

func test_carte_mode_applique_le_titre_exporte_defini_avant_ready() -> void:
	var carte: Control = SCENE_CARTE_MODE.instantiate()
	carte._titre = "Qui perd gagne"
	add_child_autofree(carte)

	assert_eq(carte.get_node("Titre").text, "Qui perd gagne")

func test_carte_mode_met_a_jour_le_titre_quand_la_propriete_change_apres_ready() -> void:
	var carte: Control = add_child_autofree(SCENE_CARTE_MODE.instantiate())

	carte._titre = "Classique"

	assert_eq(carte.get_node("Titre").text, "Classique")
	assert_eq(carte._titre, "Classique")

func test_carte_plateau_et_carte_mode_ne_partagent_pas_leurs_valeurs() -> void:
	var carte_plateau: Control = add_child_autofree(SCENE_CARTE_PLATEAU.instantiate())
	var carte_mode: Control = add_child_autofree(SCENE_CARTE_MODE.instantiate())

	carte_plateau.nb_essais_reussis("5")

	assert_eq(carte_plateau.get_node("EssaisReussis/Valeur").text, "5")
	assert_ne(carte_mode.get_node("EssaisReussis/Valeur").text, "5")

func test_carte_score_associe_une_medaille_distincte_a_chaque_grade() -> void:
	var carte: Control = add_child_autofree(SCENE_CARTE_SCORE.instantiate())
	var textures := {}

	for grade in ["bronze", "argent", "or", "diamant"]:
		carte.medaille(grade)
		var texture: Texture2D = carte.get_node("GradeIdentite/Medaille").texture
		assert_not_null(texture, grade)
		textures[texture.resource_path] = grade

	assert_eq(textures.size(), 4)

func _position_item(carte: Control, nom: String) -> Vector2:
	var item: Control = carte.get_node(nom)
	return item.get_global_transform_with_canvas() * (item.size / 2.0)

func test_carte_score_affiche_les_scores_absolus_au_survol() -> void:
	var carte: Control = add_child_autofree(SCENE_CARTE_SCORE.instantiate())
	carte.scores_absolus({
		"rapidite": 135, "reussite": 430, "niveau": 120, "niveau_parfait": 50,
		"campagne_reussite": 400, "campagne_completion": 200,
	})
	var mouvement := InputEventMouseMotion.new()
	var valeurs := {"Rapidite": "135", "Reussite": "430", "Niveau": "120", "Parfait": "50", "Campagne": "600"}
	for nom in valeurs:
		mouvement.position = _position_item(carte, nom)
		carte._input(mouvement)
		var infobulle: Control = carte.get_node("Infobulle")
		var item: Control = carte.get_node(nom)
		assert_true(infobulle.visible, nom)
		assert_eq(carte.get_node("Infobulle/Valeur").text, valeurs[nom], nom)
		assert_lt(infobulle.position.y + infobulle.size.y, item.position.y, nom)

	mouvement.position = carte.get_global_transform_with_canvas() * Vector2.ZERO
	carte._input(mouvement)
	assert_false(carte.get_node("Infobulle").visible)

func test_carte_score_suit_le_doigt_et_masque_l_infobulle_au_relachement() -> void:
	var carte: Control = add_child_autofree(SCENE_CARTE_SCORE.instantiate())
	carte.scores_absolus({"rapidite": 42, "reussite": 17})
	var toucher := InputEventScreenTouch.new()
	toucher.index = 3
	toucher.pressed = true
	toucher.position = _position_item(carte, "Rapidite")
	carte._input(toucher)
	assert_eq(carte.get_node("Infobulle/Valeur").text, "42")
	assert_true(carte.get_node("Infobulle").visible)

	var glisser := InputEventScreenDrag.new()
	glisser.index = 3
	glisser.position = _position_item(carte, "Reussite")
	carte._input(glisser)
	assert_eq(carte.get_node("Infobulle/Valeur").text, "17")
	glisser.position = carte.get_global_transform_with_canvas() * Vector2.ZERO
	carte._input(glisser)
	assert_false(carte.get_node("Infobulle").visible)
	glisser.position = _position_item(carte, "Rapidite")
	carte._input(glisser)
	assert_true(carte.get_node("Infobulle").visible)
	toucher.pressed = false
	carte._input(toucher)
	assert_false(carte.get_node("Infobulle").visible)

func test_carte_score_ignore_un_doigt_commence_hors_des_items() -> void:
	var carte: Control = add_child_autofree(SCENE_CARTE_SCORE.instantiate())
	var toucher := InputEventScreenTouch.new()
	toucher.pressed = true
	toucher.position = carte.get_global_transform_with_canvas() * Vector2.ZERO
	carte._input(toucher)
	var glisser := InputEventScreenDrag.new()
	glisser.position = _position_item(carte, "Rapidite")
	carte._input(glisser)
	assert_false(carte.get_node("Infobulle").visible)

func test_carte_score_recoit_les_evenements_du_viewport() -> void:
	var carte: Control = add_child_autofree(SCENE_CARTE_SCORE.instantiate())
	carte.scores_absolus({"rapidite": 42})
	var toucher := InputEventScreenTouch.new()
	toucher.index = 2
	toucher.pressed = true
	toucher.position = _position_item(carte, "Rapidite")
	get_viewport().push_input(toucher, true)
	await get_tree().process_frame
	assert_true(carte.get_node("Infobulle").visible)
	assert_eq(carte.get_node("Infobulle/Valeur").text, "42")
	toucher.pressed = false
	get_viewport().push_input(toucher, true)
	await get_tree().process_frame
	assert_false(carte.get_node("Infobulle").visible)

func test_carte_score_masque_l_infobulle_quand_elle_est_cachee() -> void:
	var carte: Control = add_child_autofree(SCENE_CARTE_SCORE.instantiate())
	var mouvement := InputEventMouseMotion.new()
	mouvement.position = _position_item(carte, "Rapidite")
	carte._input(mouvement)
	assert_true(carte.get_node("Infobulle").visible)
	carte.hide()
	carte.show()
	assert_false(carte.get_node("Infobulle").visible)

func test_carte_score_ignore_les_items_hors_d_un_parent_qui_decoupe() -> void:
	var conteneur := Control.new()
	conteneur.clip_contents = true
	conteneur.size = Vector2(100, 100)
	add_child_autofree(conteneur)
	var carte: Control = SCENE_CARTE_SCORE.instantiate()
	conteneur.add_child(carte)
	var mouvement := InputEventMouseMotion.new()
	mouvement.position = _position_item(carte, "Rapidite")
	carte._input(mouvement)
	assert_false(carte.get_node("Infobulle").visible)
