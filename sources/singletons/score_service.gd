extends Node

const FIN_CAMPAGNE_REUSSITE := 200_000
const FIN_CAMPAGNE_COMPLETION := 500_000

func mettre_a_jour_score_pour_victoire() -> Dictionary:
	"Calculer le score suite à une victoire (duree, ratio réussites, niveau, campagne)"
	var score_duree = mettre_a_jour_score_duree()
	var score_ratio_reussite = mettre_a_jour_score_ratio_reussite()
	var score_niveau = mettre_a_jour_score_niveau()
	var score_niveau_parfait = mettre_a_jour_score_niveau_parfait()
	var score_campagne = mettre_a_jour_score_campagne()

	var score_global = {
					'duree': score_duree,
					'ratio_reussite': score_ratio_reussite,
					'niveau': score_niveau,
					'niveau_parfait': score_niveau_parfait,
					'campagne': score_campagne
					}

	var bonus_anna = bonus_score_anna_damour(score_global)
	if bonus_anna:
		score_global['bonus_anna'] = bonus_anna
	return score_global

func mettre_a_jour_score_pour_import_campagne(nom_joueur: String, campagne: Dictionary) -> void:
	"Ajoute au score du joueur les points de la campagne importée."
	recalculer_scores_campagne(campagne)
	var score_total = SauvegardeBddJoueursService.enregistrement_campagne_lire_score_total_campagne(campagne)
	SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, score_total)

## Recalcule les scores d'une campagne enregistrée selon les règles actuelles.
func recalculer_scores_campagne(campagne: Dictionary) -> void:
	for niveau in SauvegardeBddJoueursService.enregistrement_campagne_lire_niveaux(campagne):
		var nombre_tentatives = 0
		var nombre_reussites = 0
		for plateau in SauvegardeBddJoueursService.enregistrement_campagne_lire_plateaux(niveau):
			var statut = SauvegardeBddJoueursService.enregistrement_campagne_lire_statut_plateau(plateau)
			nombre_tentatives += 1
			if statut == "reussi":
				nombre_reussites += 1
				var difficulte = SauvegardeBddJoueursService.enregistrement_campagne_lire_difficulte_plateau_particulier(plateau)
				var ratio = roundi(100. * nombre_reussites / nombre_tentatives)
				var score_ratio = calculer_score_ratio_reussite(difficulte, ratio)
				SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_ratio_reussite_plateau_particulier(plateau, score_ratio)
				var temps_reference = calculer_temps_reference_duree(difficulte, plateau.get("gameplay"))
				var duree_recommencee = SauvegardeBddJoueursService.enregistrement_campagne_lire_duree_plateau_recommence_pour_plateau(
					niveau, SauvegardeBddJoueursService.enregistrement_campagne_lire_nom_plateau_particulier(plateau)
				)
				var points = calculer_score_duree(
					difficulte, temps_reference, duree_recommencee + plateau.get("duree")
				)
				SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_duree_plateau_particulier(plateau, points)
		if niveau.get("date_fin") and niveau.get("score", {}).has("niveau"):
			var score_niveau = calculer_score_niveau(niveau)
			SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_niveau_particulier(niveau, score_niveau)
			if niveau.get("score", {}).has("niveau_parfait"):
				var score_niveau_parfait = calculer_score_niveau_parfait(score_niveau)
				SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_niveau_parfait_particulier(niveau, score_niveau_parfait)
	if campagne.get("date_fin") and campagne.get("score", {}):
		campagne["score"].erase("fin_campagne")
		var ratio_reussite = StatsService.campagne_taux_reussite_campagne_particuliere(campagne)
		var score_fin_campagne_reussite = calculer_score_campagne_reussite(ratio_reussite)
		SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_campagne_reussite_particulier(campagne, score_fin_campagne_reussite)
		var ratio_plateaux_realises = StatsService.plateau_taux_de_realisation_campagne_particuliere(campagne)
		var score_fin_campagne_completion = calculer_score_campagne_completion(ratio_plateaux_realises)
		SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_campagne_completion_particulier(campagne, score_fin_campagne_completion)

