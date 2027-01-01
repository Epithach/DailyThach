import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/features/sport/data/weight_repository.dart';
import 'package:dailythach/features/sport/domain/kilos.dart';
import 'package:dailythach/features/sport/presentation/widgets/weight_section.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import 'sport_helpers.dart';

Map<Day, int> _saved(ProviderContainer container) => {
  for (final entry in container.read(weightsProvider).requireValue)
    entry.day: entry.grams,
};

void main() {
  test('un poids a une seule décimale', () {
    expect(parseKilos('72,4', maxDecimals: 1), 72400);
    expect(parseKilos('72', maxDecimals: 1), 72000);
    expect(parseKilos('72,45', maxDecimals: 1), isNull);
  });

  testWidgets('sans relevé, la page propose d’en ajouter un', (tester) async {
    await pumpApp(tester, location: '/sport', size: tallScreen);
    await tester.tapAndSettle(find.text('Ajouter un premier relevé'));
    expect(find.text('Aucun relevé pour l’instant'), findsOneWidget);
    await tester.tapAndSettle(find.text('Ajouter un relevé'));
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(find.text('Saisis un poids, comme 72,4.'), findsOneWidget);
    await tester.fill('Poids', '72,4');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(findNumber('72,4 kg'), findsNWidgets(2));
    expect(find.text('aujourd’hui'), findsOneWidget);
  });

  testWidgets('le dernier poids et sa date sont sur la page Sport', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/sport',
      size: tallScreen,
      seed: seedWeights({
        Day(2026, 12, 14): 72600,
        Day(2026, 12, 15): 72500,
        Day(2026, 11, 1): 75000,
      }),
    );
    expect(
      find.descendant(
        of: find.byType(WeightSection),
        matching: findNumber('72,5 kg'),
      ),
      findsOneWidget,
    );
    expect(find.text('Hier'), findsOneWidget);
  });

  testWidgets('une nouvelle saisie le même jour remplace la précédente', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      location: '/sport/poids',
      seed: seedWeights({wednesday: 72400}),
    );
    await tester.tapAndSettle(find.byTooltip('Ajouter un relevé'));
    await tester.fill('Poids', '72');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(_saved(container), {wednesday: 72000});
    expect(findNumber('72,0 kg'), findsNWidgets(2));
  });

  testWidgets('corriger puis supprimer un relevé passé', (tester) async {
    final monday = Day(2026, 12, 14);
    final container = await pumpApp(
      tester,
      location: '/sport/poids',
      seed: seedWeights({wednesday: 72400, monday: 72600}),
    );
    await tester.tapAndSettle(find.text('Lundi 14 décembre'));
    await tester.fill('Poids', '72,8');
    await tester.tapAndSettle(find.text('Enregistrer'));
    expect(_saved(container), {wednesday: 72400, monday: 72800});

    await tester.tapAndSettle(find.text('Lundi 14 décembre'));
    await tester.tapAndSettle(find.text('Supprimer'));
    await tester.tapAndSettle(find.text('Supprimer').last);
    expect(_saved(container), {wednesday: 72400});
  });
}
