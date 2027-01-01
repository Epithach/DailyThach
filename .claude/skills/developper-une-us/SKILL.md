---
name: developper-une-us
description: Développe une US de DailyThach de bout en bout, de l'issue GitHub à la pull request. À utiliser quand Antoine demande de coder, faire ou commencer une US ou une issue.
---

# Développer une US

## 1. Comprendre
- Lis l'issue et chacun de ses critères, puis son Epic.
- Lis les fiches `docs/us/` des US dont elle dépend.
- Si un critère est ambigu, choisis la lecture la plus simple et note-la dans « Choix à valider ».

## 2. Créer la branche
- Pars de `develop` à jour : `git switch develop && git pull && git switch -c feature/us-XXX-nom-court`.
- Si l'US dépend d'une branche pas encore fusionnée, pars de cette branche. Sa pull request visera alors cette branche, pas `develop`.

## 3. Coder, règle d'abord
1. La règle métier dans `domain`, avec son test.
2. L'enregistrement dans `data`.
3. L'écran dans `presentation`, avec les composants de `lib/core/widgets`.
4. Un test d'écran par critère visible. Utilise `pumpApp` de `test/helpers/pump_app.dart`.

Ne code rien qui n'est pas dans l'US.

## 4. Vérifier
- `dart format .`, `flutter analyze`, `flutter test`.
- Lance l'app et fais le parcours de l'US, en clair et en sombre.

## 5. Écrire la fiche
Crée `docs/us/US-XXX-nom.md` sur le modèle `docs/us/MODELE.md`.

## 6. Ouvrir la pull request
- Commit : `feat(domaine): résumé (#numéro)`.
- Suis `.github/pull_request_template.md`. Ne fusionne pas.
