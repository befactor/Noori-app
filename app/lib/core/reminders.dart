import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'store.dart';

/// One reminder a day at the hour that a parent chose. It is made by the phone itself, not by a server.
abstract class Reminders {
  /// Asks the phone for its permission. False when it was refused.
  Future<bool> allow();
  Future<void> sync(AppStore s);
}

class NoReminders implements Reminders {
  bool allowed = true;
  int synced = 0;
  @override
  Future<bool> allow() async => allowed;
  @override
  Future<void> sync(AppStore s) async => synced++;
}

Reminders reminders = NoReminders();

/// The next time the clock shows [minutes] after midnight.
DateTime nextAt(DateTime now, int minutes) {
  final d = DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
  return d.isAfter(now) ? d : DateTime(now.year, now.month, now.day + 1, minutes ~/ 60, minutes % 60);
}

class PhoneReminders implements Reminders {
  final _p = FlutterLocalNotificationsPlugin();
  bool _started = false;
  static const _id = 1;

  Future<void> _start() async {
    if (_started) return;
    _started = true;
    await _p.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_rabee'),
        iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      ),
    );
  }

  @override
  Future<bool> allow() async {
    try {
      await _start();
      return await _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission() ??
          await _p.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true) ??
          false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> sync(AppStore s) async {
    try {
      if (s.reminder == null && !_started) return;
      await _start();
      await _p.cancel(id: _id);
      final at = s.reminder;
      if (at == null) return;
      await _p.zonedSchedule(
        id: _id,
        title: 'ربيع',
        body: s.t(s.bg('حان وقت وردك يا ${s.name}', 'حان وقت وردك يا ${s.name}'), 'Time for your portion, ${s.name}'),
        scheduledDate: tz.TZDateTime.from(nextAt(DateTime.now(), at), tz.UTC),
        matchDateTimeComponents: DateTimeComponents.time,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails('daily', s.t('تذكير الورد', 'Daily reminder'), color: const Color(0xFF006761)),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('reminder: $e');
    }
  }
}
