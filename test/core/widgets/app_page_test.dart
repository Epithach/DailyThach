import 'package:dailythach/core/theme/app_colors.dart';
import 'package:dailythach/core/theme/app_theme.dart';
import 'package:dailythach/core/widgets/app_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('une page plein écran a le fond du thème', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const AppPage(title: 'Page'),
      ),
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppColors.dark.background,
    );
  });
}
