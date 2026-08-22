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
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // Draw Outer Circle (Globe Boundary)
    canvas.drawCircle(center, radius, paint);

    // Draw Horizontal Equator line
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      paint,
    );

    // Draw Vertical Prime Meridian line
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      paint,
    );

    // Draw Curved Latitude line (Top curve)
    final pathLatitude = Path();
    pathLatitude.moveTo(center.dx - radius * 0.86, center.dy - radius * 0.5);
    pathLatitude.quadraticBezierTo(
      center.dx,
      center.dy - radius * 0.1,
      center.dx + radius * 0.86,
      center.dy - radius * 0.5,
    );
    canvas.drawPath(pathLatitude, paint);

    // Draw Curved Meridian line (Left curve)
    final pathMeridian = Path();
    pathMeridian.moveTo(center.dx - radius * 0.5, center.dy - radius * 0.86);
    pathMeridian.quadraticBezierTo(
      center.dx - radius * 0.1,
      center.dy,
      center.dx - radius * 0.5,
      center.dy + radius * 0.86,
    );
    canvas.drawPath(pathMeridian, paint);

    // Draw stylized Compass Pointer (Solid Triangle overlay in top right corner)
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
      
    final compassPath = Path();
    compassPath.moveTo(center.dx + radius * 0.3, center.dy - radius * 0.3);
    compassPath.lineTo(center.dx + radius * 0.9, center.dy - radius * 0.9);
    compassPath.lineTo(center.dx + radius * 0.7, center.dy - radius * 0.1);
    compassPath.close();
    canvas.drawPath(compassPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
