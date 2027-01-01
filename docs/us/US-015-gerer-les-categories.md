# US 015 : gérer mes catégories et sous-catégories

[Issue #15](https://github.com/Epithach/DailyThach/issues/15) · branche `feature/us-015-gerer-les-categories` · dépend de : US 005

## Ce que ça apporte

Une page Catégories, ouverte par l'icône en haut à droite du mois en cours, pour créer, modifier, réordonner, fusionner et supprimer ses catégories et sous-catégories.

## Comment c’est fait

- Une sous-catégorie est une catégorie qui a un parent. Elle reprend son icône et sa couleur.
- `CategoryRepository` garde les mouvements cohérents, et chaque opération est une transaction : tout est enregistré, ou rien.
- Les catégories de départ ne sont créées qu'une fois. Supprimées, elles ne reviennent pas.

Une transaction est la notion à retenir ici : lis `merge` dans `lib/features/expenses/data/category_repository.dart`.

## Essayer à la main

1. Sur le mois en cours, appuie sur l'icône en haut à droite.
2. Crée une catégorie avec une sous-catégorie.
3. Déplace-la avec la poignée à droite.
4. Ouvre-la, puis fusionne-la avec une autre.

## Critères et tests

| Critère | Test |
|---|---|
| Créer, modifier, réordonner, supprimer | `categories_test.dart` : « créer une catégorie… », « modifier, fusionner et supprimer… », « faire glisser… » |
| Nom, icône, couleur, dépense ou rentrée | « créer une catégorie… » |
| Sous-catégories | « créer une catégorie… » et « une sous-catégorie se choisit… » |
| Fusionner sans perdre les mouvements | « fusionner déplace les mouvements… » |

## Choix à valider

- Supprimer une catégorie garde ses mouvements, sans catégorie. La confirmation indique combien sont concernés.
- Le type, dépense ou rentrée, se choisit à la création et ne change plus. Sinon, des dépenses se retrouveraient dans une catégorie de rentrées.
