
import 'dart:async';

import 'package:basika/theme/app_theme.dart';
import 'package:basika/theme/theme_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'customer/home/home_screen.dart';
import 'customer/onboarding/onboarding_screen.dart';
import 'customer/screens/splash_screen.dart';
import 'customer/services/notification_service.dart';
import 'firebase_options.dart';

// ======================================================
// MAIN
// ======================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService.initialize();
  await appThemeProvider.loadTheme();
  runApp(const BasikaApp());
}

// ======================================================
// BASIKA APP
// ======================================================

class BasikaApp extends StatelessWidget {
  const BasikaApp({super.key});

  @override
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appThemeProvider,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: NotificationService.scaffoldMessengerKey,
          title: 'BASIKA - THE FASHION HOUSE',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: appThemeProvider.themeMode,

          // Yahan apna existing home, routes,
          // navigatorKey aur baaki MaterialApp settings rakho.
          home: const AuthGate(),
        );
      },
    );
  }
  // Widget build(BuildContext context) {
  //   return MaterialApp(
  //     debugShowCheckedModeBanner: false,
  //     scaffoldMessengerKey: NotificationService.scaffoldMessengerKey,
  //     title: 'BASIKA - THE FASHION HOUSE',
  //
  //     themeMode: ThemeMode.system,
  //
  //     // LIGHT THEME
  //     theme: ThemeData(
  //       brightness: Brightness.light,
  //       scaffoldBackgroundColor: const Color(0xFFF8F6F1),
  //       useMaterial3: true,
  //     ),
  //
  //     // DARK THEME
  //     darkTheme: ThemeData(
  //       brightness: Brightness.dark,
  //       scaffoldBackgroundColor: const Color(0xFF080808),
  //       useMaterial3: true,
  //     ),
  //
  //     home: const AuthGate(),
  //   );
  // }
}

// ======================================================
// AUTH GATE
// ======================================================

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _splashFinished = false;

  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();

    // Splash screen minimum display time: 3 seconds
    _splashTimer = Timer(
      const Duration(seconds: 3),
          () {
        if (mounted) {
          setState(() {
            _splashFinished = true;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),

      builder: (context, snapshot) {

        // Always show Splash for at least 3 seconds.
        // Also wait until Firebase checks login status.
        if (!_splashFinished ||
            snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // Already logged-in user
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // New user or logged-out user
        return const OnboardingScreen();
      },
    );
  }
}
