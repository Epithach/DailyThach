import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'day.dart';

/// Horloge de l'application, remplacée par une date fixe dans les tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Le jour courant. Se met à jour à minuit, et au retour dans l'application :
/// iOS suspend les minuteurs quand elle est en arrière-plan.
final todayProvider = NotifierProvider<TodayNotifier, Day>(TodayNotifier.new);

class TodayNotifier extends Notifier<Day> {
  Timer? _midnight;

  @override
  Day build() {
    final lifecycle = AppLifecycleListener(onResume: _refresh);
    ref.onDispose(() {
      lifecycle.dispose();
      _midnight?.cancel();
    });
    _schedule();
    return _read();
  }

  Day _read() => Day.fromDateTime(ref.read(clockProvider)());

  void _refresh() {
    state = _read();
    _schedule();
  }

  void _schedule() {
    _midnight?.cancel();
    final now = ref.read(clockProvider)();
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(
      nextDay.difference(now) + const Duration(seconds: 1),
      _refresh,
    );
  }
}
