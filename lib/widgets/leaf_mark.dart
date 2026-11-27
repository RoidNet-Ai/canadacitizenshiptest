import 'package:material_ui/material_ui.dart';

/// Right half of a stylised 11-point maple leaf, tip at y = -1 (y grows down).
/// Mirrored to draw the whole leaf. Shared with tools/make_icon.py.
const _half = <Offset>[
  Offset(0.0, -1.0),
  Offset(0.13, -0.70),
  Offset(0.27, -0.76),
  Offset(0.24, -0.44),
  Offset(0.50, -0.60),
  Offset(0.57, -0.50),
  Offset(0.72, -0.55),
  Offset(0.62, -0.22),
  Offset(0.93, -0.20),
  Offset(0.80, 0.02),
  Offset(0.90, 0.14),
  Offset(0.52, 0.22),
  Offset(0.46, 0.34),
  Offset(0.10, 0.28),
  Offset(0.07, 0.66),
  Offset(0.0, 0.66),
];

Path mapleLeafPath(Offset center, double scale) {
  Offset at(Offset p, {bool mirror = false}) => Offset(
    center.dx + (mirror ? -p.dx : p.dx) * scale,
    center.dy + p.dy * scale,
  );
  final path = Path()..moveTo(at(_half.first).dx, at(_half.first).dy);
  for (final p in _half.skip(1)) {
    final o = at(p);
    path.lineTo(o.dx, o.dy);
  }
  for (final p in _half.sublist(1, _half.length - 1).reversed) {
    final o = at(p, mirror: true);
    path.lineTo(o.dx, o.dy);
  }
  return path..close();
}

/// The maple leaf brand mark, drawn in code so it scales and tints freely.
class LeafMark extends StatelessWidget {
  const LeafMark({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LeafPainter(color));
}

class _LeafPainter extends CustomPainter {
  _LeafPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = mapleLeafPath(
      size.center(Offset.zero).translate(0, size.height * 0.02),
      size.width * 0.5,
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LeafPainter old) => old.color != color;
}
