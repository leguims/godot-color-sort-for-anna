# ScoreService

Type : Service

Fichier principal : `sources/singletons/score_service.gd`

## Rôle

Calculateur de score. Il convertit le déroulement d’une partie en score exploitable par la progression et le classement.

## Responsabilité principale

- Compose le score final à partir du résultat, du temps et du contexte de campagne.
- Applique les bonus ou coefficients propres à une ascension ou à un niveau.
- Exporte un résultat cohérent pour les services de sauvegarde et d’affichage.

## Dépendances

- `SauvegardeBddJoueursService`
- `SauvegardeTableauDesScoresService`
- `LogService`

## Actions clés

- Évalue le score de durée
- Retourne le temps de référence et calcule le score de durée à partir des données fournies sans lire ni modifier les sauvegardes. Lors d’un passage, le score calculé est ensuite annulé pour conserver zéro point de durée et de ratio.
- Calcule le score de ratio de réussite en multipliant 50 par la difficulté du plateau élevée à la puissance 1,35 et le taux de réussite du niveau au moment de la victoire.
- Calcule le score de niveau en multipliant par 50 la somme des difficultés des plateaux réussis ; le bonus de niveau parfait ajoute à nouveau ce score.
- Applique le bonus Anna

## Points de vigilance

- L'écran ne doit pas écrire directement la sauvegarde si la logique de persistance est déjà dans un service.
- Les signaux doivent rester orientés métier et ne pas mélanger affichage, règles et données.
- Le composant est plus lisible s'il ne contient qu'une logique spécifique à son périmètre.

## Voir aussi

- [README de l'architecture](README.md)
- [Menu principal](scene-menu-principal.md)
- [Campagne](scene-campagne.md)
