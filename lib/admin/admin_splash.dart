
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../firebase_options.dart';
import 'auth/admin_login_screen.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AdminSplashScreen(),
    ),
  );
}

class AdminSplashScreen extends StatefulWidget {
  const AdminSplashScreen({super.key});

  @override
  State<AdminSplashScreen> createState() =>
      _AdminSplashScreenState();
}

class _AdminSplashScreenState extends State<AdminSplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // ADMIN LUXURY THEME
  static const Color background = Color(0xFFFFF6EF);
  static const Color peach = Color(0xFFFDE2D0);
  static const Color accent = Color(0xFFF4CDB4);
  static const Color darkBrown = Color(0xFF382B24);
  static const Color muted = Color(0xFFA49387);
  static const Color border = Color(0xFFEAD8CB);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();

    // OPEN ADMIN LOGIN AFTER SPLASH
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const AdminLoginScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: background,
        systemNavigationBarColor: background,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF6EF),
              Color(0xFFFFFAF6),
              Color(0xFFFFF1E7),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [

                            const Spacer(),

                            // ADMIN SECURITY ICON
                            Container(
                              width: 145,
                              height: 145,
                              decoration: BoxDecoration(
                                color: peach,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: border,
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFE8CBBB)
                                        .withOpacity(0.25),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.admin_panel_settings_outlined,
                                size: 75,
                                color: darkBrown,
                              ),
                            ),

                            const SizedBox(height: 30),

                            // BRAND NAME
                            const Text(
                              'BASIKA',
                              style: TextStyle(
                                fontSize: 34,
                                color: darkBrown,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 6,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'ADMINISTRATION',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFFB58B70),
                                fontWeight: FontWeight.w600,
                                letterSpacing: 4,
                              ),
                            ),

                            const SizedBox(height: 25),

                            Container(
                              width: 55,
                              height: 2,
                              decoration: BoxDecoration(
                                color: accent,
                                borderRadius:
                                BorderRadius.circular(10),
                              ),
                            ),

                            const SizedBox(height: 30),

                            const Text(
                              'Welcome to Admin Panel',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21,
                                color: darkBrown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'MANAGE  •  CONTROL  •  GROW',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                color: muted,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const Spacer(),

                            // SECURE ADMIN ACCESS
                            Container(
                              margin: const EdgeInsets.only(
                                bottom: 35,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFAF6),
                                borderRadius:
                                BorderRadius.circular(30),
                                border: Border.all(
                                  color: border,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.lock_outline,
                                    size: 15,
                                    color: Color(0xFFB58B70),
                                  ),
                                  SizedBox(width: 9),
                                  Text(
                                    'SECURE ADMIN ACCESS',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: darkBrown,
                                      letterSpacing: 1.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
