import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/remx_model.dart';
import '../../data/remx_repository.dart';
import '../../services/scheduler_service.dart';
import 'remx_list_tile.dart';

final _notifsProvider = StreamProvider<List<RemXModel>>((ref) async* {
  final repo = ref.read(remxRepositoryProvider);
  yield repo.getAll();
  await for (final _ in repo.watch()) {
    yield repo.getAll();
  }
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(_notifsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('RemX')),
      body: notifsAsync.when(
        data: (notifs) => notifs.isEmpty
            ? const Center(child: Text('No notifications yet'))
            : ListView.separated(
                itemCount: notifs.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final notif = notifs[i];
                  return RemXListTile(
                    notif: notif,
                    onTap: () => context.push('/create?id=${notif.id}'),
                    onToggle: (value) => _toggle(ref, notif, value),
                    onDelete: () => _confirmDelete(context, ref, notif),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/create'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _toggle(WidgetRef ref, RemXModel notif, bool enabled) async {
    final repo = ref.read(remxRepositoryProvider);
    final scheduler = ref.read(schedulerServiceProvider);
    notif.enabled = enabled;
    await repo.save(notif);
    if (enabled) {
      await scheduler.schedule(notif);
    } else {
      await scheduler.cancel(notif);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    RemXModel notif,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete notification?'),
        content: Text('Delete "${notif.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = ref.read(remxRepositoryProvider);
    final scheduler = ref.read(schedulerServiceProvider);
    await scheduler.cancel(notif);
    await repo.delete(notif.id);
  }
}
