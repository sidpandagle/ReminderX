import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/remx_model.dart';
import '../../data/remx_repository.dart';
import '../../services/notification_service.dart';
import '../../services/scheduler_service.dart';
import 'type_form_interval.dart';
import 'type_form_onetime.dart';
import 'type_form_recurring.dart';

class CreateEditScreen extends ConsumerStatefulWidget {
  const CreateEditScreen({super.key});

  @override
  ConsumerState<CreateEditScreen> createState() => _CreateEditScreenState();
}

class _CreateEditScreenState extends ConsumerState<CreateEditScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _oneTimeKey = GlobalKey<TypeFormOneTimeState>();
  final _dailyKey = GlobalKey<TypeFormDailyState>();
  final _weeklyKey = GlobalKey<TypeFormWeeklyState>();
  final _intervalKey = GlobalKey<TypeFormIntervalState>();
  RemXModel? _editModel;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this)
      ..addListener(() {
        if (!_tabController.indexIsChanging) setState(() {});
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final idStr = GoRouterState.of(context).uri.queryParameters['id'];
      if (idStr != null) {
        final id = int.tryParse(idStr);
        if (id != null) {
          _editModel = ref.read(remxRepositoryProvider).getById(id);
          if (_editModel != null) {
            _tabController.index = _editModel!.type.index;
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editModel == null ? 'New Notification' : 'Edit Notification'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            tooltip: 'Test notification',
            onPressed: _testNotif,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'One-Time'),
            Tab(text: 'Daily'),
            Tab(text: 'Weekly'),
            Tab(text: 'Interval'),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tabController.index,
        children: [
          TypeFormOneTime(
            key: _oneTimeKey,
            initial: _editModel?.type == RemXType.oneTime ? _editModel : null,
          ),
          TypeFormDaily(
            key: _dailyKey,
            initial: _editModel?.type == RemXType.daily ? _editModel : null,
          ),
          TypeFormWeekly(
            key: _weeklyKey,
            initial: _editModel?.type == RemXType.weekly ? _editModel : null,
          ),
          TypeFormInterval(
            key: _intervalKey,
            initial: _editModel?.type == RemXType.interval ? _editModel : null,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _save,
        icon: const Icon(Icons.check),
        label: const Text('Save'),
      ),
    );
  }

  Future<void> _testNotif() async {
    final (title, body) = switch (_tabController.index) {
      0 => (_oneTimeKey.currentState?.currentTitle ?? '', _oneTimeKey.currentState?.currentBody),
      1 => (_dailyKey.currentState?.currentTitle ?? '', _dailyKey.currentState?.currentBody),
      2 => (_weeklyKey.currentState?.currentTitle ?? '', _weeklyKey.currentState?.currentBody),
      3 => (_intervalKey.currentState?.currentTitle ?? '', _intervalKey.currentState?.currentBody),
      _ => ('', null),
    };

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a title to test')),
      );
      return;
    }

    await NotificationService.instance.showNow(0, title, body);
  }

  Future<void> _save() async {
    final repo = ref.read(remxRepositoryProvider);
    final scheduler = ref.read(schedulerServiceProvider);

    final isEdit = _editModel != null;
    final id = isEdit ? _editModel!.id : _nextId(repo);
    final createdAt = isEdit ? _editModel!.createdAt : DateTime.now();

    RemXModel? model;
    switch (_tabController.index) {
      case 0:
        model = _oneTimeKey.currentState?.buildModel(id: id, createdAt: createdAt);
      case 1:
        model = _dailyKey.currentState?.buildModel(id: id, createdAt: createdAt);
      case 2:
        model = _weeklyKey.currentState?.buildModel(id: id, createdAt: createdAt);
      case 3:
        model = _intervalKey.currentState?.buildModel(id: id, createdAt: createdAt);
      default:
        return;
    }
    if (model == null) return;

    if (isEdit) await scheduler.cancel(_editModel!);
    await repo.save(model);
    if (context.mounted) context.pop();
    if (model.enabled) scheduler.schedule(model);
  }

  int _nextId(RemXRepository repo) {
    final all = repo.getAll();
    if (all.isEmpty) return 1;
    return all.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;
  }
}
