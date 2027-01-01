# US 002 : voir le total gagné et le total dépensé du mois en cours

[Issue #2](https://github.com/Epithach/DailyThach/issues/2) · branche `feature/us-002-totaux-du-mois` · dépend de : US 084

## Ce que ça apporte

La page Dépenses affiche le mois en cours, le total gagné, le total dépensé, et un sélecteur entre solde, dépenses et rentrées.

On ne peut pas encore ajouter de mouvement : c'est l'objet des US 6 et 7.

## Comment c’est fait

- `Movement` représente une dépense ou une rentrée. Son montant est un entier en centimes, toujours positif.
- `MonthSummary` additionne les mouvements d'un mois. C'est une fonction pure, donc facile à tester.
- `monthSummaryProvider` refait le calcul dès que la base change.

À lire en premier : `lib/features/expenses/domain/month_summary.dart`, puis `data/movement_repository.dart`.

## Essayer à la main

1. Ouvre l'onglet Dépenses : le mois en cours est en haut, les totaux sont à 0 €.
2. Passe de Solde à Dépenses, puis à Rentrées.

## Critères et tests

| Critère | Test |
|---|---|
| Ouverture sur le mois en cours, avec son nom | `expenses_page_test.dart` : « affiche le mois en cours… » |
| Total gagné et total dépensé | « affiche le mois en cours… » |
| Mise à jour après chaque ajout | « les totaux suivent chaque ajout » |
| Un mois vide affiche 0 € | « un mois sans mouvement affiche 0 € » |
| Sélecteur solde, dépenses, rentrées | « le sélecteur bascule… » |

## Choix à valider

Aucun.
