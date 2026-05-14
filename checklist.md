# RemX — Build Checklist

Track every task from MVP to production. Check off as you go.

---

## Phase 1 — MVP

### Project Setup
- [ ] Create Flutter project (`flutter create remx`)
- [x] Set `minSdkVersion 21`, `targetSdkVersion 34` in `build.gradle`
- [x] Add all MVP dependencies to `pubspec.yaml`
- [x] Initialize Hive boxes in `main.dart`
- [x] Initialize timezone database in `main.dart`
- [x] Configure `go_router` with Home and CreateEdit routes
- [x] Set up Riverpod `ProviderScope` at root

### Android Manifest
- [x] Add `POST_NOTIFICATIONS` permission
- [x] Add `SCHEDULE_EXACT_ALARM` permission
- [x] Add `USE_EXACT_ALARM` permission
- [x] Add `RECEIVE_BOOT_COMPLETED` permission
- [x] Add `VIBRATE` and `WAKE_LOCK` permissions
- [x] Register `BootReceiver` as a `<receiver>` for `BOOT_COMPLETED`
- [x] Register `AlarmService` receiver for `android_alarm_manager_plus`

### Permissions
- [x] Build `PermissionGate` screen shown on first launch
- [x] Request `POST_NOTIFICATIONS` (Android 13+)
- [x] Request `SCHEDULE_EXACT_ALARM` — deep link to system settings if denied
- [x] Persist permission state; don't re-ask if already granted
- [x] Graceful fallback to inexact alarms if exact alarm denied

### Data Layer
- [x] Define `RemXModel` with all MVP fields
- [x] Register `RemXModel` as a Hive `TypeAdapter`
- [x] Implement `RemXRepository`: `getAll`, `getById`, `save`, `delete`, `updateStatus`
- [x] Wire repository into a Riverpod provider

### Notification Service
- [x] Initialize `FlutterLocalNotificationsPlugin` with Android settings
- [x] Create `General` notification channel (default importance)
- [x] `showNow(id, title, body)` — immediate fire
- [x] `scheduleOnce(id, title, body, dateTime)` — exact one-time
- [x] `scheduleDaily(id, title, body, time)` — daily repeat
- [x] `scheduleWeekly(id, title, body, time, weekday)` — per-weekday
- [x] `cancelById(id)` — cancel a single notification
- [x] `cancelAll()` — cancel all

### Scheduler Service
- [x] `schedule(RemXModel)` — dispatches to correct method based on type
- [x] Interval scheduling via `android_alarm_manager_plus` (exact, wakeup)
- [x] Interval callback: fires notification + reschedules next occurrence
- [x] `cancel(RemXModel)` — cancels alarm + notification
- [x] `rescheduleAll()` — loops all enabled records and calls `schedule()`

### Boot Receiver
- [x] Implement `BootReceiver` Dart entry point (top-level function)
- [x] On boot: open Hive, load all enabled records, call `rescheduleAll()`
- [x] Register entry point in `AndroidManifest.xml` with `callbackDispatcher`

### Home Screen
- [x] List all notifications from repository (Riverpod `StreamProvider` or `FutureProvider`)
- [x] Each tile shows: title, type badge, next scheduled time, enabled toggle
- [x] Toggle enabled/disabled inline (updates DB + reschedules or cancels)
- [x] Tap tile → navigate to CreateEdit in edit mode
- [x] FAB → navigate to CreateEdit in create mode
- [x] Delete tile (swipe or icon) → confirm dialog → delete from DB + cancel alarm

### Create / Edit Screen
- [x] Type selector: One-Time | Daily | Weekly | Interval (tab row or segmented button)
- [x] **One-Time form**: title, body, date picker, time picker
- [x] **Daily form**: title, body, time picker
- [x] **Weekly form**: title, body, time picker, weekday multi-select (Mon–Sun)
- [x] **Interval form**: title, body, number input + unit selector (minutes/hours)
- [x] Save button: validate → save to DB → schedule → pop screen
- [x] Edit mode: pre-fill form from existing record, cancel old alarm on save

### Basic Validation
- [x] Title required (non-empty)
- [x] One-time: scheduled time must be in the future
- [x] Interval: value must be > 0
- [x] Weekly: at least one weekday selected

---

## Phase 2 — Polish

### Visual
- [ ] Dark mode support (Material 3 `ThemeData.dark`)
- [ ] Dynamic color on Android 12+ (`DynamicColorBuilder`)
- [ ] Empty state on Home screen (illustration + "Add your first reminder" CTA)
- [ ] Swipe-to-delete on list tiles with `Dismissible`
- [ ] Status chips on tiles (Pending / Active / Fired / Disabled)

