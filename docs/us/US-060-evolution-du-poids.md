# US 060 : voir l'évolution de mon poids

[Issue #60](https://github.com/Epithach/DailyThach/issues/60) · branche `feature/us-060-evolution-du-poids` · dépend de : US 059

## Ce que ça apporte

La page « Mon poids » montre une courbe sur la semaine, le mois ou l'année, avec l'écart depuis le début de la période.

## Comment c’est fait

- `WeightTrend` garde seulement les jours qui ont un relevé. La courbe relie les points existants et ne descend jamais à 0.
- La courbe est `TouchLineChart`, déjà utilisée par le graphique du mois (US 010). Elle a seulement gagné une option pour marquer chaque point.
- L'échelle couvre au moins 1 kg, pour qu'un écart de 100 g ne paraisse pas énorme.

## Essayer à la main

1. Ajoute trois relevés à des dates différentes.
2. Change de période, puis appuie sur un point de la courbe.

## Critères et tests

| Critère | Test |
|---|---|
| Un appui ouvre la courbe, un point par relevé | `weight_trend_test.dart` : « le poids actuel ouvre la courbe, sur trois périodes » |
| Semaine, mois ou année | même test |
| Écart avec le début de la période | même test |
| Un jour vide ne vaut pas 0 | « un jour sans relevé est absent, il ne vaut pas 0 » |

## Choix à valider

- « Mois » veut dire le mois en cours, du 1er au 31, comme dans la maquette. Au début d'un mois, la courbe est donc presque vide. L'autre choix serait les 30 derniers jours.
- L'écart part du premier relevé de la période.
