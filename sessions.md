# RemX — Claude Code Session Prompts

One prompt per session. Complete each session, run `flutter analyze`, verify output, then move to the next.

## Model Guide

| Model | When to use |
|---|---|
| **Opus** | Platform APIs, cross-file reasoning — bugs here are hard to debug |
| **Sonnet** | Standard Flutter/Riverpod UI and logic |
| **Haiku** | Pure mechanical edits (XML, config files) |

Switch models in Claude Code with `/model`.

---

## Session 1 — Project Skeleton
> Model: **Sonnet** — boilerplate, well-known patterns

```
Read CLAUDE.md and plan.md. Then:
1. Create pubspec.yaml with all MVP dependencies from the Tech Stack in CLAUDE.md
2. Create lib/main.dart: initialize Hive boxes, timezone database, then runApp()
3. Create lib/app.dart: MaterialApp.router with go_router, ProviderScope at root, placeholder routes for '/' (HomeScreen) and '/create' (CreateEditScreen)
4. Create lib/core/theme.dart: basic Material 3 ThemeData, light only for now

Do not create any screen files yet. Mark these checklist items done when finished:
- Add all MVP dependencies to pubspec.yaml
- Initialize Hive boxes in main.dart
- Initialize timezone database in main.dart
- Configure go_router with Home and CreateEdit routes
- Set up Riverpod ProviderScope at root
```

---

## Session 2 — Android Manifest
> Model: **Haiku** — pure XML edits, no logic

```
Read CLAUDE.md and android/app/src/main/AndroidManifest.xml. Then add:
1. All six permissions listed in CLAUDE.md
2. BootReceiver registered as a <receiver> for BOOT_COMPLETED
3. AlarmService receiver entry required by android_alarm_manager_plus

Only edit AndroidManifest.xml. Do not touch any Dart files.
Mark the Android Manifest checklist section done when finished.
```

---

## Session 3 — Data Layer
> Model: **Sonnet** — straightforward but Hive TypeAdapter needs care

```
Read CLAUDE.md and the Data Model section in plan.md. Then:
1. Create lib/data/remx_model.dart: RemXModel class with all fields, RemXType enum, RemXStatus enum, Hive TypeAdapter, and toJson/fromJson
2. Create lib/data/remx_repository.dart: RemXRepository class with getAll, getById, save, delete, updateStatus methods backed by Hive
3. Wire RemXRepository as a Riverpod provider at the bottom of remx_repository.dart

Do not create any service or screen files. Mark the Data Layer checklist section done.
```

---

## Session 4 — Notification Service
> Model: **Opus** — `zonedSchedule` API is fiddly; wrong params = silent failure

```
Read CLAUDE.md, lib/data/remx_model.dart, and the Notification Service section in checklist.md. Then:
Create lib/services/notification_service.dart with:
- FlutterLocalNotificationsPlugin initialization with Android channel "General"
- showNow(id, title, body)
- scheduleOnce(id, title, body, dateTime)
- scheduleDaily(id, title, body, time)
- scheduleWeekly(id, title, body, time, weekday)
- cancelById(id)
- cancelAll()

Use zonedSchedule for all timed methods. Do not create SchedulerService yet.
Mark the Notification Service checklist section done.
```

---

## Session 5 — Scheduler Service
> Model: **Opus** — `android_alarm_manager_plus` exact scheduling is the highest-risk code in the app

```
Read CLAUDE.md, lib/services/notification_service.dart, and lib/data/remx_model.dart. Then:
Create lib/services/scheduler_service.dart with:
- schedule(RemXModel): dispatches to the correct NotificationService method based on RemXType
- interval scheduling via android_alarm_manager_plus (exact, wakeup); callback fires notification + reschedules next occurrence
- cancel(RemXModel): cancels alarm + notification
- rescheduleAll(List<RemXModel>): loops all enabled records and calls schedule()

Register SchedulerService as a Riverpod provider. Mark the Scheduler Service checklist section done.
```

---

## Session 6 — Boot Receiver
> Model: **Sonnet** — top-level functions are simple once Sessions 4–5 exist to read

```
Read CLAUDE.md, lib/services/scheduler_service.dart, lib/data/remx_repository.dart, and lib/main.dart. Then:
Create lib/services/boot_receiver.dart:
- Top-level callbackDispatcher function (entry point for android_alarm_manager_plus)
- Top-level bootCallback function: opens Hive, loads all enabled RemXModels, calls rescheduleAll()

Update lib/main.dart to register the callbackDispatcher entry point.
Do not modify any other files. Mark the Boot Receiver checklist section done.
```

