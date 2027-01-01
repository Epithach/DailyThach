# US 011 : fixer un objectif d'économie pour le mois

[Issue #11](https://github.com/Epithach/DailyThach/issues/11) · branche `feature/us-011-objectif-economie` · dépend de : US 010

## Ce que ça apporte

Tu fixes une somme à garder ce mois-ci. Le graphique montre une ligne en pointillés, et la page indique ce qu'il reste à dépenser.

## Comment c’est fait

- `MonthBudget` contient le calcul : rentrées − dépenses − objectif, mensualités à venir comprises. L'accueil (US 083) réutilise ce même calcul, donc les deux chiffres ne peuvent pas se contredire.
- Un objectif est rangé par mois. Changer de mois ne recopie pas celui d'avant.

`MonthBudget` est le meilleur exemple du projet pour comprendre pourquoi une règle métier vit dans `domain` : cinq petits tests la couvrent sans ouvrir d'écran.

## Essayer à la main

1. Dans Dépenses, appuie sur « Fixer un objectif d'économie » et choisis 300 €.
2. Regarde la ligne sur le graphique et le reste à dépenser.
3. Modifie l'objectif avec le crayon, puis retire-le.

## Critères et tests

| Critère | Test |
|---|---|
| Saisir et modifier l'objectif | `savings_goal_test.dart` : « saisir, modifier puis retirer l'objectif du mois » |
| Visible sur le graphique | « la ligne d'objectif accompagne seulement le solde » |
| Graphique normal sans objectif | « saisir, modifier puis retirer… » |
| Reste à dépenser | `month_budget_test.dart` |

## Choix à valider

- La ligne d'objectif n'apparaît que sur la vue « Solde », car on la compare à l'argent qui reste.
- L'objectif d'un mois terminé ne se modifie plus. La page affiche « Objectif tenu » ou « Objectif manqué ».
