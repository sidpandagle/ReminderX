import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'app.dart';
import 'data/remx_model.dart';
import 'services/boot_receiver.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  tz.initializeTimeZones();
  try {
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
  } catch (_) {
    // MIUI/OEM ROMs sometimes return non-IANA timezone IDs not in the tz database.
    tz.setLocalLocation(tz.UTC);
  }

  await Hive.initFlutter();
  Hive.registerAdapter(RemXModelAdapter());
  await Hive.openBox<RemXModel>('remx');
  await Hive.openBox('settings');

  await AndroidAlarmManager.initialize();
  await NotificationService.instance.init();

  runApp(const ProviderScope(child: RemXApp()));
}
