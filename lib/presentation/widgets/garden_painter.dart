import 'package:flutter/material.dart';

class GardenPainter extends CustomPainter {
  final ColorScheme cs;
  GardenPainter(this.cs);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = cs.primaryContainer.withValues(alpha: 0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)),
      bg,
    );

    // Simple plot rows
    final plotPaint = Paint()..color = cs.primary.withValues(alpha: 0.15);
    const rows = 5;
    const cols = 6;
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final rect = Rect.fromLTWH(c * cellW + 8, r * cellH + 8, cellW - 16, cellH - 16);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12)), plotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
