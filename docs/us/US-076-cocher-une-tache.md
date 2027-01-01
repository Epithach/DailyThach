# US 076 : cocher une tâche effectuée

[Issue #76](https://github.com/Epithach/DailyThach/issues/76) · branche `feature/us-076-cocher-une-tache` · dépend de : US 075

## Ce que ça apporte

Un appui sur le rond marque la tâche comme faite. Un second appui annule.

## Comment c’est fait

- Cocher ajoute la date du jour à la liste des jours faits. Décocher la retire. Le statut précédent revient tout seul, puisqu'il est calculé et non enregistré.
- Aucune remise à zéro n'est nécessaire la nuit : à la date suivante, le calcul redonne « à faire ».
- La liste des jours faits est conservée, ce qui permettra un historique plus tard.

## Essayer à la main

1. Coche une tâche : elle passe dans « Faites aujourd'hui ».
2. Décoche-la : elle retrouve sa place.

## Critères et tests

| Critère | Test |
|---|---|
| Une case pour les tâches du jour et en retard | `check_chore_test.dart` : « seules les tâches du jour et en retard ont une case » |
| Faite aujourd'hui, jusqu'au soir | « cocher une tâche en retard, puis la décocher » et « la case est de nouveau vide… » |
| Décocher rend le statut précédent | « cocher une tâche en retard, puis la décocher » |
| Case vide à la prochaine date | « la case est de nouveau vide à la date suivante » |

## Choix à valider

- Une tâche à venir ne peut pas être cochée en avance. L'US ne le demande pas.
