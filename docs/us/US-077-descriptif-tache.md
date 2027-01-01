# US 077 : consulter le descriptif d'une tâche

[Issue #77](https://github.com/Epithach/DailyThach/issues/77) · branche `feature/us-077-descriptif-tache` · dépend de : US 076

## Ce que ça apporte

Un appui sur une tâche ouvre sa fiche : descriptif, répétition, prochaine date et calendrier du mois.

## Comment c’est fait

- La fiche a sa propre adresse, `/menage/tache/<id>`. Elle lit la tâche en base par son identifiant, donc elle reste à jour.
- `parentNavigatorKey` l'affiche par-dessus la barre de navigation, comme dans la maquette.
- Chaque jour du calendrier est lu en entier par VoiceOver : « vendredi 18 décembre, prévue ».

## Essayer à la main

1. Appuie sur une tâche.
2. Si elle n'a pas de descriptif, ajoute-en un sur plusieurs lignes.
3. Vérifie les jours prévus dans le calendrier.

## Critères et tests

| Critère | Test |
|---|---|
| Un appui ouvre la fiche | `chore_page_test.dart` : « un appui sur le titre ouvre la fiche complète » |
| Titre, descriptif, répétition, prochaine date | même test |
| Plusieurs lignes | même test |
| Proposer un descriptif | « sans descriptif, la fiche propose d'en ajouter un » |

## Choix à valider

- « Prochaine date » est toujours après aujourd'hui, même si la tâche est à faire aujourd'hui.
- Si la tâche ne revient plus ce mois-ci, le calendrier montre le mois de sa prochaine date.
