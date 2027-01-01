import 'package:dailythach/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

/// Remplace les espaces insécables, invisibles dans un test.
String plain(String text) => text.replaceAll(RegExp('[\u00A0\u202F]'), ' ');

void main() {
  test('affiche les montants à la française', () {
    expect(plain(formatEuros(107990)), '1 079,90 €');
    expect(plain(formatEuros(0)), '0 €');
    expect(plain(formatEuros(-640)), '−6,40 €');
    expect(plain(formatEuros(640, withSign: true)), '+6,40 €');
    expect(plain(formatEurosShort(30000)), '300 €');
    expect(plain(formatEurosShort(30050)), '300,50 €');
  });

  test('lit les saisies courantes', () {
    expect(parseEuros('38,50'), 3850);
    expect(parseEuros('12.5'), 1250);
    expect(parseEuros('1 200 €'), 120000);
    expect(parseEuros('7,'), 700);
  });

  test('refuse ce qui n’est pas un montant', () {
    for (final input in ['', 'abc', '-5', '1,234', '1,2,3', '99999999999999']) {
      expect(parseEuros(input), isNull, reason: input);
    }
  });

  test('relit le texte placé dans un champ', () {
    for (final cents in [5, 640, 30000, 123456]) {
      expect(parseEuros(centsToInput(cents)), cents);
    }
  });
}
