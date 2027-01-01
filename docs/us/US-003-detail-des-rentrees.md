# US 003 : consulter le détail des rentrées d'argent

[Issue #3](https://github.com/Epithach/DailyThach/issues/3) · branche `feature/us-003-detail-des-rentrees` · dépend de : US 004

## Ce que ça apporte

Un appui sur le total gagné ouvre la liste des rentrées du mois, avec leur provenance.

## Comment c’est fait

La page et le formulaire de l'US 4 savent déjà afficher un type de mouvement : il reste à relier le total gagné. C'est l'intérêt d'avoir écrit un seul composant pour les deux.

## Essayer à la main

1. Ajoute un salaire, avec sa provenance.
2. Appuie sur « Gagné », puis sur la ligne pour la modifier.

## Critères et tests

| Critère | Test |
|---|---|
| Le total gagné ouvre la liste du mois | `income_list_test.dart` : « un appui sur le total gagné… » |
| Date, montant, titre et provenance | « un appui sur le total gagné… » |
| Somme des lignes égale au total | « un appui sur le total gagné… » |
| Regroupement par jour | « un appui sur le total gagné… » |
| Un appui permet de modifier | « un appui sur une ligne… » |

## Choix à valider

Aucun.
