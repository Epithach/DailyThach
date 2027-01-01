import 'package:dailythach/app/app.dart';
import 'package:dailythach/app/router.dart';
import 'package:dailythach/core/storage/database.dart';
import 'package:dailythach/core/time/today.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// Date fixe des tests, la même que dans la maquette : mercredi 16 décembre 2026.
final testNow = DateTime(2026, 12, 16, 10);

/// Base vide en mémoire.
Future<Database> openTestDatabase() =>
    newDatabaseFactoryMemory().openDatabase('test.db');

/// Conteneur de providers pour tester la logique sans interface.
Future<ProviderContainer> createContainer({DateTime? now}) async {
  // `todayProvider` écoute la mise en arrière-plan de l'app.
  TestWidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  final database = await openTestDatabase();
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(database),
      clockProvider.overrideWithValue(() => now ?? testNow),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Lance l'application entière sur un écran d'iPhone, à l'adresse demandée.
///
/// [seed] remplit la base avant le premier affichage. [clock] permet de changer
/// de jour pendant un test.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  String location = '/',
  DateTime? now,
  DateTime Function()? clock,
  Size size = const Size(390, 844),
  Future<void> Function(ProviderContainer container)? seed,
  List<Override> overrides = const [],
}) async {
  await initializeDateFormatting('fr_FR');
  await _loadFonts();
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final database = (await tester.runAsync(openTestDatabase))!;
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(database),
      clockProvider.overrideWithValue(clock ?? () => now ?? testNow),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  if (seed != null) await tester.runAsync(() => seed(container));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const DailyThachApp(),
    ),
  );
  if (location != '/') container.read(routerProvider).go(location);
  await tester.settle();
  return container;
}

bool _fontsLoaded = false;

/// Sans la vraie police, chaque lettre est un carré et les largeurs mesurées
/// dans les tests n'ont rien à voir avec celles du téléphone.
Future<void> _loadFonts() async {
  if (_fontsLoaded) return;
  final loader = FontLoader('Geist');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Geist-$weight.ttf'));
  }
  await loader.load();
  _fontsLoaded = true;
}

extension SettleTester on WidgetTester {
  /// Laisse la base répondre, puis attend la fin des animations.
  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await runAsync(() => Future<void>.delayed(Duration.zero));
      await pumpAndSettle();
    }
  }

  Future<void> tapAndSettle(Finder finder) async {
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await settle();
  }

  /// Remplit le champ dont le libellé est [label].
  Future<void> fill(String label, String text) async {
    await enterText(
      find.descendant(
        of: find.ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == 'AppTextField',
          ),
        ),
        matching: find.byType(TextField),
      ),
      text,
    );
    await pump();
  }
}
