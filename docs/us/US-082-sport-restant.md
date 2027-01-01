# US 082 : voir le sport qu'il me reste à faire

[Issue #82](https://github.com/Epithach/DailyThach/issues/82) · branche `feature/us-082-sport-restant` · dépend de : US 061

## Ce que ça apporte

L'accueil montre les pas et les minutes qui restent, avec un anneau pour chacun.

## Comment c’est fait

- `SportBlock` lit `sportDayProvider`, le même objet que la page Sport. Les règles de progression ne sont écrites qu'une fois.
- Le bloc vide n'apparaît que si rien n'a jamais été saisi. Ensuite, chaque matin affiche les objectifs du jour.

## Essayer à la main

1. Saisis 5240 pas dans Sport, puis reviens à l'accueil : il en reste 2 760.
2. Mets la mobilité à 0 : son anneau disparaît.

## Critères et tests

| Critère | Test |
|---|---|
| Pas restants | `sport_block_test.dart` : « le bloc montre les pas et les minutes qui restent » |
| Minutes restantes par type | même test |
| Un loader par élément | même test |
| 0 restant, type à 0 caché | « un objectif dépassé affiche 0, un type à 0 disparaît » |
| Journée complète | même test |

## Choix à valider

- Un type terminé affiche « Fait » au lieu de « 0 min », comme dans la maquette.
