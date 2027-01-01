import 'package:intl/intl.dart';

final _integer = NumberFormat.decimalPattern('fr_FR');

/// « 8 000 ».
String formatInt(int value) => _integer.format(value);

/// Accorde un nom avec un nombre : « 1 tâche », « 3 tâches ».
/// En français, zéro et un sont au singulier.
String countLabel(int count, String singular, [String? plural]) =>
    '${formatInt(count)} ${count < 2 ? singular : plural ?? '${singular}s'}';
