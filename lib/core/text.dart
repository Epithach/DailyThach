import 'package:intl/intl.dart';

final _integer = NumberFormat.decimalPattern('fr_FR');

/// Remplace l'espace fine des nombres par une espace insécable normale : la
/// police Geist dessine la première si étroite que 5 240 se lit 5240.
String widenSpaces(String number) => number.replaceAll('\u202F', '\u00A0');

/// « 8 000 ».
String formatInt(int value) => widenSpaces(_integer.format(value));

/// Accorde un nom avec un nombre : « 1 tâche », « 3 tâches ».
/// En français, zéro et un sont au singulier.
String countLabel(int count, String singular, [String? plural]) =>
    '${formatInt(count)} ${count < 2 ? singular : plural ?? '${singular}s'}';
