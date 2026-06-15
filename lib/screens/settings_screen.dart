import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/habit_provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/hive_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/banner_ad_widget.dart';
import 'welcome_screen.dart';
import 'home_screen.dart';
import 'stats_screen.dart';
import 'add_habit_screen.dart';
import 'signup_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _strictModeGlobal = false;
  String _weekStartsOn = "Monday";

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isGuest = user == null;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFFC4C0FF)),
          onPressed: () {},
        ),
        title: const Text(
          "Settings",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFC4C0FF),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFF35343E),
              child: Icon(
                isGuest ? Icons.person : Icons.person_rounded,
                color: const Color(0xFFC7C4D8),
                size: 20,
              ),
            ),
          ),
        ],
        shape: const Border(bottom: BorderSide(color: Color(0xFF21262D), width: 1)),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. ACCOUNT SECTION
                  _buildSectionLabel("Account"),
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF21262D)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: const BoxDecoration(
                                color: Color(0xFF21262D),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Color(0xFF8B949E),
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isGuest ? "Guest User" : (user.displayName ?? "User"),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  isGuest ? "Local device only" : (user.email ?? ""),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF8B949E),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (isGuest)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.login, size: 20),
                              label: const Text("Sign in with Google"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6C63FF),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                textStyle: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SignUpScreen()),
                                );
                              },
                            ),
                          )
                        else
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () async {
                                await AuthService.signOut();
                                if (context.mounted) {
                                  Navigator.pushReplacement(
                                      context, MaterialPageRoute(builder: (_) => const WelcomeScreen()));
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFFF6B6B),
                              ),
                              child: const Text("Sign Out"),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // 2. PREFERENCES SECTION
                  _buildSectionLabel("Preferences"),
                  _buildSectionContainer([
                    _SettingsRow(
                      icon: Icons.notifications,
                      title: "Notifications",
                      trailing: CupertinoSwitch(
                        value: _notificationsEnabled,
                        activeTrackColor: const Color(0xFF6C63FF),
                        onChanged: (val) => setState(() => _notificationsEnabled = val),
                      ),
                    ),
                    const _SettingsRow(
                      icon: Icons.dark_mode,
                      title: "Dark Mode",
                      subtitle: "Always on",
                      opacity: 0.7,
                      trailing: Opacity(
                        opacity: 0.5,
                        child: CupertinoSwitch(value: true, onChanged: null),
                      ),
                    ),
                    _SettingsRow(
                      icon: Icons.calendar_today,
                      title: "Week starts on",
                      onTap: () => _showWeekStartPicker(context),
                      trailing: Row(
                        children: [
                          Text(_weekStartsOn,
                              style: const TextStyle(color: Color(0xFF8B949E), fontSize: 13)),
                          const Icon(Icons.chevron_right, color: Color(0xFF8B949E), size: 20),
                        ],
                      ),
                    ),
                    _SettingsRow(
                      icon: Icons.verified_user,
                      title: "Strict Mode",
                      subtitle: "Cannot skip habits",
                      trailing: CupertinoSwitch(
                        value: _strictModeGlobal,
                        activeTrackColor: const Color(0xFF6C63FF),
                        onChanged: (val) => setState(() => _strictModeGlobal = val),
                      ),
                    ),
                  ]),

                  // 3. DATA SECTION
                  _buildSectionLabel("Data"),
                  _buildSectionContainer([
                    _SettingsRow(
                      icon: Icons.cloud_sync,
                      title: "Sync to Cloud",
                      subtitle: isGuest ? "Sign in required" : "Always synced",
                      opacity: isGuest ? 0.7 : 1.0,
                      trailing: isGuest
                          ? const Icon(Icons.lock, color: Color(0xFF8B949E), size: 20)
                          : CupertinoSwitch(
                              value: true,
                              activeTrackColor: const Color(0xFF6C63FF),
                              onChanged: (val) {}),
                    ),
                    _SettingsRow(
                      icon: Icons.download,
                      title: "Export Data",
                      trailing: const Text("CSV",
                          style: TextStyle(color: Color(0xFF8B949E), fontSize: 13)),
                      onTap: () {
                        final habits = context.read<HabitProvider>().habits;
                        String csv = "Habit,Completed Dates\n";
                        for (var h in habits) {
                          csv += "${h.name},${h.completedDates.join(';')}\n";
                        }
                        Share.share(csv, subject: 'DailyStreak Export');
                      },
                    ),
                    _SettingsRow(
                      icon: Icons.delete_forever,
                      title: "Clear All Data",
                      color: const Color(0xFFFF6B6B),
                      onTap: () => _showClearDataDialog(context),
                    ),
                  ]),

                  // 4. ABOUT SECTION
                  _buildSectionLabel("About"),
                  _buildSectionContainer([
                    const _SettingsRow(
                      icon: Icons.info_outline,
                      title: "App Version",
                      trailing: Text("v1.0.0",
                          style: TextStyle(color: Color(0xFF8B949E), fontSize: 13)),
                    ),
                    _SettingsRow(
                      icon: Icons.star_outline,
                      title: "Rate App",
                      onTap: () => _launchURL("https://play.google.com/store"),
                      trailing: const Icon(Icons.chevron_right, color: Color(0xFF8B949E), size: 20),
                    ),
                    _SettingsRow(
                      icon: Icons.lock_outline,
                      title: "Privacy Policy",
                      onTap: () => _launchURL("https://example.com/privacy"),
                      trailing: const Icon(Icons.chevron_right, color: Color(0xFF8B949E), size: 20),
                    ),
                  ]),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          const BannerAdWidget(),
          BottomNavBar(
            currentIndex: 3,
            onTap: (index) {
              if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
              if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const StatsScreen()));
              if (index == 2) Navigator.push(context, MaterialPageRoute(builder: (_) => const AddHabitScreen()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Color(0xFF8B949E),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSectionContainer(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF21262D)),
      ),
      child: Column(
        children: [
          for (var child in children) ...[
            child,
            if (child != children.last) const Divider(color: Color(0xFF21262D), height: 1),
          ],
        ],
      ),
    );
  }

  void _showWeekStartPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C2128),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ["Monday", "Sunday"]
              .map((day) => ListTile(
                    title: Text(day, style: const TextStyle(color: Colors.white)),
                    onTap: () {
                      setState(() => _weekStartsOn = day);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1C2128),
        title: const Text("Clear All Data?", style: TextStyle(color: Colors.white)),
        content: const Text(
            "This will permanently delete all your habits and streaks. This action cannot be undone.",
            style: TextStyle(color: Color(0xFF8B949E))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await HiveService.clearAll();
              if (context.mounted) {
                context.read<HabitProvider>().loadHabits();
                Navigator.pop(context);
              }
            },
            child: const Text("Delete", style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
        ],
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;
  final double opacity;

  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.color,
    this.opacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Row(
            children: [
              Icon(icon, color: color ?? const Color(0xFF8B949E), size: 22),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        color: color ?? Colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF8B949E)),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
