
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class HomeSectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback onViewAllTap;

  const HomeSectionTitle({
    super.key,
    required this.title,
    required this.onViewAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final titleColor = isDark
        ? Colors.white
        : AppColors.black;

    final accentColor = isDark
        ? AppColors.champagneGold
        : AppColors.gold;

    final buttonBackground = isDark
        ? const Color(0xFF302C23)
        : AppColors.cream;

    final buttonBorder = isDark
        ? AppColors.champagneGold.withValues(alpha: 0.35)
        : AppColors.lightGold;

    final buttonTextColor = isDark
        ? AppColors.champagneGold
        : AppColors.darkGold;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // SECTION TITLE
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: titleColor,
                fontFamily: 'serif',
                letterSpacing: 0.2,
              ),
            ),

            const SizedBox(height: 6),

            Container(
              height: 2,
              width: 35,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ],
        ),

        // VIEW ALL
        GestureDetector(
          onTap: onViewAllTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: buttonBackground,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: buttonBorder,
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'VIEW ALL',
                  style: TextStyle(
                    color: buttonTextColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),

                const SizedBox(width: 5),

                Icon(
                  Icons.arrow_forward_rounded,
                  color: buttonTextColor,
                  size: 13,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
