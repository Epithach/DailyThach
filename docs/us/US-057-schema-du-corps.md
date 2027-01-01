# US 057 : voir les muscles travaillés sur un schéma du corps

[Issue #57](https://github.com/Epithach/DailyThach/issues/57) · branche `feature/us-057-schema-du-corps` · dépend de : US 056

## Ce que ça apporte

Un corps de face et de dos montre en couleur les muscles travaillés aujourd'hui, du vert au rouge. Un appui sur une zone donne les exos.

## Comment c’est fait

- `muscleLoads` donne un score à chaque muscle, en « séries de 10 répétitions ». Un muscle secondaire compte pour moitié.

| Score | Niveau |
|---|---|
| moins de 1,5 | Peu (vert) |
| de 1,5 à 2,5 | Modéré (jaune) |
| de 2,5 à 4 | Soutenu (orange) |
| 4 et plus | Beaucoup (rouge) |

- Sans séries saisies, la durée sert d'estimation : 3 minutes de renforcement, ou 10 minutes de cardio, valent une série.
- `BodyMap` dessine les tracés de la maquette avec un `CustomPainter`. Il n'y a ni image ni bibliothèque en plus. Un appui cherche quel tracé contient le point touché.

## Essayer à la main

1. Ajoute un développé couché de 4 séries de 10 : les pectoraux deviennent rouges.
2. Appuie sur le schéma pour l'ouvrir en grand, puis touche plusieurs zones.

## Critères et tests

| Critère | Test |
|---|---|
| Face et dos | `body_map_test.dart` : « un appui sur une zone montre ses exos » |
| Sans exo, pas de couleur | « sans exo, aucun muscle n'est colorié » |
| Du vert au rouge selon volume et exos | « la couleur monte avec le volume et les exos » |
| Légende | « un appui sur une zone montre ses exos » |
| Exos d'une zone | même test |

## Choix à valider

- Les seuils ci-dessus sont les miens. Ils se changent à un seul endroit, dans `muscle_load.dart`.
- La charge en kilos ne change pas la couleur, car un même poids est facile pour un muscle et lourd pour un autre.
- La mobilité ne colore rien. L'US 58, prévue après la v1, s'en occupera.
