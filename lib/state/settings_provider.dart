// lib/state/settings_provider.dart
//
// SettingsProvider
//
// Responsibilities:
// - Hold app settings (theme mode, budget)
// - Load from SettingsRepository (local first, then cloud)
// - Save updates to both local + cloud
//
// UI uses this provider to:
// - switch theme mode
// - set monthly budget
// - show budget progress in Stats

import 'package:flutter/material.dart';

import '../services/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repo;

  AppSettings _settings = AppSettings.defaults();
  AppSettings get settings => _settings;

  ThemeMode get themeMode => _settings.themeMode;
  double get monthlyBudget => _settings.monthlyBudget;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  SettingsProvider(this._repo);

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _settings = await _repo.load();
    } catch (e) {
      _error = 'Failed to load settings: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();

    // Save in background (best effort)
    try {
      await _repo.save(_settings);
    } catch (_) {}
  }

  Future<void> setMonthlyBudget(double value) async {
    final safe = value < 0 ? 0.0 : value;

    _settings = _settings.copyWith(monthlyBudget: safe);
    notifyListeners();

    try {
      await _repo.save(_settings);
    } catch (_) {}
  }
}
