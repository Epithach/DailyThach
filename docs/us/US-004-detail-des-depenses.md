# US 004 : consulter le détail des dépenses

[Issue #4](https://github.com/Epithach/DailyThach/issues/4) · branche `feature/us-004-detail-des-depenses` · dépend de : US 007

## Ce que ça apporte

Un appui sur le total dépensé ouvre la liste des dépenses du mois, regroupées par jour. Un appui sur une ligne permet de la modifier.

## Comment c’est fait

- `MovementListPage` affiche un type de mouvement pour un mois donné. L'US 3 la réutilise pour les rentrées.
- `groupByDay` regroupe les mouvements par jour.
- `MovementFormSheet` accepte un mouvement existant : le même formulaire sert à créer et à modifier.
- L'adresse de la page contient le type et le mois. Une adresse invalide est refusée par la route.

À lire en premier : `lib/features/expenses/presentation/movement_list_page.dart`.

## Essayer à la main

1. Ajoute deux ou trois dépenses, à des dates différentes.
2. Appuie sur « Dépensé ».
3. Appuie sur une ligne, change le montant et enregistre.

## Critères et tests

| Critère | Test |
|---|---|
| Le total dépensé ouvre la liste du mois | `expense_list_test.dart` : « un appui sur le total dépensé… » |
| Date, montant, titre et bénéficiaire | « un appui sur le total… » et « chaque ligne montre… » |
| Descriptif affiché s'il existe | « chaque ligne montre… » |
| Somme des lignes égale au total | « un appui sur le total dépensé… » |
| Regroupement par jour | « regroupe par jour… » |
| Un appui permet de modifier | « un appui sur une ligne… » |

## Choix à valider

Aucun.
