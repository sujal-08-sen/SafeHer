import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The SafeHer mark: a red shield holding a white protection (female)
/// symbol, drawn with paths so it stays sharp at every size.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40, this.showShadow = false});

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFF6B7E), AppColors.red, AppColors.deepRed],
        ),
        boxShadow: showShadow
            ? <BoxShadow>[
                BoxShadow(
                  color: AppColors.red.withOpacity(0.35),
                  blurRadius: size * 0.4,
                  offset: Offset(0, size * 0.14),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.18),
        child: CustomPaint(painter: _ShieldPainter()),
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path shield = Path()
      ..moveTo(w * 0.06, h * 0.16)
      ..lineTo(w * 0.5, h * 0.03)
      ..lineTo(w * 0.94, h * 0.16)
      ..lineTo(w * 0.94, h * 0.52)
      ..cubicTo(w * 0.94, h * 0.78, w * 0.74, h * 0.93, w * 0.5, h * 0.99)
      ..cubicTo(w * 0.26, h * 0.93, w * 0.06, h * 0.78, w * 0.06, h * 0.52)
      ..close();

    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );

    // Protection (female) symbol punched out of the shield.
    final Paint stroke = Paint()
      ..color = AppColors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset(w * 0.5, h * 0.34), w * 0.145, stroke);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.485), Offset(w * 0.5, h * 0.78), stroke);
    canvas.drawLine(
        Offset(w * 0.38, h * 0.66), Offset(w * 0.62, h * 0.66), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
