import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import 'package:provider/provider.dart';
import '../theme/habit_icons.dart';

class HabitCard extends StatelessWidget {
  final HabitModel habit;

  const HabitCard({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    Color habitColor = Color(int.parse(habit.colorHex.replaceFirst('#', '0xFF')));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF21262D), width: 1),
      ),
      child: Stack(
        children: [
          // Color indicator on the left
          Positioned(
            left: -16,
            top: -16,
            bottom: -16,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: habitColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
          ),
          Row(
            children: [
              // Icon Circle
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFF0D1117),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    HabitIcons.getIcon(habit.emoji), // 'emoji' field stores the icon key
                    color: habitColor,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Habit Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (habit.streakCount > 0)
                      Text(
                        "🔥 ${habit.streakCount} days",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFFF6B6B),
                        ),
                      )
                    else
                      const Text(
                        "Start your streak",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8B949E),
                        ),
                      ),
                  ],
                ),
              ),
              // Checkbox
              GestureDetector(
                onLongPress: () {
                  _showDeleteDialog(context);
                },
                onTap: () {
                  context.read<HabitProvider>().toggleComplete(habit.id);
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: habit.isCompletedToday ? const Color(0xFF6C63FF) : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: habit.isCompletedToday
                        ? null
                        : Border.all(color: const Color(0xFF21262D), width: 2),
                  ),
                  child: habit.isCompletedToday
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1C2128),
        title: const Text("Delete Habit?", style: TextStyle(color: Colors.white)),
        content: Text("Are you sure you want to delete '${habit.name}'?", style: const TextStyle(color: Color(0xFF8B949E))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              context.read<HabitProvider>().deleteHabit(habit.id);
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
        ],
      ),
    );
  }
}
