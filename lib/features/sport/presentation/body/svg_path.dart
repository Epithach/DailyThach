import 'dart:ui';

/// Lit un tracé SVG limité aux commandes absolues M, L, C et Z, les seules
/// utilisées par le schéma du corps.
Path parseSvgPath(String data) {
  final path = Path();
  final tokens = RegExp(r'[MLCZ]|-?\d*\.?\d+')
      .allMatches(data)
      .map((match) => match[0]!)
      .toList();
  var index = 0;
  var command = '';
  double next() => double.parse(tokens[index++]);

  while (index < tokens.length) {
    if ('MLCZ'.contains(tokens[index])) command = tokens[index++];
    switch (command) {
      case 'M':
        path.moveTo(next(), next());
      case 'L':
        path.lineTo(next(), next());
      case 'C':
        path.cubicTo(next(), next(), next(), next(), next(), next());
      case 'Z':
        path.close();
      default:
        throw FormatException('Tracé SVG invalide', data, index);
    }
  }
  return path;
}
