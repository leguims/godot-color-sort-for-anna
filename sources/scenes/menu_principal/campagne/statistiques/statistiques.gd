extends Control

const PREFIXE_CAMPAGNE_TEST := "[test]"

func _ready():
	$PanneauPartagePerformances/PartagePerformancesAPI.partage_echoue.connect(_on_partage_echoue)
	theme_medaille()
	score()
	campagne()
	niveaux()
	difficultes()
	plateaux()
	classique()
	qui_perd_gagne()
	_afficher_le_partage_si_necessaire()

func _afficher_le_partage_si_necessaire() -> void:
	# Vérifier si nous sommes sur ANDROID
	if not OS.has_feature("android"):
		return

	var campagne: Dictionary = SauvegardeBddJoueursService.enregistrement_campagne_lire_derniere_campagne()
	var nom_campagne: Variant = campagne.get("campagne", "")
	var niveaux: Variant = campagne.get("niveaux", [])

	# Vérifier si une beta-test de campagne est en cours
	if not nom_campagne is String or not nom_campagne.begins_with(PREFIXE_CAMPAGNE_TEST) \
		or not campagne.get("date_fin", 0) or not niveaux is Array or niveaux.is_empty():
		return

	_afficher_le_partage()

func _afficher_le_partage() -> void:
	var panneau: PartagePerformancesUI = $PanneauPartagePerformances
	var api: PartagePerformancesAPI = panneau.get_node("PartagePerformancesAPI")
	var donnees: Dictionary = api.lire_donnees_derniere_campagne()
	if not api.campagne_a_deja_ete_partagee(donnees):
		panneau.afficher_export(donnees)

func _on_panneau_partage_performances_fermer() -> void:
	$PanneauPartagePerformances.hide()

func _on_bouton_retour_pressed() -> void:
	AudioService.son_menu_click()
	VibrationService.vibration_click()
	if ProgressionCampagneService.la_campagne_est_terminee():
		# Retour au menu principal
		get_tree().change_scene_to_file("res://scenes/menu_principal/menu_principal.tscn")
	else:
		# Retour au menu de campagne
		get_tree().change_scene_to_file("res://scenes/menu_principal/campagne/campagne.tscn")

func _on_bouton_partager_pressed() -> void:
	if OS.has_feature("android"):
		_partager_derniere_campagne(ShareService)

func _partager_derniere_campagne(share: Node) -> void:
	var api: PartagePerformancesAPI = $PanneauPartagePerformances/PartagePerformancesAPI
	var resultat := api.partager_campagne(share, api.lire_donnees_derniere_campagne(), true)
	if not resultat.get("succes", false):
		_afficher_erreur_partage(resultat.get("erreur", "Impossible de partager le fichier JSON."))

func _on_partage_echoue(message: String, manuel: bool) -> void:
	if manuel:
		_afficher_erreur_partage("Le partage du fichier a échoué : %s" % message)

func _afficher_erreur_partage(message: String) -> void:
	LogService.log_erreur(message)
	$DialogueErreurPartage.dialog_text = message
	$DialogueErreurPartage.popup_centered()

