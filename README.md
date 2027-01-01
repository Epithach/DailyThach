# DailyThach

Application personnelle pour gérer la vie quotidienne : dépenses, sport et tâches ménagères. Elle vise l'iPhone, et s'essaie aussi dans un navigateur. Les données restent sur l'appareil, sans compte ni serveur.

## Lancer l'app

Il faut [Flutter 3.50](https://docs.flutter.dev/get-started) et Chrome. Le pas-à-pas pour Windows est dans [docs/lancer-sur-windows.md](docs/lancer-sur-windows.md).

```
flutter pub get
flutter run -d chrome
```

Pour l'iPhone, voir [docs/installer-sur-iphone.md](docs/installer-sur-iphone.md).

## Vérifier le code

```
dart format .
flutter analyze
flutter test
```

GitHub lance les mêmes contrôles sur chaque pull request.

## Se repérer

| Dossier | Contenu |
|---|---|
| `lib/app` | Démarrage, navigation et barre d'onglets |
| `lib/core` | Dates, argent, base locale, thème et composants communs |
| `lib/features` | Un dossier par domaine : accueil, dépenses, sport, ménage, paramètres |
| `test` | Les tests, rangés comme `lib` |
| `docs` | La documentation, avec une fiche par US dans `docs/us` |
| `.github` | Les contrôles automatiques et la fabrication de l'app |
| `.claude` | Les règles et méthodes données à Claude |

## Documentation

- [Architecture](docs/architecture.md) : comment le code est rangé, et pourquoi
- [Git-flow](docs/git-flow.md) : les branches et l'ordre des validations
- [CI/CD](docs/ci-cd.md) : ce que GitHub fait tout seul
- [Harnais Claude](docs/harnais-claude.md) : à quoi servent `CLAUDE.md`, les hooks et les skills
- [Fiches des US](docs/us) : une par branche

## Licences

La police [Geist](assets/fonts/Geist-LICENSE.txt) est sous licence SIL Open Font.
