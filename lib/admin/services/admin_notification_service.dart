
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class AdminNotificationService {
  StreamSubscription<RemoteMessage>? _messageSubscription;

  static const String _vapidKey =
      'BOMfvNa7Pt7Q5Jgi4jlAXzxY8pbLIhMONwBCDBd-_F_8euC4wWAg9OLWzAFAeUd9e-ufk7JESIr_O6hwPuuLrOk';

  Future<void> initialize({
    required void Function(RemoteMessage message) onMessage,
  }) async {
    // Admin web panel only.
    if (!kIsWeb) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null || !user.emailVerified) {
      debugPrint('Admin notification: No verified user found.');
      return;
    }

    // Verify admin custom claim.
    final tokenResult = await user.getIdTokenResult(true);

    if (tokenResult.claims?['admin'] != true) {
      debugPrint('Admin notification: User is not an admin.');
      return;
    }

    // Verify active admin profile.
    final adminDoc = await FirebaseFirestore.instance
        .collection('admin_users')
        .doc(user.uid)
        .get();

    if (!adminDoc.exists || adminDoc.data()?['status'] != 'active') {
      debugPrint('Admin notification: Admin profile is not active.');
      return;
    }

    final messaging = FirebaseMessaging.instance;

    // Ask browser permission.
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      debugPrint('Admin notification permission was not granted.');
      return;
    }

    // Get browser FCM token.
    final fcmToken = await messaging.getToken(
      vapidKey: _vapidKey,
    );

    if (fcmToken == null || fcmToken.isEmpty) {
      debugPrint('Admin notification: FCM token unavailable.');
      return;
    }

    // Save token only in the verified admin profile.
    await FirebaseFirestore.instance
        .collection('admin_users')
        .doc(user.uid)
        .update({
      'fcmTokens': FieldValue.arrayUnion([fcmToken]),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    debugPrint('Admin FCM token registered successfully.');

    // Listen for notifications while dashboard is open.
    await _messageSubscription?.cancel();

    _messageSubscription = FirebaseMessaging.onMessage.listen(onMessage);
  }

  Future<void> dispose() async {
    await _messageSubscription?.cancel();
    _messageSubscription = null;
  }
}
