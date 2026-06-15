import 'package:flutter/material.dart';

class BarChartPainter extends CustomPainter {
  final List<int> weekData;
  final int totalHabits;

  BarChartPainter({required this.weekData, required this.totalHabits});

  @override
  void paint(Canvas canvas, Size size) {
    const double barWidth = 24.0;
    final double maxBarHeight = size.height - 40;
    final double spacing = (size.width - (7 * barWidth)) / 6;
    
    final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayIndex = (DateTime.now().weekday - 1);

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    // Y Axis Labels
    for (var label in ['100', '50', '0']) {
      double y = maxBarHeight - (double.parse(label) / 100 * maxBarHeight) + 10;
      textPainter.text = TextSpan(
        text: label,
        style: const TextStyle(color: Color(0xFF8B949E), fontSize: 10),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(0, y - 5));
    }

    // Bars and X Axis
    for (int i = 0; i < 7; i++) {
      double x = 30 + i * (barWidth + spacing);
      double completionPct = totalHabits == 0 ? 0 : weekData[i] / totalHabits;
      double barHeight = completionPct * maxBarHeight;

      final paint = Paint()
        ..color = const Color(0xFF6C63FF).withValues(alpha: i == todayIndex ? 1.0 : 0.7)
        ..style = PaintingStyle.fill;

      // Draw Bar
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, maxBarHeight + 10 - barHeight, barWidth, barHeight),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        paint,
      );

      // Draw label
      textPainter.text = TextSpan(
        text: labels[i],
        style: TextStyle(
          color: i == todayIndex ? Colors.white : const Color(0xFF8B949E),
          fontSize: 10,
          fontWeight: i == todayIndex ? FontWeight.bold : FontWeight.normal,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x + (barWidth / 2) - (textPainter.width / 2), maxBarHeight + 15));
    }
  }

  @override
  bool shouldRepaint(covariant BarChartPainter oldDelegate) {
    return oldDelegate.weekData != weekData || oldDelegate.totalHabits != totalHabits;
  }
}
