import 'package:dailythach/core/widgets/glass_nav_bar.dart';
import 'package:dailythach/features/home/presentation/blocks/chores_block.dart';
import 'package:dailythach/features/home/presentation/blocks/money_block.dart';
import 'package:dailythach/features/home/presentation/blocks/sport_block.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  final blocks = {
    'les dépenses': (MoneyBlock, 1),
    'le sport': (SportBlock, 2),
    'le ménage': (ChoresBlock, 3),
  };

  for (final MapEntry(key: name, value: (type, tab)) in blocks.entries) {
    testWidgets('un appui sur le bloc ouvre $name, et le retour ramène à '
        'l’accueil', (tester) async {
      await pumpApp(tester);
      int currentTab() =>
          tester.widget<GlassNavBar>(find.byType(GlassNavBar)).currentIndex;

      // Le coin du bloc, et non son bouton : tout le bloc est cliquable.
      await tester.tapAt(tester.getTopLeft(find.byType(type)).translate(4, 8));
      await tester.settle();
      expect(currentTab(), tab);

      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(currentTab(), 0);
      expect(find.byType(type), findsOneWidget);
    });
  }
}