func theme_medaille():
	# Identifier la medaille et charger le theme_medaille associé
	var medaille : String = StatsService.lire_medaille_joueur()

	# Fond d'ecran
	var ui_score = $Scroll/Content/Background
	ui_score.texture = load('res://art/ui/statistiques/background.png')
	if medaille.to_lower() == 'bronze':
		ui_score.texture = load('res://art/ui/statistiques/background_bronze.png')
	if medaille.to_lower() == 'argent':
		ui_score.texture = load('res://art/ui/statistiques/background_argent.png')
	if medaille.to_lower() == 'or':
		ui_score.texture = load('res://art/ui/statistiques/background_or.png')
	if medaille.to_lower() == 'diamant':
		ui_score.texture = load('res://art/ui/statistiques/background_diamant.png')

	# Panneau Statistique
	$Scroll/Content/Banniere/Fond.get("theme_override_styles/panel").bg_color = Color('102b50')
	$Scroll/Content/Banniere/Titre.add_theme_color_override("font_color", Color('ffffff'))
	if medaille.to_lower() == 'bronze':
		$Scroll/Content/Banniere/Fond.get("theme_override_styles/panel").bg_color = Color('f5dfbd')
		$Scroll/Content/Banniere/Titre.add_theme_color_override("font_color", Color('24463a'))
	if medaille.to_lower() == 'argent':
		$Scroll/Content/Banniere/Fond.get("theme_override_styles/panel").bg_color = Color('eaf2f7')
		$Scroll/Content/Banniere/Titre.add_theme_color_override("font_color", Color('243848'))
	if medaille.to_lower() == 'or':
		$Scroll/Content/Banniere/Fond.get("theme_override_styles/panel").bg_color = Color('e0b865')
		$Scroll/Content/Banniere/Titre.add_theme_color_override("font_color", Color('39212d'))
	if medaille.to_lower() == 'diamant':
		$Scroll/Content/Banniere/Fond.get("theme_override_styles/panel").bg_color = Color('eff4fe')
		$Scroll/Content/Banniere/Titre.add_theme_color_override("font_color", Color('2f5478'))

	# Bouton retour
	$Scroll/Content/BoutonRetour.medaille(medaille)

	# Bouton partager (android)
	if OS.has_feature("android"):
		$Scroll/Content/BoutonPartager.show()
		$Scroll/Content/BoutonPartager.medaille(medaille)
	else:
		$Scroll/Content/BoutonPartager.hide()

	# Modes de jeu
	$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").bg_color = Color('102b50')
	$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").border_color = Color('efc49f')
	$Scroll/Content/BanniereMode/Titre.add_theme_color_override("font_color", Color('ffffff'))
	if medaille.to_lower() == 'bronze':
		$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").bg_color = Color('f5dfbd')
		$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").border_color = Color('b57645')
		$Scroll/Content/BanniereMode/Titre.add_theme_color_override("font_color", Color('24463a'))
	if medaille.to_lower() == 'argent':
		$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").bg_color = Color('eaf2f7')
		$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").border_color = Color('9fb2c0')
		$Scroll/Content/BanniereMode/Titre.add_theme_color_override("font_color", Color('243848'))
	if medaille.to_lower() == 'or':
		$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").bg_color = Color('e0b865')
		$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").border_color = Color('ad7e47')
		$Scroll/Content/BanniereMode/Titre.add_theme_color_override("font_color", Color('39212d'))
	if medaille.to_lower() == 'diamant':
		$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").bg_color = Color('eff4fe')
		$Scroll/Content/BanniereMode/Fond.get("theme_override_styles/panel").border_color = Color('4c78a2')
		$Scroll/Content/BanniereMode/Titre.add_theme_color_override("font_color", Color('2f5478'))

func score():
	# Identifier le joueur
	# Consulter la BDD pour obtenir les indicateurs à afficher
	var valeur
	# TODO : score : diagrammes et courbes

	var ui_score = $Scroll/Content/Score

	var medaille : String = StatsService.lire_medaille_joueur()
	ui_score.medaille(medaille)
	ui_score.nom_joueur(StatsService.campagne_nom_joueur())
	ui_score.score(StatsService.score().replace('.', ' '))

	valeur = StatsService.score_pourcentage_rapidite()
	valeur = str_arrondir_pourcentage(valeur)
	ui_score.rapidite_pourcentage(valeur)

	valeur = StatsService.score_pourcentage_reussite()
	valeur = str_arrondir_pourcentage(valeur)
	ui_score.reussite_pourcentage(valeur)

	valeur = StatsService.score_pourcentage_niveau()
	valeur = str_arrondir_pourcentage(valeur)
	ui_score.niveau_pourcentage(valeur)

	valeur = StatsService.score_pourcentage_niveau_parfait()
	valeur = str_arrondir_pourcentage(valeur)
	ui_score.parfait_pourcentage(valeur)

	valeur = StatsService.score_pourcentage_fin_campagne()
	valeur = str_arrondir_pourcentage(valeur)
	ui_score.campagne_pourcentage(valeur)

	var detail_score: Dictionary = StatsService.detail_score_cumule()
	ui_score.rapidite_absolu(str_score_absolu(detail_score.get("rapidite", 0)))
	ui_score.reussite_absolu(str_score_absolu(detail_score.get("reussite", 0)))
	ui_score.niveau_absolu(str_score_absolu(detail_score.get("niveau", 0)))
	ui_score.parfait_absolu(str_score_absolu(detail_score.get("niveau_parfait", 0)))
	var score_campagne: int = detail_score.get("campagne_reussite", 0) + detail_score.get("campagne_completion", 0)
	ui_score.campagne_absolu(str_score_absolu(score_campagne))

