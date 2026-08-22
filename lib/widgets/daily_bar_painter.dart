import 'package:flutter/material.dart';

class DailyBarPainter extends CustomPainter {
  final List<double> dailyCosts;
  final double limitThreshold;
  final Color barColor;
  final Color alertColor;
  final Color limitLineColor;

  DailyBarPainter({
    required this.dailyCosts,
    required this.limitThreshold,
    required this.barColor,
    required this.alertColor,
    required this.limitLineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dailyCosts.isEmpty) return;

    final double maxVal = dailyCosts.fold(limitThreshold, (max, val) => val > max ? val : max);
    final double scaleY = maxVal > 0 ? size.height / (maxVal * 1.15) : 1.0;

    final int numBars = dailyCosts.length;
    final double spacing = size.width * 0.04;
    final double barWidth = (size.width - (spacing * (numBars + 1))) / numBars;

    final Paint paint = Paint()..style = PaintingStyle.fill;
    
    // 1. Draw Bars
    for (int i = 0; i < numBars; i++) {
      final double cost = dailyCosts[i];
      final double barHeight = cost * scaleY;
      
      final double left = spacing + (i * (barWidth + spacing));
      final double top = size.height - barHeight;
      final double right = left + barWidth;
      final double bottom = size.height;

      final rrect = RRect.fromRectAndCorners(
        Rect.fromLTRB(left, top, right, bottom),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );

      // Color selection based on budget limit breach
      paint.color = cost > limitThreshold ? alertColor : barColor;
      canvas.drawRRect(rrect, paint);

      // Draw Day index text below bar if space permits
      final textPainter = TextPainter(
        text: TextSpan(
          text: 'D${i + 1}',
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade600,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(left + (barWidth - textPainter.width) / 2, size.height + 4),
      );
    }

    // 2. Draw Dashed Budget Limit Line
    final double limitY = size.height - (limitThreshold * scaleY);
    final Paint linePaint = Paint()
      ..color = limitLineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const double dashWidth = 5.0;
    const double dashSpace = 3.0;
    double currentX = 0;

    while (currentX < size.width) {
      canvas.drawLine(
        Offset(currentX, limitY),
        Offset(currentX + dashWidth, limitY),
        linePaint,
      );
      currentX += dashWidth + dashSpace;
    }

    // Label for Budget Limit
    final limitTextPainter = TextPainter(
      text: TextSpan(
        text: 'Limit \$${limitThreshold.toStringAsFixed(0)}',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: limitLineColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    limitTextPainter.layout();
    limitTextPainter.paint(
      canvas,
      Offset(size.width - limitTextPainter.width - 4, limitY - 14),
    );
  }

  @override
  bool shouldRepaint(covariant DailyBarPainter oldDelegate) {
    return oldDelegate.dailyCosts != dailyCosts ||
        oldDelegate.limitThreshold != limitThreshold ||
        oldDelegate.barColor != barColor ||
        oldDelegate.alertColor != alertColor;
  }
}
