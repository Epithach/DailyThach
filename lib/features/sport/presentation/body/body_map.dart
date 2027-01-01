import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/muscle.dart';
import '../../domain/muscle_load.dart';
import 'body_shapes.dart';
import 'svg_path.dart';

extension LoadLevelColor on LoadLevel {
  /// Identiques en clair et en sombre : la légende les nomme toujours.
  Color get color => switch (this) {
    LoadLevel.low => const Color(0xFF5BB574),
    LoadLevel.moderate => const Color(0xFFF0C53A),
    LoadLevel.high => const Color(0xFFF08A3C),
    LoadLevel.veryHigh => const Color(0xFFDC3F3A),
  };
}

/// Une zone du dessin : un muscle, vu de face ou de dos, des deux côtés.
typedef _Zone = ({Muscle muscle, Path path});

/// Géométrie du dessin, calculée une seule fois.
abstract final class _Body {
  /// Cadre du dessin dans la maquette.
  static const frame = Rect.fromLTWH(0, 4, 330, 430);
  static const _front = Offset(82, 0);
  static const _back = Offset(248, 0);

  static final silhouettes = [
    for (final center in [_front, _back])
      Path()
        ..addOval(
          Rect.fromCenter(
            center: center.translate(0, 30),
            width: 32,
            height: 42,
          ),
        )
        ..addPath(_bothSides([bodyOutline]), center),
  ];

  static final List<_Zone> zones = [
    for (final (center, muscles) in [
      (_front, frontMuscles),
      (_back, backMuscles),
    ])
      for (final MapEntry(key: muscle, value: shapes) in muscles.entries)
        (muscle: muscle, path: _bothSides(shapes).shift(center)),
  ];

  static Path _bothSides(List<String> shapes) {
    final right = Path();
    for (final shape in shapes) {
      right.addPath(parseSvgPath(shape), Offset.zero);
    }
    final mirror = Matrix4.diagonal3Values(-1, 1, 1).storage;
    return Path()
      ..addPath(right, Offset.zero)
      ..addPath(right.transform(mirror), Offset.zero);
  }
}

/// Corps de face et de dos, avec les muscles travaillés en couleur.
class BodyMap extends StatelessWidget {
  const BodyMap({required this.loads, this.onMuscleTap, super.key});

  final Map<Muscle, MuscleLoad> loads;

  /// Appelé quand on touche une zone. Sans lui, le dessin n'est pas tactile.
  final ValueChanged<Muscle>? onMuscleTap;

  /// Centre d'une zone sur un dessin de [size], pour les tests.
  @visibleForTesting
  static Offset positionOf(Muscle muscle, Size size) {
    final zone = _Body.zones.firstWhere((zone) => zone.muscle == muscle);
    final bounds = zone.path.getBounds();
    // Le centre tombe entre les deux côtés : on vise le côté droit.
    for (var ratio = .55; ratio < 1; ratio += .01) {
      final point = Offset(
        bounds.left + bounds.width * ratio,
        bounds.center.dy,
      );
      if (zone.path.contains(point)) {
        return (point - _Body.frame.topLeft) * (size.width / _Body.frame.width);
      }
    }
    throw StateError('Zone introuvable : ${muscle.label}');
  }

  void _handleTap(Offset position, double width) {
    final point = position * (_Body.frame.width / width) + _Body.frame.topLeft;
    for (final zone in _Body.zones) {
      if (zone.path.contains(point)) return onMuscleTap!(zone.muscle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final worked = [
      for (final MapEntry(key: muscle, value: load) in loads.entries)
        '${muscle.label} : ${load.level.label.toLowerCase()}',
    ];
    return Semantics(
      image: true,
      label: [
        'Corps de face et de dos',
        if (worked.isEmpty) 'aucun muscle travaillé' else ...worked,
      ].join(', '),
      child: AspectRatio(
        aspectRatio: _Body.frame.width / _Body.frame.height,
        child: LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            behavior: onMuscleTap == null
                ? HitTestBehavior.translucent
                : HitTestBehavior.opaque,
            onTapUp: onMuscleTap == null
                ? null
                : (details) =>
                      _handleTap(details.localPosition, constraints.maxWidth),
            child: CustomPaint(
              painter: _BodyPainter(
                levels: loads.map(
                  (muscle, load) => MapEntry(muscle, load.level),
                ),
                base: colors.bodyBase,
                resting: colors.bodyMuscle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  const _BodyPainter({
    required this.levels,
    required this.base,
    required this.resting,
  });

  final Map<Muscle, LoadLevel> levels;
  final Color base;
  final Color resting;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    canvas
      ..scale(size.width / _Body.frame.width)
      ..translate(-_Body.frame.left, -_Body.frame.top);
    for (final silhouette in _Body.silhouettes) {
      canvas.drawPath(silhouette, paint..color = base);
    }
    for (final zone in _Body.zones) {
      canvas.drawPath(
        zone.path,
        paint..color = levels[zone.muscle]?.color ?? resting,
      );
    }
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.levels != levels || old.base != base || old.resting != resting;
}

/// Légende des quatre couleurs.
class LoadLegend extends StatelessWidget {
  const LoadLegend({super.key});

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (final level in LoadLevel.values)
        Expanded(
          child: Column(
            children: [
              Container(
                height: 5,
                decoration: BoxDecoration(
                  color: level.color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 5),
              Text(level.label, style: AppText.caption),
            ],
          ),
        ),
    ],
  );
}
