# Architecture

## L'idée

Le code est rangé par domaine, puis par couche. Chaque domaine (dépenses, sport, ménage) est indépendant : on peut le modifier sans craindre de casser les autres.

```
lib/features/expenses/
  domain/         les règles, en Dart pur
  data/           lecture et enregistrement
  presentation/   les écrans
  expenses_routes.dart
```

Les dépendances vont dans un seul sens : `presentation` utilise `data` et `domain`, et `domain` n'utilise rien d'autre que `core`. Une règle se teste donc en quelques millisecondes, sans lancer l'app.

## Le trajet d'une saisie

1. L'écran appelle le dépôt, par exemple `ref.read(movementRepositoryProvider).save(...)`.
2. Le dépôt écrit dans la base locale.
3. La base prévient qu'elle a changé, et le provider émet la nouvelle liste.
4. Les calculs qui en dépendent (totaux, graphique, accueil) sont refaits, et les écrans se redessinent.

Aucun écran ne se met à jour à la main. C'est ce qui garantit que l'accueil et les pages affichent toujours les mêmes chiffres.

## Les choix

| Besoin | Choix | Raison |
|---|---|---|
| État | Riverpod | Les calculs se recomposent seuls, et se remplacent facilement dans les tests |
| Base locale | Sembast | Fonctionne sur iPhone et dans le navigateur, sans génération de code ni migration de tables |
| Navigation | go_router | Une adresse par page, et chaque onglet garde sa position |
| Graphiques | fl_chart | Courbes avec appui sur un point |
| Icônes | Lucide | Celles de la maquette |

## Les règles à ne pas enfreindre

- **L'argent est en centimes entiers.** Avec des nombres à virgule, 0,1 + 0,2 ne fait pas 0,3.
- **Une date sans heure est un `Day`.** Compter des jours avec `DateTime` se trompe d'un jour lors du passage à l'heure d'été.
- **Le jour courant vient de `todayProvider`.** Les tests fixent ainsi la date, et l'app change de jour à minuit.
- **Les couleurs viennent de `context.colors`.** Le thème sombre et le contraste fonctionnent alors partout.
- **Une page déclare ses routes dans son domaine.** `lib/app/router.dart` ne change jamais, et deux branches ne se gênent pas.
