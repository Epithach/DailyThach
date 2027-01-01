// Les masses sont des grammes entiers, comme les montants sont des centimes.

/// Lit « 72,4 » ou « 22.5 » en grammes. Renvoie `null` si ce n'est pas un
/// nombre, s'il a plus de [maxDecimals] décimales ou s'il dépasse 999 kg.
int? parseKilos(String input, {int maxDecimals = 2}) {
  final match = RegExp(r'^(\d{1,3})(?:[.,](\d*))?$').firstMatch(input.trim());
  final decimals = match?[2] ?? '';
  if (match == null || decimals.length > maxDecimals) return null;
  return int.parse(match[1]!) * 1000 + int.parse(decimals.padRight(3, '0'));
}

/// « 40 », « 22,5 » : les zéros inutiles disparaissent.
String gramsToInput(int grams) {
  final decimals = (grams % 1000)
      .toString()
      .padLeft(3, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return decimals.isEmpty ? '${grams ~/ 1000}' : '${grams ~/ 1000},$decimals';
}
