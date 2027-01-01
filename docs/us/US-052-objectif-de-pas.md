# US 052 : modifier mon objectif de pas

[Issue #52](https://github.com/Epithach/DailyThach/issues/52) · branche `feature/us-052-objectif-de-pas` · dépend de : US 051

## Ce que ça apporte

La page « Mes objectifs » règle le nombre de pas à faire chaque jour.

## Comment c’est fait

- Un changement d'objectif est enregistré avec sa date de départ, sans effacer le précédent. `goalsOn` retrouve l'objectif en vigueur un jour donné.
- Deux changements le même jour : le second remplace le premier.

C'est une technique classique pour garder l'historique d'un réglage : on ajoute une ligne datée au lieu de modifier une valeur.

## Essayer à la main

1. Dans Sport, ouvre les réglages en haut à droite.
2. Change le nombre avec − et +, ou touche-le pour l'écrire.

## Critères et tests

| Critère | Test |
|---|---|
| Objectif supérieur à 0 | `goals_test.dart` : « un objectif de 0 pas est refusé » |
| Valable dès aujourd'hui | « le nouvel objectif vaut dès son jour et pour la suite » |
| Les jours passés gardent le leur | « les jours passés gardent le leur » |
| Objectif par défaut | « modifier l'objectif de pas » |

## Choix à valider

- 8 000 pas par défaut, et des sauts de 500 avec − et +.
