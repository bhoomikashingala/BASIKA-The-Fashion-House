
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class ProfileAvatar extends StatelessWidget {
  final double radius;

  const ProfileAvatar({
    super.key,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return _defaultAvatar(context);
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              AppSnackbar.error(
                context,
                'Unable to load profile picture.',
              );
            }
          });

          return _defaultAvatar(context);
        }

        final photoUrl =
            snapshot.data?.data()?['photoUrl']?.toString().trim() ??
                user.photoURL ??
                '';

        if (photoUrl.isEmpty) {
          return _defaultAvatar(context);
        }

        return _avatarContainer(
          context,
          child: ClipOval(
            child: Image.network(
              photoUrl,
              width: radius * 2,
              height: radius * 2,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }

                return _avatarLoading(context);
              },
              errorBuilder: (context, error, stackTrace) {
                return _avatarPlaceholder(context);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _avatarContainer(
      BuildContext context, {
        required Widget child,
      }) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final gold = isDark
        ? AppColors.champagneGold
        : AppColors.gold;

    final borderColor = gold;

    final shadowColor = gold.withValues(
      alpha: isDark ? 0.12 : 0.18,
    );

    return Container(
      width: radius * 2,
      height: radius * 2,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: borderColor,
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipOval(child: child),
    );
  }

  Widget _defaultAvatar(BuildContext context) {
    return _avatarContainer(
      context,
      child: _avatarPlaceholder(context),
    );
  }

  Widget _avatarLoading(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final background = isDark
        ? const Color(0xFF302C25)
        : AppColors.cream;

    final gold = isDark
        ? AppColors.champagneGold
        : AppColors.gold;

    return Container(
      color: background,
      alignment: Alignment.center,
      child: SizedBox(
        width: radius * 0.65,
        height: radius * 0.65,
        child: CircularProgressIndicator(
          strokeWidth: 1.5,
          color: gold,
        ),
      ),
    );
  }

  Widget _avatarPlaceholder(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final background = isDark
        ? const Color(0xFF302C25)
        : AppColors.cream;

    final iconColor = isDark
        ? AppColors.champagneGold
        : AppColors.darkGold;

    return Container(
      color: background,
      alignment: Alignment.center,
      child: Icon(
        Icons.person_outline_rounded,
        color: iconColor,
        size: radius * 1.05,
      ),
    );
  }
}
