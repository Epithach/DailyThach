# US 056 : associer les muscles travaillés à chaque exo

[Issue #56](https://github.com/Epithach/DailyThach/issues/56) · branche `feature/us-056-muscles-des-exos` · dépend de : US 055

## Ce que ça apporte

Chaque exo connaît ses muscles principaux et secondaires. Tu peux créer ton propre exo.

## Comment c’est fait

- `Muscle` liste 15 muscles, les mêmes que sur le schéma du corps (US 057).
- Les exos créés sont en base, et `exercisesProvider` les réunit avec ceux de l'app.
- Un test parcourt les 55 exos et vérifie que chacun a un muscle principal. Un oubli dans la liste bloque la CI.

## Essayer à la main

1. Ouvre « Ajouter un exo » : les muscles sont sous chaque nom.
2. En bas de la liste, appuie sur « Créer mon exo ».
3. Un appui sur un muscle le met en secondaire, un deuxième en principal, un troisième l'enlève.

## Critères et tests

| Critère | Test |
|---|---|
| Muscles principaux et secondaires | `muscles_test.dart` : « chaque exo a un muscle principal… » |
| Développé couché : pectoraux et triceps | « le développé couché compte pour les pectoraux et les triceps » |
| La mobilité indique les muscles étirés | « la liste et la fiche indiquent les muscles » |
| Créer son exo | « créer un exo et choisir ses muscles » |

## Choix à valider

- Pour le développé couché, les pectoraux sont principaux. Les triceps et les épaules sont secondaires.
- J'ai choisi les muscles de chaque exo à partir de connaissances générales. Dis-moi si l'un d'eux te semble faux.
- L'US ne prévoit pas de modifier ni de supprimer un exo créé.
