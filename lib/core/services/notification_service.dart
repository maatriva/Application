import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../network/api_client.dart';
import '../utils/app_log.dart';
import 'providers.dart';

/// Top-level background message handler for FCM.
/// Must be annotated with `@pragma('vm:entry-point')` so Flutter engine can locate it.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  AppLog.d(
    'Handling background FCM notification: ${message.messageId} - data: ${message.data}',
    tag: 'FCM_BG',
  );
}

/// Service that coordinates incoming FCM push notification tokens, emergency channels,
/// friendly permission prompts, and deep-link navigation.
class NotificationService {
  final FirebaseMessaging _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _localNotifications;

  StreamSubscription<String>? _tokenRefreshSubscription;
  String? _cachedToken;
  bool _isInitialized = false;

  NotificationService({
    FirebaseMessaging? firebaseMessaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _firebaseMessaging = firebaseMessaging ?? FirebaseMessaging.instance,
       _localNotifications =
           localNotifications ?? FlutterLocalNotificationsPlugin();

  static const String emergencyChannelId = 'maatriva_emergency_channel';
  static const String emergencyChannelName = 'MAATRIVA Emergencies';
  static const String emergencyChannelDescription =
      'High priority alerts for baby physiological warnings and safety emergencies.';

  /// Requests permissions, configures high-importance channel, and binds notification listeners.
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // 1. Configure Android high-priority channel details
      const androidInitSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const iosInitSettings = DarwinInitializationSettings(
        requestAlertPermission: false, // Prompt politely via friendly UX first
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidInitSettings,
        iOS: iosInitSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onDidReceiveLocalNotification,
      );

      // 2. Create custom emergency notification channel on Android
      final androidNotificationPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidNotificationPlugin != null) {
        await androidNotificationPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            emergencyChannelId,
            emergencyChannelName,
            description: emergencyChannelDescription,
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
            showBadge: true,
          ),
        );
      }

      // 3. Foreground notifications handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        AppLog.d(
          'Received foreground notification message: ${message.notification?.title}',
          tag: 'FCM',
        );
        _showLocalNotification(message);
      });

      // 4. Background notification clicked handler
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        AppLog.d(
          'FCM notification clicked from background: ${message.data}',
          tag: 'FCM',
        );
        _handleNotificationNavigation(message.data);
      });

      // 5. Terminated state notification clicked handler
      final initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        AppLog.d(
          'App launched from terminated state via FCM: ${initialMessage.data}',
          tag: 'FCM',
        );
        _handleNotificationNavigation(initialMessage.data);
      }

      _isInitialized = true;
    } catch (e) {
      AppLog.w(
        'NotificationService initialize failed or Firebase unconfigured: $e',
        tag: 'FCM',
      );
    }
  }

  /// Friendly permission prompt explaining why notifications help parents monitor their baby.
  /// Avoids aggressive permission requests by showing a transparent modal first.
  Future<bool> requestPermissionWithFriendlyExplanation(
    BuildContext context,
  ) async {
    try {
      final settings = await _firebaseMessaging.getNotificationSettings();
      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        return true;
      }

      if (!context.mounted) return false;

      final bool? proceed = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (ctx) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3EDFA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Color(0xFF8855EC),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Enable Baby Safety Alerts',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1B2E),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Receive immediate critical notifications if your baby is crying, rolling over, or experiencing abnormal vitals. We only send notifications for urgent baby care.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                        side: BorderSide(color: Colors.grey.shade300),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Not Now'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8855EC),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Enable Alerts'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      if (proceed != true) {
        return false;
      }

      final requested = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      return requested.authorizationStatus == AuthorizationStatus.authorized ||
          requested.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      AppLog.w('Notification permission request error: $e', tag: 'FCM');
      return false;
    }
  }

  /// Retrieves client FCM device registration token.
  Future<String?> getDeviceToken() async {
    try {
      _cachedToken = await _firebaseMessaging.getToken();
      return _cachedToken;
    } catch (e) {
      AppLog.w('Could not obtain FCM device token: $e', tag: 'FCM');
      return null;
    }
  }

  /// Registers or updates device token with backend `POST /notifications/token`.
  /// Subscribes to `onTokenRefresh` to keep token updated throughout session.
  Future<void> registerTokenWithBackend(ApiClient apiClient) async {
    try {
      final token = await getDeviceToken();
      if (token == null || token.trim().isEmpty) return;

      final platform = defaultTargetPlatform == TargetPlatform.android
          ? 'android'
          : defaultTargetPlatform == TargetPlatform.iOS
          ? 'ios'
          : 'web';

      await apiClient.post(
        '/notifications/token',
        body: {'token': token, 'platform': platform},
        requireAuth: true,
      );
      AppLog.d('Registered push token with backend successfully', tag: 'FCM');

      // Bind token refresh handler
      _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = _firebaseMessaging.onTokenRefresh.listen((
        newToken,
      ) async {
        if (newToken.isEmpty) return;
        _cachedToken = newToken;
        try {
          await apiClient.post(
            '/notifications/token',
            body: {'token': newToken, 'platform': platform},
            requireAuth: true,
          );
          AppLog.d('Updated refreshed push token with backend', tag: 'FCM');
        } catch (e) {
          AppLog.w('Failed to register refreshed push token: $e', tag: 'FCM');
        }
      });
    } catch (e) {
      AppLog.w('Failed to register push token with backend: $e', tag: 'FCM');
    }
  }

  /// Removes push token from backend during logout `DELETE /notifications/token`.
  Future<void> deleteTokenFromBackend(ApiClient apiClient) async {
    try {
      _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = null;

      final token = _cachedToken ?? await getDeviceToken();
      if (token != null && token.isNotEmpty) {
        await apiClient.delete(
          '/notifications/token',
          body: {'token': token},
          requireAuth: true,
        );
        AppLog.d('Deleted push token from backend', tag: 'FCM');
      }

      await _firebaseMessaging.deleteToken();
      _cachedToken = null;
    } catch (e) {
      AppLog.w('Failed to delete push token from backend: $e', tag: 'FCM');
    }
  }

  /// Handles deep-linking navigation on notification tap using `data.babyId` and `data.alertId`.
  void _handleNotificationNavigation(Map<String, dynamic> data) {
    try {
      final babyId = (data['babyId'] ?? data['baby_id']) as String?;
      final alertId = (data['alertId'] ?? data['alert_id']) as String?;

      AppLog.d(
        'Processing notification tap deep-link: babyId=$babyId, alertId=$alertId',
        tag: 'FCM',
      );

      final navContext = rootNavigatorKey.currentContext;
      if (navContext == null) {
        AppLog.w(
          'rootNavigatorKey context not available for deep link',
          tag: 'FCM',
        );
        return;
      }

      // If alertId or babyId is present, navigate to Notifications screen or Dashboard
      if (alertId != null && alertId.isNotEmpty) {
        GoRouter.of(navContext).go('/notifications');
      } else if (babyId != null && babyId.isNotEmpty) {
        GoRouter.of(navContext).go('/');
      } else {
        // Fallback to notifications screen gracefully
        GoRouter.of(navContext).go('/notifications');
      }
    } catch (e) {
      AppLog.w('Failed to handle notification tap navigation: $e', tag: 'FCM');
    }
  }

  void _onDidReceiveLocalNotification(NotificationResponse response) {
    if (response.payload != null && response.payload!.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.payload!) as Map<String, dynamic>;
        _handleNotificationNavigation(decoded);
      } catch (_) {
        _handleNotificationNavigation({});
      }
    } else {
      _handleNotificationNavigation({});
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      emergencyChannelId,
      emergencyChannelName,
      channelDescription: emergencyChannelDescription,
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'Critical Baby Warning',
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    String? payloadStr;
    try {
      payloadStr = jsonEncode(message.data);
    } catch (_) {
      payloadStr = null;
    }

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: payloadStr,
    );
  }
}
