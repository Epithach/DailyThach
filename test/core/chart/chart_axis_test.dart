import 'package:dailythach/core/chart/chart_axis.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('l’échelle a des graduations rondes et contient les valeurs', () {
    expect(niceAxis(0, 1920), (min: 0, max: 2000, step: 500));
    expect(niceAxis(-130, 480), (min: -200, max: 600, step: 200));
    final weight = niceAxis(71.8, 73.1);
    expect(weight.step, .5);
    expect(weight.min, 71.5);
    expect(weight.max, 73.5);
  });

  test('une valeur unique garde une échelle utilisable', () {
    expect(niceAxis(5, 5), (min: 5, max: 6, step: 1));
  });
}
