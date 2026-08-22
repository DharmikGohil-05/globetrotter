import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';

class GlobeTrotterLogo extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final Color? color;
  final bool showText;
  final bool horizontal;

  const GlobeTrotterLogo({
    Key? key,
    this.iconSize = 36,
    this.fontSize = 20,
    this.color,
    this.showText = true,
    this.horizontal = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.deepForest;

    Widget logoIcon = SizedBox(
      width: iconSize,
      height: iconSize,
      child: CustomPaint(
        painter: _LogoPainter(color: activeColor),
      ),
    );

    if (!showText) return logoIcon;

    Widget textColumn = Column(
      crossAxisAlignment: horizontal ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'GLOBETROTTER',
            style: AppStyles.bodySans(
              fontSize: horizontal ? fontSize * 0.9 : fontSize,
              fontWeight: FontWeight.w900,
              color: activeColor,
              letterSpacing: horizontal ? 0.5 : 4.0,
            ),
            maxLines: 1,
          ),
        ),
        const SizedBox(height: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'CURATED JOURNEYS',
            style: AppStyles.bodySans(
              fontSize: fontSize * 0.35,
              fontWeight: FontWeight.w700,
              color: activeColor.withValues(alpha: 0.6),
              letterSpacing: horizontal ? 0.2 : 1.5,
            ),
            maxLines: 1,
          ),
        ),
      ],
    );

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          logoIcon,
          const SizedBox(width: 10),
          Flexible(
            child: textColumn,
          ),
        ],
      );
    } else {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          logoIcon,
          const SizedBox(height: 14),
          textColumn,
        ],
      );
    }
  }
}

class _LogoPainter extends CustomPainter {
  final Color color;

  _LogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.05
      ..strokeCap = StrokeCap.round;

    final gridPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.035;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.38;

    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      gridPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi * 0.5,
      pi,
      false,
      gridPaint,
    );

    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -pi * 0.2, pi * 1.45, false, paint);

    canvas.drawLine(
      Offset(center.dx + radius * 0.65, center.dy),
      Offset(center.dx + radius * 0.15, center.dy),
      paint,
    );

    canvas.drawLine(
      Offset(center.dx + radius * 0.65, center.dy),
      Offset(center.dx + radius * 0.65, center.dy + radius * 0.35),
      paint,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    
    canvas.save();
    canvas.rotate(-pi / 6);
    final orbitPaint1 = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: radius * 2.3, height: radius * 0.4),
      orbitPaint1,
    );
    
    final voyagerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(radius * 1.15, 0),
      size.width * 0.065,
      voyagerPaint,
    );
    canvas.restore();

    canvas.save();
    canvas.rotate(pi / 4);
    final orbitPaint2 = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: radius * 2.1, height: radius * 0.35),
      orbitPaint2,
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
