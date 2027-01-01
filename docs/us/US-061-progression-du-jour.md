# US 061 : voir la progression de chaque exo du jour

[Issue #61](https://github.com/Epithach/DailyThach/issues/61) · branche `feature/us-061-progression-du-jour` · dépend de : US 060

## Ce que ça apporte

Les pas, le renforcement, la mobilité et le cardio ont chacun une barre qui se remplit. La page annonce quand la journée est complète.

## Comment c’est fait

- Les règles sont dans `SportDay` : `progressOf`, `activeTypes` et `isComplete`. L'accueil (US 082) les réutilise.
- La valeur est limitée à 1. Faire 45 minutes sur 30 laisse la barre pleine.

## Essayer à la main

1. Saisis des pas et ajoute des exos : les barres avancent.
2. Atteins tous les objectifs : la page affiche « Journée de sport complète ».

## Critères et tests

| Critère | Test |
|---|---|
| Un loader par élément | `progress_test.dart` : « les pas et chaque type ont leur loader » |
| Part déjà faite | même test |
| Terminé à 100 %, plein au-delà | « le loader suit la part faite et reste plein au-delà » |
| Journée complète | « atteindre le dernier objectif complète la journée » |
| 0 minute non compté | « un type réglé sur 0 minute n'est pas compté » |

## Choix à valider

- Un type réglé sur 0 minute reste visible, avec « Rien à faire » et sans barre. On peut ainsi encore ouvrir ses exos.
