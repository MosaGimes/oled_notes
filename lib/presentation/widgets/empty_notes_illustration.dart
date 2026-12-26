import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Custom vector illustration matching the reference empty state:
/// tilted white note paper, teal/cyan pencil, and yellow sparkle stars.
class EmptyNotesIllustration extends StatelessWidget {
  const EmptyNotesIllustration({super.key, this.size = 132});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _EmptyNotesPainter()),
    );
  }
}

class _EmptyNotesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;

    // 1. Subtle soft glow behind the paper
    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(Offset(s * 0.50, s * 0.52), s * 0.34, glowPaint);

    // 2. Tilted white note paper
    canvas.save();
    canvas.translate(s * 0.46, s * 0.52);
    canvas.rotate(-0.18);

    final paperRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.46, height: s * 0.56),
      Radius.circular(s * 0.055),
    );
    final paperShadow = Paint()..color = Colors.black.withValues(alpha: 0.45);
    canvas.drawRRect(paperRect.shift(Offset(s * 0.025, s * 0.035)), paperShadow);

    final paperPaint = Paint()..color = AppColors.illustrationPaper;
    canvas.drawRRect(paperRect, paperPaint);

    // Subtle ruled lines on note paper
    final linePaint = Paint()
      ..color = AppColors.illustrationPaperLine
      ..strokeWidth = s * 0.022
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final y = -s * 0.14 + (i * s * 0.095);
      final endX = i == 3 ? s * 0.04 : s * 0.14;
      canvas.drawLine(Offset(-s * 0.14, y), Offset(endX, y), linePaint);
    }
    canvas.restore();

    // 3. Angled teal/cyan pencil on the right side
    canvas.save();
    canvas.translate(s * 0.68, s * 0.56);
    canvas.rotate(0.55);

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.11, height: s * 0.44),
      Radius.circular(s * 0.015),
    );
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[
          AppColors.illustrationPencilCyan,
          AppColors.illustrationPencilTeal,
        ],
      ).createShader(bodyRect.outerRect);
    canvas.drawRRect(bodyRect, bodyPaint);

    // Eraser cap
    final eraserRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(0, -s * 0.24),
        width: s * 0.11,
        height: s * 0.075,
      ),
      topLeft: Radius.circular(s * 0.03),
      topRight: Radius.circular(s * 0.03),
    );
    canvas.drawRRect(eraserRect, Paint()..color = const Color(0xFFFFAB91));

    // Metallic ferrule band
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(0, -s * 0.19),
        width: s * 0.112,
        height: s * 0.032,
      ),
      Paint()..color = const Color(0xFFCFD8DC),
    );

    // Sharpened wooden cone
    final tipPath = Path()
      ..moveTo(-s * 0.055, s * 0.215)
      ..lineTo(s * 0.055, s * 0.215)
      ..lineTo(0, s * 0.31)
      ..close();
    canvas.drawPath(tipPath, Paint()..color = const Color(0xFFFFE0B2));

    // Graphite tip
    final leadPath = Path()
      ..moveTo(-s * 0.02, s * 0.275)
      ..lineTo(s * 0.02, s * 0.275)
      ..lineTo(0, s * 0.31)
      ..close();
    canvas.drawPath(leadPath, Paint()..color = const Color(0xFF263238));
    canvas.restore();

    // 4. Yellow sparkle stars
    _drawSparkle(
      canvas,
      Offset(s * 0.24, s * 0.28),
      s * 0.085,
      AppColors.illustrationSparkleYellow,
    );
    _drawSparkle(
      canvas,
      Offset(s * 0.78, s * 0.24),
      s * 0.065,
      AppColors.illustrationSparkleYellow,
    );
    _drawSparkle(
      canvas,
      Offset(s * 0.18, s * 0.62),
      s * 0.042,
      AppColors.illustrationSparkleYellow.withValues(alpha: 0.85),
    );
    _drawSparkle(
      canvas,
      Offset(s * 0.78, s * 0.78),
      s * 0.038,
      AppColors.illustrationPencilCyan.withValues(alpha: 0.9),
    );
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    const points = 4;
    for (var i = 0; i < points * 2; i++) {
      final angle = (i * math.pi) / points - math.pi / 2;
      final r = i.isEven ? radius : radius * 0.28;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
