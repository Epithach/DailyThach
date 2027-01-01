# US 081 : voir les tâches ménagères restantes

[Issue #81](https://github.com/Epithach/DailyThach/issues/81) · branche `feature/us-081-taches-restantes` · dépend de : US 078

## Ce que ça apporte

L'accueil montre combien de tâches il reste aujourd'hui, et combien sont en retard.

## Comment c’est fait

- `ChoresBlock` lit `choresOverviewProvider`, le même résumé que la page Ménage. Les deux écrans affichent toujours le même nombre.

## Essayer à la main

1. Ajoute deux tâches pour aujourd'hui et coches-en une.
2. Reviens à l'accueil : il reste une tâche et la barre est à moitié.

## Critères et tests

| Critère | Test |
|---|---|
| Nombre de tâches du jour et en retard | `chores_block_test.dart` : « le bloc compte les tâches du jour et en retard » |
| Retards signalés à part | même test |
| Part déjà faite | même test |
| Tâches à venir non comptées | « une tâche à venir n'est pas comptée » |
| Tout est fait | « cocher la dernière tâche vide le bloc » |

## Choix à valider

- Une journée sans aucune tâche prévue affiche aussi « Tout est fait pour aujourd'hui ».
