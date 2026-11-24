import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '/app_state.dart';
import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/firebase_options.dart';
import '/flutter_flow/nav/nav.dart';
import '/index.dart';

/// Top-level background message handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('PushNotificationService background init error: $e');
  }
}

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  static const String _androidChannelId = 'gca_reviews_channel';
  static const String _androidChannelName = 'Review Notifications';
  static const String _androidChannelDescription =
      'Notifications for new review submissions and review status updates.';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  GoRouter? _router;
  bool _initialized = false;
  String? _lastSyncedToken;
  String? _lastSyncedUserId;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  Map<String, dynamic>? _pendingNavigationData;

  void attachRouter(GoRouter router) {
    _router = router;
    if (_pendingNavigationData != null) {
      final data = _pendingNavigationData!;
      _pendingNavigationData = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleNotificationNavigation(data);
      });
    }
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await _initLocalNotifications();
      await _requestPermissions();

      final messaging = FirebaseMessaging.instance;
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      _onMessageSub = FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      _onMessageOpenedSub =
          FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteMessageTap);

      // ignore: deprecated_member_use
      _tokenRefreshSub = messaging.onTokenRefresh.listen((newToken) {
        _syncSpecificToken(newToken);
      });

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleRemoteMessageTap(initialMessage);
      }
    } catch (e) {
      debugPrint('PushNotificationService init error: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    if (kIsWeb) return;

    const androidInit = AndroidInitializationSettings('@mipmap/launcher_icon');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final decoded = jsonDecode(payload);
          if (decoded is Map<String, dynamic>) {
            _handleNotificationNavigation(decoded);
          }
        } catch (e) {
          debugPrint('PushNotificationService payload decode error: $e');
        }
      },
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      const channel = AndroidNotificationChannel(
        _androidChannelId,
        _androidChannelName,
        description: _androidChannelDescription,
        importance: Importance.high,
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  Future<void> _requestPermissions() async {
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await _localNotifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
    } catch (e) {
      debugPrint('PushNotificationService permission error: $e');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ??
        message.data['title']?.toString() ??
        'Golf Club Advisor';
    final body = notification?.body ?? message.data['body']?.toString() ?? '';

    if (kIsWeb) {
      final ctx = appNavigatorKey.currentContext;
      if (ctx != null && ctx.mounted && body.isNotEmpty) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text('$title: $body'),
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      await _localNotifications.show(
        id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannelId,
            _androidChannelName,
            channelDescription: _androidChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/launcher_icon',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  }

  void _handleRemoteMessageTap(RemoteMessage message) {
    _handleNotificationNavigation(message.data);
  }

  /// Resolves the target GoRouter route name for a push notification payload.
  static String? resolveRouteNameForNotification(
    Map<String, dynamic> data,
    String currentRole,
  ) {
    final type = (data['type'] ?? '').toString().trim().toLowerCase();
    final role = currentRole.trim().toLowerCase();

    if (type == 'new_review') {
      if (role == 'admin' || role == 'subadmin') {
        return ReviewsManagementWidget.routeName;
      }
      return null;
    }

    if (type == 'review_approved' || type == 'review_rejected') {
      return MyReviewsWidget.routeName;
    }

    return null;
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    final router = _router;
    if (router == null) {
      _pendingNavigationData = data;
      return;
    }

    final routeName =
        resolveRouteNameForNotification(data, FFAppState().currentRole);
    if (routeName != null) {
      router.goNamed(routeName);
    }
  }

  Future<String?> _getCurrentToken() async {
    try {
      if (kIsWeb) {
        // ignore: deprecated_member_use
        return await FirebaseMessaging.instance.getToken();
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null) {
          // On iOS simulators or before APNs registration finishes, getToken may fail.
          debugPrint(
              'PushNotificationService: APNs token not yet available on iOS.');
        }
      }
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('PushNotificationService getToken error: $e');
      return null;
    }
  }

  String _currentPlatformName() {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      default:
        return defaultTargetPlatform.name;
    }
  }

  /// Registers the current device's FCM token in Supabase for the signed-in user.
  Future<void> syncTokenForCurrentUser() async {
    if (FFAppState().isGuest || currentUserUid.isEmpty) {
      return;
    }
    final token = await _getCurrentToken();
    if (token == null || token.isEmpty) {
      return;
    }
    await _syncSpecificToken(token);
  }

  Future<void> _syncSpecificToken(String token) async {
    final uid = currentUserUid;
    if (FFAppState().isGuest || uid.isEmpty || token.isEmpty) {
      return;
    }
    if (_lastSyncedToken == token && _lastSyncedUserId == uid) {
      return;
    }

    try {
      await SupaFlow.client.rpc(
        'register_fcm_token',
        params: {
          'p_token': token,
          'p_platform': _currentPlatformName(),
        },
      );
      _lastSyncedToken = token;
      _lastSyncedUserId = uid;
    } catch (e) {
      // Fallback to direct upsert if RPC isn't available yet.
      try {
        await UserFcmTokensTable().insert({
          'user_id': uid,
          'token': token,
          'platform': _currentPlatformName(),
        });
        _lastSyncedToken = token;
        _lastSyncedUserId = uid;
      } catch (fallbackErr) {
        debugPrint(
            'PushNotificationService syncToken error: $e (fallback: $fallbackErr)');
      }
    }
  }

  /// Removes this device's FCM token from Supabase when the user signs out.
  Future<void> unregisterCurrentDeviceToken() async {
    try {
      final token = _lastSyncedToken ?? await _getCurrentToken();
      _lastSyncedToken = null;
      _lastSyncedUserId = null;
      if (token == null || token.isEmpty || currentUserUid.isEmpty) {
        return;
      }
      await SupaFlow.client.rpc(
        'unregister_fcm_token',
        params: {'p_token': token},
      );
    } catch (e) {
      debugPrint('PushNotificationService unregister token error: $e');
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
    await _onMessageOpenedSub?.cancel();
  }
}
