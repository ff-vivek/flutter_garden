import 'package:flutter/material.dart';

/// Shared layout constants for the garden grid so background and overlays align
class GardenLayout {
  static const int rows = 5;
  static const int cols = 6;
  static const double cellPadding = 8.0;
  static const Radius boardRadius = Radius.circular(24);
  static const Radius cellRadius = Radius.circular(12);
}

class GardenPainter extends CustomPainter {
  final ColorScheme cs;
  GardenPainter(this.cs);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = cs.primaryContainer.withValues(alpha: 0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, GardenLayout.boardRadius),
      bg,
    );

    // Simple plot rows
    final plotPaint = Paint()..color = cs.primary.withValues(alpha: 0.15);
    const rows = GardenLayout.rows;
    const cols = GardenLayout.cols;
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final rect = Rect.fromLTWH(
          c * cellW + GardenLayout.cellPadding,
          r * cellH + GardenLayout.cellPadding,
          cellW - GardenLayout.cellPadding * 2,
          cellH - GardenLayout.cellPadding * 2,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, GardenLayout.cellRadius),
          plotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
