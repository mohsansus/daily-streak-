import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../services/notification_service.dart';
import '../services/ad_service.dart';
import '../theme/habit_icons.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedIconKey = 'sneaker';
  String _selectedFrequency = 'daily';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  bool _reminderEnabled = false;
  bool _strictMode = false;
  int _nameLength = 0;

  final List<String> _colors = [
    '#6C63FF', '#FF6B6B', '#3FB950', '#FFD700', 
    '#FF8C00', '#00BFFF', '#9B59B6', '#E91E63'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveHabit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    final iconIndex = HabitIcons.keys.indexOf(_selectedIconKey);
    final habitId = const Uuid().v4();

    final habit = HabitModel(
      id: habitId,
      name: name,
      emoji: _selectedIconKey, // Storing key now
      colorHex: _colors[iconIndex >= 0 ? iconIndex : 0],
      reminderTime: '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
      reminderEnabled: _reminderEnabled,
      frequency: _selectedFrequency,
      strictMode: _strictMode,
      notes: _notesController.text.trim(),
    );

    if (_reminderEnabled) {
      await NotificationService.scheduleDaily(
        habitId.hashCode,
        name,
        _selectedTime,
      );
    }

    if (!mounted) return;
    await context.read<HabitProvider>().addHabit(habit);
    
    // Trigger Interstitial Ad logic
    AdService.onHabitAdded();

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "New Habit",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _saveHabit,
            child: const Text(
              "Save",
              style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
        shape: const Border(bottom: BorderSide(color: Color(0xFF21262D), width: 1)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HABIT NAME
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "HABIT NAME",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E)),
                ),
                Text(
                  "$_nameLength/50",
                  style: const TextStyle(fontSize: 11, color: Color(0xFF8B949E)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              maxLength: 50,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              onChanged: (val) => setState(() => _nameLength = val.length),
              decoration: InputDecoration(
                hintText: "e.g. Morning Run",
                hintStyle: const TextStyle(color: Color(0xFF464D56)),
                counterText: "",
                filled: true,
                fillColor: const Color(0xFF161B22),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF21262D)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2. ICON SELECTOR
            const Text(
              "ICON",
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E)),
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: HabitIcons.keys.map((key) {
                bool isSelected = _selectedIconKey == key;
                final iconIndex = HabitIcons.keys.indexOf(key);
                final iconColor = Color(int.parse(_colors[iconIndex].replaceFirst('#', '0xFF')));
                
                return GestureDetector(
                  onTap: () => setState(() => _selectedIconKey = key),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? const Color(0xFF6C63FF) : const Color(0xFF21262D),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        HabitIcons.getIcon(key),
                        color: isSelected ? iconColor : const Color(0xFF8B949E),
                        size: 24,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 3. FREQUENCY
            const Text(
              "FREQUENCY",
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E)),
            ),
            const SizedBox(height: 8),
            Row(
              children: ['daily', 'weekdays', 'custom'].map((freq) {
                bool isSelected = _selectedFrequency == freq;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedFrequency = freq),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF6C63FF) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected ? null : Border.all(color: const Color(0xFF21262D)),
                      ),
                      child: Text(
                        freq[0].toUpperCase() + freq.substring(1),
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected ? Colors.white : const Color(0xFF8B949E),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 4. REMINDER ROW
            GestureDetector(
              onTap: () async {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime,
                );
                if (picked != null) setState(() => _selectedTime = picked);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF161B22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF21262D)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule, color: Color(0xFF6C63FF), size: 20),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "DAILY REMINDER",
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E)),
                            ),
                            Text(
                              _selectedTime.format(context),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                    CupertinoSwitch(
                      value: _reminderEnabled,
                      activeTrackColor: const Color(0xFF6C63FF),
                      onChanged: (val) => setState(() => _reminderEnabled = val),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 5. STRICT MODE ROW
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF21262D)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text(
                              "STRICT MODE",
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E)),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.info_outline, color: Color(0xFF8B949E), size: 14),
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Prevents marking past dates as done",
                          style: TextStyle(fontSize: 12, color: Color(0xFF8B949E)),
                        ),
                      ],
                    ),
                  ),
                  CupertinoSwitch(
                    value: _strictMode,
                    activeTrackColor: const Color(0xFF6C63FF),
                    onChanged: (val) => setState(() => _strictMode = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 6. NOTES
            const Text(
              "NOTES (OPTIONAL)",
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E)),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              minLines: 3,
              maxLines: 5,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: "Why is this habit important to you?",
                hintStyle: const TextStyle(color: Color(0xFF464D56)),
                filled: true,
                fillColor: const Color(0xFF161B22),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF21262D)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
