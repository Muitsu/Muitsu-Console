import 'package:flutter/material.dart';
import 'package:muitsu_console/widgets/glow_cursor.dart';
import 'screens/splash_screen.dart';

class GameLibraryApp extends StatelessWidget {
  const GameLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Game Library',
      builder: (context, child) {
        return MouseRegion(
          cursor: SystemMouseCursors.none,
          child: GlowCursorOverlay(child: child!),
        );
      },

      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0070D1),
          secondary: Color(0xFF00D4FF),
          surface: Color(0xFF0a0a0a),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
          headlineMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: Color(0xFFCCCCCC)),
          bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF8a8a8a)),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
