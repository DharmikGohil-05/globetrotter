import 'dart:math';
import 'package:flutter/material.dart';

class BudgetChartPainter extends CustomPainter {
  final Map<String, double> categoryCosts;
  final List<Color> colors;

  BudgetChartPainter({
    required this.categoryCosts,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double total = categoryCosts.values.fold(0, (sum, val) => sum + val);
    
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.18
      ..strokeCap = StrokeCap.round; // Luxurious rounded segment caps

    final Rect rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - paint.strokeWidth) / 2,
    );

    if (total == 0) {
      // Paint single neutral grey circle if no expenses
      paint.color = Colors.grey.withOpacity(0.15);
      canvas.drawArc(rect, 0, 2 * pi, false, paint);
      return;
    }

    double startAngle = -pi / 2; // Start at the top vertical axis
    int colorIndex = 0;

    categoryCosts.forEach((category, cost) {
      if (cost > 0) {
        final double sweepAngle = (cost / total) * 2 * pi;
        
        paint.color = colors[colorIndex % colors.length];
        
        // Draw the segment arc
        // Leave a very tiny gap (e.g., 0.05 rads) between segments to look extremely polished
        canvas.drawArc(
          rect,
          startAngle + 0.03,
          sweepAngle - 0.06,
          false,
          paint,
        );
        
        startAngle += sweepAngle;
      }
      colorIndex++;
    });
  }

  @override
  bool shouldRepaint(covariant BudgetChartPainter oldDelegate) {
    return oldDelegate.categoryCosts != categoryCosts || oldDelegate.colors != colors;
  }
}
