extends Control

signal effacer(nom_joueur : String)
signal jouer(nom_joueur : String)

var nom_joueur : String = ''
var autoriser_effacer : bool = true

func choisir_le_joueur(nom : String) -> void:
	if not nom_joueur and nom:
		nom_joueur = nom
		$Campagne/Jouer.text = nom
		ajouter_avatar()
		afficher_campagne()

func ajouter_avatar() -> void:
		if nom_joueur == ScoreService.lire_nom_anna_triche():
			$Campagne/Avatar.texture = load("res://art/ui/menu_principal/avatar_anna_32x32.png")
			$Campagne/Avatar.show()
		else:
			$Campagne/Avatar.texture = null
			$Campagne/Avatar.hide()

func interdire_effacer() -> void:
	autoriser_effacer = false
	$Campagne/Effacer.icon = null

func afficher_campagne() -> void:
	$Campagne.show()
	$Confirmation.hide()

func afficher_confirmation() -> void:
	$Campagne.hide()
	$Confirmation.show()


func _on_jouer_pressed() -> void:
	jouer.emit(nom_joueur)

func _on_effacer_pressed() -> void:
	if autoriser_effacer:
		afficher_confirmation()

func _on_annuler_pressed() -> void:
	afficher_campagne()

func _on_confirmer_pressed() -> void:
	effacer.emit(nom_joueur)
