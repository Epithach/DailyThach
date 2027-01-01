# Socle de l'application

Branche `feature/socle` · dépend de : aucune

## Ce que ça apporte

Une application vide mais complète : quatre onglets, le style de la maquette en clair et en sombre, une base locale, les tests, la CI et le harnais Claude. Aucune US n'est traitée ici.

## Comment c'est fait

- `lib/app` : démarrage, routes et barre d'onglets en verre.
- `lib/core/time` : `Day` et `Month`, des dates sans heure, et `todayProvider`, qui change de jour à minuit.
- `lib/core/money` : affichage et lecture des montants, en centimes entiers.
- `lib/core/storage` : `Collection`, qui enregistre des objets et prévient quand ils changent.
- `lib/core/theme` et `lib/core/widgets` : couleurs, textes et composants de la maquette (boutons, champs, petites fenêtres floutées, sélecteurs, anneaux).
- `.github`, `.claude`, `CLAUDE.md`, `tool/hooks` : voir [CI/CD](../ci-cd.md) et [harnais](../harnais-claude.md).

Par où commencer la lecture : `lib/main.dart`, `lib/app/router.dart`, puis `lib/core/time/day.dart` avec son test.

## Essayer à la main

1. Lance l'app, et change d'onglet en bas.
2. Passe ton ordinateur ou ton téléphone en mode sombre : l'app suit.

## Tests

Dates, montants, base locale, composants, navigation et protection des branches : `test/core`, `test/app` et `test/tool`.

## Choix à valider

- Les données sont uniquement sur l'appareil. La sauvegarde est prévue par l'US 37.
- L'app est bloquée en portrait sur iPhone.
- L'icône de l'app est encore celle de Flutter.
