# US 014 : modifier, dupliquer ou supprimer un mouvement

[Issue #14](https://github.com/Epithach/DailyThach/issues/14) · branche `feature/us-014-modifier-dupliquer-supprimer` · dépend de : US 003

## Ce que ça apporte

La fiche d'un mouvement permet de le dupliquer ou de le supprimer. Dans une liste, un appui long en sélectionne plusieurs pour les supprimer ensemble.

## Comment c’est fait

- « Dupliquer » garde les champs et repasse le formulaire en création, à la date du jour. Rien n'est enregistré avant la validation.
- `confirmDeletion` est la seule fenêtre de confirmation de l'app. Fermer la fenêtre vaut une annulation.
- En mode sélection, le retour annule la sélection au lieu de quitter la page.

À lire en premier : `lib/features/expenses/presentation/movement_list_page.dart`, méthodes `_toggle` et `_deleteSelection`.

## Essayer à la main

1. Ouvre une dépense, appuie sur « Dupliquer », puis valide.
2. Dans la liste, garde le doigt appuyé sur une ligne, puis touche une autre ligne.
3. Supprime les deux, et vérifie le total.

## Critères et tests

| Critère | Test |
|---|---|
| Tous les champs se modifient | `edit_movement_test.dart` : « tous les champs se modifient » |
| Duplication | « dupliquer crée un second mouvement… » |
| Confirmation avant suppression | « la suppression demande une confirmation » |
| Appui long et suppression groupée | « un appui long sélectionne… » et « le retour annule… » |

## Choix à valider

Une copie est datée du jour, et non de la date d'origine.
