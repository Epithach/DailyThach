import 'package:dailythach/core/widgets/glass_nav_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('la barre du bas ouvre les quatre domaines', (tester) async {
    await pumpApp(tester);
    final bar = find.byType(GlassNavBar);
    for (final label in ['Dépenses', 'Sport', 'Ménage', 'Accueil']) {
      await tester.tap(find.descendant(of: bar, matching: find.text(label)));
      await tester.settle();
      expect(
        tester.widget<GlassNavBar>(bar).currentIndex,
        ['Accueil', 'Dépenses', 'Sport', 'Ménage'].indexOf(label),
      );
    }
  });
}
