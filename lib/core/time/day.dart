import 'package:intl/intl.dart';

/// Un jour du calendrier, sans heure ni fuseau.
///
/// `DateTime` en heure locale est piégeux pour compter des jours : lors du
/// passage à l'heure d'été, une journée dure 23 h. Ce type s'appuie sur l'UTC
/// en interne, où chaque journée dure exactement 24 h.
class Day implements Comparable<Day> {
  Day(int year, int month, int day) : _utc = DateTime.utc(year, month, day);

  Day.fromDateTime(DateTime date) : this(date.year, date.month, date.day);

  const Day._(this._utc);

  /// Lit le format `2026-12-16`, celui utilisé en base.
  factory Day.parse(String iso) => Day.fromDateTime(DateTime.parse(iso));

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// 1 pour lundi, 7 pour dimanche.
  int get weekday => _utc.weekday;

  Day addDays(int count) => Day._(_utc.add(Duration(days: count)));

  /// Ajoute des mois. Si le mois d'arrivée est trop court, prend son dernier
  /// jour : le 31 janvier plus un mois donne le 28 ou le 29 février.
  Day addMonths(int count) => Month.of(this).add(count).dayAt(day);

  int differenceInDays(Day other) => _utc.difference(other._utc).inDays;

  bool isBefore(Day other) => _utc.isBefore(other._utc);
  bool isAfter(Day other) => _utc.isAfter(other._utc);

  /// Pour les widgets Flutter qui attendent un `DateTime` local.
  DateTime toDateTime() => DateTime(year, month, day);

  String toIso() => _utc.toIso8601String().substring(0, 10);

  /// « mercredi 16 décembre », et « mardi 1er décembre » le premier du mois.
  String get longLabel =>
      '${DateFormat('EEEE', 'fr_FR').format(_utc)} $dayMonthLabel';

  /// « 16 décembre ».
  String get dayMonthLabel =>
      '${day == 1 ? '1er' : day} ${DateFormat('MMMM', 'fr_FR').format(_utc)}';

  /// « 16 déc. 2026 ».
  String get shortLabel => DateFormat('d MMM y', 'fr_FR').format(_utc);

  /// « Aujourd'hui », « Hier », « Demain », ou la date complète.
  String relativeLabel(Day today) => switch (differenceInDays(today)) {
    0 => 'Aujourd’hui',
    -1 => 'Hier',
    1 => 'Demain',
    _ =>
      year == today.year
          ? longLabel.capitalized
          : '${longLabel.capitalized} $year',
  };

  @override
  int compareTo(Day other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is Day && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => toIso();
}

/// Un mois du calendrier.
class Month implements Comparable<Month> {
  const Month(this.year, this.month) : assert(month >= 1 && month <= 12);

  Month.of(Day day) : this(day.year, day.month);

  factory Month._fromIndex(int index) => Month(index ~/ 12, index % 12 + 1);

  /// Lit le format `2026-12`.
  factory Month.parse(String iso) {
    final parts = iso.split('-');
    return Month(int.parse(parts[0]), int.parse(parts[1]));
  }

  final int year;
  final int month;

  int get _index => year * 12 + month - 1;

  int get length => DateTime.utc(year, month + 1, 0).day;
  Day get firstDay => Day(year, month, 1);
  Day get lastDay => Day(year, month, length);

  /// Le jour demandé, ramené au dernier jour si le mois est trop court.
  Day dayAt(int day) => Day(year, month, day > length ? length : day);

  Month add(int count) => Month._fromIndex(_index + count);
  int differenceInMonths(Month other) => _index - other._index;
  bool contains(Day day) => day.year == year && day.month == month;

  String toIso() => '$year-${month.toString().padLeft(2, '0')}';

  /// « Décembre 2026 ».
  String get label =>
      DateFormat('MMMM y', 'fr_FR').format(DateTime(year, month)).capitalized;

  /// « décembre ».
  String get name => DateFormat('MMMM', 'fr_FR').format(DateTime(year, month));

  /// « Déc. ».
  String get shortName =>
      DateFormat('MMM', 'fr_FR').format(DateTime(year, month)).capitalized;

  @override
  int compareTo(Month other) => _index.compareTo(other._index);

  @override
  bool operator ==(Object other) => other is Month && other._index == _index;

  @override
  int get hashCode => _index;

  @override
  String toString() => toIso();
}

extension Capitalize on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