func mettre_a_jour_score_pour_passer() -> Dictionary:
	"Calculer et enregistrer le score suite au passage d'un plateau"
	var score_global = mettre_a_jour_score_pour_victoire()
	# Les scores locaux du plateaux sont forcés à zéro
	SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_duree_plateau(0)
	SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_ratio_reussite_plateau(0)
	var nom_joueur = SauvegardeBddJoueursService.lire_nom_joueur()
	SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, -score_global['duree']['points'])
	SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, -score_global['ratio_reussite']['points'])
	score_global['duree']['points'] = 0
	score_global['duree']['recommence'] = 0
	score_global['duree']['realise'] = 0
	score_global['ratio_reussite']['ratio'] = 0
	score_global['ratio_reussite']['points'] = 0

	if 'bonus_anna' in score_global:
		SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, -score_global['bonus_anna']['points'])
		score_global.erase('bonus_anna')
		var bonus_anna = bonus_score_anna_damour(score_global)
		score_global['bonus_anna'] = bonus_anna
	return score_global

func mettre_a_jour_score_duree() -> Dictionary:
	"Calculer le score relatif au temps"
	var nom_joueur = SauvegardeBddJoueursService.lire_nom_joueur()
	var difficulte = SauvegardeBddJoueursService.enregistrement_campagne_lire_difficulte_plateau()
	var gameplay = SauvegardeBddJoueursService.enregistrement_campagne_lire_gameplay_plateau()
	var duree_recommence_en_s = SauvegardeBddJoueursService.enregistrement_campagne_lire_duree_plateau_recommence()
	var duree_realise_en_s = SauvegardeBddJoueursService.enregistrement_campagne_lire_duree_plateau()
	var duree_totale_en_s = duree_recommence_en_s + duree_realise_en_s
	var temps_reference_en_s = calculer_temps_reference_duree(difficulte, gameplay)
	var bonus_duree = calculer_score_duree(difficulte, temps_reference_en_s, duree_totale_en_s)
	SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_duree_plateau(bonus_duree)
	SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, bonus_duree)
	return {'type':'duree',
			'reference': temps_reference_en_s,
			'recommence': duree_recommence_en_s,
			'realise': duree_realise_en_s,
			'points': bonus_duree}

func calculer_temps_reference_duree(difficulte: int, gameplay: String) -> float:
	"Retourne le temps de référence selon le gameplay et la difficulté."
	if gameplay.to_lower() == "classique":
		return _classique_temps_reference_par_difficulte(difficulte)
	if gameplay.to_lower() == "qui_perd_gagne":
		return _qui_perd_gagne_temps_reference_par_difficulte(difficulte)
	LogService.log_erreur("Erreur : Gameplay inattendu pour le score ! " + str(gameplay))
	return 0.

func calculer_score_duree(difficulte: int, temps_reference_en_s: float, duree_totale_en_s: float) -> int:
	"Calcule les points de durée à partir des arguments fournis."
	var bonus_duree = 0
	if duree_totale_en_s:
		bonus_duree = roundi(100 * difficulte * temps_reference_en_s / duree_totale_en_s)
	return bonus_duree

func _classique_temps_reference_par_difficulte(difficulte: int) -> int:
	var temps_reference_par_difficulte = {
		10 : 15.,
		20 : 20.,
		30 : 25.,
		40 : 30.,
		50 : 40.,
		60 : 45.,
		65 : 65.,
		70 : 90.,
		75 : 115.,
		80 : 140.,
		90 : 160.,
		95 : 170.,
		100 : 180.
		}
	return _temps_reference_par_difficulte(difficulte, temps_reference_par_difficulte)

func _qui_perd_gagne_temps_reference_par_difficulte(difficulte: int) -> int:
	var temps_reference_par_difficulte = {
		20 : 20.,
		30 : 25.,
		40 : 30.,
		50 : 35.,
		60 : 40.,
		70 : 45.,
		80 : 50.,
		90 : 55.,
		95 : 60.,
		100 : 70.
		}
	return _temps_reference_par_difficulte(difficulte, temps_reference_par_difficulte)