### Notification Actions
- [ ] Add Snooze action button (10 min default) to all scheduled notifications
- [ ] Add Dismiss action button
- [ ] Handle Snooze action: reschedule notification +10 min
- [ ] Notification tap payload: JSON `{"id": X}`
- [ ] On tap: open app, scroll list to matching notif

### New Type
- [ ] **Countdown** form: duration input (minutes / hours) — schedules a one-time `now + duration`

### Settings Screen
- [ ] Create Settings screen and add to nav
- [ ] Quiet hours toggle
- [ ] Quiet hours start time + end time pickers
- [ ] Default sound: System Default vs Silent (picker)
- [ ] Suppress scheduling within quiet hours window

### Error Handling
- [ ] Wrap all `schedule()` calls in try/catch
- [ ] Show `SnackBar` on scheduling failure with retry option
- [ ] Input validation error messages inline (below field)

---

## Phase 3 — Feature Complete

### New Recurrence Patterns
- [ ] **Monthly**: day-of-month picker + time picker
- [ ] **Custom weekdays**: existing weekly form already supports this — verify multi-day scheduling fires one alarm per day

### Notification Customization
- [ ] Sound picker per notification (system ringtones via `android_alarm_manager_plus` intent or `flutter_local_notifications` sound param)
- [ ] Vibration toggle per notification
- [ ] Priority selector: Low / Default / High
- [ ] Up to 2 custom action buttons with label

### Notification Channels
- [ ] Channel manager: list, create, delete user channels
- [ ] Assign channel when creating a notification
- [ ] Per-channel importance, sound, vibration
- [ ] Default "General" channel always present and non-deletable

### History
- [ ] Fire event log table in Hive: `{notifId, firedAt}`
- [ ] Append entry on every notification fire
- [ ] History screen: list grouped by notification name

### All Notifs Screen
- [ ] Filter chips: All / Pending / Recurring / Interval / Fired / Disabled
- [ ] Sort options: by next fire time, by creation date, by name
- [ ] Search bar (filters by title)

### Export / Import
- [ ] Export: serialize all `RemXModel` records to JSON, save to Downloads via `path_provider`
- [ ] Share export via Android share sheet
- [ ] Import: file picker → parse JSON → validate schema → upsert into Hive → reschedule

### Badge Count
- [ ] Increment badge on notification fire
- [ ] Clear badge when app opens
- [ ] Reset badge button in Settings

---

## Phase 4 — Production Hardening

### Reliability
- [ ] Add `flutter_workmanager` as Doze-mode fallback
- [ ] WorkManager periodic task: every 15 min, check and reschedule any missing alarms
- [ ] "Protect this reminder" toggle on create/edit → starts `ForegroundService` for that alarm
- [ ] On app foreground (`WidgetsBindingObserver`): audit all enabled alarms, silently reschedule missing ones
- [ ] Detect `SCHEDULE_EXACT_ALARM` revocation at runtime; show persistent warning banner

### Quality
- [ ] **Yearly** recurrence type (same date every year)
- [ ] Multi-select on list: long-press to enter selection mode, bulk delete, bulk pause
- [ ] Dev Tools screen (debug builds only):
  - [ ] Fire any notification immediately
  - [ ] Simulate `BOOT_COMPLETED`
  - [ ] List all active alarm IDs from AlarmManager
  - [ ] Clear all notifications + Hive DB
- [ ] Local error log: append scheduling errors to a log file
- [ ] View error log in Settings > Debug Log
- [ ] ProGuard rules: keep Hive adapters, keep alarm manager callback

### Store Readiness
- [ ] App icon (all densities: mdpi → xxxhdpi + adaptive icon)
- [ ] Splash screen via `flutter_native_splash`
- [ ] Review all `TODO` and `FIXME` comments
- [ ] Remove Dev Tools from release builds (`kDebugMode` gate)
- [ ] Test on Android 8, 10, 12, 13, 14
- [ ] Test notification fire after: app killed, device rebooted, battery optimization enabled
- [ ] Build signed release APK / AAB
- [ ] Write README: setup steps, build instructions, permission notes
- [ ] Prepare Play Store listing: description, screenshots (5+), feature graphic

---

## Ongoing (all phases)

- [ ] No notification fires during quiet hours
- [ ] No duplicate alarms after reschedule
- [ ] Enabled toggle always reflects actual alarm state
- [ ] Deleted notifications have all alarms cancelled
- [ ] App works with no internet connection (fully local)
