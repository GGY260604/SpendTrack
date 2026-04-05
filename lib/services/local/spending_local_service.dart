// lib/services/local/spending_local_service.dart
//
// SpendingLocalService
//
// Responsibilities:
// - Save spendings to SharedPreferences
// - Load spendings from SharedPreferences
// - Clear local data
//
// This is ONLY for local backend mode.
// Repository layer will call this.

import '../../models/spending.dart';
import 'local_db.dart';

class SpendingLocalService {
  final LocalDb _db;

  SpendingLocalService(this._db);

  /// Save full list of spendings locally.
  Future<void> saveAll(List<Spending> spendings) async {
    final jsonList = spendings.map((s) => s.toJson()).toList();
    await _db.setJsonList(LocalDb.spendingsKey, jsonList);
  }

  /// Load full list of spendings.
  Future<List<Spending>> loadAll() async {
    final jsonList = await _db.getJsonList(LocalDb.spendingsKey);
    if (jsonList == null) return [];

    return jsonList.map((j) => Spending.fromJson(j)).toList();
  }

  /// Clear all local spendings.
  Future<void> clearAll() async {
    await _db.remove(LocalDb.spendingsKey);
  }
}
