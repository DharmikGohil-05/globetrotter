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
        Text(
          'GLOBETROTTER',
          style: AppStyles.bodySans(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: activeColor,
            letterSpacing: 3.0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'c u r a t e d   j o u r n e y s',
          style: AppStyles.titleSerif(
            fontSize: fontSize * 0.45,
            fontWeight: FontWeight.w400,
            color: activeColor.withOpacity(0.7),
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
          const SizedBox(width: 14),
          textColumn,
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
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round;

    final gridPaint = Paint()
      ..color = color.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.38;

    // 1. Draw Globe Grid Lines inside (Equator & Meridian curves)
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

    // 2. Draw Geometric G shape (Circle Arc + Crossbar + Riser)
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    
    // G outer curve (from top right 315 deg to bottom right 45 deg, sweeping 270 deg)
    canvas.drawArc(rect, -pi * 0.25, pi * 1.5, false, paint);

    // G horizontal crossbar cut-in
    canvas.drawLine(
      Offset(center.dx + radius * 0.7, center.dy),
      Offset(center.dx + radius * 0.15, center.dy),
      paint,
    );

    // G vertical riser connecting curve end to crossbar
    canvas.drawLine(
      Offset(center.dx + radius * 0.7, center.dy),
      Offset(center.dx + radius * 0.7, center.dy + radius * 0.4),
      paint,
    );

    // 3. Draw Tilted Journey Orbit & Voyager Dot
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-pi / 6); // -30 degrees tilt

    final orbitPaint = Paint()
      ..color = color.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04;

    final solidPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Orbit ellipse path
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: radius * 2.3, height: radius * 0.45),
      orbitPaint,
    );

    // Voyager dot representing traveler movement
    canvas.drawCircle(
      Offset(radius * 1.15, 0),
      size.width * 0.08,
      solidPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
