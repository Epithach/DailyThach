import 'package:dailythach/core/widgets/check_mark.dart';
import 'package:dailythach/core/widgets/progress.dart';
import 'package:dailythach/features/chores/domain/repetition.dart';
import 'package:dailythach/features/home/presentation/blocks/chores_block.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../chores/chores_helpers.dart';

double _done(WidgetTester tester) => tester
    .widget<ThinProgressBar>(
      find.descendant(
        of: find.byType(ChoresBlock),
        matching: find.byType(ThinProgressBar),
      ),
    )
    .value;

void main() {
  testWidgets('le bloc compte les tâches du jour et en retard', (tester) async {
    await pumpApp(tester, seed: seedChores(sampleChores()));
    expect(find.text('2'), findsOneWidget);
    expect(find.text('tâches restantes'), findsOneWidget);
    expect(find.text('dont 1 en retard'), findsOneWidget);
    expect(_done(tester), closeTo(1 / 3, .001));
  });

  testWidgets('une tâche à venir n’est pas comptée', (tester) async {
    await pumpApp(tester, seed: seedChores([chore(start: dec(20))]));
    expect(find.text('Tout est fait pour aujourd’hui'), findsOneWidget);
    expect(_done(tester), 1);
  });

  testWidgets('cocher la dernière tâche vide le bloc', (tester) async {
    await pumpApp(
      tester,
      seed: seedChores([
        chore(title: 'Vitres', start: dec(14), unit: RepetitionUnit.weeks),
      ]),
    );
    expect(find.text('tâche restante'), findsOneWidget);
    expect(find.text('en retard'), findsOneWidget);

    await tester.tapAndSettle(find.text('tâche restante'));
    await tester.tapAndSettle(find.byType(CheckMark));
    await tester.tapAndSettle(find.text('Accueil'));
    expect(find.text('Tout est fait pour aujourd’hui'), findsOneWidget);
    expect(_done(tester), 1);
  });
}
