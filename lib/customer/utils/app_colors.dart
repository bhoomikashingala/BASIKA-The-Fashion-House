
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // BRAND COLORS
  static const Color black = Color(0xFF111111);
  static const Color gold = Color(0xFFC5A46D);
  static const Color cream = Color(0xFFF8F5EF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGold = Color(0xFFE8DFC9);
  static const Color darkGold = Color(0xFFA8864D);
  static const Color champagneGold = Color(0xFFD6B878);

  // LIGHT THEME
  static const Color lightBackground = Color(0xFFF8F5EF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightInput = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF111111);
  static const Color lightSecondaryText = Color(0xFF77736C);
  static const Color lightHintText = Color(0xFFAAA49A);
  static const Color lightBorder = Color(0xFFE8E2D8);

  // DARK THEME
  static const Color darkBackground = Color(0xFF090909);
  static const Color darkCard = Color(0xFF151515);
  static const Color darkInput = Color(0xFF1D1D1D);
  static const Color darkText = Color(0xFFF5F1E8);
  static const Color darkSecondaryText = Color(0xFFAAA49A);
  static const Color darkHintText = Color(0xFF77716A);
  static const Color darkBorder = Color(0xFF393125);

  // LEGACY / DEFAULT LIGHT COLORS
  static const Color textPrimary = lightText;
  static const Color textSecondary = lightSecondaryText;
  static const Color hintText = lightHintText;

  static const Color background = lightBackground;
  static const Color cardBackground = lightCard;
  static const Color inputBackground = lightInput;

  static const Color border = lightBorder;
  static const Color focusedBorder = gold;

  // STATUS COLORS
  static const Color success = Color(0xFF388E3C);
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFED9B28);

  // BUTTON COLORS
  static const Color primaryButton = black;
  static const Color primaryButtonText = white;
  static const Color secondaryButton = gold;
  static const Color secondaryButtonText = black;
  // static const Color darkBackground = Color(0xFF171613);
}
