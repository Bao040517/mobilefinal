import 'dart:math';
import 'package:flutter/material.dart';

/// CustomPainter that draws wood grain texture.
class WoodPainter extends CustomPainter {
  final Color baseColor;
  final int seed;

  WoodPainter({required this.baseColor, this.seed = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(seed);

    // Base fill
    final basePaint = Paint()..color = baseColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), basePaint);

    // Wood grain lines
    final grainPaint = Paint()
      ..color = baseColor.withValues(alpha: 0.6)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    // Draw subtle grain lines
    for (int i = 0; i < 5; i++) {
      double y = random.nextDouble() * size.height;
      double startX = 0;
      double endX = size.width;

      final path = Path();
      path.moveTo(startX, y);
      for (double x = startX; x < endX; x += size.width / 4) {
        double cy = y + (random.nextDouble() - 0.5) * 3;
        path.lineTo(x, cy);
      }
      path.lineTo(endX, y + (random.nextDouble() - 0.5) * 2);

      canvas.drawPath(path, grainPaint);
    }

    // Subtle highlight on top-left
    final highlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white.withValues(alpha: 0.15), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width * 0.6, size.height * 0.6),
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant WoodPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor || oldDelegate.seed != seed;
  }
}
