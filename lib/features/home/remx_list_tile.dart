import 'package:flutter/material.dart';

import '../../data/remx_model.dart';

class RemXListTile extends StatelessWidget {
  const RemXListTile({
    super.key,
    required this.notif,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final RemXModel notif;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: _TypeBadge(type: notif.type),
      title: Text(notif.title),
      subtitle: Text(_scheduleLabel()),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(value: notif.enabled, onChanged: onToggle),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }

  String _scheduleLabel() {
    switch (notif.type) {
      case RemXType.oneTime:
        final dt = notif.scheduledAt;
        if (dt == null) return '';
        return '${_fmtDate(dt)} at ${_fmtHM(dt.hour, dt.minute)}';
      case RemXType.daily:
        final t = notif.timeOfDay;
        if (t == null) return '';
        return 'Daily at ${_fmtHM(t.hour, t.minute)}';
      case RemXType.weekly:
        final days = (notif.weekdays ?? []).map(_dayAbbr).join(', ');
        final t = notif.timeOfDay;
        final time = t != null ? ' at ${_fmtHM(t.hour, t.minute)}' : '';
        return '$days$time';
      case RemXType.interval:
        final mins = notif.intervalMinutes ?? 0;
        if (mins < 60) return 'Every $mins min';
        final h = mins ~/ 60;
        final m = mins % 60;
        return m == 0 ? 'Every ${h}h' : 'Every ${h}h ${m}m';
    }
  }

  String _fmtDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  String _fmtHM(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String _dayAbbr(int weekday) {
    const abbrs = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return abbrs[weekday];
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});

  final RemXType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withOpacity(0.4)),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }

  String get _label {
    switch (type) {
      case RemXType.oneTime:
        return 'Once';
      case RemXType.daily:
        return 'Daily';
      case RemXType.weekly:
        return 'Weekly';
      case RemXType.interval:
        return 'Interval';
    }
  }

  Color get _color {
    switch (type) {
      case RemXType.oneTime:
        return Colors.blue;
      case RemXType.daily:
        return Colors.green;
      case RemXType.weekly:
        return Colors.purple;
      case RemXType.interval:
        return Colors.orange;
    }
  }
}
