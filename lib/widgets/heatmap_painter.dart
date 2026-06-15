import 'package:flutter/material.dart';

class HeatmapPainter extends CustomPainter {
  final List<String> completedDates;

  HeatmapPainter({required this.completedDates});

  @override
  void paint(Canvas canvas, Size size) {
    const double cellSize = 10.0;
    const double gap = 2.0;
    const double radius = 2.0;

    final Map<String, int> dateCounts = {};
    for (var date in completedDates) {
      dateCounts[date] = (dateCounts[date] ?? 0) + 1;
    }

    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 364)); // Roughly a year ago
    
    // Find the first Sunday before or on firstDate to align weeks
    final startOffset = firstDate.weekday % 7;
    final startDate = firstDate.subtract(Duration(days: startOffset));

    for (int col = 0; col < 52; col++) {
      for (int row = 0; row < 7; row++) {
        final currentDate = startDate.add(Duration(days: col * 7 + row));
        final dateKey = "${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}";
        
        final count = dateCounts[dateKey] ?? 0;
        final paint = Paint()..style = PaintingStyle.fill;

        if (count == 0) {
          paint.color = const Color(0xFF21262D);
        } else if (count <= 2) {
          paint.color = const Color(0xFF6C63FF).withValues(alpha: 0.3);
        } else if (count <= 5) {
          paint.color = const Color(0xFF6C63FF).withValues(alpha: 0.6);
        } else {
          paint.color = const Color(0xFF6C63FF);
        }

        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            col * (cellSize + gap),
            row * (cellSize + gap),
            cellSize,
            cellSize,
          ),
          const Radius.circular(radius),
        );

        canvas.drawRRect(rect, paint);

        // Border for today
        final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
        if (dateKey == todayStr) {
          final borderPaint = Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0;
          canvas.drawRRect(rect, borderPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant HeatmapPainter oldDelegate) {
    return oldDelegate.completedDates != completedDates;
  }
}
