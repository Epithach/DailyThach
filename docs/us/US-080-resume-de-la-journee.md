# US 080 : voir le résumé de ma journée en ouvrant l'application

[Issue #80](https://github.com/Epithach/DailyThach/issues/80) · branche `feature/us-080-resume-de-la-journee` · dépend de : US 045

## Ce que ça apporte

La page d'accueil : la date du jour et trois blocs, argent, sport et ménage. Sans donnée, chaque bloc propose de commencer la saisie dans son domaine.

Les chiffres eux-mêmes arrivent avec les US 81, 82 et 83, à la fin de chaque pile.

## Comment c’est fait

- Un fichier par bloc, dans `lib/features/home/presentation/blocks`. Les trois domaines peuvent ainsi être développés en parallèle sans toucher au même fichier.
- Sur un petit iPhone, l'espace entre les blocs se réduit pour que tout reste visible.

## Essayer à la main

1. Ouvre l'app : la date et les trois blocs sont là.
2. Appuie sur « Ajouter une tâche » : l'onglet Ménage s'ouvre.

## Critères et tests

| Critère | Test |
|---|---|
| Ouverture sur l'accueil, avec la date | `home_page_test.dart` : « l'app s'ouvre sur l'accueil… » |
| Trois blocs | « les trois blocs vides proposent de commencer » |
| Visibles ensemble sans défiler | « les trois blocs tiennent sans défiler », en 390 × 844 et 375 × 667 |
| Mise à jour après chaque saisie et chaque nouveau jour | `today_test.dart` pour le jour, puis les tests des US 81, 82 et 83 pour les saisies |
| Un bloc vide propose de commencer la saisie | « les trois blocs vides proposent de commencer » |

## Choix à valider

Aucun.