func campagne():
	# Identifier le joueur
	# Consulter la BDD pour obtenir les indicateurs à afficher
	var valeur
	# TODO : campagne : diagrammes et courbes
	
	var ui_campagne = $Scroll/Content/Campagne

	var medaille : String = StatsService.lire_medaille_joueur()
	ui_campagne.medaille(medaille)
	valeur = StatsService.campagne_nom()
	ui_campagne.nom(valeur)

	valeur = StatsService.campagne_taux_completion()
	valeur = str_arrondir_pourcentage(valeur)
	ui_campagne.completion(valeur)

	valeur = StatsService.campagne_temps_total_en_s()
	valeur = str_arrondir_temps_en_s(valeur)
	ui_campagne.temps(valeur)

	valeur = StatsService.campagne_taux_reussite()
	valeur = str_arrondir_pourcentage(valeur)
	ui_campagne.reussite(valeur)

	valeur = str(StatsService.campagne_serie_max_reussite())
	ui_campagne.serie_max(valeur)

func niveaux():
	# Identifier le joueur
	# Consulter la BDD pour obtenir les indicateurs à afficher
	var valeur
	# TODO : niveaux : diagrammes et courbes

	var ui_niveau = $Scroll/Content/Niveau
	
	ui_niveau.en_cours(str(SauvegardeBddJoueursService.enregistrement_campagne_lire_valeur_niveau_joueur()))

	var medaille : String = StatsService.lire_medaille_joueur()
	ui_niveau.medaille(medaille)
	valeur = StatsService.niveau_taux_completion()
	valeur = str_arrondir_pourcentage(valeur)
	ui_niveau.completion(valeur)

	# TODO : Changer les min_lg/max_lg en niveau.
	var taux_reussite = StatsService.niveau_taux_reussite_infos()
	valeur = str_arrondir_pourcentage(taux_reussite.get('taux_min'))
	ui_niveau.taux_reussite_minimum(valeur)
	valeur = str(taux_reussite.get('taux_min_niveau'))
	ui_niveau.difficulte_reussite_minimum(valeur)

	valeur = str_arrondir_pourcentage(taux_reussite.get('taux_max'))
	ui_niveau.taux_reussite_maximum(valeur)
	valeur = str(taux_reussite.get('taux_max_niveau'))
	ui_niveau.difficulte_reussite_maximum(valeur)

func difficultes():
	# Identifier le joueur
	# Consulter la BDD pour obtenir les indicateurs à afficher
	# TODO : difficultés : diagrammes et courbes

	# KPI
	# TODO : difficultés : KPI
	pass

