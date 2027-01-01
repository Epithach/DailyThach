import 'dart:math' as math;

/// Échelle verticale d'un graphique, avec des graduations rondes.
typedef ChartAxis = ({double min, double max, double step});

/// Choisit une échelle lisible (pas de 1, 2 ou 5 fois une puissance de dix)
/// qui contient [low] et [high] en [intervals] graduations environ.
ChartAxis niceAxis(double low, double high, {int intervals = 4}) {
  final range = high - low;
  final rough = range <= 0 ? 1.0 : range / intervals;
  final magnitude = math
      .pow(10, (math.log(rough) / math.ln10).floor())
      .toDouble();
  final step = [1, 2, 5, 10]
      .map((factor) => factor * magnitude)
      .firstWhere((step) => step >= rough * .999);
  final min = (low / step).floor() * step;
  var max = (high / step).ceil() * step;
  if (max <= min) max = min + step;
  return (min: min, max: max, step: step);
}
