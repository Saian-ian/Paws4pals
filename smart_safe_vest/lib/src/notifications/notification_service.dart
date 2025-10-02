import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  Future<void> showSos(String vestId) async {
    const AndroidNotificationDetails android = AndroidNotificationDetails(
      'sos',
      'SOS Alerts',
      channelDescription: 'Critical SOS alerts from vests',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails details = NotificationDetails(android: android);
    await _plugin.show(1, 'SOS Alert', 'Vest $vestId triggered SOS', details);
  }
}
