// lib/services/local/local_db.dart
//
// LocalDb (SharedPreferences wrapper)
//
// Responsibilities:
// - Provide simple get/set methods
// - Hide SharedPreferences details from other layers
//
// This keeps your architecture clean.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalDb {
  // Keys used in SharedPreferences
  static const String spendingsKey = 'spendings_v1';
  static const String settingsKey = 'settings_v1';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<void> setString(String key, String value) async {
    final prefs = await _prefs;
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await _prefs;
    return prefs.getString(key);
  }

  Future<void> remove(String key) async {
    final prefs = await _prefs;
    await prefs.remove(key);
  }

  // JSON helpers (convenient)

  Future<void> setJson(String key, Map<String, dynamic> json) async {
    await setString(key, jsonEncode(json));
  }

  Future<Map<String, dynamic>?> getJson(String key) async {
    final raw = await getString(key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> setJsonList(String key, List<Map<String, dynamic>> list) async {
    await setString(key, jsonEncode(list));
  }

  Future<List<Map<String, dynamic>>?> getJsonList(String key) async {
    final raw = await getString(key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
