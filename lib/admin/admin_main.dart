
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_dashboard.dart';
import 'widgets/admin_splash.dart';
import '../firebase_options.dart';

const Color gold = Color(0xFFD6B46A);
const Color darkBg = Color(0xFF0B0B0B);
const Color cardBg = Color(0xFF171717);

// ============================================================
// MAIN
// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BasikaAdminApp());
}

class BasikaAdminApp extends StatelessWidget {
  const BasikaAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BASIKA Admin',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: darkBg,
      ),
      home: const AdminSplashScreen(),
    );
  }
}

// ============================================================
// BACKGROUND
// ============================================================

// class AdminBackground extends StatelessWidget {
//   final Widget child;
//
//   const AdminBackground({
//     super.key,
//     required this.child,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: darkBg,
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Color(0xFF080808),
//               Color(0xFF191713),
//               Color(0xFF090909),
//             ],
//           ),
//         ),
//         child: Stack(
//           children: [
//             Positioned(
//               top: -180,
//               right: -140,
//               child: _glow(400),
//             ),
//             Positioned(
//               bottom: -200,
//               left: -150,
//               child: _glow(420),
//             ),
//             Center(
//               child: Container(
//                 width: 500,
//                 height: 500,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(
//                     color: const Color(0x22D6B46A),
//                   ),
//                 ),
//               ),
//             ),
//             SafeArea(child: child),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _glow(double size) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         gradient: RadialGradient(
//           colors: [
//             gold.withValues(alpha: 0.12),
//             gold.withValues(alpha: 0.03),
//             Colors.transparent,
//           ],
//         ),
//       ),
//     );
//   }
// }

