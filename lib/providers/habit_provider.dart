import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/habit_model.dart';
import '../services/hive_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class HabitProvider extends ChangeNotifier {
  List<HabitModel> _habits = [];
  List<HabitModel> get habits => _habits;

  // Filtered habits for current day
  List<HabitModel> get habitsForToday {
    final now = DateTime.now();
    final isWeekday = now.weekday >= 1 && now.weekday <= 5;

    return _habits.where((h) {
      if (h.frequency == 'daily') return true;
      if (h.frequency == 'weekdays') return isWeekday;
      // 'custom' logic can be expanded here
      return true;
    }).toList();
  }

  String? _uid;
  bool _isGuest = true;

  Future<void> loadHabits({String? uid, bool isGuest = true}) async {
    _uid = uid;
    _isGuest = isGuest;
    if (isGuest || uid == null) {
      _habits = HiveService.getAllHabits();
    } else {
      _habits = await FirestoreService.getHabits(uid);
    }
    _checkTodayCompletion();
    notifyListeners();
  }

  void _checkTodayCompletion() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    for (var habit in _habits) {
      habit.isCompletedToday = habit.lastCompletedDate == today;
    }
  }

  Future<void> toggleComplete(String id) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final habit = _habits.firstWhere((h) => h.id == id);

    if (habit.isCompletedToday) return; // already done today

    final yesterday = DateFormat('yyyy-MM-dd').format(
      DateTime.now().subtract(const Duration(days: 1))
    );

    if (habit.lastCompletedDate == yesterday) {
      habit.streakCount += 1;
    } else {
      habit.streakCount = 1;
    }

    habit.lastCompletedDate = today;
    habit.isCompletedToday = true;
    if (!habit.completedDates.contains(today)) {
      habit.completedDates.add(today);
    }

    await _saveHabit(habit);
    notifyListeners();
  }

  Future<void> addHabit(HabitModel habit) async {
    _habits.add(habit);
    await _saveHabit(habit);
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    await NotificationService.cancelNotification(id.hashCode);
    
    if (_isGuest || _uid == null) {
      await HiveService.deleteHabit(id);
    } else {
      await FirestoreService.deleteHabit(_uid!, id);
    }
    notifyListeners();
  }

  Future<void> _saveHabit(HabitModel habit) async {
    if (_isGuest || _uid == null) {
      await HiveService.saveHabit(habit);
    } else {
      await FirestoreService.saveHabit(_uid!, habit);
      await HiveService.saveHabit(habit); // local cache
    }
  }

  int get completedToday => habitsForToday.where((h) => h.isCompletedToday).length;
  int get totalHabits => habitsForToday.length;
}
