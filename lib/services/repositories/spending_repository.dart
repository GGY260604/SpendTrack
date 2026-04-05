// lib/services/repositories/spending_repository.dart
//
// SpendingRepository (abstract contract)
//
// Purpose:
// - Define what operations the app needs
// - Allow different implementations (Local / Firestore)
//
// UI & Providers depend on this interface,
// NOT on concrete implementations.

import '../../models/spending.dart';

abstract class SpendingRepository {
  /// Real-time stream of all spendings.
  ///
  /// - Firestore implementation: use snapshots()
  /// - Local implementation: can use simple stream wrapper
  Stream<List<Spending>> watchAll();

  /// One-time load (useful for local mode).
  Future<List<Spending>> loadAll();

  /// Add new spending.
  Future<void> add(Spending spending);

  /// Update existing spending.
  Future<void> update(Spending spending);

  /// Delete spending by id.
  Future<void> delete(String id);

  /// Clear all spendings (for this user).
  Future<void> clearAll();
}
