import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_colors.dart';

class NammaBackground extends StatelessWidget {
  const NammaBackground({super.key, this.showWatermark = false});

  final bool showWatermark;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: CustomPaint(
        painter: _NammaBackgroundPainter(showWatermark: showWatermark),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _NammaBackgroundPainter extends CustomPainter {
  const _NammaBackgroundPainter({required this.showWatermark});

  final bool showWatermark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(AppColors.backgroundBase, BlendMode.src);

    final curvePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.052
      ..color = const Color(0xFFDDEED8).withValues(alpha: 0.48);
    final fineCurvePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.014
      ..color = const Color(0xFFB8D7AA).withValues(alpha: 0.16);

    final upperCurve = Path()
      ..moveTo(size.width * 0.78, -size.height * 0.10)
      ..cubicTo(size.width * 1.02, size.height * 0.10, size.width * 0.96, size.height * 0.28, size.width * 0.68, size.height * 0.40)
      ..cubicTo(size.width * 0.42, size.height * 0.52, size.width * 0.58, size.height * 0.64, size.width * 1.04, size.height * 0.76);
    final lowerCurve = Path()
      ..moveTo(size.width * 1.10, size.height * 0.52)
      ..cubicTo(size.width * 0.76, size.height * 0.62, size.width * 0.82, size.height * 0.84, size.width * 0.40, size.height * 1.10);
    final fineCurve = Path()
      ..moveTo(-size.width * 0.08, size.height * 0.82)
      ..cubicTo(size.width * 0.24, size.height * 0.66, size.width * 0.26, size.height * 0.46, size.width * 0.02, size.height * 0.30);

    canvas.drawPath(upperCurve, curvePaint);
    canvas.drawPath(lowerCurve, curvePaint);
    canvas.drawPath(upperCurve, fineCurvePaint);
    canvas.drawPath(lowerCurve, fineCurvePaint);
    canvas.drawPath(fineCurve, fineCurvePaint);

    if (showWatermark) {
      final watermarkStyle = GoogleFonts.cormorantGaramond(
        fontSize: size.width * 1.34,
        fontWeight: FontWeight.w300,
        color: const Color(0xFFCFE3B8).withValues(alpha: 0.085),
        height: 0.78,
      );
      final leftWatermark = TextPainter(
        text: TextSpan(text: 'N', style: watermarkStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final rightWatermark = TextPainter(
        text: TextSpan(text: 'S', style: watermarkStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      leftWatermark.paint(canvas, Offset(-size.width * 0.12, -size.height * 0.06));
      rightWatermark.paint(canvas, Offset(size.width * 0.48, -size.height * 0.02));
    }
  }

  @override
  bool shouldRepaint(covariant _NammaBackgroundPainter oldDelegate) => oldDelegate.showWatermark != showWatermark;
}
