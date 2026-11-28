
import 'package:basika/customer/bottombar/personal_information_screen.dart';
import 'package:basika/theme/theme_settings_tile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../profile_service.dart';
import '../order/my_addresses_screen.dart';
import '../order/my_orders_screen.dart';
import '../screens/profile_avatar.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class HomeProfilePage extends StatelessWidget {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final ProfileService profileService;
  final VoidCallback onMessage;
  final VoidCallback onWishlistTap;
  final VoidCallback onLogout;

  const HomeProfilePage({
    super.key,
    required this.auth,
    required this.firestore,
    required this.profileService,
    required this.onMessage,
    required this.onWishlistTap,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final primaryText = colors.onSurface;

    final secondaryText = isDark
        ? colors.onSurfaceVariant
        : AppColors.textSecondary;

    final accent = isDark
        ? AppColors.champagneGold
        : AppColors.darkGold;

    final gold = isDark
        ? AppColors.champagneGold
        : AppColors.gold;

    final cardColor = colors.surface;

    if (user == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_outline_rounded,
              color: accent,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              'Please login first.',
              style: TextStyle(
                color: primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: firestore
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildErrorView(context);
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(
              color: accent,
              strokeWidth: 2,
            ),
          );
        }

        final data = snapshot.data?.data();

        final firestoreName =
            data?['name']?.toString().trim() ?? '';

        final name = firestoreName.isNotEmpty
            ? firestoreName
            : (user.displayName?.trim().isNotEmpty == true
            ? user.displayName!
            : 'BASIKA User');

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PAGE HEADING

              _sectionHeading(
                context,
                'MY PROFILE',
              ),

              const SizedBox(height: 9),

              Text(
                'Personal Space',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: primaryText,
                  letterSpacing: -0.7,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Your account, your preferences, your BASIKA experience.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: secondaryText,
                ),
              ),

              const SizedBox(height: 16),

              Container(
                width: 48,
                height: 2,
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 25),

              // PROFILE CARD

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isDark
                        ? colors.outlineVariant.withValues(alpha: 0.45)
                        : AppColors.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryText.withValues(
                        alpha: isDark ? 0.08 : 0.035,
                      ),
                      blurRadius: 20,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // PROFILE IMAGE

                    const ProfileAvatar(radius: 68),

                    const SizedBox(height: 20),

                    // USER NAME

                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: primaryText,
                        letterSpacing: 0.1,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // USER EMAIL

                    Text(
                      user.email ?? '',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: secondaryText,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // MEMBER LABEL

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: gold.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        'BASIKA MEMBER',
                        style: TextStyle(
                          color: accent,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // ACCOUNT SECTION

              _sectionHeading(context, 'YOUR ACCOUNT'),

              const SizedBox(height: 13),

              _menuCard(
                context: context,
                children: [
                  _profileTile(
                    context: context,
                    icon: Icons.person_outline_rounded,
                    title: 'Personal Information',
                    subtitle: 'Manage your personal details',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PersonalInformationScreen(
                            auth: auth,
                            firestore: firestore,
                            profileService: profileService,
                          ),
                        ),
                      );
                    },
                  ),

                  _tileDivider(context),

                  _profileTile(
                    context: context,
                    icon: Icons.shopping_bag_outlined,
                    title: 'My Orders',
                    subtitle: 'View your orders and their status',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyOrdersScreen(),
                        ),
                      );
                    },
                  ),

                  _tileDivider(context),

                  _profileTile(
                    context: context,
                    icon: Icons.location_on_outlined,
                    title: 'My Addresses',
                    subtitle: 'Manage your delivery addresses',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyAddressesScreen(),
                        ),
                      );
                    },
                  ),

                  _tileDivider(context),

                  _profileTile(
                    context: context,
                    icon: Icons.favorite_border_rounded,
                    title: 'My Wishlist',
                    subtitle: 'Your favourite collections',
                    onTap: onWishlistTap,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // PREFERENCES SECTION

              _sectionHeading(context, 'PREFERENCES'),

              const SizedBox(height: 13),

              _menuCard(
                context: context,
                children: [
                  // THEME SETTING

                   ThemeSettingsTile(),

                  _tileDivider(context),

                  _profileTile(
                    context: context,
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    subtitle: 'App preferences and settings',
                    onTap: () {
                      AppSnackbar.info(
                        context,
                        'Settings feature coming soon.',
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // LOGOUT

              _buildLogoutTile(context),

              const SizedBox(height: 35),

              // BRAND FOOTER

              Center(
                child: Column(
                  children: [
                    Text(
                      'BASIKA',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                        color: primaryText,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      'THE FASHION HOUSE',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 2.5,
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'CURATED STYLE • TIMELESS ELEGANCE',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.1,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  // ERROR VIEW

  Widget _buildErrorView(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 42,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to load your profile.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SECTION HEADING

  Widget _sectionHeading(
      BuildContext context,
      String title,
      ) {
    final theme = Theme.of(context);

    final accent = theme.brightness == Brightness.dark
        ? AppColors.champagneGold
        : AppColors.darkGold;

    return Text(
      title,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: accent,
        letterSpacing: 2,
      ),
    );
  }

  // MENU CARD

  Widget _menuCard({
    required BuildContext context,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? colors.outlineVariant.withValues(alpha: 0.45)
              : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.onSurface.withValues(
              alpha: isDark ? 0.06 : 0.025,
            ),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: colors.surface,
          child: Column(
            children: children,
          ),
        ),
      ),
    );
  }

  // MENU DIVIDER

  Widget _tileDivider(BuildContext context) {
    final theme = Theme.of(context);

    return Divider(
      height: 1,
      thickness: 0.7,
      indent: 60,
      endIndent: 15,
      color: theme.brightness == Brightness.dark
          ? theme.colorScheme.outlineVariant.withValues(alpha: 0.35)
          : AppColors.border,
    );
  }

  // PROFILE MENU TILE

  Widget _profileTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final accent = isDark
        ? AppColors.champagneGold
        : AppColors.darkGold;

    final gold = isDark
        ? AppColors.champagneGold
        : AppColors.gold;

    return ListTile(
      onTap: onTap,
      splashColor: gold.withValues(alpha: 0.10),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 7,
      ),
      leading: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: gold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: gold.withValues(alpha: 0.18),
          ),
        ),
        child: Icon(
          icon,
          color: accent,
          size: 21,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: TextStyle(
            fontSize: 10,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 13,
        color: colors.onSurfaceVariant,
      ),
    );
  }

  // LOGOUT TILE

  Widget _buildLogoutTile(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onLogout,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors.error.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.logout_rounded,
              color: colors.error,
              size: 21,
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Text(
                'Logout',
                style: TextStyle(
                  color: colors.error,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,
              color: colors.error,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
