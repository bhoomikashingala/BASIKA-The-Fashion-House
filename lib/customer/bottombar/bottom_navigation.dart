
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../basika_luxury_background.dart';
import '../utils/app_colors.dart';

class HomeBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final CollectionReference<Map<String, dynamic>> cartRef;
  final GlobalKey cartIconInactiveKey;
  final GlobalKey cartIconActiveKey;

  const HomeBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.cartRef,
    required this.cartIconInactiveKey,
    required this.cartIconActiveKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final selectedColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;

    final unselectedColor = isDark
        ? Colors.white60
        : AppColors.textSecondary;

    final backgroundColor = isDark
        ? const Color(0xFF171613)
        : AppColors.white;

    final borderColor = isDark
        ? AppColors.champagneGold.withValues(alpha: 0.25)
        : AppColors.lightGold;

    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.20)
        : AppColors.black.withValues(alpha: 0.045);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: cartRef.snapshots(),
      builder: (context, snapshot) {
        final itemCount = (snapshot.data?.docs ?? []).fold<int>(
          0,
              (total, doc) =>
          total +
              ((doc.data()['quantity'] as num?)?.toInt() ?? 0),
        );

        return Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border(
              top: BorderSide(
                color: borderColor,
                width: 0.8,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(
                top: 9,
                bottom: 5,
              ),
              child: BottomNavigationBar(
                currentIndex: selectedIndex,
                onTap: onTap,
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                elevation: 0,
                selectedItemColor: selectedColor,
                unselectedItemColor: unselectedColor,
                selectedFontSize: 10,
                unselectedFontSize: 10,
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
                showUnselectedLabels: true,
                items: [
                  _buildNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                  ),
                  _buildNavItem(
                    icon: Icons.grid_view_outlined,
                    activeIcon: Icons.grid_view_rounded,
                    label: 'Categories',
                  ),
                  _buildNavItem(
                    icon: Icons.favorite_border_rounded,
                    activeIcon: Icons.favorite_rounded,
                    label: 'Wishlist',
                  ),
                  _buildNavItem(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Profile',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildBottomCartIcon(
                      itemCount,
                      selected: false,
                      isDark: isDark,
                    ),
                    activeIcon: _buildBottomCartIcon(
                      itemCount,
                      selected: true,
                      isDark: isDark,
                    ),
                    label: 'Cart',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  BottomNavigationBarItem _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    return BottomNavigationBarItem(
      icon: Icon(icon, size: 23),
      activeIcon: Icon(activeIcon, size: 24),
      label: label,
    );
  }

  Widget _buildBottomCartIcon(
      int itemCount, {
        required bool selected,
        required bool isDark,
      }) {
    final badgeColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;

    final badgeTextColor =
    isDark ? const Color(0xFF171613) : AppColors.white;

    final badgeBorderColor =
    isDark ? const Color(0xFF171613) : AppColors.white;

    return SizedBox(
      key: selected ? cartIconActiveKey : cartIconInactiveKey,
      width: 34,
      height: 30,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Icon(
            selected
                ? Icons.shopping_bag_rounded
                : Icons.shopping_bag_outlined,
            size: 24,
          ),
          if (itemCount > 0)
            Positioned(
              right: -7,
              top: -7,
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: 17,
                  minHeight: 17,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: badgeBorderColor,
                    width: 1.2,
                  ),
                ),
                child: Text(
                  itemCount > 99 ? '99+' : '$itemCount',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
