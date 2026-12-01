import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:my_personal_app/theme/app_colors.dart';

/// Circle that fills up as you get closer to your goal.
class GoalRing extends StatelessWidget {
  final double value; // 0..1
  final double size;
  final Color trackColor;
  final Color textColor;
  const GoalRing({
    super.key,
    required this.value,
    this.size = 72,
    this.trackColor = BN.plum,
    this.textColor = BN.cream,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (value.clamp(0.0, 1.0) * 100).round();
    return Semantics(
      label: '$pct percent of goal',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(value.clamp(0.0, 1.0), trackColor),
          child: Center(
            child: Text(
              '$pct%',
              style: TextStyle(
                fontSize: size * 0.21,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color track;
  _RingPainter(this.value, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.12;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    if (value > 0) {
      final fg = Paint()
        ..color = BN.amber
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke;
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * value, false, fg);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.track != track;
}
