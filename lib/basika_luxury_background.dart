
import 'package:flutter/material.dart';

import 'customer/utils/app_colors.dart';


class BASIKALuxuryBackground extends StatelessWidget {
  final Widget child;

  const BASIKALuxuryBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? theme.scaffoldBackgroundColor
        : AppColors.background;

    final circleColor = isDark
        ? AppColors.champagneGold
        : AppColors.gold;

    return ColoredBox(
      color: backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Upper right luxury circle
          Positioned(
            top: -115,
            right: -105,
            child: _buildCircle(
              size: 270,
              color: circleColor,
              alpha: isDark ? 0.10 : 0.12,
            ),
          ),

          // Upper right secondary circle
          Positioned(
            top: 65,
            right: -155,
            child: _buildCircle(
              size: 230,
              color: circleColor,
              alpha: isDark ? 0.045 : 0.055,
            ),
          ),

          // Bottom left subtle circle
          Positioned(
            bottom: 100,
            left: -135,
            child: _buildCircle(
              size: 220,
              color: circleColor,
              alpha: isDark ? 0.035 : 0.045,
            ),
          ),

          // Screen content
          Positioned.fill(
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildCircle({
    required double size,
    required Color color,
    required double alpha,
  }) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: alpha),
        ),
      ),
    );
  }
}
