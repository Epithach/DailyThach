# US 055 : modifier ou supprimer un exo fait

[Issue #55](https://github.com/Epithach/DailyThach/issues/55) · branche `feature/us-055-modifier-un-exo` · dépend de : US 054

## Ce que ça apporte

Un appui sur un exo de la journée l'ouvre pour le corriger ou le supprimer.

## Comment c’est fait

- La fenêtre de l'US 054 sert aussi à modifier : `ExerciseSheet.edit` la remplit avec l'exo.
- L'exo garde son identifiant et son jour. Il reste donc à sa place dans la liste.

## Essayer à la main

1. Appuie sur un exo et change sa durée.
2. Appuie sur Supprimer, annule, puis confirme.

## Critères et tests

| Critère | Test |
|---|---|
| Un appui ouvre la modification | `edit_exercise_test.dart` : « modifier un exo de la journée » |
| Confirmation avant suppression | « supprimer un exo demande une confirmation » |
| Progression mise à jour | les deux tests. Le schéma du corps arrive avec l'US 057 |

## Choix à valider

- On ne change pas l'exo lui-même : pour corriger un mauvais choix, supprime-le et ajoute le bon.
