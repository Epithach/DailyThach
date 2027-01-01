import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

const _duration = Duration(milliseconds: 500);

/// Barre de progression fine. [value] est ramenée entre 0 et 1.
class ThinProgressBar extends StatelessWidget {
  const ThinProgressBar({required this.value, this.color, super.key});

  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: target),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : _duration,
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) => LinearProgressIndicator(
        value: animated,
        minHeight: 3,
        borderRadius: BorderRadius.circular(2),
        color: color ?? context.colors.accent,
        backgroundColor: context.colors.line,
        semanticsValue: '${(target * 100).round()} %',
      ),
    );
  }
}

/// Anneau de progression avec un contenu au centre.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    required this.value,
    required this.child,
    this.size = 60,
    super.key,
  });

  final double value;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    final colors = context.colors;
    return Semantics(
      value: '${(target * 100).round()} %',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: target),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : _duration,
        curve: Curves.easeOutCubic,
        builder: (context, animated, child) => CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(animated, colors.ink, colors.line),
          child: child,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.color, this.track);

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * value,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}
