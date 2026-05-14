import 'package:hive_flutter/hive_flutter.dart';

import '../data/remx_model.dart';
import 'notification_service.dart';
import 'scheduler_service.dart';

@pragma('vm:entry-point')
Future<void> bootCallback() async {
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(RemXModelAdapter());
  }
  final box = await Hive.openBox<RemXModel>('remx');

  final enabled = box.values.where((m) => m.enabled).toList();

  final notifications = NotificationService.instance;
  await notifications.init();

  final scheduler = SchedulerService(notifications);
  await scheduler.rescheduleAll(enabled);
}
