import 'package:dailythach/core/theme/app_colors.dart';
import 'package:dailythach/features/settings/data/settings_repository.dart';
import 'package:dailythach/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppSettings', () {
    test('thème automatique et contraste standard par défaut', () {
      const settings = AppSettings();
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.contrast, AppContrast.standard);
    });

    test('ignore une valeur inconnue au lieu de bloquer le démarrage', () {
      expect(
        AppSettings.fromJson({'theme': 'fluo', 'contrast': 3}),
        const AppSettings(),
      );
    });
  });

  testWidgets('chaque choix s’applique tout de suite et est conservé', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await tester.tapAndSettle(find.byTooltip('Paramètres'));

    await tester.tapAndSettle(find.text('Sombre'));
    await tester.tapAndSettle(find.text('Élevé'));
    await tester.tapAndSettle(find.bySemanticsLabel('Vert'));

    final context = tester.element(find.text('Aperçu'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(
      context.colors.accent,
      AccentColor.green.resolve(Brightness.dark, AppContrast.high),
    );

    final saved = await tester.runAsync(
      container.read(settingsRepositoryProvider).read,
    );
    expect(
      saved,
      const AppSettings(
        themeMode: ThemeMode.dark,
        contrast: AppContrast.high,
        accent: AccentColor.green,
      ),
    );
  });

  testWidgets('en automatique, le thème suit le téléphone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester, location: '/parametres');
    final context = tester.element(find.text('Aperçu'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('les réglages d’origine se rétablissent', (tester) async {
    final container = await pumpApp(tester, location: '/parametres');
    await tester.tapAndSettle(find.text('Sombre'));
    await tester.tapAndSettle(find.text('Rétablir les réglages d’origine'));
    expect(container.read(settingsProvider), const AppSettings());
  });

  testWidgets('le retour ramène à l’accueil', (tester) async {
    await pumpApp(tester, location: '/parametres');
    await tester.tapAndSettle(find.byTooltip('Retour'));
    expect(find.text('Aperçu'), findsNothing);
    expect(find.byTooltip('Paramètres'), findsOneWidget);
  });
}
