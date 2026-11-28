
import 'package:flutter/material.dart';

import '../../basika_luxury_background.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class HomeCategoriesPage extends StatelessWidget {
  final List<String> categories;
  final ValueChanged<String> onCategoryTap;

  const HomeCategoriesPage({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  void _handleCategoryTap(
      BuildContext context,
      String category,
      ) {
    try {
      onCategoryTap(category);
    } catch (e) {
      if (!context.mounted) return;

      AppSnackbar.error(
        context,
        'Unable to open this category. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final primaryText =
    isDark ? Colors.white : AppColors.black;

    final secondaryText =
    isDark ? Colors.white70 : AppColors.textSecondary;

    final accentColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;

    final goldColor =
    isDark ? AppColors.champagneGold : AppColors.gold;

    final cardColor = isDark
        ? const Color(0xFF211F1B)
        : AppColors.cardBackground;

    final iconBackground = isDark
        ? const Color(0xFF302C25)
        : AppColors.cream;

    final borderColor = isDark
        ? AppColors.champagneGold.withValues(alpha: 0.30)
        : AppColors.lightGold;

    return BASIKALuxuryBackground(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            // SECTION LABEL

            Row(
              children: [
                Container(
                  width: 23,
                  height: 1,
                  color: goldColor,
                ),
                const SizedBox(width: 9),
                Text(
                  'CURATED COLLECTIONS',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 2.2,
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // PAGE TITLE

            Text(
              'Explore Categories',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 27,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              'Find your style, discover your elegance.',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.25,
                color: secondaryText,
              ),
            ),

            const SizedBox(height: 22),

            // CATEGORY GRID

            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: categories.isNotEmpty
                    ? categories.length - 1
                    : 0,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 13,
                  mainAxisSpacing: 13,
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, index) {
                  final category = categories[index + 1];

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(17),
                      onTap: () =>
                          _handleCategoryTap(context, category),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: borderColor,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.12 : 0.035,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 53,
                              height: 53,
                              decoration: BoxDecoration(
                                color: iconBackground,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: borderColor,
                                  width: 0.8,
                                ),
                              ),
                              child: Icon(
                                Icons.shopping_bag_outlined,
                                color: accentColor,
                                size: 25,
                              ),
                            ),

                            const SizedBox(height: 12),

                            Padding(
                              padding:
                              const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Text(
                                category,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                  color: primaryText,
                                ),
                              ),
                            ),

                            const SizedBox(height: 7),

                            Container(
                              width: 22,
                              height: 1,
                              color: goldColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
