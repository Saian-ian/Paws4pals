import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);
  }

  Future<void> showSOS(String vestId) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'sos_channel', 'SOS Alerts', importance: Importance.max, priority: Priority.high),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(100, 'SOS Alert', '$vestId triggered SOS', details);
  }
}

