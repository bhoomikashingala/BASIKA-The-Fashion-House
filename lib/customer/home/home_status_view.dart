
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

// ============================================================
// EMPTY STATE
// ============================================================

class HomeEmptyView extends StatelessWidget {
  final String message;

  const HomeEmptyView({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF29251F)
        : AppColors.lightGold.withValues(alpha: 0.20);

    final borderColor = isDark
        ? AppColors.champagneGold.withValues(alpha: 0.35)
        : AppColors.lightGold;

    final accentColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;

    final primaryText =
    isDark ? Colors.white : AppColors.textPrimary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 105,
              width: 105,
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor,
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 43,
                color: accentColor,
              ),
            ),

            const SizedBox(height: 22),

            Text(
              'NOTHING HERE YET',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
                color: accentColor,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                fontWeight: FontWeight.w500,
                color: primaryText,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              height: 2,
              width: 38,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.champagneGold
                    : AppColors.gold,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ERROR STATE
// ============================================================

class HomeErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const HomeErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  void _handleRetry(BuildContext context) {
    AppSnackbar.info(
      context,
      'Retrying... Please wait.',
    );

    onRetry();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF29251F)
        : AppColors.cream;

    final borderColor = isDark
        ? AppColors.champagneGold.withValues(alpha: 0.25)
        : AppColors.border;

    final accentColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;

    final primaryText =
    isDark ? Colors.white : AppColors.textPrimary;

    final secondaryText = isDark
        ? Colors.white70
        : AppColors.textSecondary;

    final buttonBackground = isDark
        ? AppColors.champagneGold
        : AppColors.primaryButton;

    final buttonForeground = isDark
        ? const Color(0xFF171613)
        : AppColors.primaryButtonText;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 95,
              width: 95,
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor,
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.cloud_off_outlined,
                size: 40,
                color: accentColor,
              ),
            ),

            const SizedBox(height: 22),

            Text(
              'OOPS! SOMETHING WENT WRONG',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: accentColor,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: secondaryText,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 48,
              width: 155,
              child: ElevatedButton.icon(
                onPressed: () => _handleRetry(context),
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 18,
                ),
                label: const Text(
                  'TRY AGAIN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.3,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonBackground,
                  foregroundColor: buttonForeground,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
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
