# US 078 : modifier ou supprimer une tâche ménagère

[Issue #78](https://github.com/Epithach/DailyThach/issues/78) · branche `feature/us-078-modifier-une-tache` · dépend de : US 077

## Ce que ça apporte

La fiche d'une tâche a deux boutons : Modifier et Supprimer.

## Comment c’est fait

- La modification réutilise la fenêtre d'ajout, remplie avec la tâche. Une seule fenêtre à maintenir.
- Le statut étant calculé, changer le rythme ou la date suffit à le mettre à jour.
- Les jours déjà cochés sont conservés.

## Essayer à la main

1. Ouvre une tâche, puis change son rythme : la prochaine date suit.
2. Appuie sur Supprimer, annule, puis recommence et confirme.

## Critères et tests

| Critère | Test |
|---|---|
| Modifier titre, descriptif, répétition, départ | `edit_chore_test.dart` : « modifier tous les champs depuis la fiche » |
| Prochaine date et statut recalculés | même test |
| Confirmation avant suppression | « supprimer demande une confirmation » |
| Disparaît de la page | même test |

## Choix à valider

- La suppression est définitive : il n'y a pas de corbeille.
