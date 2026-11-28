
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class HomeSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String searchText;
  final ValueChanged<String> onChanged;

  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.searchText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF22211E)
        : AppColors.cardBackground;

    final primaryText = isDark
        ? Colors.white
        : AppColors.black;

    final secondaryText = isDark
        ? Colors.white54
        : AppColors.hintText;

    final accentColor = isDark
        ? AppColors.champagneGold
        : AppColors.darkGold;

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : AppColors.border;

    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.18)
        : AppColors.black.withValues(alpha: 0.045);

    final labelBackground = isDark
        ? const Color(0xFF302C23)
        : AppColors.cream;

    final labelBorder = isDark
        ? AppColors.champagneGold.withValues(alpha: 0.35)
        : AppColors.lightGold;

    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: borderColor,
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 17),

          Icon(
            Icons.search_rounded,
            color: accentColor,
            size: 24,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: primaryText,
              ),
              cursorColor: AppColors.gold,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search designer styles...',
                hintStyle: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 17,
                ),
              ),
            ),
          ),

          if (searchText.isNotEmpty)
            IconButton(
              onPressed: () {
                controller.clear();
                onChanged('');
              },
              icon: Icon(
                Icons.close_rounded,
                color: accentColor,
                size: 19,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 13),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: labelBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: labelBorder,
                    width: 0.7,
                  ),
                ),
                child: Text(
                  'SEARCH',
                  style: TextStyle(
                    fontSize: 8,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
