# DailyThach

Application Flutter personnelle : dépenses, sport, tâches ménagères. Cible : iPhone, avec une version web pour tester. Un seul utilisateur, données locales, aucun serveur.

## Langue

- Réponds à Antoine en français simple.
- Textes de l'app, documentation, commits et noms de tests en français. Code (classes, variables) en anglais.

## Commandes

```
flutter pub get
flutter run -d chrome          # lancer l'app
dart format .                  # à faire avant chaque commit
flutter analyze                # zéro avertissement accepté
flutter test                   # tous les tests
flutter test test/features/expenses   # un seul domaine
```

## Architecture

`lib/core` : ce qui sert partout (dates, argent, base, thème, composants). `lib/features/<domaine>` : `domain` (règles, sans Flutter), `data` (dépôts), `presentation` (pages). Détails dans `docs/architecture.md`.

- Un domaine n'importe jamais la `presentation` d'un autre domaine. L'accueil peut lire les providers des trois domaines.
- Une règle métier va dans `domain`, sous forme de fonction pure, avec ses tests. Jamais dans un widget.
- Un montant est un `int` en centimes. Jamais de `double`.
- Une date sans heure est un `Day`, un mois est un `Month`. Jamais `DateTime.now()` : lis `todayProvider`.
- Une couleur vient de `context.colors`, un style de texte de `AppText`.
- Un nouveau champ enregistré doit se lire même s'il manque dans les anciennes données.
- Flutter 3.50 : importe `package:material_ui/material_ui.dart`, pas `package:flutter/material.dart`.

## Méthode

- Une US est une issue GitHub, une branche `feature/us-XXX-nom-court` et une pull request vers `develop`.
- Chaque critère de l'US a au moins un test.
- Chaque US a sa fiche dans `docs/us/`. Ne liste pas les US dans le README : cela crée des conflits entre branches.
- Ne fusionne jamais une pull request : Antoine valide et fusionne.
- Le dépôt est public : aucune donnée personnelle dans le code, les tests ou les issues.
