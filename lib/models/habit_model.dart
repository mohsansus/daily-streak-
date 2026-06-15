import 'package:hive/hive.dart';

part 'habit_model.g.dart';

@HiveType(typeId: 0)
class HabitModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String emoji;
  @HiveField(3)
  String colorHex;
  @HiveField(4)
  int streakCount;
  @HiveField(5)
  String? lastCompletedDate; // format: yyyy-MM-dd
  @HiveField(6)
  String reminderTime; // format: HH:mm
  @HiveField(7)
  bool reminderEnabled;
  @HiveField(8)
  String frequency; // 'daily' | 'weekdays' | 'custom'
  @HiveField(9)
  bool strictMode;
  @HiveField(10)
  String notes;
  @HiveField(11)
  bool isCompletedToday;
  @HiveField(12)
  List<String> completedDates; // list of yyyy-MM-dd strings
  @HiveField(13)
  bool isRenewalAcknowledged; // reserved for future use

  HabitModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorHex,
    this.streakCount = 0,
    this.lastCompletedDate,
    this.reminderTime = '08:00',
    this.reminderEnabled = false,
    this.frequency = 'daily',
    this.strictMode = false,
    this.notes = '',
    this.isCompletedToday = false,
    this.completedDates = const [],
    this.isRenewalAcknowledged = false,
  });
}
