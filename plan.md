# RemX — Flutter Android App: MVP → Production Plan

## Guiding Principle

Ship the smallest useful version first. Each phase builds on the last. Nothing is added until the prior phase is stable. App is fully local — no backend, no accounts, no cloud sync.

---

## Phase 1 — MVP (Week 1–2)

The minimum app someone can actually use daily.

### What MVP includes

- Create a one-time notification with title, body, date, and time
- Create a recurring notification (daily or weekly only)
- Create an interval notification (every N minutes or hours)
- List all notifications (pending + fired)
- Toggle enable/disable a notification
- Delete a notification
- Notifications fire correctly when app is killed
- Notifications survive device reboot
- Ask for required permissions on first launch

### What MVP explicitly excludes

- Groups, channels, batch operations
- Sound/vibration customization
- Export/import
- Snooze
- Action buttons
- Rich notification styles (big picture, inbox)
- Settings screen (use sensible defaults)
- Dark mode
- Any onboarding or empty state illustrations

### Tech Stack (MVP only)

| Purpose | Package |
|---|---|
| Notifications | `flutter_local_notifications` |
| Exact scheduling | `android_alarm_manager_plus` |
| Timezone | `timezone` + `flutter_timezone` |
| Local DB | `hive_flutter` |
| State | `flutter_riverpod` |
| Routing | `go_router` |
| Permissions | `permission_handler` |

### Android Manifest (MVP)

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
```

Register `BootReceiver` as a `BroadcastReceiver` for `BOOT_COMPLETED`.

### Data Model (MVP)

```dart
class RemXModel {
  int id;
  String title;
  String? body;
  RemXType type;         // oneTime | daily | weekly | interval
  DateTime? scheduledAt;  // for oneTime
  TimeOfDay? timeOfDay;   // for daily/weekly
  List<int>? weekdays;    // 1=Mon..7=Sun, for weekly
  int? intervalMinutes;   // for interval
  bool enabled;
  RemXStatus status;     // pending | fired | cancelled
  DateTime createdAt;
  DateTime? lastFiredAt;
}
```

### Screens (MVP)

1. **Home** — list of all notifications, FAB to create new
2. **Create / Edit** — type selector (tabs), form fields, save button
3. **Permission gate** — shown on first launch, blocks app until granted

### Scheduling Logic (MVP)

- `oneTime` → `flutterLocalNotifications.zonedSchedule()`
- `daily` → `flutterLocalNotifications.periodicallyShow()` with `RepeatInterval.daily` or `zonedSchedule` with `DateTimeComponents.time`
- `weekly` → `zonedSchedule` with `DateTimeComponents.dayOfWeekAndTime`, one alarm per selected weekday
- `interval` → `android_alarm_manager_plus` with exact repeating; each callback reschedules the next occurrence and calls `flutterLocalNotifications.show()`

Boot receiver: on `BOOT_COMPLETED`, load all `enabled` records from Hive and reschedule.

### Folder Structure (MVP)

```
lib/
  main.dart
  app.dart
  core/
    permissions.dart
    theme.dart
  data/
    remx_model.dart
    remx_repository.dart     # Hive read/write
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

---

## Phase 2 — Polish (Week 3–4)

Make the MVP feel like a real app.

### Additions

- **Dark mode** — Material 3 with dynamic color (Android 12+)
- **Snooze** — 5 / 15 / 30 min action button on all notifications
- **Dismiss action** — explicit dismiss button in notification
- **Notification tap** — opens app and highlights the matching notif in the list
- **Empty state** — simple illustration + CTA when list is empty
- **Swipe to delete** on list tiles
- **Countdown type** — "remind me in X minutes/hours" (simple variant)
- **Input validation** — past date, empty title, invalid interval
- **Error banners** — if scheduling fails, show in-app snackbar
- **Settings screen** (minimal):
  - Quiet hours toggle (start time, end time — suppresses scheduling in that window)
  - Default notification sound (system default vs silent)

---

## Phase 3 — Feature Complete (Week 5–6)

Round out to a complete local notification manager.

### Additions

- **Monthly recurring** — pick day of month + time
- **Custom weekday combos** — e.g., Mon + Wed + Fri
- **Notification channels** — user-named channels with per-channel sound/vibration/importance
- **Sound customization** — choose from system ringtones
- **Vibration toggle** per notification
- **Priority** — Low / Default / High per notification
- **Action buttons** — up to 2 custom label + action per notification
- **Notification history log** — list of all past fires with timestamp
- **Search + filter** on the All Notifs screen (by type, status)
- **Export / Import** — write all records to a `.json` file in Downloads; import from file picker
- **Badge count** — increment on fire, clear on open

---

## Phase 4 — Production Hardening (Week 7–8)

Make it reliable enough to ship on Play Store.

### Reliability

- **WorkManager fallback** (`flutter_workmanager`) — reschedules after Doze/battery optimization kills alarms
- **Foreground service** option for critical reminders — "protect this reminder" toggle
- **Alarm audit on resume** — on app foreground, check all `enabled` records; if any alarm is missing from the system, silently reschedule
- **Exact alarm permission revoked** — detect and degrade to inexact with user warning

### Quality

- **Yearly recurring** type
- **Bulk actions** — multi-select on list for bulk delete / bulk pause
- **Dev Tools screen** (debug only) — fire now, simulate boot, show alarm IDs
- **Crash-safe** — wrap all scheduler calls in try/catch, log to local file
- **Local error log** — viewable in Settings > Debug Log

### Store Readiness

- App icon (all densities)
- Splash screen (flutter_native_splash)
- `minSdkVersion 21`, `targetSdkVersion 34`
- ProGuard rules for Hive + alarm manager
- README with build instructions
- Play Store listing copy, screenshots

---

## Non-Goals (All Phases)

These will never be added unless the product direction changes:

- User accounts or login
- Cloud sync or backup
- Push notifications (FCM/APNs)
- Widgets (home screen)
- Wear OS / iOS
- Collaboration or sharing reminders
- AI / smart suggestions

---

## Defaults (used when user doesn't configure)

| Setting | Default |
|---|---|
| Sound | System default |
| Vibration | On |
| Priority | Default |
| Channel | "General" |
| Quiet hours | Off |
| Snooze duration | 10 min |
