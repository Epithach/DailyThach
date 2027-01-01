# US 008 : rendre une dépense ou une rentrée mensuelle

[Issue #8](https://github.com/Epithach/DailyThach/issues/8) · branche `feature/us-008-mouvement-mensuel` · dépend de : US 015

## Ce que ça apporte

Une case « Mensuel » avec le jour du mois et une date de fin facultative. Le mouvement est ensuite ajouté tout seul chaque mois.

## Comment c’est fait

- `RecurringRule` garde un modèle de mouvement, le jour du mois et le dernier mois traité. `catchUp` renvoie les mouvements à créer jusqu'à aujourd'hui.
- L'app n'a pas besoin d'être ouverte le jour même : au lancement, elle rattrape les mois manqués.
- Le dernier mois traité évite les doublons, et empêche un mouvement supprimé de revenir.

À lire en premier : `lib/features/expenses/domain/recurring_rule.dart`, puis le premier groupe de `recurring_test.dart`.

## Essayer à la main

1. Ajoute une rentrée, coche « Mensuel » et choisis un jour.
2. Pour voir le rattrapage, date-la d'il y a trois mois : les mois suivants se remplissent.
3. Ouvre-la, décoche « Mensuel » : la récurrence s'arrête, l'historique reste.

## Critères et tests

| Critère | Test |
|---|---|
| Case « Mensuel » dans les deux fenêtres | `recurring_test.dart` : « la case Mensuel permet… » et « une date de fin… » |
| Choix du jour du mois | « la case Mensuel permet de choisir le jour » |
| Ajout automatique chaque mois | « crée les mois manqués… », « attend le jour prévu », « relancer l'app… » |
| Mois trop court | « utilise le dernier jour d'un mois trop court » |
| Arrêter ou donner une date de fin | « décocher Mensuel… », « s'arrête à la date de fin », « une date de fin… » |

## Choix à valider

- Modifier le mouvement du dernier mois change aussi les mois à venir, utile pour une augmentation. Modifier un mois plus ancien ne change que lui.
- Supprimer un mouvement mensuel demande s'il faut aussi arrêter la récurrence.
