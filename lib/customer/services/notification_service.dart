
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';

/// BACKGROUND FCM HANDLER
/// Must remain a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('========== BASIKA BACKGROUND FCM ==========');
  debugPrint('Message ID: ${message.messageId}');
  debugPrint('Title: ${message.notification?.title}');
  debugPrint('Body: ${message.notification?.body}');
  debugPrint('Data: ${message.data}');

  // Notification payloads are automatically displayed by Android
  // when the app is in the background.
  // For data-only messages, display a local notification.
  if (message.notification == null) {
    final plugin = FlutterLocalNotificationsPlugin();

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await plugin.initialize(settings: settings);

    const channel = AndroidNotificationChannel(
      'basika_order_updates_v2',
      'BASIKA Order Updates',
      description: 'Premium BASIKA order notifications',
      importance: Importance.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('ring_bell'),
    );

    final androidPlugin =
    plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(channel);

    final title =
        message.data['title']?.toString() ?? 'BASIKA Order Update';

    final body =
        message.data['body']?.toString() ??
            'Your order has an update.';

    final shortId =
        message.data['shortOrderId']?.toString().trim() ?? '';

    final orderId =
        message.data['orderId']?.toString().trim() ?? '';

    final displayOrderId =
    shortId.isNotEmpty ? shortId : orderId;

    final finalBody = displayOrderId.isNotEmpty
        ? '$body\n\nORDER ID: $displayOrderId'
        : body;

    await plugin.show(
      id: message.messageId?.hashCode ?? 1001,
      title: title,
      body: finalBody,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'basika_order_updates_v2',
          'BASIKA Order Updates',
          channelDescription: 'Premium BASIKA order notifications',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('ring_bell'),
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(
            '',
            summaryText: 'BASIKA • THE FASHION HOUSE',
          ),
        ),
      ),
      payload: message.data['orderId']?.toString(),
    );
  }

  debugPrint('============================================');
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin
  _localNotifications = FlutterLocalNotificationsPlugin();

  static const Color _gold = Color(0xFFC6A15B);

  static final GlobalKey<ScaffoldMessengerState>
  scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static const AndroidNotificationChannel _channel =
  AndroidNotificationChannel(
    'basika_order_updates_v2',
    'BASIKA Order Updates',
    description: 'Premium BASIKA order notifications',
    importance: Importance.high,
    playSound: true,
    sound: RawResourceAndroidNotificationSound('ring_bell'),
  );

  static StreamSubscription<RemoteMessage>? _foregroundSubscription;
  static StreamSubscription<RemoteMessage>? _openedSubscription;
  static StreamSubscription<String>? _tokenSubscription;
  static StreamSubscription<User?>? _authSubscription;

  static StreamSubscription<
      QuerySnapshot<Map<String, dynamic>>>?
  _firestoreNotificationSubscription;

  static bool _initialized = false;

  static void Function(String? payload)? onNotificationTap;

  /// Adds order ID to notification body.
  static String _buildOrderMessage(
      String body,
      Map<String, dynamic> data,
      ) {
    final shortOrderId =
        data['shortOrderId']?.toString().trim() ?? '';

    final fullOrderId =
        data['orderId']?.toString().trim() ?? '';

    final orderId =
    shortOrderId.isNotEmpty ? shortOrderId : fullOrderId;

    if (orderId.isEmpty || body.contains('ORDER ID:')) {
      return body;
    }

    return '$body\n\nORDER ID: $orderId';
  }

  /// BASIKA luxury notification design.
  static NotificationDetails _luxuryNotificationDetails() {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        channelDescription: _channel.description,
        importance: Importance.high,
        priority: Priority.high,
        color: _gold,
        visibility: NotificationVisibility.public,
        category: AndroidNotificationCategory.message,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound(
          'ring_bell',
        ),
        icon: '@mipmap/ic_launcher',
        styleInformation: const BigTextStyleInformation(
          '',
          summaryText: 'BASIKA • THE FASHION HOUSE',
        ),
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// INITIALIZE NOTIFICATION SERVICE.
  static Future<void> initialize() async {
    if (_initialized) {
      debugPrint('BASIKA: Notification service already initialized.');
      return;
    }

    debugPrint('');
    debugPrint('========== BASIKA NOTIFICATION INIT ==========');
    debugPrint('Platform: ${kIsWeb ? 'WEB' : 'MOBILE'}');

    try {
      if (!kIsWeb) {
        // Initialize local notifications.
        const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

        const initializationSettings = InitializationSettings(
          android: androidSettings,
          iOS: DarwinInitializationSettings(),
        );

        await _localNotifications.initialize(
          settings: initializationSettings,
          onDidReceiveNotificationResponse: (response) {
            debugPrint(
              'Notification tapped: ${response.payload}',
            );
            onNotificationTap?.call(response.payload);
          },
        );

        debugPrint('Local notifications initialized.');

        final androidPlugin =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

        await androidPlugin?.createNotificationChannel(_channel);

        debugPrint('BASIKA notification channel created.');

        // Request notification permissions.
        final permissionSettings =
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        await androidPlugin?.requestNotificationsPermission();

        debugPrint(
          'FCM permission status: ${permissionSettings.authorizationStatus}',
        );

        // Enable automatic FCM initialization.
        await FirebaseMessaging.instance.setAutoInitEnabled(true);

        // Foreground FCM listener.
        _foregroundSubscription =
            FirebaseMessaging.onMessage.listen((message) {
              debugPrint('========== FOREGROUND FCM ==========');
              debugPrint('Message ID: ${message.messageId}');
              debugPrint('Data: ${message.data}');

              unawaited(_showLocalNotification(message));
            });

        // Notification opened from background.
        _openedSubscription =
            FirebaseMessaging.onMessageOpenedApp.listen((message) {
              debugPrint('FCM notification opened from background.');

              onNotificationTap?.call(
                message.data['orderId']?.toString(),
              );
            });

        // Notification opened from terminated state.
        final initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

        if (initialMessage != null) {
          debugPrint('App opened from terminated FCM notification.');

          onNotificationTap?.call(
            initialMessage.data['orderId']?.toString(),
          );
        }

        // FCM token refresh listener.
        _tokenSubscription =
            FirebaseMessaging.instance.onTokenRefresh.listen((token) {
              debugPrint('========== FCM TOKEN REFRESHED ==========');
              unawaited(_saveToken(token));
            });
      }

      // Listen for authentication changes.
      _authSubscription =
          FirebaseAuth.instance.authStateChanges().listen((user) {
            debugPrint('========== BASIKA AUTH DEBUG ==========');

            if (user != null) {
              debugPrint('Customer logged in.');
              debugPrint('Customer UID: ${user.uid}');
              debugPrint('Customer Email: ${user.email}');

              if (!kIsWeb) {
                unawaited(_saveToken());
              }

              unawaited(_listenToCustomerNotifications(user));
            } else {
              debugPrint('No customer logged in.');

              _firestoreNotificationSubscription?.cancel();
              _firestoreNotificationSubscription = null;
            }

            debugPrint('========================================');
          });

      _initialized = true;

      debugPrint('BASIKA Notification Service Initialized.');
      debugPrint('============================================');
    } catch (e, stackTrace) {
      _initialized = false;

      debugPrint('NOTIFICATION INITIALIZATION ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');
    }
  }

  /// SAVE CUSTOMER FCM TOKEN TO FIRESTORE.
  static Future<void> _saveToken([
    String? refreshedToken,
  ]) async {
    try {
      debugPrint('========== BASIKA SAVE FCM TOKEN ==========');

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        debugPrint('FCM TOKEN ERROR: No logged-in user.');
        return;
      }

      if (kIsWeb) {
        debugPrint('FCM TOKEN: Skipped on web.');
        return;
      }

      debugPrint('Logged-in UID: ${user.uid}');

      // Get FCM token.
      final token = refreshedToken ??
          await FirebaseMessaging.instance.getToken();

      if (token == null || token.isEmpty) {
        debugPrint('FCM TOKEN ERROR: Token is null or empty.');
        return;
      }

      debugPrint(
        'FCM TOKEN GENERATED: ${token.substring(0, token.length > 12 ? 12 : token.length)}...',
      );

      // Save token in the logged-in user's document.
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('FCM TOKEN SAVED SUCCESSFULLY.');
      debugPrint('Firestore path: users/${user.uid}');
      debugPrint('============================================');
    } catch (e, stackTrace) {
      debugPrint('========== FCM TOKEN SAVE FAILED ==========');
      debugPrint('FCM TOKEN SAVE ERROR: $e');
      debugPrint('FCM TOKEN STACK TRACE: $stackTrace');
      debugPrint('============================================');
    }
  }

  /// FIRESTORE CUSTOMER NOTIFICATION LISTENER.
  static Future<void> _listenToCustomerNotifications(
      User user,
      ) async {
    debugPrint('========== FIRESTORE LISTENER START ==========');
    debugPrint('Customer UID: ${user.uid}');

    await _firestoreNotificationSubscription?.cancel();

    bool isFirstSnapshot = true;

    _firestoreNotificationSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .snapshots()
        .listen(
          (snapshot) {
        debugPrint('Firestore snapshot received.');
        debugPrint(
          'Total notification documents: ${snapshot.docs.length}',
        );

        // Ignore existing documents when listener first connects.
        if (isFirstSnapshot) {
          isFirstSnapshot = false;

          debugPrint(
            'Listener active. Existing notifications: ${snapshot.docs.length}',
          );
          debugPrint('Waiting for new notifications...');
          return;
        }

        for (final change in snapshot.docChanges) {
          debugPrint('Change type: ${change.type}');

          if (change.type == DocumentChangeType.added) {
            final data = change.doc.data();

            debugPrint('NEW FIRESTORE NOTIFICATION RECEIVED');
            debugPrint('Notification ID: ${change.doc.id}');
            debugPrint('Title: ${data?['title']}');
            debugPrint('Body: ${data?['body']}');
            debugPrint('Order ID: ${data?['orderId']}');

            unawaited(
              _showFirestoreNotification(
                change.doc.id,
                data!,
              ),
            );
          }
        }

        debugPrint('==============================================');
      },
      onError: (error, stackTrace) {
        debugPrint('FIRESTORE LISTENER ERROR: $error');
        debugPrint('FIRESTORE STACK TRACE: $stackTrace');
      },
      onDone: () {
        debugPrint('Firestore notification stream closed.');
      },
    );

    debugPrint('Firestore listener subscription created.');
  }

  /// SHOW FIRESTORE NOTIFICATION ON MOBILE.
  static Future<void> _showFirestoreNotification(
      String id,
      Map<String, dynamic> data,
      ) async {
    try {
      final title =
          data['title']?.toString() ?? 'BASIKA Order Update';

      final body =
          data['body']?.toString() ??
              'Your order has been updated.';

      final orderMessage = _buildOrderMessage(body, data);

      debugPrint('========== SHOW FIRESTORE NOTIFICATION ==========');
      debugPrint('Notification ID: $id');
      debugPrint('Title: $title');
      debugPrint('Body: $orderMessage');

      if (kIsWeb) {
        debugPrint('WEB: Local notification skipped.');
        return;
      }

      await _localNotifications.show(
        id: id.hashCode & 0x7fffffff,
        title: title,
        body: orderMessage,
        notificationDetails: _luxuryNotificationDetails(),
        payload: data['orderId']?.toString(),
      );

      debugPrint('FIRESTORE LOCAL NOTIFICATION DISPLAY REQUEST SENT.');
      debugPrint('=================================================');
    } catch (e, stackTrace) {
      debugPrint('FIRESTORE LOCAL NOTIFICATION ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');
    }
  }

  /// SHOW FOREGROUND FCM NOTIFICATION.
  static Future<void> _showLocalNotification(
      RemoteMessage message,
      ) async {
    try {
      final notification = message.notification;

      final title =
          notification?.title ??
              message.data['title']?.toString() ??
              'BASIKA Order Update';

      final body =
          notification?.body ??
              message.data['body']?.toString() ??
              'Your order has an update.';

      final orderMessage = _buildOrderMessage(
        body,
        message.data,
      );

      debugPrint('Showing FCM local notification.');
      debugPrint('Title: $title');
      debugPrint('Body: $orderMessage');

      await _localNotifications.show(
        id: message.messageId?.hashCode ?? message.hashCode,
        title: title,
        body: orderMessage,
        notificationDetails: _luxuryNotificationDetails(),
        payload: message.data['orderId']?.toString(),
      );

      debugPrint('FCM LOCAL NOTIFICATION DISPLAYED.');
    } catch (e, stackTrace) {
      debugPrint('FCM LOCAL NOTIFICATION ERROR: $e');
      debugPrint('FCM STACK TRACE: $stackTrace');
    }
  }

  /// REMOVE CUSTOMER FCM TOKEN.
  static Future<void> removeToken() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        debugPrint('REMOVE TOKEN: No logged-in customer.');
        return;
      }

      await _firestoreNotificationSubscription?.cancel();
      _firestoreNotificationSubscription = null;

      if (kIsWeb) {
        debugPrint('WEB: Firestore listener stopped.');
        return;
      }

      final token = await FirebaseMessaging.instance.getToken();

      if (token == null || token.isEmpty) {
        debugPrint('REMOVE TOKEN: Token not found.');
        return;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'fcmTokens': FieldValue.arrayRemove([token]),
      });

      debugPrint('Customer FCM token removed successfully.');
    } catch (e, stackTrace) {
      debugPrint('FCM TOKEN REMOVAL ERROR: $e');
      debugPrint('FCM TOKEN REMOVAL STACK TRACE: $stackTrace');
    }
  }
}
