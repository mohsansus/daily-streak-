import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'services/hive_service.dart';
import 'services/notification_service.dart';
import 'providers/habit_provider.dart';
import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await HiveService.init();
  await NotificationService.init();
  MobileAds.instance.initialize();

  final prefs = await SharedPreferences.getInstance();
  final isGuest = prefs.getBool('is_guest') ?? false;
  final currentUser = FirebaseAuth.instance.currentUser;
  final bool isLoggedIn = currentUser != null || isGuest;

  runApp(
    ChangeNotifierProvider(
      create: (_) => HabitProvider()
        ..loadHabits(
          uid: currentUser?.uid,
          isGuest: isGuest,
        ),
      child: DailyStreakApp(startLoggedIn: isLoggedIn),
    ),
  );
}

class DailyStreakApp extends StatelessWidget {
  final bool startLoggedIn;
  const DailyStreakApp({super.key, required this.startLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DailyStreak',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        fontFamily: 'Inter',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6C63FF),
          secondary: Color(0xFFFF6B6B),
          surface: Color(0xFF161B22),
        ),
      ),
      home: startLoggedIn ? const HomeScreen() : const WelcomeScreen(),
    );
  }
}
