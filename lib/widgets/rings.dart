import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A circular progress ring with optional child in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    this.stroke = 8,
    this.color,
    this.track,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color? color;
  final Color? track;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          value.clamp(0, 1),
          stroke,
          color ?? scheme.primary,
          track ?? scheme.outlineVariant,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.color, this.track);

  final double value;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, 0, 2 * pi, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(arc, -pi / 2, 2 * pi * value, false, base..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Half-circle gauge used for the readiness score.
class Gauge extends StatelessWidget {
  const Gauge({
    super.key,
    required this.value,
    required this.width,
    required this.color,
    required this.track,
    this.child,
  });

  final double value;
  final double width;
  final Color color;
  final Color track;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width / 2 + 12,
    child: CustomPaint(
      painter: _GaugePainter(value.clamp(0, 1), color, track),
      child: Align(alignment: Alignment.bottomCenter, child: child),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value, this.color, this.track);

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.width - stroke,
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, pi, pi, false, p..color = track);
    if (value > 0) {
      canvas.drawArc(rect, pi, pi * value, false, p..color = color);
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value || old.color != color || old.track != track;
}
