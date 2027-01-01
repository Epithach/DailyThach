# US 053 : modifier la durée de chaque exo

[Issue #53](https://github.com/Epithach/DailyThach/issues/53) · branche `feature/us-053-duree-des-exos` · dépend de : US 052

## Ce que ça apporte

La page « Mes objectifs » règle aussi les minutes de renforcement, de mobilité et de cardio.

## Comment c’est fait

- Les durées suivent le même historique que les pas (US 052). Aucun nouveau mécanisme n'a été ajouté.
- `GoalField` sert pour les quatre objectifs.

## Essayer à la main

1. Dans Mes objectifs, mets la mobilité à 0.
2. La page Sport affiche « Rien à faire » pour la mobilité.

## Critères et tests

| Critère | Test |
|---|---|
| Une durée par type | `durations_test.dart` : « régler une durée pour chaque type d'exo » |
| Valable dès aujourd'hui et ensuite | même test |
| Les jours passés gardent la leur | même test |
| 0 = rien à faire | « 0 minute signifie rien à faire » |

## Choix à valider

- Par défaut : 30 min de renforcement, 10 de mobilité et 20 de cardio, avec des sauts de 5 minutes.
