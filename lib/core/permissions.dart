import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/notification_service.dart';

class PermissionGate extends StatefulWidget {
  const PermissionGate({super.key, required this.child});

  final Widget child;

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate>
    with WidgetsBindingObserver {
  static const _kDone = 'permDone';
  static const _kExact = 'exactAlarm';

  bool _checking = true;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_done) {
      _recheckExact();
    }
  }

  Future<void> _init() async {
    final box = Hive.box('settings');
    final done = box.get(_kDone, defaultValue: false) as bool;

    if (done) {
      final exact = box.get(_kExact, defaultValue: false) as bool;
      NotificationService.exactAlarmGranted = exact;
      if (mounted) setState(() { _checking = false; _done = true; });
      return;
    }

    final notif = await Permission.notification.status;
    final exact = await Permission.scheduleExactAlarm.status;

    if (notif.isGranted && exact.isGranted) {
      await _markDone(exactGranted: true);
      return;
    }

    if (mounted) setState(() => _checking = false);
  }

  Future<void> _recheckExact() async {
    final status = await Permission.scheduleExactAlarm.status;
    if (status.isGranted) {
      await _markDone(exactGranted: true);
    }
  }

  Future<void> _requestAll() async {
    await Permission.notification.request();

    final exact = await Permission.scheduleExactAlarm.status;
    if (exact.isGranted) {
      await _markDone(exactGranted: true);
    } else {
      // Opens app settings; on return, didChangeAppLifecycleState re-checks
      await openAppSettings();
    }
  }

  Future<void> _markDone({required bool exactGranted}) async {
    final box = Hive.box('settings');
    await box.put(_kExact, exactGranted);
    await box.put(_kDone, true);
    NotificationService.exactAlarmGranted = exactGranted;
    if (mounted) setState(() { _checking = false; _done = true; });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) return const SizedBox.shrink();
    if (_done) return widget.child;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Permissions needed',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'RemX needs two permissions to deliver your reminders reliably.',
              ),
              const SizedBox(height: 32),
              const _PermRow(
                icon: Icons.notifications_outlined,
                title: 'Post notifications',
                description: 'Show reminders on your device.',
              ),
              const SizedBox(height: 20),
              const _PermRow(
                icon: Icons.alarm_outlined,
                title: 'Exact alarms',
                description:
                    'Fire at the exact minute you set. Without this, reminders may arrive late.',
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _requestAll,
                  child: const Text('Grant permissions'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _markDone(exactGranted: false),
                  child: const Text('Continue without exact alarms'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermRow extends StatelessWidget {
  const _PermRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
