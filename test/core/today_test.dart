import 'package:dailythach/core/time/day.dart';
import 'package:dailythach/core/time/today.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('change de jour à minuit', (tester) async {
    var now = DateTime(2026, 12, 16, 23, 59);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);
    container.listen(todayProvider, (_, _) {});
    expect(container.read(todayProvider), Day(2026, 12, 16));

    now = DateTime(2026, 12, 17, 0, 0, 2);
    await tester.pump(const Duration(minutes: 1, seconds: 2));

    expect(container.read(todayProvider), Day(2026, 12, 17));
    container.dispose();
  });
}
