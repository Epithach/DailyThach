# US 051 : saisir mes pas à la main

[Issue #51](https://github.com/Epithach/DailyThach/issues/51) · branche `feature/us-051-saisir-mes-pas` · dépend de : US 050

## Ce que ça apporte

Un appui sur les pas ouvre une fenêtre pour saisir le total du jour, ou celui d'un jour passé.

## Comment c’est fait

- Chaque jour a une seule entrée en base, dont la clé est la date. Enregistrer deux fois remplace donc le premier total.
- Changer le jour dans la fenêtre recharge le total de ce jour.

Un test vérifie que le fichier `Info.plist` ne demande aucune autorisation de santé ou de mouvement. Il échouera si quelqu'un en ajoute une par erreur.

## Essayer à la main

1. Appuie sur « Saisir mes pas » et entre 5240.
2. Recommence avec un autre nombre : il remplace le premier.
3. Change la date pour corriger hier.

## Critères et tests

| Critère | Test |
|---|---|
| Un appui permet de saisir | `steps_test.dart` : « saisir le total du jour, puis le remplacer » |
| La saisie remplace le total | même test |
| Corriger un jour passé | « corriger les pas d'un jour passé » |
| Nombre entier, 0 ou plus | « seuls les chiffres sont acceptés » |
| Le loader se met à jour | testé avec l'US 061 |
| Aucun capteur, aucune autorisation | « l'app ne demande aucun accès aux capteurs » |

## Choix à valider

- **Le schéma du corps ne change pas avec les pas.** L'US dit qu'il se met à jour après la saisie, mais les US 056 et 057 le calculent à partir des exos seulement. Dis-moi si marcher doit colorier les jambes.
