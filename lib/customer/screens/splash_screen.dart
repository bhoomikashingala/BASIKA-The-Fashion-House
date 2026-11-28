
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../onboarding/luxuryTexturePainter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  Timer? _navigationTimer;

  static const Color gold = Color(0xFFC6A15B);
  static const Color cream = Color(0xFFF6F2E9);

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.88,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();

    _navigationTimer = Timer(
      const Duration(seconds: 3),
      _checkLoginAndNavigate,
    );
  }

  Future<void> _checkLoginAndNavigate() async {
    if (!mounted) return;

    try {
      // Wait for Firebase Auth to restore the login session.
      final User? user =
      await FirebaseAuth.instance.authStateChanges().first;

      if (!mounted) return;

      final Widget nextScreen = user != null
          ? const HomeScreen()
          : const OnboardingScreen();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => nextScreen,
        ),
      );
    } catch (e) {
      debugPrint('Splash authentication check error: $e');

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark =
        Theme.of(context).brightness == Brightness.dark;

    final Color primaryText =
    isDark ? cream : const Color(0xFF25221D);

    final Color secondaryText =
    isDark ? Colors.white54 : Colors.black54;

    final String logoPath = isDark
        ? 'assets/images/basika_logo_black.png'
        : 'assets/images/basika_logo_white.png';

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF171511)
          : cream,
      body: LuxuryBackground(
        isDark: isDark,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Center(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 320,
                          height: 230,
                          child: Center(
                            child: Image.asset(
                              logoPath,
                              width: 300,
                              height: 220,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                  ) {
                                return const Icon(
                                  Icons.diamond_outlined,
                                  size: 90,
                                  color: gold,
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 25,
              child: SafeArea(
                top: false,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    'A TOUCH OF LUXURY',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 3,
                      color: gold.withOpacity(0.85),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