func plateaux():
	# Identifier le joueur
	# Consulter la BDD pour obtenir les indicateurs à afficher
	var valeur
	# TODO : plateaux : diagrammes et courbes

	var ui_plateau = $Scroll/Content/Plateau

	var medaille : String = StatsService.lire_medaille_joueur()
	ui_plateau.medaille(medaille)

	valeur = str(StatsService.plateau_nombre_de_plateaux_reussis())
	ui_plateau.nb_reussis(valeur)

	valeur = str(StatsService.plateau_nombre_essais_de_plateaux_reussis())
	ui_plateau.nb_essais_reussis(valeur)

	var temps_moyen = StatsService.plateau_temps_moyen_en_s()
	valeur = str_arrondir_temps_en_s(temps_moyen)
	ui_plateau.temps_moyen(valeur)

	valeur = StatsService.plateau_taux_de_reussite_de_plateaux_reussis()
	valeur = str_arrondir_pourcentage(valeur)
	ui_plateau.taux_reussite(valeur)

	valeur = str(StatsService.plateau_nombre_de_plateaux_passes())
	ui_plateau.nb_passes(valeur)

	valeur = str(StatsService.plateau_nombre_essais_de_plateaux_passes())
	ui_plateau.nb_essais_passes(valeur)

	var plus_rapide = StatsService.plateau_plus_rapide_infos()
	valeur = str_arrondir_temps_en_s(plus_rapide.get('temps_en_s'))
	ui_plateau.plus_rapide_temps(valeur)
	valeur = str(plus_rapide.get('niveau'))
	ui_plateau.plus_rapide_niveau(valeur)

	var plus_lent = StatsService.plateau_plus_lent_infos()
	valeur = str_arrondir_temps_en_s(plus_lent.get('temps_en_s'))
	ui_plateau.plus_lent_temps(valeur)
	valeur = str(plus_lent.get('niveau'))
	ui_plateau.plus_lent_niveau(valeur)

	var plus_galere = StatsService.plateau_plus_galere_infos()
	var accord_en_nombre = 's' if plus_galere.get('essais') > 1 else ''
	valeur = str(plus_galere.get('essais')) + ' essai' + accord_en_nombre
	ui_plateau.plus_galere_essais(valeur)
	valeur = str(plus_galere.get('niveau'))
	ui_plateau.plus_galere_niveau(valeur)

func classique():
	# Identifier le joueur
	# Consulter la BDD pour obtenir les indicateurs à afficher
	var valeur
	# TODO : plateaux : diagrammes et courbes

	var ui_classique = $Scroll/Content/Classique

	var medaille : String = StatsService.lire_medaille_joueur()
	ui_classique.medaille(medaille)

	valeur = str(StatsService.classique_nombre_de_plateaux_reussis())
	ui_classique.nb_reussis(valeur)

	valeur = str(StatsService.classique_nombre_essais_de_plateaux_reussis())
	ui_classique.nb_essais_reussis(valeur)

	valeur = StatsService.classique_temps_moyen_en_s()
	valeur = str_arrondir_temps_en_s(valeur)
	ui_classique.temps_moyen(valeur)

	valeur = StatsService.classique_taux_de_reussite()
	valeur = str_arrondir_pourcentage(valeur)
	ui_classique.taux_reussite(valeur)

	valeur = str(StatsService.classique_nombre_de_plateaux_passes())
	ui_classique.nb_passes(valeur)

	valeur = str(StatsService.classique_nombre_essais_de_plateaux_passes())
	ui_classique.nb_essais_passes(valeur)

	var plus_rapide = StatsService.classique_plus_rapide_infos()
	valeur = str_arrondir_temps_en_s(plus_rapide.get('temps_en_s'))
	ui_classique.plus_rapide_temps(valeur)
	valeur = str(plus_rapide.get('niveau'))
	ui_classique.plus_rapide_niveau(valeur)

	var plus_lent = StatsService.classique_plus_lent_infos()
	valeur = str_arrondir_temps_en_s(plus_lent.get('temps_en_s'))
	ui_classique.plus_lent_temps(valeur)
	valeur = str(plus_lent.get('niveau'))
	ui_classique.plus_lent_niveau(valeur)

	var plus_galere = StatsService.classique_plus_galere_infos()
	var accord_en_nombre = 's' if plus_galere.get('essais') > 1 else ''
	valeur = str(plus_galere.get('essais')) + ' essai' + accord_en_nombre
	ui_classique.plus_galere_essais(valeur)
	valeur = str(plus_galere.get('niveau'))
	ui_classique.plus_galere_niveau(valeur)
	# TODO : representer le plateau en miniature

