import 'package:dailythach/core/storage/new_id.dart';
import 'package:dailythach/core/text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accorde les noms à la française', () {
    expect(countLabel(0, 'tâche'), '0 tâche');
    expect(countLabel(1, 'tâche'), '1 tâche');
    expect(countLabel(3, 'tâche'), '3 tâches');
    expect(countLabel(2, 'pas', 'pas'), '2 pas');
  });

  test('les identifiants se suivent dans l’ordre de création', () async {
    final first = newId();
    await Future<void>.delayed(const Duration(milliseconds: 2));
    expect(newId().compareTo(first), greaterThan(0));
  });
}
