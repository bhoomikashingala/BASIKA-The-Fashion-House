
import 'dart:async';

import 'package:flutter/material.dart';

import '../auth/admin_auth_screen.dart';


class AdminSplashScreen extends StatefulWidget {
  const AdminSplashScreen({super.key});

  @override
  State<AdminSplashScreen> createState() => _AdminSplashScreenState();
}

class _AdminSplashScreenState extends State<AdminSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<double> _scale;

  Timer? _timer;

  static const Color cream = Color(0xFFF7F4ED);
  static const Color cardBg = Color(0xFFFAF8F3);
  static const Color gold = Color(0xFFC6A15B);
  static const Color darkText = Color(0xFF25221D);
  static const Color mutedText = Color(0xFF99938A);
  static const Color borderColor = Color(0xFFE8E0D2);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _scale = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AdminAuthScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: Stack(
        children: [
          // Background decoration
          Positioned(
            top: -100,
            right: -100,
            child: _glowCircle(280),
          ),

          Positioned(
            bottom: -120,
            left: -100,
            child: _glowCircle(300),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 1,
              color: gold.withOpacity(0.15),
            ),
          ),

          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: const SplashContent(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            gold.withOpacity(0.13),
            gold.withOpacity(0.04),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class SplashContent extends StatelessWidget {
  const SplashContent({super.key});

  static const Color cardBg = Color(0xFFFAF8F3);
  static const Color gold = Color(0xFFC6A15B);
  static const Color darkText = Color(0xFF25221D);
  static const Color mutedText = Color(0xFF99938A);
  static const Color borderColor = Color(0xFFE8E0D2);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brand Logo
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: gold.withOpacity(0.45),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: gold.withOpacity(0.16),
                  blurRadius: 30,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFF1DDB5),
                      Color(0xFFC6A15B),
                      Color(0xFFB58B48),
                    ],
                  ),
                ),
                child: const Center(
                  child: Text(
                    'B',
                    style: TextStyle(
                      fontSize: 54,
                      fontWeight: FontWeight.w500,
                      color: darkText,
                      fontFamily: 'serif',
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          // Brand Name
          const Text(
            'BASIKA',
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w600,
              letterSpacing: 8,
              color: gold,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'THE FASHION HOUSE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 4,
              color: mutedText,
            ),
          ),

          const SizedBox(height: 25),

          // Divider
          Container(
            width: 65,
            height: 1.2,
            color: gold.withOpacity(0.65),
          ),

          const SizedBox(height: 24),

          const Text(
            'ADMIN PANEL',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              color: darkText,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'MANAGE  •  CONTROL  •  GROW',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
              color: mutedText,
            ),
          ),

          const SizedBox(height: 38),

          // Loading Indicator
          SizedBox(
            width: 27,
            height: 27,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: const AlwaysStoppedAnimation<Color>(gold),
              backgroundColor: gold.withOpacity(0.12),
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'PREPARING YOUR EXPERIENCE',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
              color: mutedText,
            ),
          ),

          const SizedBox(height: 35),

          // Secure Access Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: borderColor,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: gold,
                ),
                const SizedBox(width: 9),
                const Text(
                  'SECURE ADMIN ACCESS',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
