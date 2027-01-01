# US 084 : ouvrir la page d'un domaine depuis l'accueil

[Issue #84](https://github.com/Epithach/DailyThach/issues/84) · branche `feature/us-084-ouvrir-un-domaine` · dépend de : US 080

## Ce que ça apporte

Tout le bloc devient cliquable, et plus seulement son bouton. Le retour ramène à l'accueil.

## Comment c’est fait

- `HomeBlockLink` entoure chaque bloc et ouvre la page de son domaine.
- `AppShell` intercepte le retour du système pour revenir à l'accueil avant de quitter l'app.

## Essayer à la main

1. Appuie n'importe où sur un bloc : son domaine s'ouvre.
2. Reviens avec l'onglet Accueil, ou avec le bouton retour du navigateur.

## Critères et tests

| Critère | Test |
|---|---|
| Un appui sur les tâches ouvre le ménage | `open_domain_test.dart` : « … ouvre le ménage… » |
| Un appui sur le sport ouvre le sport | « … ouvre le sport… » |
| Un appui sur le montant ouvre les dépenses | « … ouvre les dépenses… » |
| Le retour ramène à l'accueil, à jour | Les trois tests ci-dessus. Les chiffres à jour sont testés par les US 81, 82 et 83 |

## Choix à valider

Sur iPhone, une page d'onglet n'a pas de flèche de retour : on revient avec l'onglet Accueil.
