import 'dart:math' as math;
import 'package:flutter/material.dart';

class CurvedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final double radius;
  final double startAngle; // In radians, 0 is at the top center
  final bool
  isConcaveUp; // If true, text is on the inside of the curve (bottom banner)

  const CurvedText({
    super.key,
    required this.text,
    required this.style,
    this.radius = 150,
    this.startAngle = -math.pi / 6, // Adjusted for the banner shape
    this.isConcaveUp = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: radius * 2,
      height: radius,
      child: CustomPaint(
        painter: _CurvedTextPainter(
          text: text,
          style: style,
          radius: radius,
          startAngle: startAngle,
          isConcaveUp: isConcaveUp,
        ),
      ),
    );
  }
}

class _CurvedTextPainter extends CustomPainter {
  final String text;
  final TextStyle style;
  final double radius;
  final double startAngle;
  final bool isConcaveUp;

  _CurvedTextPainter({
    required this.text,
    required this.style,
    required this.radius,
    required this.startAngle,
    required this.isConcaveUp,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Positioning the center of the circle so the arc sits at the edge of the box
    final double centerX = size.width / 2;
    final double centerY = isConcaveUp ? size.height - radius : radius;

    canvas.translate(centerX, centerY);

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Calculate total angle to center text
    double totalAngle = 0;
    List<double> charAngles = [];
    for (int i = 0; i < text.length; i++) {
      textPainter.text = TextSpan(text: text[i], style: style);
      textPainter.layout();
      double angle = textPainter.width / radius;
      charAngles.add(angle);
      totalAngle += angle;
    }

    double currentAngle = -totalAngle / 2;

    for (int i = 0; i < text.length; i++) {
      final String char = text[i];
      final double charAngle = charAngles[i];

      textPainter.text = TextSpan(text: char, style: style);
      textPainter.layout();

      final double charWidth = textPainter.width;

      // Move to the position on the circle
      final double x = radius * math.sin(currentAngle + charAngle / 2);
      final double y = isConcaveUp
          ? radius * math.cos(currentAngle + charAngle / 2)
          : -radius * math.cos(currentAngle + charAngle / 2);

      canvas.save();
      canvas.translate(x, y);

      // Rotate character to be tangent to the curve
      canvas.rotate(
        isConcaveUp
            ? -currentAngle - charAngle / 2
            : currentAngle + charAngle / 2,
      );

      textPainter.paint(
        canvas,
        Offset(-charWidth / 2, -textPainter.height / 2),
      );
      canvas.restore();

      currentAngle += charAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _CurvedTextPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.style != style ||
        oldDelegate.radius != radius ||
        oldDelegate.startAngle != startAngle ||
        oldDelegate.isConcaveUp != isConcaveUp;
  }
}
