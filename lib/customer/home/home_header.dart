
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class HomeHeader extends StatelessWidget {
  final FirebaseFirestore firestore;
  final User? user;
  final VoidCallback onProfileTap;

  const HomeHeader({
    super.key,
    required this.firestore,
    required this.user,
    required this.onProfileTap,
  });

  // MARK ALL NOTIFICATIONS AS READ
  Future<void> _markAllNotificationsAsRead() async {
    if (user == null) return;

    try {
      final snapshot = await firestore
          .collection('users')
          .doc(user!.uid)
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();

      if (snapshot.docs.isEmpty) return;

      final batch = firestore.batch();

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {
          'isRead': true,
        });
      }

      await batch.commit();
    } catch (e) {
      debugPrint('MARK ALL READ ERROR: $e');
    }
  }

  // OPEN NOTIFICATION HISTORY
  void _showNotifications(BuildContext context) {
    if (user == null) return;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = isDark ? Colors.white : AppColors.black;
    final secondaryTextColor =
    isDark ? Colors.white70 : AppColors.textSecondary;
    final borderColor =
    isDark ? Colors.white12 : AppColors.border;
    final goldColor =
    isDark ? AppColors.champagneGold : AppColors.gold;
    final accentColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;
    final iconBackground =
    isDark ? const Color(0xFF30291F) : AppColors.lightGold;

    _markAllNotificationsAsRead();

    showModalBottomSheet(
      context: context,
      backgroundColor: backgroundColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.70,
            child: Column(
              children: [
                const SizedBox(height: 12),

                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: goldColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 14, 18),
                  child: Row(
                    children: [
                      Container(
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          color: iconBackground,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.notifications_active_outlined,
                          color: accentColor,
                          size: 21,
                        ),
                      ),

                      const SizedBox(width: 13),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NOTIFICATIONS',
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.7,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Your latest updates',
                              style: TextStyle(
                                color: secondaryTextColor,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: Icon(
                          Icons.close_rounded,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),

                Divider(
                  height: 1,
                  color: borderColor,
                ),

                Expanded(
                  child: StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: firestore
                        .collection('users')
                        .doc(user!.uid)
                        .collection('notifications')
                        .orderBy(
                      'createdAt',
                      descending: true,
                    )
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Unable to load notifications.',
                            style: TextStyle(
                              color: secondaryTextColor,
                            ),
                          ),
                        );
                      }

                      if (snapshot.connectionState ==
                          ConnectionState.waiting &&
                          !snapshot.hasData) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: goldColor,
                          ),
                        );
                      }

                      final docs = snapshot.data?.docs ?? [];

                      if (docs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                height: 76,
                                width: 76,
                                decoration: BoxDecoration(
                                  color: iconBackground,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.notifications_none_rounded,
                                  size: 38,
                                  color: accentColor,
                                ),
                              ),

                              const SizedBox(height: 16),

                              Text(
                                'No notifications yet',
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                'We will notify you when something arrives.',
                                style: TextStyle(
                                  color: secondaryTextColor,
                                  fontSize: 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: docs.length,
                        separatorBuilder: (_, __) =>
                        const SizedBox(height: 11),
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data();

                          final isRead = data['isRead'] == true;

                          final title =
                          (data['title'] ?? 'Notification').toString();

                          final body =
                          (data['body'] ?? '').toString();

                          final shortOrderId =
                          (data['shortOrderId'] ?? '').toString();

                          final createdAt = data['createdAt'];

                          String dateText = '';

                          if (createdAt is Timestamp) {
                            final date = createdAt.toDate();

                            final day =
                            date.day.toString().padLeft(2, '0');

                            final month =
                            date.month.toString().padLeft(2, '0');

                            final hour = date.hour % 12 == 0
                                ? 12
                                : date.hour % 12;

                            final minute =
                            date.minute.toString().padLeft(2, '0');

                            final period =
                            date.hour >= 12 ? 'PM' : 'AM';

                            dateText =
                            '$day/$month/${date.year} • '
                                '$hour:$minute $period';
                          }

                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              if (!isRead) {
                                try {
                                  await doc.reference.update({
                                    'isRead': true,
                                  });
                                } catch (e) {
                                  debugPrint('MARK READ ERROR: $e');
                                }
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isRead ? borderColor : goldColor,
                                  width: isRead ? 0.8 : 1.2,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 42,
                                    width: 42,
                                    decoration: BoxDecoration(
                                      color: iconBackground,
                                      borderRadius:
                                      BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      Icons.local_shipping_outlined,
                                      color: accentColor,
                                      size: 22,
                                    ),
                                  ),

                                  const SizedBox(width: 13),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title,
                                          style: TextStyle(
                                            color: textColor,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Text(
                                          body,
                                          style: TextStyle(
                                            color: secondaryTextColor,
                                            fontSize: 12,
                                            height: 1.5,
                                          ),
                                        ),

                                        if (shortOrderId.isNotEmpty) ...[
                                          const SizedBox(height: 7),

                                          Text(
                                            'ORDER #$shortOrderId',
                                            style: TextStyle(
                                              color: accentColor,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                        ],

                                        if (dateText.isNotEmpty) ...[
                                          const SizedBox(height: 7),

                                          Text(
                                            dateText,
                                            style: TextStyle(
                                              color: secondaryTextColor,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),

                                  if (!isRead)
                                    Container(
                                      height: 9,
                                      width: 9,
                                      margin: const EdgeInsets.only(
                                        top: 5,
                                        left: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: goldColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardColor = theme.cardColor;
    final textColor = isDark ? Colors.white : AppColors.black;
    final secondaryTextColor =
    isDark ? Colors.white70 : AppColors.textSecondary;
    final borderColor =
    isDark ? Colors.white12 : AppColors.border;
    final goldColor =
    isDark ? AppColors.champagneGold : AppColors.gold;
    final accentColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: user == null
          ? null
          : firestore
          .collection('users')
          .doc(user!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();

        final firestoreName =
            data?['name']?.toString().trim() ?? '';

        final name = firestoreName.isNotEmpty
            ? firestoreName
            : (user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!
            : 'Fashion Lover');

        final photoUrl =
            data?['photoUrl']?.toString() ?? user?.photoURL ?? '';

        return Container(
          padding: const EdgeInsets.fromLTRB(17, 15, 17, 14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.20)
                    : AppColors.black.withValues(alpha: 0.045),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BASIKA',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 29,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 3.5,
                            color: textColor,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          'THE FASHION HOUSE',
                          style: TextStyle(
                            fontSize: 8,
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.w600,
                            color: accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // PROFILE
                  InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: onProfileTap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: goldColor,
                              width: 1.3,
                            ),
                          ),
                          child: ClipOval(
                            child: photoUrl.isNotEmpty
                                ? CachedNetworkImage(
                              imageUrl: photoUrl,
                              width: 38,
                              height: 38,
                              fit: BoxFit.cover,
                              memCacheWidth: 150,
                              placeholder: (_, __) => Icon(
                                Icons.person_outline,
                                color: accentColor,
                              ),
                              errorWidget: (_, __, ___) => Icon(
                                Icons.person_outline,
                                color: accentColor,
                              ),
                            )
                                : Icon(
                              Icons.person_outline,
                              color: accentColor,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 90,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),

                              const SizedBox(height: 3),

                              Text(
                                'MEMBER',
                                style: TextStyle(
                                  fontSize: 8,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w600,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Divider(
                height: 1,
                thickness: 0.7,
                color: borderColor,
              ),

              const SizedBox(height: 11),

              // TAGLINE + NOTIFICATION BELL
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'CURATED STYLE  •  TIMELESS ELEGANCE',
                      style: TextStyle(
                        fontSize: 8,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w600,
                        color: secondaryTextColor,
                      ),
                    ),
                  ),

                  if (user != null)
                    StreamBuilder<
                        QuerySnapshot<Map<String, dynamic>>>(
                      stream: firestore
                          .collection('users')
                          .doc(user!.uid)
                          .collection('notifications')
                          .where('isRead', isEqualTo: false)
                          .snapshots(),
                      builder: (context, notificationSnapshot) {
                        final unreadCount =
                            notificationSnapshot.data?.docs.length ?? 0;

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _showNotifications(context),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.notifications_none_rounded,
                                  color: accentColor,
                                  size: 23,
                                ),
                              ),
                            ),

                            if (unreadCount > 0)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: goldColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
