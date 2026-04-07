import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class AppNotifications {
  AppNotifications._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static int _id = 0;

  static Future<void> init() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: settings);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    _initialized = true;
  }

  static Future<void> show({
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    const androidDetails = AndroidNotificationDetails(
      'pizzeria_events',
      'Pizzeria Events',
      channelDescription: 'App events and action results',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    _id++;
    await _plugin.show(
      id: _id,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}
