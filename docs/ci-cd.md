# CI/CD

**CI**, intégration continue : chaque changement est contrôlé automatiquement. **CD**, livraison continue : l'application est fabriquée et mise à disposition automatiquement.

| Fichier | Quand | Ce qu'il fait |
|---|---|---|
| `ci.yml` | Chaque pull request, et chaque arrivée sur `develop` ou `main` | Format, analyse, tests, build web |
| `ios.yml` | Changement côté iOS, tag `v*`, ou à la main | Fabrique l'app iPhone sur un Mac de GitHub |
| `deploy-web.yml` | Arrivée sur `develop`, si activé | Met l'app en ligne sur GitHub Pages |
| `dependabot.yml` | Chaque mois | Propose les mises à jour des dépendances |

## Récupérer un fichier fabriqué

Onglet **Actions** du dépôt, puis une exécution, puis **Artifacts** en bas de page : `dailythach-web` ou `dailythach-ipa`.

## Fabriquer l'app iPhone à la demande

Onglet **Actions**, **iOS**, puis **Run workflow**. Ce bouton apparaît une fois les workflows présents sur `main`, la branche par défaut.

## Activer la version en ligne

L'adresse sera publique, mais chaque navigateur garde ses propres données : personne ne verra les tiennes.

1. **Settings > Pages > Source** : choisis **GitHub Actions**.
2. **Settings > Secrets and variables > Actions > Variables** : crée `DEPLOIEMENT_WEB` avec la valeur `oui`.

La prochaine fusion dans `develop` met l'app en ligne sur `https://epithach.github.io/DailyThach/`.

## Quand un contrôle échoue

Ouvre-le depuis la pull request : l'étape en rouge indique la cause. Les trois commandes du README reproduisent le contrôle sur ton ordinateur.
