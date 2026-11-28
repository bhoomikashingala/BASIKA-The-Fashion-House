import 'package:flutter/material.dart';

import '../admin_theme.dart';

class AdminBackground extends StatelessWidget {
  final Widget child;

  const AdminBackground({
    super.key,
    required this.child,
  });

  Widget _glow(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            gold.withValues(alpha: 0.13),
            gold.withValues(alpha: 0.04),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF171717),
                  Color(0xFF0B0B0B),
                  Color(0xFF111111),
                ],
              ),
            ),
          ),

          Positioned(
            top: -100,
            right: -100,
            child: _glow(350),
          ),

          Positioned(
            bottom: -120,
            left: -100,
            child: _glow(350),
          ),

          Center(
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: gold.withValues(alpha: 0.04),
                  width: 1,
                ),
              ),
            ),
          ),

          SafeArea(
            child: child,
          ),
        ],
      ),
    );
  }
}