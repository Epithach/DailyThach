import 'package:dailythach/core/widgets/glass_nav_bar.dart';
import 'package:dailythach/features/home/presentation/blocks/chores_block.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('l’app s’ouvre sur l’accueil, avec la date du jour', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Mercredi 16 décembre'), findsOneWidget);
  });

  testWidgets('les trois blocs vides proposent de commencer', (tester) async {
    await pumpApp(tester);
    expect(find.text('Argent disponible'), findsOneWidget);
    expect(find.text('Sport restant'), findsOneWidget);
    expect(find.text('Ajouter une tâche'), findsOneWidget);

    await tester.tapAndSettle(find.text('Ajouter une tâche'));
    expect(
      tester.widget<GlassNavBar>(find.byType(GlassNavBar)).currentIndex,
      3,
    );
  });

  // iPhone récent, puis le plus petit iPhone encore en vente ces dernières
  // années (SE).
  for (final size in const [Size(390, 844), Size(375, 667)]) {
    testWidgets('les trois blocs tiennent sans défiler en $size', (
      tester,
    ) async {
      await pumpApp(tester, size: size);
      expect(
        tester.getBottomLeft(find.byType(ChoresBlock)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(GlassNavBar)).dy),
      );
    });
  }
}
