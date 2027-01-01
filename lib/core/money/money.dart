import 'package:intl/intl.dart';

/// Les montants sont des centimes entiers dans toute l'application. Un `double`
/// ne sait pas représenter 0,10 exactement, et les sommes finiraient fausses.
final _format = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _integer = NumberFormat.decimalPattern('fr_FR');

/// « 1 079,90 € ». Zéro s'écrit « 0 € ».
String formatEuros(int cents, {bool withSign = false}) {
  if (cents == 0) return '0\u00A0€';
  final text = _format.format(cents.abs() / 100);
  if (cents < 0) return '−$text';
  return withSign ? '+$text' : text;
}

/// Comme [formatEuros], sans les centimes quand le compte est rond : « 300 € ».
String formatEurosShort(int cents) => cents % 100 == 0
    ? '${cents < 0 ? '−' : ''}${_integer.format(cents.abs() ~/ 100)}\u00A0€'
    : formatEuros(cents);

/// Texte à placer dans un champ de saisie : « 38,50 ».
String centsToInput(int cents) => cents % 100 == 0
    ? '${cents ~/ 100}'
    : '${cents ~/ 100},${(cents % 100).toString().padLeft(2, '0')}';

/// Montant maximal accepté : un milliard d'euros.
const maxAmountCents = 100000000000;

/// Lit une saisie (« 38,50 », « 1 200 », « 12.5 € ») en centimes.
/// Renvoie `null` si elle n'est pas un montant valide.
int? parseEuros(String input) {
  final cleaned = input.replaceAll(RegExp(r'[\s\u00A0\u202F€]'), '');
  final match = RegExp(r'^(\d+)(?:[.,](\d{0,2}))?$').firstMatch(cleaned);
  if (match == null) return null;
  final euros = int.tryParse(match[1]!);
  if (euros == null || euros > maxAmountCents ~/ 100) return null;
  final decimals = (match[2] ?? '').padRight(2, '0');
  return euros * 100 + int.parse(decimals);
}
