# US 007 : ajouter une rentrée d'argent

[Issue #7](https://github.com/Epithach/DailyThach/issues/7) · branche `feature/us-007-ajouter-une-rentree` · dépend de : US 006

## Ce que ça apporte

Le même formulaire sert aux rentrées, avec la provenance à la place du bénéficiaire et ses propres catégories.

## Comment c’est fait

- `MovementFormSheet` reçoit le type de mouvement : un seul formulaire à entretenir.
- `MovementTexts` regroupe les textes qui changent entre une dépense et une rentrée.
- Les deux boutons sont côte à côte, « Dépense » et « Rentrée », comme sur la maquette. VoiceOver lit « Ajouter une dépense » et « Ajouter une rentrée ».

À lire en premier : `lib/features/expenses/presentation/movement_texts.dart`.

## Essayer à la main

1. Dans Dépenses, appuie sur « Rentrée ».
2. Saisis un salaire : le total gagné et le solde changent.

## Critères et tests

| Critère | Test |
|---|---|
| Un bouton ouvre la fenêtre | `add_income_test.dart`, tous les tests |
| Montant, titre, provenance, descriptif de 20 caractères | « une rentrée complète… », et la limite est testée par l'US 6 |
| Montant et titre obligatoires, montant supérieur à 0 | « le montant et le titre sont obligatoires » |
| La rentrée apparaît dans le total | « une rentrée complète… » |
| Date du jour par défaut, modifiable | « une rentrée complète… », et le changement est testé par l'US 6 |
| Choix d'une catégorie | « une rentrée complète… » |

## Choix à valider

Trois catégories de rentrées sont proposées d'office : salaire, remboursement et autre rentrée.
