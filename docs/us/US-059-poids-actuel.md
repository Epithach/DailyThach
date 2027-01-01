# US 059 : saisir et voir mon poids actuel

[Issue #59](https://github.com/Epithach/DailyThach/issues/59) · branche `feature/us-059-poids-actuel` · dépend de : US 057

## Ce que ça apporte

La page Sport affiche le dernier poids et sa date. La page « Mon poids » liste les relevés, que l'on peut corriger ou supprimer.

## Comment c’est fait

- Comme pour les pas, la date sert de clé : un seul relevé par jour.
- Le poids est en grammes entiers. L'affichage garde toujours une décimale.

## Essayer à la main

1. En bas de la page Sport, appuie sur « Mon poids » et ajoute un relevé.
2. Ajoutes-en un second le même jour : il remplace le premier.
3. Appuie sur une ligne pour la corriger ou la supprimer.

## Critères et tests

| Critère | Test |
|---|---|
| Dernier poids et date | `weight_test.dart` : « le dernier poids et sa date sont sur la page Sport » |
| Un par jour, une décimale | « un poids a une seule décimale » |
| Remplacement le même jour | « une nouvelle saisie le même jour remplace la précédente » |
| Corriger ou supprimer | « corriger puis supprimer un relevé passé » |
| Proposer un premier relevé | « sans relevé, la page propose d'en ajouter un » |

## Choix à valider

- La liste montre tous les relevés, du plus récent au plus ancien.