func _temps_reference_par_difficulte(difficulte: int, temps_reference_par_difficulte: Dictionary) -> int:
	var temps_reference_en_s = 0.
	var liste_ref_difficulte_croissant = temps_reference_par_difficulte.keys()
	liste_ref_difficulte_croissant.sort()
	for ref_difficulte in liste_ref_difficulte_croissant:
		if difficulte <= ref_difficulte:
			temps_reference_en_s = temps_reference_par_difficulte[ref_difficulte]
			LogService.log_debug("Difficulté : ", str(difficulte),
								" <= ", str(ref_difficulte),
								", Temps de référence : ", str(temps_reference_en_s))
			break
	if temps_reference_en_s == 0.:
		LogService.log_erreur("Erreur : Difficulté inattendue pour le score !")
	return temps_reference_en_s

func mettre_a_jour_score_ratio_reussite() -> Dictionary:
	"Calculer le score relatif au ratio de réussite."
	var nom_joueur = SauvegardeBddJoueursService.lire_nom_joueur()
	var difficulte = SauvegardeBddJoueursService.enregistrement_campagne_lire_difficulte_plateau()
	var int_ratio_reussite = SauvegardeBddJoueursService.enregistrement_campagne_lire_ratio_reussite_niveau()
	var bonus_ratio_reussite = calculer_score_ratio_reussite(difficulte, int_ratio_reussite)
	SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_ratio_reussite_plateau(bonus_ratio_reussite)
	SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, bonus_ratio_reussite)
	return {'type':'ratio_reussite',
			'ratio': int_ratio_reussite,
			'points': bonus_ratio_reussite}

func calculer_score_ratio_reussite(difficulte: int, ratio_reussite: int) -> int:
	"Calcule les points de ratio à partir de la difficulté et du pourcentage de réussite."
	return roundi(50 * difficulte ** 1.35 * (ratio_reussite / 100.))

func calculer_score_niveau(niveau : Dictionary) -> int:
	"Calcule le score à partir des difficultés des plateaux réussis, pondérée par le ratio de réalisation."
	var somme_difficultes = 0
	for plateau in SauvegardeBddJoueursService.enregistrement_campagne_lire_plateaux(niveau):
		if SauvegardeBddJoueursService.enregistrement_campagne_lire_statut_plateau(plateau) == 'reussi':
			somme_difficultes += SauvegardeBddJoueursService.enregistrement_campagne_lire_difficulte_plateau_particulier(plateau)
	var ratio_plateaux_realises_niveau = StatsService.taux_de_realisation_des_plateaux_pour_niveau_particulier(niveau)
	return roundi(50 * somme_difficultes * ratio_plateaux_realises_niveau ** 3)

func mettre_a_jour_score_niveau() -> Dictionary:
	"Calculer le score suite à un niveau achevé"
	var bonus_niveau = 0
	var niveau_longueur_totale = 0
	if not SauvegardeBddJoueursService.enregistrement_campagne_niveau_en_cours():
		var nom_joueur = SauvegardeBddJoueursService.lire_nom_joueur()
		niveau_longueur_totale = SauvegardeBddJoueursService.lire_longueur_niveau_courant()
		var niveau = SauvegardeBddJoueursService.enregistrement_campagne_lire_dernier_niveau()
		bonus_niveau = calculer_score_niveau(niveau)
		SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_niveau(bonus_niveau)
		SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, bonus_niveau)
		return {'type':'niveau',
				'longueur': niveau_longueur_totale,
				'points': bonus_niveau}
	return {}

func calculer_score_niveau_parfait(score_niveau : int) -> int:
	"Calcule le bonus de score du niveau parfait à partir du score du niveau."
	return 4 * score_niveau

