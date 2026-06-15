import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit_model.dart';

class HiveService {
  static const String habitsBox = 'habits';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(HabitModelAdapter());
    await Hive.openBox<HabitModel>(habitsBox);
  }

  static Box<HabitModel> getHabitsBox() => Hive.box<HabitModel>(habitsBox);

  static List<HabitModel> getAllHabits() => getHabitsBox().values.toList();

  static Future<void> saveHabit(HabitModel habit) async {
    await getHabitsBox().put(habit.id, habit);
  }

  static Future<void> deleteHabit(String id) async {
    await getHabitsBox().delete(id);
  }

  static Future<void> clearAll() async {
    await getHabitsBox().clear();
  }
}
