import 'package:dailythach/core/time/day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  group('Day', () {
    test('compte les jours à travers le changement d’heure', () {
      final beforeChange = Day(2026, 3, 28);
      expect(beforeChange.addDays(2), Day(2026, 3, 30));
      expect(Day(2026, 3, 30).differenceInDays(beforeChange), 2);
    });

    test('ramène le 31 au dernier jour d’un mois court', () {
      expect(Day(2027, 1, 31).addMonths(1), Day(2027, 2, 28));
      expect(Day(2028, 1, 31).addMonths(1), Day(2028, 2, 29));
      expect(Day(2026, 12, 31).addMonths(2), Day(2027, 2, 28));
    });

    test('se convertit en texte et se relit à l’identique', () {
      final day = Day(2026, 1, 5);
      expect(day.toIso(), '2026-01-05');
      expect(Day.parse(day.toIso()), day);
    });

    test('affiche les dates en français', () {
      final today = Day(2026, 12, 16);
      expect(today.longLabel, 'mercredi 16 décembre');
      expect(Day(2026, 12, 1).longLabel, 'mardi 1er décembre');
      expect(today.relativeLabel(today), 'Aujourd’hui');
      expect(today.addDays(-1).relativeLabel(today), 'Hier');
      expect(today.addDays(1).relativeLabel(today), 'Demain');
      expect(today.addDays(-2).relativeLabel(today), 'Lundi 14 décembre');
      expect(Day(2025, 12, 1).relativeLabel(today), 'Lundi 1er décembre 2025');
    });
  });

  group('Month', () {
    test('passe d’une année à l’autre', () {
      expect(const Month(2026, 12).add(1), const Month(2027, 1));
      expect(const Month(2026, 1).add(-1), const Month(2025, 12));
      expect(const Month(2027, 2).differenceInMonths(const Month(2026, 11)), 3);
    });

    test('connaît sa longueur, son nom et ses jours', () {
      expect(const Month(2028, 2).length, 29);
      expect(const Month(2026, 12).label, 'Décembre 2026');
      expect(const Month(2026, 12).contains(Day(2026, 12, 31)), isTrue);
      expect(const Month(2026, 12).contains(Day(2027, 1, 1)), isFalse);
      expect(Month.parse('2026-04'), const Month(2026, 4));
    });
  });
}
