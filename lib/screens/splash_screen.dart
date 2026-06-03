import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/particle_background.dart';
import '../widgets/window_controls.dart';
import 'landing_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  bool _advance = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.2, 0.6, curve: Curves.easeIn),
      ),
    );
    _textFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    _fadeController.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && !_advance) _goToLanding();
    });
  }

  void _goToLanding() {
    _advance = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const LandingScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: KeyboardListener(
        focusNode: FocusNode(),
        onKeyEvent: (_) {
          if (!_advance) _goToLanding();
        },
        child: GestureDetector(
          onTap: () {
            if (!_advance) _goToLanding();
          },
          child: Stack(
            children: [
              // Particle background
              const ParticleBackground(
                particleCount: 200,
                particleColor: Color(0xFF88BBFF),
                minSize: 0.3,
                maxSize: 2.0,
              ),

              // Window title bar with drag + controls (at the very top)
              const Align(
                alignment: Alignment.topCenter,
                child: WindowTitleBar(),
              ),

              // Center content
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _logoFade,
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF0070D1),
                                width: 2,
                              ),
                              gradient: const RadialGradient(
                                colors: [Color(0xFF0070D1), Color(0xFF003366)],
                              ),
                            ),
                            child: const Icon(
                              Icons.gamepad,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'GAME LIBRARY',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                              letterSpacing: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),
                    FadeTransition(
                      opacity: _textFade,
                      child: const Text(
                        'Press any button to continue',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF666666),
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Subtle bottom gradient
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.5),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