---

## Session 7 — Permission Gate
> Model: **Sonnet** — `permission_handler` API is well-documented

```
Read CLAUDE.md and the Permissions section in checklist.md and plan.md. Then:
Create lib/core/permissions.dart:
- PermissionGate widget shown on first launch
- Request POST_NOTIFICATIONS (Android 13+)
- Request SCHEDULE_EXACT_ALARM; if denied, deep link to system settings
- Persist granted state in Hive so it is not re-asked
- Graceful fallback to inexact alarms if exact alarm is denied

Wire PermissionGate into app.dart so it appears before HomeScreen on first launch.
Mark the Permissions checklist section done.
```

---

## Session 8 — Home Screen
> Model: **Sonnet** — standard Riverpod + Flutter UI

```
Read CLAUDE.md, lib/data/remx_repository.dart, lib/services/scheduler_service.dart, and lib/data/remx_model.dart. Then:
1. Create lib/features/home/remx_list_tile.dart: tile showing title, type badge, next scheduled time, enabled toggle
2. Create lib/features/home/home_screen.dart:
   - FutureProvider/StreamProvider from RemXRepository
   - List of RemXListTile
   - Inline enabled toggle (updates DB + reschedules or cancels)
   - Tap tile → navigate to /create in edit mode (pass id as query param)
   - FAB → navigate to /create in create mode
   - Swipe or icon delete → confirm dialog → delete from DB + cancel alarm

Mark the Home Screen checklist section done.
```

---

## Session 9 — Create/Edit Screen Shell + One-Time Form
> Model: **Sonnet** — go_router params + form state, nothing exotic

```
Read CLAUDE.md, lib/data/remx_model.dart, lib/data/remx_repository.dart, lib/services/scheduler_service.dart. Then:
1. Create lib/features/create_edit/create_edit_screen.dart:
   - Reads optional notif id from route params (edit mode vs create mode)
   - Tab row: One-Time | Daily | Weekly | Interval
   - Shows the correct form widget based on selected tab
   - Save button: validate → save to DB → schedule → pop

2. Create lib/features/create_edit/type_form_onetime.dart:
   - Title field, body field, date picker, time picker
   - Validation: title non-empty, scheduled time must be in the future

Do not create the other form files yet. Mark the One-Time form checklist items done.
```

---

## Session 10 — Daily/Weekly Form
> Model: **Sonnet** — form widgets only

```
Read CLAUDE.md and lib/features/create_edit/create_edit_screen.dart and lib/data/remx_model.dart. Then:
Create lib/features/create_edit/type_form_recurring.dart:
- Daily sub-form: title, body, time picker
- Weekly sub-form: title, body, time picker, weekday multi-select (Mon–Sun, at least one required)
- Validation: title non-empty, at least one weekday selected for weekly

Wire it into create_edit_screen.dart. Mark the Daily and Weekly form checklist items done.
```

---

## Session 11 — Interval Form + Final Validation
> Model: **Sonnet** — same complexity as Session 10

```
Read CLAUDE.md and lib/features/create_edit/create_edit_screen.dart and lib/data/remx_model.dart. Then:
1. Create lib/features/create_edit/type_form_interval.dart:
   - Title, body, number input, unit selector (minutes / hours)
   - Validation: title non-empty, value > 0

2. Wire it into create_edit_screen.dart
3. In edit mode: pre-fill all forms from existing record; cancel old alarm before saving new one

Run through all validation rules in checklist.md and confirm each is covered across all four form types.
Mark the Interval form and Basic Validation checklist sections done.
```

---

## Session 12 — Smoke Test & Wiring Audit
> Model: **Opus** — needs to reason across every file and catch subtle mismatches

```
Read CLAUDE.md, lib/main.dart, lib/app.dart, and every file in lib/services/ and lib/data/. Then:
1. Verify go_router routes correctly pass edit-mode id to CreateEditScreen
2. Verify ProviderScope wraps the app and all providers are accessible
3. Verify Hive initialization in main.dart opens the correct box name used in RemXRepository
4. Verify callbackDispatcher is registered in main.dart for android_alarm_manager_plus
5. List any missing wiring or import errors you find — fix them

Do not add new features. This session is wiring-only. Run flutter analyze logic mentally and flag anything that would fail.
```

---

## Between Every Session

1. Run `flutter pub get` (after Session 1 and any session that touches pubspec.yaml)
2. Run `flutter analyze` — fix all errors before starting the next session
3. Check off completed items in `checklist.md`
