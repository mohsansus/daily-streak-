import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habit_model.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<List<HabitModel>> getHabits(String uid) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return HabitModel(
        id: data['id'],
        name: data['name'],
        emoji: data['emoji'],
        colorHex: data['colorHex'],
        streakCount: data['streakCount'] ?? 0,
        lastCompletedDate: data['lastCompletedDate'],
        reminderTime: data['reminderTime'] ?? '08:00',
        reminderEnabled: data['reminderEnabled'] ?? false,
        frequency: data['frequency'] ?? 'daily',
        strictMode: data['strictMode'] ?? false,
        notes: data['notes'] ?? '',
        isCompletedToday: false,
        completedDates: List<String>.from(data['completedDates'] ?? []),
      );
    }).toList();
  }

  static Future<void> saveHabit(String uid, HabitModel habit) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(habit.id)
        .set({
      'id': habit.id,
      'name': habit.name,
      'emoji': habit.emoji,
      'colorHex': habit.colorHex,
      'streakCount': habit.streakCount,
      'lastCompletedDate': habit.lastCompletedDate,
      'reminderTime': habit.reminderTime,
      'reminderEnabled': habit.reminderEnabled,
      'frequency': habit.frequency,
      'strictMode': habit.strictMode,
      'notes': habit.notes,
      'completedDates': habit.completedDates,
    });
  }

  static Future<void> deleteHabit(String uid, String id) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(id)
        .delete();
  }

  static Future<void> migrateGuestToFirestore(
      String uid, List<HabitModel> habits) async {
    for (final habit in habits) {
      await saveHabit(uid, habit);
    }
  }
}
