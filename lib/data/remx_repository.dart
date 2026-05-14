import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'remx_model.dart';

class RemXRepository {
  Box<RemXModel> get _box => Hive.box<RemXModel>('remx');

  List<RemXModel> getAll() => _box.values.toList();

  Stream<BoxEvent> watch() => _box.watch();

  RemXModel? getById(int id) {
    try {
      return _box.values.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(RemXModel model) => _box.put(model.id, model);

  Future<void> delete(int id) => _box.delete(id);

  Future<void> updateStatus(int id, RemXStatus status) async {
    final model = getById(id);
    if (model == null) return;
    model.status = status;
    await model.save();
  }
}

final remxRepositoryProvider = Provider<RemXRepository>(
  (_) => RemXRepository(),
);
