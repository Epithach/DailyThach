# US 073 : ajouter une tâche ménagère

[Issue #73](https://github.com/Epithach/DailyThach/issues/73) · branche `feature/us-073-ajouter-une-tache` · dépend de : US 072

## Ce que ça apporte

Un bouton « + » ouvre une fenêtre pour saisir le titre, la répétition, la première fois et un descriptif.

## Comment c’est fait

- `ChoreFormSheet` garde la saisie, puis enregistre une `Chore`. La page se met à jour seule, car elle observe la base.
- La répétition propose ici trois rythmes simples. L'US 074 les remplace par le choix complet.

## Essayer à la main

1. Dans Ménage, appuie sur « Ajouter une tâche ».
2. Valide sans titre : un message apparaît.
3. Ajoute une tâche pour aujourd'hui et une autre pour la semaine prochaine.

## Critères et tests

| Critère | Test |
|---|---|
| Un bouton ouvre la saisie | `chores_page_test.dart` : « sans tâche, la page invite à en ajouter une » |
| Titre, répétition, première fois, descriptif | `add_chore_test.dart` : « ajouter une tâche avec tous ses champs » |
| Titre obligatoire, aujourd'hui par défaut | « le titre est obligatoire, la date du jour est proposée » |
| Apparaît avec son statut | les deux tests ci-dessus |

## Choix à valider

- La première fois peut être dans le passé, jusqu'à deux ans. Une tâche commencée la semaine dernière est donc tout de suite « en retard ».
