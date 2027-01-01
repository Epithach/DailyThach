# US 050 : voir ma journée de sport

[Issue #50](https://github.com/Epithach/DailyThach/issues/50) · branche `feature/us-050-journee-de-sport` · dépend de : US 084

## Ce que ça apporte

La page Sport montre les pas du jour et trois blocs : renforcement, mobilité et cardio. Un appui sur un bloc ouvre ses exos du jour.

## Comment c’est fait

- `SportDay` réunit les pas, les exos et les objectifs d'un seul jour. Toutes les pages Sport et l'accueil lisent ce même objet.
- Rien n'est remis à zéro la nuit : chaque donnée porte sa date, et la page demande simplement le jour courant. Les jours passés restent en base.

## Essayer à la main

La page affiche des zéros à cette étape. La saisie arrive avec l'US 051 (pas) et l'US 054 (exos).

## Critères et tests

| Critère | Test |
|---|---|
| Pas du jour et objectif | `sport_page_test.dart` : « la page montre les pas et les trois types d'exo » |
| Trois blocs avec durée faite et à faire | même test |
| Un appui ouvre les exos du type | « un appui sur un bloc ouvre les exos du jour de ce type » |
| Chaque jour repart de zéro, le passé est gardé | « un nouveau jour repart de zéro et garde la veille » |

## Choix à valider

- Les jours passés sont conservés, mais aucune US de la v1 ne prévoit d'écran pour les relire.
