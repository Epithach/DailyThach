# Lancer l'app sur Windows

## Installer, une seule fois

1. [Git pour Windows](https://git-scm.com/download/win).
2. [Visual Studio Code](https://code.visualstudio.com), puis son extension **Flutter**.
3. Flutter, en suivant le [guide officiel](https://docs.flutter.dev/get-started). Prends la version 3.50 ou plus récente.
4. Dans un terminal, `flutter doctor`. Seules les lignes **Flutter** et **Chrome** doivent être cochées. Android et Visual Studio ne servent pas ici.

## Lancer

```
git clone https://github.com/Epithach/DailyThach.git
cd DailyThach
git switch develop
flutter pub get
flutter run -d chrome
```

Dans le terminal, `r` recharge le code modifié et `q` quitte. Pour voir l'app au format téléphone, ouvre les outils de Chrome avec F12, puis Ctrl+Maj+M.

Avec `flutter run`, Chrome utilise un profil temporaire et les données ne sont pas gardées d'un lancement à l'autre. Pour les garder, lance `flutter run -d web-server --web-port 5000` et ouvre `http://localhost:5000` dans ton navigateur.

## Essayer une branche

```
git fetch
git switch feature/us-006-ajouter-une-depense
flutter pub get
flutter run -d chrome
```