func mettre_a_jour_score_niveau_parfait() -> Dictionary:
	"Calculer le score suite à un niveau parfaitement achevé (sans détour)"
	var bonus_niveau_parfait = 0
	var niveau = SauvegardeBddJoueursService.enregistrement_campagne_lire_dernier_niveau()
	if not SauvegardeBddJoueursService.enregistrement_campagne_niveau_en_cours() \
		and SauvegardeBddJoueursService.enregistrement_campagne_lire_ratio_reussite_niveau() == 100 \
		and StatsService.taux_de_realisation_des_plateaux_pour_niveau_particulier(niveau) == 1.:
		var nom_joueur = SauvegardeBddJoueursService.lire_nom_joueur()
		var score_niveau = calculer_score_niveau(niveau)
		bonus_niveau_parfait = calculer_score_niveau_parfait(score_niveau)
		SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_niveau_parfait(bonus_niveau_parfait)
		SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, bonus_niveau_parfait)
		return {'type':'niveau_parfait',
				'bonus': 'x5', # x5 = score_niveau + 4 x score_niveau
				'points': bonus_niveau_parfait}
	return{}

func calculer_score_campagne_reussite(ratio_reussite : float) -> int:
	"Calcule le bonus de score de la campagne en fonction du ratio de réussite."
	return roundi(FIN_CAMPAGNE_REUSSITE * ratio_reussite)

func calculer_score_campagne_completion(ratio_plateaux_realises : float) -> int:
	"Calcule le bonus de score de la campagne en fonction du ratio de complétion."
	# Le 'ratio_plateaux_realises' est elevé au cube pour pénaliser fortement les plateaux passés
	# 10 passé = 50% ; 20 passé = 12,5% ; 30 passé = 1,56% ; etc.
	return roundi(FIN_CAMPAGNE_COMPLETION * ratio_plateaux_realises ** 6)

func mettre_a_jour_score_campagne() -> Dictionary:
	"Calculer le score suite à la campagne achevée, pondérée par le ratio de réalisation au cube."
	if SauvegardeBddJoueursService.campagne_la_campagne_est_terminee():
		var nom_joueur = SauvegardeBddJoueursService.lire_nom_joueur()

		var ratio_reussite = StatsService.campagne_taux_reussite()
		var bonus_campagne_reussite = calculer_score_campagne_reussite(ratio_reussite)

		var ratio_plateaux_realises = StatsService.plateau_taux_de_realisation()
		var bonus_campagne_completion = calculer_score_campagne_completion(ratio_plateaux_realises)

		var bonus_campagne = bonus_campagne_reussite + bonus_campagne_completion
		SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_campagne_reussite(bonus_campagne_reussite)
		SauvegardeBddJoueursService.enregistrement_campagne_modifier_score_campagne_completion(bonus_campagne_completion)
		SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, bonus_campagne)
		return {'type':'campagne',
				'reussite': bonus_campagne_reussite,
				'completion': bonus_campagne_completion,
				'points': bonus_campagne}
	return {}

func bonus_score_anna_damour(score_global : Dictionary) -> Dictionary:
	"Bonus spécifique pour Anna d'Amour, la déesse de ce jeu."
	var nom_joueur = SauvegardeBddJoueursService.lire_nom_joueur()
	var nom_anna_triche = lire_nom_anna_triche()
	if nom_joueur.to_lower() == nom_anna_triche.to_lower():
		var score_total = 0
		for score in score_global.values():
			score_total += score.get('points', 0)
		var bonus_anna = score_total * 3
		LogService.log_debug("Bonus ", nom_anna_triche, " d'Amour !")
		SauvegardeTableauDesScoresService.incrementer_score_joueur(nom_joueur, bonus_anna)
		return {'type':'bonus_anna', 'points': bonus_anna}
	return {}

func nouveau_joueur_est_nom_anna_triche(nom : String) -> bool:
	return nom.to_lower() == 'Anna'.to_lower()

func lire_nom_anna_triche() -> String:
	var nom_anna_triche = String.chr(0x1F5A4) + 'Anna' + String.chr(0x1F9E1)
	if OS.has_feature("web"):
		nom_anna_triche = '*Anna*'
	return nom_anna_triche
