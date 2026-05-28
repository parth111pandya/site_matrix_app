import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService extends GetxService {
  final _plugin = FlutterLocalNotificationsPlugin();

  // Channel IDs
  static const _geofenceChannelId = 'site_matrix_geofence';
  static const _taskChannelId = 'site_matrix_tasks';

  // Tracks notified projects to avoid repeated alerts within a session
  final Set<int> _notifiedGeofences = {};

  Future<NotificationService> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    return this;
  }

  // ---------------------------------------------------------------------------
  // Geofence alert (fires once per session per project)
  // ---------------------------------------------------------------------------

  void showGeofenceAlert({
    required int projectId,
    required String projectName,
    required int distanceMeters,
  }) {
    if (_notifiedGeofences.contains(projectId)) return;
    _notifiedGeofences.add(projectId);

    _plugin.show(
      projectId,
      'High-Value Project Nearby',
      '$projectName is $distanceMeters m away',
      NotificationDetails(
        android: const AndroidNotificationDetails(
          _geofenceChannelId,
          'Geofence Alerts',
          channelDescription: 'Alerts when near high-value project sites',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          subtitle: 'Tap to view project details',
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Scheduled task reminder
  // ---------------------------------------------------------------------------

  Future<void> scheduleTaskReminder({
    required int notificationId,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    await _plugin.zonedSchedule(
      notificationId,
      title,
      body,
      tz.TZDateTime.from(scheduledAt, tz.local),
      NotificationDetails(
        android: const AndroidNotificationDetails(
          _taskChannelId,
          'Task Reminders',
          channelDescription: 'Follow-up task reminders',
          importance: Importance.defaultImportance,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  void clearGeofenceSession() => _notifiedGeofences.clear();
}
