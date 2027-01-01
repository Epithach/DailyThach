# US 009 : classer les mouvements avec des libellés

[Issue #9](https://github.com/Epithach/DailyThach/issues/9) · branche `feature/us-009-libelles` · dépend de : US 008

## Ce que ça apporte

Un mouvement peut porter plusieurs libellés de couleur, visibles dans les listes et utilisables comme filtre.

## Comment c’est fait

- Un mouvement garde les identifiants de ses libellés, pas leur nom.
- `LabelPicker` sert à choisir et à créer. Un libellé créé depuis un mouvement lui est tout de suite appliqué.
- `LabelFilter` ne propose que les libellés présents dans le mois affiché. Le total suit le filtre.

Un mouvement enregistré avant cette US n'a pas de champ `labelIds` : lis `Movement.fromJson` pour voir comment il reste lisible.

## Essayer à la main

1. Ajoute une dépense, appuie sur « Créer » et invente un libellé.
2. Ajoute une seconde dépense sans libellé.
3. Dans la liste, appuie sur le libellé, puis sur « Toutes ».

## Critères et tests

| Critère | Test |
|---|---|
| Choisir un ou plusieurs libellés | `labels_test.dart` : « créer un libellé et en choisir plusieurs » |
| Créer un libellé | « créer un libellé… » |
| Visibles dans les listes | « les libellés s'affichent… » |
| Une couleur par libellé | « créer un libellé… » |
| Filtrer une liste | « les libellés s'affichent et filtrent la liste » |

## Choix à valider

- Aucun libellé n'existe au départ.
- L'US ne prévoit ni renommage ni suppression d'un libellé. Une US serait à ajouter si tu en as besoin.
