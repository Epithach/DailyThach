# US 075 : alterner deux tâches un jour sur deux

[Issue #75](https://github.com/Epithach/DailyThach/issues/75) · branche `feature/us-075-alterner-deux-taches` · dépend de : US 074

## Ce que ça apporte

Deux tâches au même rythme peuvent tomber sur des jours différents. La fenêtre montre les cinq premières dates avant d'enregistrer.

## Comment c’est fait

- L'alternance vient seulement de la première date de chaque tâche. Il n'y a pas de lien entre les deux tâches.
- Les dates partent toujours du premier jour, jamais du jour où tu as coché. Un retard ne casse donc pas l'alternance.

## Essayer à la main

1. Ajoute « Aspirateur », tous les 2 jours, à partir d'aujourd'hui.
2. Ajoute « Serpillère », tous les 2 jours, à partir de demain.
3. Compare les dates affichées dans la fenêtre.

## Critères et tests

| Critère | Test |
|---|---|
| Une première date par tâche | `alternate_chores_test.dart` : « deux tâches au même rythme, décalées d'un jour » |
| 1, 3, 5 et 2, 4, 6 | « aspirateur les jours impairs, serpillère les jours pairs » |
| Un retard ne décale rien | « cocher en retard ne décale pas les dates suivantes » |

## Choix à valider

- Une tâche faite en retard le 4 revient bien le 5, même si c'est le lendemain.
- Un mois de 31 jours inverse les jours pairs et impairs du mois suivant. L'écart d'un jour entre les deux tâches, lui, ne change jamais.
