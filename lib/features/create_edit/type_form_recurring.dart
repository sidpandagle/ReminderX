import 'package:flutter/material.dart';

import '../../data/remx_model.dart';

// --- Daily ---

class TypeFormDaily extends StatefulWidget {
  const TypeFormDaily({super.key, this.initial});

  final RemXModel? initial;

  @override
  TypeFormDailyState createState() => TypeFormDailyState();
}

class TypeFormDailyState extends State<TypeFormDaily> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initial?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.initial?.body ?? '');
    _time = widget.initial?.timeOfDay;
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

  RemXModel? buildModel({required int id, required DateTime createdAt}) {
    if (!(_formKey.currentState?.validate() ?? false)) return null;
    return RemXModel(
      id: id,
      title: _titleCtrl.text.trim(),
      body: _bodyCtrl.text.trim().isEmpty ? null : _bodyCtrl.text.trim(),
      type: RemXType.daily,
      timeOfDay: _time,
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
          FormField<TimeOfDay>(
            initialValue: _time,
            validator: (_) => _time == null ? 'Select a time' : null,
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
                      style: TextStyle(color: colorScheme.error, fontSize: 12),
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

// --- Weekly ---

const _kDayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class TypeFormWeekly extends StatefulWidget {
  const TypeFormWeekly({super.key, this.initial});

  final RemXModel? initial;

  @override
  TypeFormWeeklyState createState() => TypeFormWeeklyState();
}

class TypeFormWeeklyState extends State<TypeFormWeekly> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  TimeOfDay? _time;
  // 1=Mon..7=Sun matching RemXModel.weekdays convention
  late Set<int> _selectedDays;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initial?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.initial?.body ?? '');
    _time = widget.initial?.timeOfDay;
    _selectedDays = Set<int>.from(widget.initial?.weekdays ?? []);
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

  RemXModel? buildModel({required int id, required DateTime createdAt}) {
    if (!(_formKey.currentState?.validate() ?? false)) return null;
    return RemXModel(
      id: id,
      title: _titleCtrl.text.trim(),
      body: _bodyCtrl.text.trim().isEmpty ? null : _bodyCtrl.text.trim(),
      type: RemXType.weekly,
      timeOfDay: _time,
      weekdays: _selectedDays.toList()..sort(),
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
          FormField<TimeOfDay>(
            initialValue: _time,
            validator: (_) => _time == null ? 'Select a time' : null,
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
                      style: TextStyle(color: colorScheme.error, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FormField<Set<int>>(
            initialValue: _selectedDays,
            validator: (_) =>
                _selectedDays.isEmpty ? 'Select at least one day' : null,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Repeat on'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List.generate(7, (i) {
                    final day = i + 1; // 1=Mon..7=Sun
                    final selected = _selectedDays.contains(day);
                    return FilterChip(
                      label: Text(_kDayLabels[i]),
                      selected: selected,
                      onSelected: (on) {
                        setState(() {
                          if (on) {
                            _selectedDays.add(day);
                          } else {
                            _selectedDays.remove(day);
                          }
                        });
                        field.didChange(_selectedDays);
                      },
                    );
                  }),
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(
                      field.errorText!,
                      style: TextStyle(color: colorScheme.error, fontSize: 12),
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
