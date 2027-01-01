# US 006 : ajouter une dépense

[Issue #6](https://github.com/Epithach/DailyThach/issues/6) · branche `feature/us-006-ajouter-une-depense` · dépend de : US 002

## Ce que ça apporte

Un bouton ouvre une petite fenêtre pour saisir une dépense : montant, titre, bénéficiaire, date, catégorie et descriptif de 20 caractères maximum.

## Comment c’est fait

- `MovementFormSheet` contient le formulaire. Les erreurs n'apparaissent qu'après un premier essai de validation.
- `parseEuros` lit « 6,40 », « 6.40 » ou « 1 200 € », et renvoie des centimes.
- Six catégories de dépenses sont proposées d'office. Leur gestion arrive avec l'US 15.

À lire en premier : `lib/features/expenses/presentation/widgets/movement_form_sheet.dart`.

## Essayer à la main

1. Dans Dépenses, appuie sur « Ajouter une dépense ».
2. Valide sans rien saisir : deux messages apparaissent.
3. Remplis le montant et le titre, puis valide : le total dépensé change.

## Critères et tests

| Critère | Test |
|---|---|
| Un bouton ouvre la fenêtre | `add_expense_test.dart`, tous les tests |
| Montant, titre, bénéficiaire, descriptif de 20 caractères | « une dépense complète… » et « le descriptif s'arrête à 20 caractères » |
| Montant et titre obligatoires, montant supérieur à 0 | « le montant et le titre sont obligatoires » |
| La dépense apparaît dans le total | « une dépense complète… » |
| Date du jour par défaut, modifiable | « une dépense complète… » et « la date se change… » |
| Choix d'une catégorie | « une dépense complète… » |

L'apparition dans le détail est testée par l'US 4, qui crée cette liste.

## Choix à valider

Une dépense peut être datée jusqu'à la fin du mois en cours, pas au-delà : elle serait invisible, puisqu'on ne navigue pas vers les mois futurs.
