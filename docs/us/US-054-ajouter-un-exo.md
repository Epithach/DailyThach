# US 054 : ajouter un exo fait dans la journée

[Issue #54](https://github.com/Epithach/DailyThach/issues/54) · branche `feature/us-054-ajouter-un-exo` · dépend de : US 053

## Ce que ça apporte

Tu choisis un exo dans une liste, tu saisis la durée, et il apparaît dans ta journée.

## Comment c’est fait

- `exercise_catalog.dart` contient 55 exos écrits pour l'app. La liste est dans le code : elle fonctionne hors ligne.
- L'exo fait recopie l'exo choisi. Modifier la liste plus tard ne changera pas tes journées passées.
- Les charges sont en grammes entiers, pour la même raison que l'argent est en centimes : 22,5 kg reste exact.

## Essayer à la main

1. Dans Sport, appuie sur « + » et cherche « couche » sans accent.
2. Choisis le développé couché, puis saisis 15 min, 4 séries, 10 répétitions et 40 kg.
3. Ajoute un vélo : seule la durée est demandée.

## Critères et tests

| Critère | Test |
|---|---|
| Bouton « Ajouter un exo » | `add_exercise_test.dart` : « ajouter un exo de renforcement » |
| Liste par type, avec recherche | « la recherche ignore les accents… » et « la liste couvre les trois types… » |
| Durée pour tous | « un exo de cardio demande seulement une durée » |
| Séries, répétitions, charge | « ajouter un exo de renforcement » |
| Journée et progression à jour | même test. Le schéma du corps arrive avec l'US 057 |

## Choix à valider

- Une recherche porte sur les trois types à la fois.
- L'exo est toujours ajouté à aujourd'hui, comme l'indique l'US.
