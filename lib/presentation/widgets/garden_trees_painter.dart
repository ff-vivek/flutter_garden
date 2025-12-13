import 'package:flutter/material.dart';
import 'package:flutter_garden/models/game_event.dart';
import 'package:flutter_garden/presentation/widgets/garden_painter.dart';

/// Painter that renders planted trees onto the garden grid using the
/// same layout as GardenPainter so cells align perfectly.
class GardenTreesPainter extends CustomPainter {
  final List<GameEvent> events;
  final ColorScheme cs;

  GardenTreesPainter({required this.events, required this.cs});

  @override
  void paint(Canvas canvas, Size size) {
    const rows = GardenLayout.rows;
    const cols = GardenLayout.cols;
    final cellW = size.width / cols;
    final cellH = size.height / rows;

    // We only show up to total cells (row-major). Older events scroll off.
    final maxItems = rows * cols;
    final toDraw = events.length > maxItems
        ? events.sublist(events.length - maxItems)
        : events;

    for (int i = 0; i < toDraw.length; i++) {
      final e = toDraw[i];
      final index = i; // newest at end
      final r = index ~/ cols;
      final c = index % cols;

      final rect = Rect.fromLTWH(
        c * cellW + GardenLayout.cellPadding,
        r * cellH + GardenLayout.cellPadding,
        cellW - GardenLayout.cellPadding * 2,
        cellH - GardenLayout.cellPadding * 2,
      );

      // Draw a filled circle at the cell center with color per tree type
      final center = rect.center;
      final radius = (rect.shortestSide) * 0.25;
      final fill = Paint()..color = _colorForType(e.type).withValues(alpha: 0.9);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = cs.onSurface.withValues(alpha: 0.15);

      canvas.drawCircle(center, radius, fill);
      canvas.drawCircle(center, radius, stroke);

      // Tiny leaf marker to hint type
      final leafRadius = radius * 0.35;
      final leafOffset = Offset(radius * 0.6, -radius * 0.6);
      final leafPaint = Paint()..color = cs.onPrimaryContainer.withValues(alpha: 0.8);
      canvas.drawCircle(center + leafOffset, leafRadius, leafPaint);
    }
  }

  Color _colorForType(TreeType type) {
    switch (type) {
      case TreeType.widget:
        return cs.primary;
      case TreeType.element:
        return cs.tertiary;
      case TreeType.render:
        return cs.secondary;
    }
  }

  @override
  bool shouldRepaint(covariant GardenTreesPainter oldDelegate) {
    // Repaint whenever event list length or reference changes
    return oldDelegate.events.length != events.length ||
        oldDelegate.events != events ||
        oldDelegate.cs != cs;
  }
}
