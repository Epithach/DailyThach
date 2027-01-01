---
name: publier-une-version
description: Publie une version de DailyThach en git-flow, avec le fichier à installer sur l'iPhone. À utiliser quand Antoine demande de sortir, livrer ou publier une version.
---

# Publier une version

Demande l'accord d'Antoine avant les étapes 4 et 5 : elles ne s'annulent pas facilement.

1. Vérifie que la CI de `develop` est verte.
2. Choisis le numéro : correction `0.1.1`, nouveautés `0.2.0`.
3. Crée `release/X.Y.Z` depuis `develop`, et mets `version: X.Y.Z+N` dans `pubspec.yaml`. `N` augmente à chaque version.
4. Ouvre une pull request vers `main`. Antoine la fusionne.
5. Pose le tag sur `main` : `git tag vX.Y.Z && git push origin vX.Y.Z`. GitHub fabrique l'IPA et l'attache à la version.
6. Ouvre une pull request de `main` vers `develop`, pour que le numéro de version y revienne.
7. Donne à Antoine le lien de la version et le guide `docs/installer-sur-iphone.md`.
