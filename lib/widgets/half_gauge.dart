import 'package:flutter/material.dart';
import 'dart:math';

class HalfGauge extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final String label;
  final String unit;

  const HalfGauge({
    Key? key,
    required this.value,
    required this.min,
    required this.max,
    required this.label,
    required this.unit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.black54),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 90,
            height: 45,
            child: CustomPaint(
              painter: _GaugePainter(
                percent: (value - min) / (max - min),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${value.toStringAsFixed(1)} $unit',
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double percent;

  _GaugePainter({required this.percent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;

    final paintBg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.square;

    final rect = Rect.fromCircle(center: center, radius: radius - 5);

    // Draw segmented gauge colors (Red, Yellow, Green layout matching image)
    paintBg.color = Colors.redAccent;
    canvas.drawArc(rect, pi, pi / 3, false, paintBg);

    paintBg.color = Colors.orangeAccent;
    canvas.drawArc(rect, pi + (pi / 3), pi / 3, false, paintBg);

    paintBg.color = Colors.green;
    canvas.drawArc(rect, pi + (2 * pi / 3), pi / 3, false, paintBg);

    // Draw needle indicator
    final clampedPercent = percent.clamp(0.0, 1.0);
    final needleAngle = pi + (clampedPercent * pi);

    final needlePaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final needleEndX = center.dx + (radius - 8) * cos(needleAngle);
    final needleEndY = center.dy + (radius - 8) * sin(needleAngle);

    canvas.drawLine(center, Offset(needleEndX, needleEndY), needlePaint);
    canvas.drawCircle(center, 4, Paint()..color = Colors.black87);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
