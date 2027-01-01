# US 045 : choisir le thème et le contraste des couleurs

[Issue #45](https://github.com/Epithach/DailyThach/issues/45) · branche `feature/us-045-theme-et-contraste` · dépend de : socle

## Ce que ça apporte

Une page Paramètres, ouverte par la roue dentée de l'accueil, pour choisir le thème, le contraste et la couleur principale.

## Comment c’est fait

- `AppColors.resolve` calcule la palette : il mélange la palette standard et la palette contrastée selon le niveau choisi.
- `SettingsNotifier` applique chaque choix tout de suite, puis l'enregistre.
- `main.dart` lit les réglages avant le premier affichage, pour éviter un flash blanc en thème sombre.

À lire en premier : `lib/core/theme/app_colors.dart`, puis `test/features/settings/contrast_test.dart`.

## Essayer à la main

1. Sur l'accueil, appuie sur la roue dentée.
2. Choisis « Sombre », « Élevé » et le vert : toute la page change.
3. Ferme et rouvre l'app : tes choix sont gardés.
4. Appuie sur « Rétablir les réglages d'origine ».

## Critères et tests

| Critère | Test |
|---|---|
| Thème clair, sombre ou automatique | `settings_test.dart` : « en automatique, le thème suit le téléphone » |
| Trois niveaux de contraste, en clair et en sombre | `contrast_test.dart` |
| Couleur principale au choix | `settings_test.dart` : « chaque choix s'applique… » |
| Appliqué tout de suite et conservé | `settings_test.dart` : « chaque choix s'applique… » |
| Contraste d'au moins 4,5:1, et 7:1 au niveau élevé | `contrast_test.dart`, sur les 30 combinaisons |

## Choix à valider

Les trois niveaux de contraste et les cinq couleurs sont ceux de la maquette.
