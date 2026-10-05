import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'push_notification_service.dart';

/// Top-level background notification tap handler for local notifications
@pragma('vm:entry-point')
void notificationTapBackgroundHandler(NotificationResponse response) {
  final payloadString = response.payload;
  if (payloadString == null || payloadString.isEmpty) return;
  try {
    final Map<String, dynamic> payload = jsonDecode(payloadString);
    PushNotificationService.instance.setPendingNotificationPayload(payload);
  } catch (e) {
    debugPrint('[LocalNotificationService] Background tap handler error: $e');
  }
}

/// Service responsible for displaying native system heads-up notifications
/// when the app is in the foreground / running, and routing on tap.
class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'peers_unity_notifications_woodblock';
  static const String _channelName = 'Peers Global Notifications';
  static const String _channelDescription =
      'Real-time updates, messages, connections, and meeting alerts';
  static const String _soundName = 'peers_woodblock';

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    // 1. Android Initialization Settings
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // 2. iOS / macOS Initialization Settings
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    // 3. Initialize plugin with response callbacks (foreground + background)
    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse:
          notificationTapBackgroundHandler,
    );

    // 4. Create High-Importance Android Notification Channel with custom sound
    final androidNotificationPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidNotificationPlugin != null) {
      const customSound = RawResourceAndroidNotificationSound(_soundName);

      await androidNotificationPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.max,
          playSound: true,
          sound: customSound,
          enableVibration: true,
        ),
      );

      await androidNotificationPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'high_importance_channel',
          'High Importance Notifications',
          description: 'Used for important alerts and messages',
          importance: Importance.max,
          playSound: true,
          sound: customSound,
          enableVibration: true,
        ),
      );

      // Request notification permission for Android 13+ (API 33+)
      await androidNotificationPlugin.requestNotificationsPermission();
    }

    // 5. Check if app was launched by tapping a local notification from terminated state
    try {
      final launchDetails = await _localNotifications
          .getNotificationAppLaunchDetails();
      if (launchDetails != null &&
          launchDetails.didNotificationLaunchApp &&
          launchDetails.notificationResponse != null) {
        final payloadString = launchDetails.notificationResponse!.payload;
        if (payloadString != null && payloadString.isNotEmpty) {
          final Map<String, dynamic> payload = jsonDecode(payloadString);
          debugPrint(
            '[LocalNotificationService] Terminated app launch via local notification: $payload',
          );
          PushNotificationService.instance.setPendingNotificationPayload(
            payload,
          );
        }
      }
    } catch (e) {
      debugPrint(
        '[LocalNotificationService] Error checking app launch details: $e',
      );
    }

    _isInitialized = true;
    debugPrint('[LocalNotificationService] Initialized successfully');
  }

  /// Displays a native system notification pop-up
  Future<void> showNotification({
    int? id,
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {
    final notifId =
        id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);

    const customSound = RawResourceAndroidNotificationSound(_soundName);

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: customSound,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: '$_soundName.wav',
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    final payloadString = payload != null ? jsonEncode(payload) : null;

    await _localNotifications.show(
      id: notifId,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: payloadString,
    );
  }

  /// Displays notification directly from a remote FCM payload map
  Future<void> showFromRemotePayload(
    Map<String, dynamic> data, {
    String? title,
    String? body,
  }) async {
    if (PushNotificationService.instance.shouldSuppressNotification(data)) {
      debugPrint(
        '[LocalNotificationService] Suppressing notification because chat is active',
      );
      return;
    }

    final displayTitle =
        title ??
        data['title']?.toString() ??
        data['notification_title']?.toString() ??
        'Peers Global';
    final displayBody =
        body ??
        data['body']?.toString() ??
        data['message']?.toString() ??
        data['notification_body']?.toString() ??
        '';

    await showNotification(
      title: displayTitle,
      body: displayBody,
      payload: data,
    );
  }

  /// Callback when user taps on the native system notification banner
  void _onNotificationTapped(NotificationResponse response) {
    final payloadString = response.payload;
    if (payloadString == null || payloadString.isEmpty) return;

    try {
      final Map<String, dynamic> payload = jsonDecode(payloadString);
      PushNotificationService.instance.handleNotificationTap(payload);
    } catch (e) {
      debugPrint(
        '[LocalNotificationService] Error handling tapped notification: $e',
      );
    }
  }
}
