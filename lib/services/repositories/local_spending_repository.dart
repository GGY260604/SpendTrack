// lib/services/repositories/local_spending_repository.dart
//
// LocalSpendingRepository
//
// Implementation of SpendingRepository using local SharedPreferences.
// We simulate "realtime" by broadcasting changes through a StreamController.
//
// This keeps provider/UI code consistent across backends.

import 'dart:async';

import '../../models/spending.dart';
import '../local/spending_local_service.dart';
import 'spending_repository.dart';

class LocalSpendingRepository implements SpendingRepository {
  final SpendingLocalService _local;

  final StreamController<List<Spending>> _controller =
      StreamController<List<Spending>>.broadcast();

  // Cache in memory for quick operations
  List<Spending> _cache = [];

  LocalSpendingRepository(this._local);

  Future<void> _emitAndPersist() async {
    // Always keep sorted newest-first
    _cache.sort((a, b) => b.date.compareTo(a.date));

    // Emit to listeners
    _controller.add(List.unmodifiable(_cache));

    // Persist to local storage
    await _local.saveAll(_cache);
  }

  @override
  Stream<List<Spending>> watchAll() async* {
    // On first listen, load from local and emit once
    if (_cache.isEmpty) {
      _cache = await _local.loadAll();
      _cache.sort((a, b) => b.date.compareTo(a.date));
      _controller.add(List.unmodifiable(_cache));
    }

    yield* _controller.stream;
  }

  @override
  Future<List<Spending>> loadAll() async {
    _cache = await _local.loadAll();
    _cache.sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(_cache);
  }

  @override
  Future<void> add(Spending spending) async {
    _cache.add(spending);
    await _emitAndPersist();
  }

  @override
  Future<void> update(Spending spending) async {
    final index = _cache.indexWhere((s) => s.id == spending.id);
    if (index == -1) return;

    _cache[index] = spending;
    await _emitAndPersist();
  }

  @override
  Future<void> delete(String id) async {
    _cache.removeWhere((s) => s.id == id);
    await _emitAndPersist();
  }

  @override
  Future<void> clearAll() async {
    _cache = [];
    _controller.add(const []);
    await _local.clearAll();
  }

  void dispose() {
    _controller.close();
  }
}
