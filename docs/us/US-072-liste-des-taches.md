# US 072 : voir toutes mes tâches et leur statut

[Issue #72](https://github.com/Epithach/DailyThach/issues/72) · branche `feature/us-072-liste-des-taches` · dépend de : US 084

## Ce que ça apporte

La page Ménage range les tâches en quatre groupes : en retard, à faire aujourd'hui, faites aujourd'hui, à venir.

## Comment c’est fait

- Le statut n'est jamais enregistré. `ChoreState` le calcule à partir de trois choses : la première date, le rythme et les jours cochés. Il ne peut donc pas devenir faux.
- `choresOverviewProvider` recalcule tout quand une tâche change et quand le jour change.
- `Repetition` calcule les dates. Les règles de répétition sont testées avec l'US 074.

Lis `chore_status.dart` : la règle complète des quatre statuts tient en une dizaine de lignes.

## Essayer à la main

La page est vide à cette étape. Essaie-la depuis la branche de l'US 073, qui permet d'ajouter des tâches.

## Critères et tests

| Critère | Test |
|---|---|
| Toutes les tâches, avec titre et statut | `chores_page_test.dart` : « chaque tâche est rangée sous son statut » |
| Un seul statut | `chore_status_test.dart` : « une tâche n'a qu'un statut, celui du jour » |
| Ordre et prochaine date | « chaque tâche est rangée sous son statut » |
| Mise à jour après une case cochée et chaque jour | « les statuts suivent la base et le changement de jour » |
| Page vide | « sans tâche, la page invite à en ajouter une » |

## Choix à valider

- Si une tâche oubliée revient aujourd'hui, elle est « à faire aujourd'hui » et non « en retard ». Une tâche de tous les jours n'est donc jamais en retard.
