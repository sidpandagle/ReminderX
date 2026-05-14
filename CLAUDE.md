# RemX — Claude Code Context

## What This App Is

A fully local Android notification manager built in Flutter. No backend, no accounts, no cloud sync. Everything lives on-device in Hive.

## Non-Negotiables

- Do not add features not listed in `plan.md`
- Do not create files outside the folder structure below
- Do not use any package not listed in the Tech Stack section
- Do not add comments explaining what code does — only add a comment when the WHY is non-obvious
- Do not add error handling for scenarios that cannot happen

## Tech Stack

| Purpose | Package |
|---|---|
| Notifications | `flutter_local_notifications` |
| Exact scheduling | `android_alarm_manager_plus` |
| Timezone | `timezone` + `flutter_timezone` |
| Local DB | `hive_flutter` |
| State | `flutter_riverpod` |
| Routing | `go_router` |
| Permissions | `permission_handler` |

No other packages unless the user explicitly approves them.

## Folder Structure

```
lib/
  main.dart
  app.dart
  core/
    permissions.dart
    theme.dart
  data/
    remx_model.dart
    remx_repository.dart
  services/
    notification_service.dart
    scheduler_service.dart
    boot_receiver.dart
  features/
    home/
      home_screen.dart
      remx_list_tile.dart
    create_edit/
      create_edit_screen.dart
      type_form_onetime.dart
      type_form_recurring.dart
      type_form_interval.dart
```

Do not create files outside this structure without asking.

## Data Model

```dart
class RemXModel {
  int id;
  String title;
  String? body;
  RemXType type;          // oneTime | daily | weekly | interval
  DateTime? scheduledAt;  // oneTime only
  TimeOfDay? timeOfDay;   // daily/weekly
  List<int>? weekdays;    // 1=Mon..7=Sun, weekly only
  int? intervalMinutes;   // interval only
  bool enabled;
  RemXStatus status;      // pending | fired | cancelled
  DateTime createdAt;
  DateTime? lastFiredAt;
}
```

## Scheduling Logic

- `oneTime` → `flutterLocalNotifications.zonedSchedule()`
- `daily` → `zonedSchedule` with `DateTimeComponents.time`
- `weekly` → `zonedSchedule` with `DateTimeComponents.dayOfWeekAndTime`, one alarm per selected weekday
- `interval` → `android_alarm_manager_plus` exact repeating; callback fires notification + reschedules next occurrence

## Key Architectural Decisions

- Riverpod `ProviderScope` wraps the entire app at root in `main.dart`
- Hive boxes are initialized before `runApp()`
- Timezone database is initialized before `runApp()`
- `RemXRepository` is wired as a Riverpod provider; screens never access Hive directly
- `SchedulerService` is the single entry point for all scheduling — nothing else calls `flutter_local_notifications` or `android_alarm_manager_plus` directly except through the services layer

## Android Manifest Requirements

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
```

`BootReceiver` must be registered as a `<receiver>` for `BOOT_COMPLETED`. `AlarmService` receiver required for `android_alarm_manager_plus`.

## Session Workflow

When asked to implement a checklist section:
1. Read the relevant section of `plan.md` for the spec
2. Read any existing files that the new code depends on
3. Write only what the checklist section asks for — nothing more
4. Do not modify files from a previous session unless the task explicitly requires it

## Current Phase

Phase 1 — MVP. See `checklist.md` for item-by-item progress. See `plan.md` for full spec.
