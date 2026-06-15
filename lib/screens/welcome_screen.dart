import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/app_logo.dart';
import 'home_screen.dart';
import 'signup_screen.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Column(
          children: [
            // TOP SECTION
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App logo
                  const AppLogo(size: 100),
                  const SizedBox(height: 16),
                  const Text(
                    "DailyStreak",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(
                    width: 280,
                    child: Text(
                      "Build discipline. Track your progress. Achieve your goals.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF8B949E),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // ILLUSTRATION CARD
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: const Color(0xFF161B22),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF21262D)),
                      ),
                      child: CustomPaint(
                        painter: WelcomeBarPainter(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // BOTTOM SECTION
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Get Started button
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 52,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "Get Started",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // I already have an account button
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 52,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        border: Border.all(color: const Color(0xFF6C63FF)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "I already have an account",
                        style: TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Continue as Guest link
                  TextButton(
                    onPressed: () async {
                      SharedPreferences prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('is_guest', true);
                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                        );
                      }
                    },
                    child: const Text(
                      "Continue as Guest",
                      style: TextStyle(
                        color: Color(0xFF8B949E),
                        fontSize: 13,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WelcomeBarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double barWidth = 40.0;
    final heights = [0.20, 0.40, 0.65, 0.15, 0.15];
    final colors = [
      const Color(0xFF6C63FF).withValues(alpha: 0.3),
      const Color(0xFF6C63FF).withValues(alpha: 0.5),
      const Color(0xFF6C63FF).withValues(alpha: 0.9),
      const Color(0xFF21262D),
      const Color(0xFF21262D),
    ];

    final double totalBarsWidth = (barWidth * heights.length);
    final double spacing = (size.width - totalBarsWidth) / (heights.length + 1);

    for (int i = 0; i < heights.length; i++) {
      final double x = spacing + i * (barWidth + spacing);
      final double barHeight = size.height * heights[i];
      final double y = size.height - barHeight - 20; // 20 padding bottom

      final paint = Paint()..color = colors[i];
      
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, y, barWidth, barHeight),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        paint,
      );

      // Above 3rd bar: 🔥 3
      if (i == 2) {
        const textStyle = TextStyle(
          color: Color(0xFF6C63FF),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          fontFamily: 'Inter',
        );
        final textSpan = TextSpan(text: '🔥 3', style: textStyle);
        final textPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(x + (barWidth / 2) - (textPainter.width / 2), y - 18));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
