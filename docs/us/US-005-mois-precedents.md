# US 005 : glisser vers les mois précédents

[Issue #5](https://github.com/Epithach/DailyThach/issues/5) · branche `feature/us-005-mois-precedents` · dépend de : US 014

## Ce que ça apporte

On fait glisser la page vers la droite pour voir le mois précédent, et vers la gauche pour revenir. Des flèches et une barre de mois permettent aussi de se déplacer.

## Comment c’est fait

- `ExpensesPage` devient un `PageView` inversé : la page 0 est le mois en cours, la page 1 le mois précédent, et ainsi de suite jusqu'en janvier 2000.
- Chaque page utilise le même composant `_MonthContent` : un mois passé a donc exactement les mêmes fonctions.
- Dans un mois passé, la date proposée pour un ajout est le dernier jour de ce mois.
- Le choix solde, dépenses ou rentrées est gardé d'un mois à l'autre.

À lire en premier : `lib/features/expenses/presentation/expenses_page.dart`.

## Essayer à la main

1. Fais glisser la page vers la droite. Dans Chrome, utilise les flèches ou la barre de mois.
2. Ajoute une dépense dans un mois passé.
3. Reviens au mois en cours.

## Critères et tests

| Critère | Test |
|---|---|
| Glisser vers le mois précédent, puis suivant | `month_navigation_test.dart` : « glisser affiche le mois précédent… » |
| Mêmes fonctions dans un mois passé | « un mois passé offre les mêmes fonctions » |
| La barre saute à un mois | « la barre saute directement… » |

## Choix à valider

On ne peut pas aller au-delà du mois en cours.
