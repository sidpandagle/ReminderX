import 'package:flutter/material.dart';

import '../../data/remx_model.dart';

class TypeFormOneTime extends StatefulWidget {
  const TypeFormOneTime({super.key, this.initial});

  final RemXModel? initial;

  @override
  TypeFormOneTimeState createState() => TypeFormOneTimeState();
}

class TypeFormOneTimeState extends State<TypeFormOneTime> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  DateTime? _date;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initial?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.initial?.body ?? '');
    if (widget.initial?.scheduledAt != null) {
      _date = widget.initial!.scheduledAt!;
      _time = TimeOfDay.fromDateTime(widget.initial!.scheduledAt!);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  String get currentTitle => _titleCtrl.text.trim();
  String? get currentBody {
    final b = _bodyCtrl.text.trim();
    return b.isEmpty ? null : b;
  }

  /// Returns a valid [RemXModel] if all fields pass validation, null otherwise.
  RemXModel? buildModel({required int id, required DateTime createdAt}) {
    if (!(_formKey.currentState?.validate() ?? false)) return null;
    final scheduled = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    return RemXModel(
      id: id,
      title: _titleCtrl.text.trim(),
      body: _bodyCtrl.text.trim().isEmpty ? null : _bodyCtrl.text.trim(),
      type: RemXType.oneTime,
      scheduledAt: scheduled,
      createdAt: createdAt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Title'),
            textCapitalization: TextCapitalization.sentences,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Title is required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bodyCtrl,
            decoration: const InputDecoration(labelText: 'Body (optional)'),
            textCapitalization: TextCapitalization.sentences,
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          FormField<DateTime>(
            initialValue: _date,
            validator: (_) => _date == null ? 'Select a date' : null,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: Text(
                    _date == null
                        ? 'Select date'
                        : '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}',
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                    );
                    if (picked != null) {
                      setState(() => _date = picked);
                      field.didChange(picked);
                    }
                  },
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      field.errorText!,
                      style: TextStyle(
                        color: colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FormField<TimeOfDay>(
            initialValue: _time,
            validator: (_) {
              if (_time == null) return 'Select a time';
              if (_date == null) return null;
              final combined = DateTime(
                _date!.year,
                _date!.month,
                _date!.day,
                _time!.hour,
                _time!.minute,
              );
              if (!combined.isAfter(DateTime.now())) {
                return 'Scheduled time must be in the future';
              }
              return null;
            },
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.access_time),
                  title: Text(
                    _time == null ? 'Select time' : _time!.format(context),
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _time ?? TimeOfDay.now(),
                    );
                    if (picked != null) {
                      setState(() => _time = picked);
                      field.didChange(picked);
                    }
                  },
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      field.errorText!,
                      style: TextStyle(
                        color: colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
