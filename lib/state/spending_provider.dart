// lib/state/spending_provider.dart
//
// SpendingProvider (core engine)
//
// Responsibilities:
// - Subscribe to repository stream for realtime updates
// - Hold spendings list in memory
// - Provide CRUD methods
// - Provide filtering and analytics helpers
//
// Design notes:
// - Repository decides backend (Firestore/local).
// - Provider never imports Firebase directly.
// - AuthService is used only to ensure a user exists before streaming (safe).

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/date_utils.dart';
import '../models/spending.dart';
import '../services/firebase/auth_service.dart';
import '../services/repositories/spending_repository.dart';

class SpendingProvider extends ChangeNotifier {
  final SpendingRepository _repo;
  final AuthService _authService;

  StreamSubscription<List<Spending>>? _sub;

  List<Spending> _all = [];
  List<Spending> get all => List.unmodifiable(_all);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // --- Filters ---
  String _searchText = '';
  String get searchText => _searchText;

  String? _categoryId; // null means "all categories"
  String? get categoryId => _categoryId;

  double? _minAmount;
  double? get minAmount => _minAmount;

  double? _maxAmount;
  double? get maxAmount => _maxAmount;

  DateTime? _rangeStart; // date-only
  DateTime? get rangeStart => _rangeStart;

  DateTime? _rangeEnd; // date-only
  DateTime? get rangeEnd => _rangeEnd;

  SpendingProvider(this._repo, this._authService);

  /// Start streaming spendings.
  /// - Ensures user exists (guest or signed-in).
  /// - Subscribes to repository watchAll stream.
  Future<void> start() async {
    _sub?.cancel();

    final user = _authService.currentUser;
    if (user == null) {
      // Not signed in => show empty state, no loading spinner forever
      _all = [];
      _isLoading = false;
      _error = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    _sub = _repo.watchAll().listen(
      (items) {
        _all = items;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _isLoading = false;
        _error = 'Stream error: $e';
        notifyListeners();
      },
    );
  }

  // --- CRUD ---

  String generateId() {
    // Enough uniqueness for learning app
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  Future<void> add(Spending s) async {
    _error = null;
    notifyListeners();

    try {
      await _repo.add(s).timeout(const Duration(seconds: 10));
    } catch (e) {
      _error = 'Add failed: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> update(Spending s) async {
    _error = null;
    notifyListeners();

    try {
      await _repo.update(s).timeout(const Duration(seconds: 10));
    } catch (e) {
      _error = 'Update failed: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    _error = null;
    notifyListeners();

    try {
      await _repo.delete(id).timeout(const Duration(seconds: 10));
    } catch (e) {
      _error = 'Delete failed: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> clearAll() async {
    _error = null;
    notifyListeners();

    try {
      await _repo.clearAll().timeout(const Duration(seconds: 15));
    } catch (e) {
      _error = 'Clear failed: $e';
      notifyListeners();
      rethrow;
    }
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _all = [];
    notifyListeners();
  }

  // --- Filter setters ---

  void setSearchText(String value) {
    _searchText = value.trim();
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _categoryId = categoryId;
    notifyListeners();
  }

  void setAmountRange({double? min, double? max}) {
    _minAmount = min;
    _maxAmount = max;
    notifyListeners();
  }

  void setDateRange({DateTime? start, DateTime? end}) {
    _rangeStart = start == null ? null : dateOnly(start);
    _rangeEnd = end == null ? null : dateOnly(end);
    notifyListeners();
  }

  void clearFilters() {
    _searchText = '';
    _categoryId = null;
    _minAmount = null;
    _maxAmount = null;
    _rangeStart = null;
    _rangeEnd = null;
    notifyListeners();
  }

  // --- Filtered view (single source of truth) ---

  List<Spending> get filtered {
    final s = _searchText.toLowerCase();

    return _all.where((item) {
      // Search by title
      if (s.isNotEmpty && !item.title.toLowerCase().contains(s)) {
        return false;
      }

      // Category filter
      if (_categoryId != null && item.category != _categoryId) {
        return false;
      }

      // Amount range
      if (_minAmount != null && item.amount < _minAmount!) return false;
      if (_maxAmount != null && item.amount > _maxAmount!) return false;

      // Date range (date-only comparisons)
      if (_rangeStart != null) {
        final d = dateOnly(item.date);
        if (d.isBefore(_rangeStart!)) return false;
      }
      if (_rangeEnd != null) {
        final d = dateOnly(item.date);
        if (d.isAfter(_rangeEnd!)) return false;
      }

      return true;
    }).toList();
  }

  // --- Analytics helpers ---

  List<Spending> forDay(DateTime day) {
    final target = dateOnly(day);
    return filtered.where((s) => isSameDay(s.date, target)).toList();
  }

  double totalForDay(DateTime day) {
    double sum = 0.0;
    for (final s in forDay(day)) {
      sum += s.amount;
    }
    return sum;
  }

  List<Spending> forMonth(DateTime anyDayInMonth) {
    final start = startOfMonth(anyDayInMonth);
    final end = endOfMonth(anyDayInMonth);

    return filtered.where((s) {
      final d = dateOnly(s.date);
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();
  }

  double totalForMonth(DateTime anyDayInMonth) {
    double sum = 0.0;
    for (final s in forMonth(anyDayInMonth)) {
      sum += s.amount;
    }
    return sum;
  }

  /// Category totals for a given month.
  /// Returns Map categoryId, totalAmount
  Map<String, double> categoryTotalsForMonth(DateTime anyDayInMonth) {
    final items = forMonth(anyDayInMonth);
    final map = <String, double>{};

    for (final s in items) {
      map[s.category] = (map[s.category] ?? 0) + s.amount;
    }
    return map;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
