import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/expenses/data/category_repository.dart';
import 'package:dailythach/features/expenses/data/movement_repository.dart';
import 'package:dailythach/features/expenses/data/recurrence_repository.dart';
import 'package:dailythach/features/expenses/domain/movement.dart';
import 'package:dailythach/features/expenses/domain/recurring_rule.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'expenses_helpers.dart';

RecurringRule rule({int day = 5, Month? lastMonth, Day? endDay}) =>
    RecurringRule(
      id: 'r',
      template: movement(id: 'loyer', cents: 69000, title: 'Loyer'),
      dayOfMonth: day,
      lastMonth: lastMonth ?? const Month(2026, 10),
      endDay: endDay,
    );

void main() {
  List<String> days(List<Movement> movements) => [
    for (final movement in movements) movement.day.toIso(),
  ];

  group('RecurringRule', () {
    test('crée les mois manqués, jusqu’à aujourd’hui compris', () {
      final result = rule(day: 16).catchUp(Day(2026, 12, 16));
      expect(days(result.movements), ['2026-11-16', '2026-12-16']);
      expect(result.rule.lastMonth, const Month(2026, 12));
    });

    test('attend le jour prévu', () {
      final result = rule(day: 17).catchUp(Day(2026, 12, 16));
      expect(days(result.movements), ['2026-11-17']);
      expect(
        result.rule.occurrenceIn(const Month(2026, 12))!.day,
        Day(2026, 12, 17),
      );
    });

    test('utilise le dernier jour d’un mois trop court', () {
      final result = rule(
        day: 31,
        lastMonth: const Month(2027, 1),
      ).catchUp(Day(2027, 4, 30));
      expect(days(result.movements), [
        '2027-02-28',
        '2027-03-31',
        '2027-04-30',
      ]);
    });

    test('s’arrête à la date de fin', () {
      final result = rule(endDay: Day(2026, 11, 30)).catchUp(Day(2026, 12, 16));
      expect(days(result.movements), ['2026-11-05']);
      expect(result.rule.occurrenceIn(const Month(2027, 1)), isNull);
    });

    test('se relit comme elle a été enregistrée', () {
      final original = rule(endDay: Day(2027, 1, 1));
      expect(
        RecurringRule.fromJson(original.toJson()).toJson(),
        original.toJson(),
      );
    });
  });

  group('dépôt', () {
    late ProviderContainer container;
    late RecurrenceRepository repository;
    final today = Day(2026, 12, 16);

    Future<List<Movement>> readMovements() async {
      await pumpEventQueue();
      return container.read(movementsProvider).requireValue;
    }

    setUp(() async {
      container = await createContainer();
      container
        ..listen(movementsProvider, (_, _) {})
        ..listen(categoriesProvider, (_, _) {});
      repository = container.read(recurrenceRepositoryProvider);
      await container.read(categoriesProvider.future);
      await repository.saveMovement(
        movement(
          id: 'loyer',
          cents: 69000,
          title: 'Loyer',
          categoryId: 'housing',
          day: Day(2026, 10, 2),
        ),
        schedule: (dayOfMonth: 2, endDay: null),
        today: today,
      );
    });

    test('un ancien mouvement mensuel rattrape les mois écoulés', () async {
      expect(days(await readMovements()), [
        '2026-12-02',
        '2026-11-02',
        '2026-10-02',
      ]);
    });

    test('relancer l’app ne crée pas de doublon', () async {
      await repository.createDueMovements(today);
      expect(await readMovements(), hasLength(3));
    });

    test('un mouvement supprimé ne revient pas, le suivant si', () async {
      final [latest, ...] = await readMovements();
      await repository.deleteMovement(latest, stopRecurrence: false);
      await repository.createDueMovements(today);
      expect(await readMovements(), hasLength(2));
      await repository.createDueMovements(Day(2027, 1, 2));
      expect(days(await readMovements()).first, '2027-01-02');
    });

    test('supprimer et arrêter coupe les mois suivants', () async {
      final [latest, ...] = await readMovements();
      await repository.deleteMovement(latest, stopRecurrence: true);
      await repository.createDueMovements(Day(2027, 3, 1));
      expect(await readMovements(), hasLength(2));
    });

    test(
      'modifier le dernier mois change les suivants, pas un ancien',
      () async {
        const schedule = (dayOfMonth: 2, endDay: null);
        Movement edited(Movement source, int cents) =>
            Movement.fromJson({...source.toJson(), 'amountCents': cents});
        final [latest, _, oldest] = await readMovements();
        await repository.saveMovement(
          edited(oldest, 1),
          schedule: schedule,
          today: today,
        );
        await repository.saveMovement(
          edited(latest, 71000),
          schedule: schedule,
          today: today,
        );
        await repository.createDueMovements(Day(2027, 1, 2));
        expect((await readMovements()).map((m) => m.amountCents), [
          71000,
          71000,
          69000,
          1,
        ]);
      },
    );

    test('fusionner une catégorie vaut aussi pour les mois suivants', () async {
      final categories = container.read(categoriesProvider).requireValue;
      await container
          .read(categoryRepositoryProvider)
          .merge(
            source: categories.firstWhere((c) => c.id == 'housing'),
            target: categories.firstWhere((c) => c.id == 'gifts'),
          );
      await repository.createDueMovements(Day(2027, 1, 2));
      expect((await readMovements()).map((m) => m.categoryId).toSet(), {
        'gifts',
      });
    });
  });

  testWidgets('la case Mensuel permet de choisir le jour', (tester) async {
    final container = await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.text('Rentrée'));
    await tester.fill('Montant', '2150');
    await tester.fill('Titre', 'Salaire');
    expect(find.text('Jour du mois'), findsNothing);
    await tester.tapAndSettle(find.text('Mensuel'));
    // Par défaut, le jour de la date choisie.
    await tester.tapAndSettle(find.text('Le 16'));
    await tester.tapAndSettle(find.text('Le 15').last);
    await tester.tapAndSettle(find.text('Ajouter la rentrée'));

    final saved = container.read(movementsProvider).requireValue.single;
    final savedRule = (await tester.runAsync(
      () => container
          .read(recurrenceRepositoryProvider)
          .rules
          .read(saved.recurrenceId!),
    ))!;
    expect(savedRule.dayOfMonth, 15);
    expect(savedRule.endDay, isNull);
  });

  testWidgets('décocher Mensuel arrête la récurrence', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/depenses/detail/expense/2026-12',
      seed: (container) => container
          .read(recurrenceRepositoryProvider)
          .saveMovement(
            movement(title: 'Internet'),
            schedule: (dayOfMonth: 16, endDay: null),
            today: Day(2026, 12, 16),
          ),
    );
    expect(find.text('Mensuel'), findsOneWidget);
    await tester.tapAndSettle(find.text('Internet'));
    await tester.tapAndSettle(find.text('Mensuel').last);
    expect(find.textContaining('La récurrence s’arrête'), findsOneWidget);
    await tester.tapAndSettle(find.text('Enregistrer'));

    expect(find.text('Internet'), findsOneWidget);
    expect(find.text('Mensuel'), findsNothing);
    final rules = await tester.runAsync(
      container.read(recurrenceRepositoryProvider).rules.readAll,
    );
    expect(rules, isEmpty);
  });

  testWidgets('une date de fin se choisit et se retire', (tester) async {
    await pumpApp(tester, location: '/depenses');
    await tester.tapAndSettle(find.text('Dépense'));
    await tester.tapAndSettle(find.text('Mensuel'));
    await tester.tapAndSettle(find.text('Jamais'));
    await tester.tapAndSettle(find.text('OK'));
    expect(find.text('16 déc. 2027'), findsOneWidget);
    await tester.tapAndSettle(find.text('Retirer la date de fin'));
    expect(find.text('Jamais'), findsOneWidget);
  });

  testWidgets('supprimer un mouvement mensuel laisse le choix', (tester) async {
    final container = await pumpApp(
      tester,
      location: '/depenses/detail/expense/2026-12',
      seed: (container) => container
          .read(recurrenceRepositoryProvider)
          .saveMovement(
            movement(title: 'Internet'),
            schedule: (dayOfMonth: 16, endDay: null),
            today: Day(2026, 12, 16),
          ),
    );
    await tester.tapAndSettle(find.text('Internet'));
    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Supprimer et arrêter la récurrence'));
    expect(container.read(movementsProvider).requireValue, isEmpty);
  });
}
