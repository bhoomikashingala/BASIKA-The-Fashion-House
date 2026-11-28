
import 'package:flutter/material.dart';

import 'app_colors.dart';

enum SnackbarType {
  success,
  error,
  info,
}

class AppSnackbar {
  AppSnackbar._();

  static void _show(
      BuildContext context, {
        required String message,
        SnackbarType type = SnackbarType.info,
        Duration duration = const Duration(seconds: 1),
      }) {
    final messenger = ScaffoldMessenger.of(context);
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    messenger.hideCurrentSnackBar();

    final IconData icon;
    final Color iconColor;

    switch (type) {
      case SnackbarType.success:
        icon = Icons.check_circle_outline_rounded;
        iconColor = Colors.green.shade600;
        break;

      case SnackbarType.error:
        icon = Icons.error_outline_rounded;
        iconColor = const Color(0xFFB76E55);
        break;

      case SnackbarType.info:
        icon = Icons.info_outline_rounded;
        iconColor = isDark
            ? AppColors.champagneGold
            : AppColors.darkGold;
        break;
    }

    final backgroundColor = isDark
        ? Theme.of(context).colorScheme.surface
        : AppColors.cardBackground;

    final textColor = isDark
        ? Theme.of(context).colorScheme.onSurface
        : AppColors.black;

    final borderColor = isDark
        ? AppColors.champagneGold.withValues(alpha: 0.25)
        : AppColors.border;

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              icon,
              color: iconColor,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        duration: duration,
        margin: const EdgeInsets.all(18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: borderColor,
          ),
        ),
      ),
    );
  }

  static void success(
      BuildContext context,
      String message,
      ) {
    _show(
      context,
      message: message,
      type: SnackbarType.success,
      duration: const Duration(seconds: 1),
    );
  }

  static void error(
      BuildContext context,
      String message,
      ) {
    _show(
      context,
      message: message,
      type: SnackbarType.error,
      duration: const Duration(seconds: 1),
    );
  }

  static void info(
      BuildContext context,
      String message,
      ) {
    _show(
      context,
      message: message,
      type: SnackbarType.info,
      duration: const Duration(seconds: 1),
    );
  }
}
