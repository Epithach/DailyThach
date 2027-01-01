# US 074 : répéter une tâche chaque jour ou à intervalle régulier

[Issue #74](https://github.com/Epithach/DailyThach/issues/74) · branche `feature/us-074-repeter-une-tache` · dépend de : US 073

## Ce que ça apporte

Une tâche revient tous les jours, ou tous les X jours, semaines ou mois.

## Comment c’est fait

- `Repetition` calcule une date à partir de son numéro : date de départ + numéro × intervalle. Elle n'avance pas de date en date.
- Ce choix règle le cas du 31 : le 31 janvier donne le 28 février, puis bien le 31 mars. En avançant de proche en proche, on resterait bloqué au 28.

`repetition_test.dart` est un bon exemple de test lisible : chaque nom de test est une phrase de la règle.

## Essayer à la main

1. Ajoute une tâche « Tous les X », avec 2 jours.
2. Essaie 0 : la fenêtre refuse.
3. Ajoute une tâche mensuelle qui commence un 31.

## Critères et tests

| Critère | Test |
|---|---|
| Tous les jours, ou tous les X | `repetition_test.dart` : « choisir « tous les X », avec X au moins égal à 1 » |
| X entier, au moins 1 | même test |
| Le 1er, puis le 3, le 5, le 7 | « tous les 2 jours à partir du 1er… » |
| En retard une seule fois | « une tâche oubliée plusieurs fois n'apparaît qu'une fois » |
| Mois trop court | « le 31 devient le dernier jour des mois trop courts » |

## Choix à valider

- Une répétition de 1 semaine s'affiche avec son jour : « Tous les lundis ».
