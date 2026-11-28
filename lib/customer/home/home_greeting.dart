
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class HomeGreeting extends StatelessWidget {
  final String name;

  const HomeGreeting({
    super.key,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = isDark
        ? Colors.white
        : AppColors.black;

    final secondaryTextColor = isDark
        ? Colors.white70
        : AppColors.textSecondary;

    final goldColor = isDark
        ? AppColors.champagneGold
        : AppColors.gold;

    final darkGoldColor = isDark
        ? AppColors.champagneGold
        : AppColors.darkGold;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TOP LABEL
        Row(
          children: [
            Container(
              width: 24,
              height: 1,
              color: goldColor,
            ),
            const SizedBox(width: 9),
            Text(
              'YOUR STYLE JOURNEY',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 2.8,
                fontWeight: FontWeight.w600,
                color: darkGoldColor,
              ),
            ),
          ],
        ),

        const SizedBox(height: 13),

        // WELCOME TEXT
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Welcome, ',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 30,
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                  color: textColor,
                ),
              ),
              TextSpan(
                text: name,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  fontStyle: FontStyle.italic,
                  height: 1.2,
                  color: darkGoldColor,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // SUBTITLE
        Text(
          'Discover pieces that define your elegance.',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 0.35,
            color: secondaryTextColor,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 17),

        // GOLD DECORATIVE LINE
        Row(
          children: [
            Container(
              width: 38,
              height: 1.2,
              color: goldColor,
            ),
            const SizedBox(width: 5),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: goldColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
