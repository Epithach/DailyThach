import 'package:flutter_test/flutter_test.dart';

import '../../tool/hooks/protege_branches.dart';

void main() {
  test('refuse un commit direct sur develop ou main', () {
    expect(refusal('git commit -m "x"', 'develop'), isNotNull);
    expect(refusal('git add . && git commit -m "x"', 'main'), isNotNull);
    expect(refusal('git commit -m "x"', 'feature/us-002'), isNull);
  });

  test('refuse un push vers une branche protégée', () {
    expect(refusal('git push', 'develop'), isNotNull);
    expect(refusal('git push origin develop', 'feature/a'), isNotNull);
    expect(refusal('git push origin HEAD:main', 'feature/a'), isNotNull);
    expect(refusal('git push -u origin HEAD', 'develop'), isNotNull);
  });

  test('laisse passer le travail normal', () {
    expect(refusal('git push -u origin feature/a', 'feature/a'), isNull);
    expect(refusal('git push', 'feature/a'), isNull);
    expect(refusal('git log develop', 'develop'), isNull);
    expect(refusal('echo "git commit"', 'develop'), isNull);
  });
}
