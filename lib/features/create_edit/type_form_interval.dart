import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/remx_model.dart';

enum _IntervalUnit { minutes, hours }

class TypeFormInterval extends StatefulWidget {
  const TypeFormInterval({super.key, this.initial});

  final RemXModel? initial;

  @override
  TypeFormIntervalState createState() => TypeFormIntervalState();
}

class TypeFormIntervalState extends State<TypeFormInterval> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late final TextEditingController _valueCtrl;
  late _IntervalUnit _unit;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initial?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.initial?.body ?? '');

    final mins = widget.initial?.intervalMinutes;
    if (mins != null && mins % 60 == 0) {
      _unit = _IntervalUnit.hours;
      _valueCtrl = TextEditingController(text: '${mins ~/ 60}');
    } else {
      _unit = _IntervalUnit.minutes;
      _valueCtrl = TextEditingController(text: mins != null ? '$mins' : '');
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _valueCtrl.dispose();
    super.dispose();
  }

  String get currentTitle => _titleCtrl.text.trim();
  String? get currentBody {
    final b = _bodyCtrl.text.trim();
    return b.isEmpty ? null : b;
  }

  RemXModel? buildModel({required int id, required DateTime createdAt}) {
    if (!(_formKey.currentState?.validate() ?? false)) return null;
    final value = int.parse(_valueCtrl.text.trim());
    final intervalMinutes =
        _unit == _IntervalUnit.hours ? value * 60 : value;
    return RemXModel(
      id: id,
      title: _titleCtrl.text.trim(),
      body: _bodyCtrl.text.trim().isEmpty ? null : _bodyCtrl.text.trim(),
      type: RemXType.interval,
      intervalMinutes: intervalMinutes,
      createdAt: createdAt,
    );
  }

  @override
  Widget build(BuildContext context) {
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _valueCtrl,
                  decoration: const InputDecoration(labelText: 'Every'),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Enter a value';
                    final n = int.tryParse(v.trim());
                    if (n == null || n <= 0) return 'Must be greater than 0';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              DropdownButton<_IntervalUnit>(
                value: _unit,
                onChanged: (u) {
                  if (u != null) setState(() => _unit = u);
                },
                items: const [
                  DropdownMenuItem(
                    value: _IntervalUnit.minutes,
                    child: Text('Minutes'),
                  ),
                  DropdownMenuItem(
                    value: _IntervalUnit.hours,
                    child: Text('Hours'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