func qui_perd_gagne():
	# Identifier le joueur
	# Consulter la BDD pour obtenir les indicateurs à afficher
	var valeur
	# TODO : plateaux : diagrammes et courbes

	var ui_qui_perd_gagne = $Scroll/Content/QuiPerdGagne

	var medaille : String = StatsService.lire_medaille_joueur()
	ui_qui_perd_gagne.medaille(medaille)

	valeur = str(StatsService.qui_perd_gagne_nombre_de_plateaux_reussis())
	ui_qui_perd_gagne.nb_reussis(valeur)

	valeur = str(StatsService.qui_perd_gagne_nombre_essais_de_plateaux_reussis())
	ui_qui_perd_gagne.nb_essais_reussis(valeur)

	valeur = StatsService.qui_perd_gagne_temps_moyen_en_s()
	valeur = str_arrondir_temps_en_s(valeur)
	ui_qui_perd_gagne.temps_moyen(valeur)

	valeur = StatsService.qui_perd_gagne_taux_de_reussite()
	valeur = str_arrondir_pourcentage(valeur)
	ui_qui_perd_gagne.taux_reussite(valeur)

	valeur = str(StatsService.qui_perd_gagne_nombre_de_plateaux_passes())
	ui_qui_perd_gagne.nb_passes(valeur)

	valeur = str(StatsService.qui_perd_gagne_nombre_essais_de_plateaux_passes())
	ui_qui_perd_gagne.nb_essais_passes(valeur)

	var plus_rapide = StatsService.qui_perd_gagne_plus_rapide_infos()
	valeur = str_arrondir_temps_en_s(plus_rapide.get('temps_en_s'))
	ui_qui_perd_gagne.plus_rapide_temps(valeur)
	valeur = str(plus_rapide.get('niveau'))
	ui_qui_perd_gagne.plus_rapide_niveau(valeur)

	var plus_lent = StatsService.qui_perd_gagne_plus_lent_infos()
	valeur = str_arrondir_temps_en_s(plus_lent.get('temps_en_s'))
	ui_qui_perd_gagne.plus_lent_temps(valeur)
	valeur = str(plus_lent.get('niveau'))
	ui_qui_perd_gagne.plus_lent_niveau(valeur)

	var plus_galere = StatsService.qui_perd_gagne_plus_galere_infos()
	var accord_en_nombre = 's' if plus_galere.get('essais') > 1 else ''
	valeur = str(plus_galere.get('essais')) + ' essai' + accord_en_nombre
	ui_qui_perd_gagne.plus_galere_essais(valeur)
	valeur = str(plus_galere.get('niveau'))
	ui_qui_perd_gagne.plus_galere_niveau(valeur)
	# TODO : representer le plateau en miniature

func str_arrondir_pourcentage(pourcentage: float) -> String:
	# Passage en pourcentage * 100
	pourcentage = 100. * pourcentage
	# Précision du pourcentage selon le taux.
	if 0.1 <= pourcentage and pourcentage < 10.0:
		# 1 decimale
		return str(round(pourcentage * 10) / 10.0) + '%'
	else:
		# 0 decimale
		return str(roundi(pourcentage)) + '%'

func str_arrondir_temps_en_s(temps: float) -> String:
	# Passage en pourcentage * 100
	# Précision du pourcentage selon le taux.
	if temps < 1.:
		# En millissecondes (arrondi)
		return str(roundi(temps * 1000)) + 'ms'
	elif temps < 10.:
		# En secondes avec 1 decimale (arrondi)
		return str(roundi(temps * 10) / 10.) + 's'
	elif temps < 60.: # < 1 min
		# En secondes sans decimale (arrondi)
		return str(roundi(temps)) + 's'
	elif temps < (60. * 60.): # < 1 h
		# En minutes + secondes (arrondi)
		var secondes = roundi(temps)
		if secondes == 3600:
			return '1h 0min'
		var mins = floori(secondes / 60.)
		var sec = secondes % 60
		return str(mins) + 'min ' + str(sec) + 's'
	else:
		# En heure + minutes + secondes (arrondi)
		var heure = floori(temps/3600.)
		var mins = floori((temps - heure * 3600.) / 60.)
		return str(heure) + 'h ' + str(mins) + 'min'

func str_score_absolu(score: int) -> String:
	return SauvegardeTableauDesScoresService.nombre_avec_separateur_de_milliers(score, '.').replace('.', ' ')
