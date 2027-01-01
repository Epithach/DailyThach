import 'package:dailythach/core/theme/app_theme.dart';
import 'package:dailythach/core/widgets/app_sheet.dart';
import 'package:dailythach/core/widgets/buttons.dart';
import 'package:dailythach/core/widgets/fields.dart';
import 'package:dailythach/core/widgets/segmented_control.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('le sélecteur renvoie le choix touché', (tester) async {
    String? picked;
    await tester.pumpWidget(
      _host(
        SegmentedControl(
          options: const {'a': 'Solde', 'b': 'Dépenses'},
          selected: 'a',
          onChanged: (value) => picked = value,
        ),
      ),
    );
    await tester.tap(find.text('Dépenses'));
    expect(picked, 'b');
  });

  testWidgets('le champ de texte bloque la saisie à la limite', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _host(
        AppTextField(
          label: 'Descriptif',
          controller: controller,
          maxLength: 20,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'a' * 30);
    await tester.pump();
    expect(controller.text.length, 20);
    expect(find.text('20/20'), findsOneWidget);
  });

  testWidgets('une suppression demande une vraie confirmation', (tester) async {
    final answers = <bool>[];
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => PillButton(
            label: 'Ouvrir',
            onPressed: () async => answers.add(
              await confirmDeletion(
                context,
                title: 'Supprimer ?',
                message: 'Définitif.',
              ),
            ),
          ),
        ),
      ),
    );
    for (final choice in ['Annuler', 'Supprimer']) {
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
    }
    // Fermer en touchant le fond vaut une annulation.
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(answers, [false, true, false]);
  });
}
