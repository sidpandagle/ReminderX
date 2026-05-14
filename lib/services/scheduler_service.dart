import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/remx_model.dart';
import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> intervalAlarmCallback(int id, Map<String, dynamic> params) async {
  final title = params['title'] as String;
  final rawBody = params['body'] as String;
  final body = rawBody.isEmpty ? null : rawBody;
  final intervalMinutes = (params['intervalMinutes'] as num).toInt();
  final exact = (params['exact'] as bool?) ?? false;

  final notifications = NotificationService.instance;
  await notifications.init();
  await notifications.showNow(id, title, body);

  final next = DateTime.now().add(Duration(minutes: intervalMinutes));
  await AndroidAlarmManager.oneShotAt(
    next,
    id,
    intervalAlarmCallback,
    exact: exact,
    wakeup: true,
    rescheduleOnReboot: true,
    allowWhileIdle: true,
    params: params,
  );
}

class SchedulerService {
  SchedulerService(this._notifications);

  final NotificationService _notifications;

  Future<void> schedule(RemXModel notif) async {
    if (!notif.enabled) return;

    switch (notif.type) {
      case RemXType.oneTime:
        await _notifications.scheduleOnce(
          notif.id,
          notif.title,
          notif.body,
          notif.scheduledAt!,
        );
        break;
      case RemXType.daily:
        await _notifications.scheduleDaily(
          notif.id,
          notif.title,
          notif.body,
          notif.timeOfDay!,
        );
        break;
      case RemXType.weekly:
        for (final weekday in notif.weekdays!) {
          await _notifications.scheduleWeekly(
            _weeklyAlarmId(notif.id, weekday),
            notif.title,
            notif.body,
            notif.timeOfDay!,
            weekday,
          );
        }
        break;
      case RemXType.interval:
        final next = DateTime.now().add(
          Duration(minutes: notif.intervalMinutes!),
        );
        final exact = NotificationService.exactAlarmGranted;
        await AndroidAlarmManager.oneShotAt(
          next,
          notif.id,
          intervalAlarmCallback,
          exact: exact,
          wakeup: true,
          rescheduleOnReboot: true,
          allowWhileIdle: true,
          params: <String, dynamic>{
            'title': notif.title,
            'body': notif.body ?? '',
            'intervalMinutes': notif.intervalMinutes!,
            'exact': exact,
          },
        );
        break;
    }
  }

  Future<void> cancel(RemXModel notif) async {
    switch (notif.type) {
      case RemXType.interval:
        await AndroidAlarmManager.cancel(notif.id);
        await _notifications.cancelById(notif.id);
        break;
      case RemXType.weekly:
        if (notif.weekdays != null) {
          for (final weekday in notif.weekdays!) {
            await _notifications
                .cancelById(_weeklyAlarmId(notif.id, weekday));
          }
        }
        break;
      case RemXType.oneTime:
      case RemXType.daily:
        await _notifications.cancelById(notif.id);
        break;
    }
  }

  Future<void> rescheduleAll(List<RemXModel> notifs) async {
    for (final notif in notifs) {
      if (notif.enabled) {
        await schedule(notif);
      }
    }
  }

  // Weekly notifications need a distinct alarm id per weekday; the base id is
  // multiplied so it never collides with the model id used by other types.
  int _weeklyAlarmId(int baseId, int weekday) => baseId * 10 + weekday;
}

final schedulerServiceProvider = Provider<SchedulerService>(
  (_) => SchedulerService(NotificationService.instance),
);
