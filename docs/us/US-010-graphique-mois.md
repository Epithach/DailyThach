# US 010 : voir les fluctuations du mois sur un graphique

[Issue #10](https://github.com/Epithach/DailyThach/issues/10) · branche `feature/us-010-graphique-mois` · dépend de : US 009

## Ce que ça apporte

La page du mois montre une courbe du solde, des dépenses ou des rentrées, jour par jour. Un appui sur un jour donne sa valeur.

## Comment c’est fait

- `monthCurve` calcule une valeur cumulée par jour. C'est une fonction pure, testée sans écran.
- La courbe est en escalier, car l'argent change d'un coup le jour du mouvement.
- `TouchLineChart` (dans `core/chart`) est aussi utilisé par la courbe de poids. Un glissement change toujours de mois. Un appui long permet de suivre la courbe du doigt.
- Avec VoiceOver, glisser vers le haut ou le bas passe d'un jour à l'autre.

## Essayer à la main

1. Ajoute une rentrée datée du 1er et une dépense datée d'aujourd'hui.
2. Appuie sur différents jours, puis une seconde fois sur le même pour revenir au mois.
3. Change de vue avec le sélecteur.

## Critères et tests

| Critère | Test |
|---|---|
| Tous les jours du mois | `month_chart_test.dart` : « l'axe couvre tous les jours du mois » |
| Évolution du solde jour après jour | « cumule le solde, les dépenses ou les rentrées… » |
| Mise à jour après un ajout | « le graphique suit un ajout et le sélecteur » |
| Un appui affiche la valeur | « un appui sur un jour affiche sa valeur » |
| Seulement dépenses ou rentrées | « le graphique suit un ajout et le sélecteur » |

## Choix à valider

- Pour le mois en cours, la ligne s'arrête à aujourd'hui. L'axe va quand même jusqu'à la fin du mois.
- Chaque mois repart de zéro : le solde du mois précédent n'est pas reporté.
