import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'add_habit_screen.dart';
import '../providers/habit_provider.dart';
import '../widgets/heatmap_painter.dart';
import '../widgets/bar_chart_painter.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/banner_ad_widget.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  DateTime _selectedMonth = DateTime.now();

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Consumer<HabitProvider>(
          builder: (context, provider, child) {
            // Data Calculations
            int bestStreak = provider.habits.isEmpty ? 0 : provider.habits.map((h) => h.streakCount).reduce((a, b) => a > b ? a : b);
            
            // Monthly calculation
            final daysInMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
            int monthCompletions = 0;
            final monthStr = DateFormat('yyyy-MM').format(_selectedMonth);
            for (var habit in provider.habits) {
              monthCompletions += habit.completedDates.where((d) => d.startsWith(monthStr)).length;
            }
            int totalPotential = provider.habits.length * daysInMonth;
            int monthPct = totalPotential == 0 ? 0 : ((monthCompletions / totalPotential) * 100).round();

            // Total active days
            Set<String> allDates = {};
            for (var habit in provider.habits) {
              allDates.addAll(habit.completedDates);
            }
            int totalActiveDays = allDates.length;

            // Week Data
            List<int> weekData = List.filled(7, 0);
            DateTime now = DateTime.now();
            DateTime monday = now.subtract(Duration(days: now.weekday - 1));
            for (int i = 0; i < 7; i++) {
              String dateStr = DateFormat('yyyy-MM-dd').format(monday.add(Duration(days: i)));
              for (var habit in provider.habits) {
                if (habit.completedDates.contains(dateStr)) {
                  weekData[i]++;
                }
              }
            }

            return Column(
              children: [
                // 1. TOP BAR
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Your Progress", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left, color: Color(0xFF6C63FF)),
                            onPressed: () => _changeMonth(-1),
                          ),
                          Text(DateFormat('MMMM yyyy').format(_selectedMonth), style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.w600)),
                          IconButton(
                            icon: const Icon(Icons.chevron_right, color: Color(0xFF6C63FF)),
                            onPressed: () => _changeMonth(1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. SUMMARY CARDS
                        Row(
                          children: [
                            _buildSummaryCard("🔥", "BEST STREAK", "$bestStreak", "days"),
                            const SizedBox(width: 12),
                            _buildSummaryCard("✅", "THIS MONTH", "$monthPct%", ""),
                            const SizedBox(width: 12),
                            _buildSummaryCard("📅", "TOTAL DAYS", "$totalActiveDays", ""),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 3. HEATMAP
                        const Text("YEARLY HEATMAP", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E), letterSpacing: 0.5)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF21262D)),
                          ),
                          child: Column(
                            children: [
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                reverse: true,
                                child: CustomPaint(
                                  size: const Size(52 * 12.0, 7 * 12.0),
                                  painter: HeatmapPainter(completedDates: allDates.toList()),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Jan", style: TextStyle(fontSize: 10, color: Color(0xFF8B949E))),
                                  Text("Jun", style: TextStyle(fontSize: 10, color: Color(0xFF8B949E))),
                                  Text("Dec", style: TextStyle(fontSize: 10, color: Color(0xFF8B949E))),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // 4. WEEKLY BAR CHART
                        const Text("THIS WEEK", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E), letterSpacing: 0.5)),
                        const SizedBox(height: 8),
                        Container(
                          height: 180,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF21262D)),
                          ),
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: BarChartPainter(weekData: weekData, totalHabits: provider.habits.length),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // 5. PER HABIT LIST
                        const Text("PER HABIT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8B949E), letterSpacing: 0.5)),
                        const SizedBox(height: 8),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.habits.length,
                          itemBuilder: (context, index) {
                            final habit = provider.habits[index];
                            final pct = (habit.completedDates.length / 30 * 100).clamp(0, 100).round(); // Mocking against 30 days
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF161B22),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF21262D)),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(habit.name, style: const TextStyle(fontSize: 14, color: Colors.white)),
                                      Text("$pct% done", style: const TextStyle(fontSize: 12, color: Color(0xFF6C63FF))),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: pct / 100,
                                    color: const Color(0xFF6C63FF),
                                    backgroundColor: const Color(0xFF21262D),
                                    minHeight: 6,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                const BannerAdWidget(),
                BottomNavBar(
                  currentIndex: 1,
                  onTap: (index) {
                    if (index == 0) Navigator.pop(context);
                    if (index == 2) Navigator.push(context, MaterialPageRoute(builder: (_) => const AddHabitScreen()));
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String emoji, String label, String value, String sublabel) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF21262D)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8B949E), letterSpacing: 0.5)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            if (sublabel.isNotEmpty) Text(sublabel, style: const TextStyle(fontSize: 10, color: Color(0xFF8B949E))),
          ],
        ),
      ),
    );
  }
}
