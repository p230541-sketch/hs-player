import 'dart:math';
import 'package:flutter/material.dart';

class CoverArt extends StatelessWidget {
  final List<Color> colors;
  final double size;
  final double radius;
  final IconData? icon;
  final int seed;

  const CoverArt({
    super.key,
    required this.colors,
    this.size = 160,
    this.radius = 12,
    this.icon,
    this.seed = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          painter: _AbstractArtPainter(seed: seed, accent: colors.last),
          child: icon != null
              ? Center(
                  child: Icon(
                    icon,
                    size: size * 0.42,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _AbstractArtPainter extends CustomPainter {
  final int seed;
  final Color accent;

  _AbstractArtPainter({required this.seed, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed + 13);
    final shapes = 3 + rng.nextInt(2);
    for (int i = 0; i < shapes; i++) {
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.06 + rng.nextDouble() * 0.14)
        ..style = PaintingStyle.fill;

      final shapeType = rng.nextInt(3);
      final cx = rng.nextDouble() * size.width;
      final cy = rng.nextDouble() * size.height;
      final r = size.width * (0.18 + rng.nextDouble() * 0.32);

      if (shapeType == 0) {
        canvas.drawCircle(Offset(cx, cy), r, paint);
      } else if (shapeType == 1) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, cy),
              width: r * 1.4,
              height: r,
            ),
            Radius.circular(r * 0.3),
          ),
          paint,
        );
      } else {
        final path = Path()
          ..moveTo(cx, cy - r * 0.5)
          ..quadraticBezierTo(cx + r, cy, cx, cy + r * 0.6)
          ..quadraticBezierTo(cx - r, cy, cx, cy - r * 0.5)
          ..close();
        canvas.drawPath(path, paint);
      }
    }

    final highlight = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.25, size.height * 0.2),
          radius: size.width * 0.7,
        ),
      );
    canvas.drawRect(Offset.zero & size, highlight);

    final shadow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.18),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, shadow);
  }

  @override
  bool shouldRepaint(covariant _AbstractArtPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
