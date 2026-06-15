import 'package:flutter/material.dart';

class HabitIcons {
  static final Map<String, IconData> iconMap = {
    'sneaker': Icons.directions_run,
    'drop': Icons.water_drop_rounded,
    'bookOpen': Icons.menu_book_rounded,
    'peace': Icons.self_improvement,
    'barbell': Icons.fitness_center,
    'apple': Icons.eco_rounded,
    'moon': Icons.bedtime_rounded,
    'pill': Icons.medication_rounded,
  };

  static IconData getIcon(String key) {
    return iconMap[key] ?? Icons.help_outline_rounded;
  }

  static List<String> get keys => iconMap.keys.toList();
}
