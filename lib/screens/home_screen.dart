import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/banner_ad_widget.dart';
import 'add_habit_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 👋';
    if (hour < 17) return 'Good Afternoon 👋';
    return 'Good Evening 👋';
  }

  void _onNavTap(int index) {
    if (index == 2) {
      // Push Add Habit Screen
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddHabitScreen()),
      );
    } else if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
      // Handle actual navigation for other tabs if they were full pages
      if (index == 1) {
         Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen()));
         setState(() => _currentIndex = 0); // Reset back to home after return
      } else if (index == 3) {
         Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
         setState(() => _currentIndex = 0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isGuest = user == null;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Column(
          children: [
            // 1. TOP BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _greeting,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF6C63FF),
                    child: isGuest
                        ? const Icon(Icons.person, color: Colors.white, size: 20)
                        : Text(
                            (user.displayName ?? 'U')[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ],
              ),
            ),

            // 2. DATE STRIP
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: 7,
                itemBuilder: (context, index) {
                  final date = DateTime.now().add(Duration(days: index - 3));
                  final isToday = index == 3;
                  final dayName = DateFormat('E').format(date).toUpperCase();
                  final dayNum = date.day.toString();

                  return SizedBox(
                    width: 50,
                    child: Column(
                      children: [
                        Text(
                          dayName,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF8B949E)),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 36,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isToday ? const Color(0xFF6C63FF) : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text(
                              dayNum,
                              style: TextStyle(
                                color: isToday ? Colors.white : const Color(0xFF8B949E),
                                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // 3. PROGRESS RING
            const SizedBox(height: 16),
            Consumer<HabitProvider>(
              builder: (context, provider, child) {
                return ProgressRing(
                  completed: provider.completedToday,
                  total: provider.totalHabits,
                );
              },
            ),

            // 4. SECTION LABEL
            const Padding(
              padding: EdgeInsets.only(top: 24, left: 16, right: 16, bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "TODAY'S HABITS",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8B949E),
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),

            // 5. HABIT LIST
            Expanded(
              child: Consumer<HabitProvider>(
                builder: (context, provider, child) {
                  final dailyHabits = provider.habitsForToday;
                  if (dailyHabits.isEmpty) {
                    return const Center(
                      child: Text(
                        "No habits for today. Tap + to add one.",
                        style: TextStyle(color: Color(0xFF8B949E), fontSize: 14),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: dailyHabits.length,
                    itemBuilder: (context, index) {
                      return HabitCard(habit: dailyHabits[index]);
                    },
                  );
                },
              ),
            ),

            // 6. BOTTOM SECTION
            const BannerAdWidget(),
            BottomNavBar(
              currentIndex: _currentIndex,
              onTap: _onNavTap,
            ),
          ],
        ),
      ),
    );
  }
}
