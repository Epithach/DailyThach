# US 083 : voir le montant disponible avant de trop dépenser

[Issue #83](https://github.com/Epithach/DailyThach/issues/83) · branche `feature/us-083-montant-disponible` · dépend de : US 011

## Ce que ça apporte

L'accueil affiche en grand ce que tu peux encore dépenser ce mois-ci.

## Comment c’est fait

- `MoneyBlock` lit `monthBudgetProvider`, le même calcul que le reste à dépenser de l'US 011.
- Les mensualités à venir viennent des règles mensuelles (US 008). Une mensualité déjà passée est un vrai mouvement : elle n'est jamais comptée deux fois.
- Le bloc ne demande aucune mise à jour : Riverpod le redessine quand un mouvement, une règle ou l'objectif change.

## Essayer à la main

1. Ajoute 2 000 € de rentrée et 900 € de dépense.
2. Ajoute une dépense mensuelle de 300 € à une date à venir, puis un objectif de 200 €.
3. L'accueil affiche 600 €.

Une dépense datée plus tard dans le mois compte tout de suite, même si elle n'est pas mensuelle.

## Critères et tests

| Critère | Test |
|---|---|
| Rentrées − dépenses − objectif | `month_budget_test.dart` et `money_block_test.dart` |
| Mouvements mensuels à venir | `month_budget_test.dart` : « une rentrée mensuelle à venir est comptée » |
| Exemple à 600 € | « l'exemple de l'US donne 600 € disponibles » |
| Objectif à 0 € par défaut | « sans objectif, rien n'est déduit » |
| Part utilisée et rouge si négatif | « un dépassement s'affiche en rouge » |

## Choix à valider

- Les mensualités à venir sont comprises dans le pourcentage utilisé.
- Un mois sans rentrée mais avec des dépenses affiche un montant négatif en rouge.
