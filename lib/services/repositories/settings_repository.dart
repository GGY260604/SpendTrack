// lib/services/repositories/settings_repository.dart
//
// SettingsRepository (Local + Firestore)
//
// Purpose:
// - Store user preferences like budget and theme mode
// - Sync settings across devices
//
// Storage strategy:
// 1) Load local first (fast)
// 2) Then try cloud (if available) to sync latest
// 3) Save writes to BOTH local and cloud
//
// Firestore path:
// users/{uid}/settings/app

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../firebase/auth_service.dart';
import '../local/local_db.dart';

class AppSettings {
  final ThemeMode themeMode;
  final double monthlyBudget;

  const AppSettings({required this.themeMode, required this.monthlyBudget});

  AppSettings copyWith({ThemeMode? themeMode, double? monthlyBudget}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
    );
  }

  Map<String, dynamic> toJson() => {
    'themeMode': themeMode.name, // "system" / "light" / "dark"
    'monthlyBudget': monthlyBudget,
  };

  static AppSettings fromJson(Map<String, dynamic> json) {
    final modeStr = (json['themeMode'] ?? 'system').toString();

    ThemeMode mode;
    switch (modeStr) {
      case 'light':
        mode = ThemeMode.light;
        break;
      case 'dark':
        mode = ThemeMode.dark;
        break;
      case 'system':
      default:
        mode = ThemeMode.system;
        break;
    }

    final rawBudget = json['monthlyBudget'];
    final budget = (rawBudget is num)
        ? rawBudget.toDouble()
        : double.tryParse(rawBudget?.toString() ?? '') ?? 0.0;

    return AppSettings(themeMode: mode, monthlyBudget: budget);
  }

  static AppSettings defaults() =>
      const AppSettings(themeMode: ThemeMode.system, monthlyBudget: 0.0);
}

class SettingsRepository {
  final LocalDb localDb;
  final FirebaseFirestore firestore;
  final AuthService authService;

  SettingsRepository({
    required this.localDb,
    required this.firestore,
    required this.authService,
  });

  Future<DocumentReference<Map<String, dynamic>>> _doc() async {
    final user = authService.currentUser;
    if (user == null) {
      throw Exception('Not signed in');
    }
    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('settings')
        .doc('app');
  }

  /// Load settings:
  /// - Local first
  /// - Then cloud (if exists) to sync
  ///
  /// Returns final settings (cloud has priority if available).
  Future<AppSettings> load() async {
    // 1) Load local
    final localJson = await localDb.getJson(LocalDb.settingsKey);
    AppSettings localSettings = localJson != null
        ? AppSettings.fromJson(localJson)
        : AppSettings.defaults();

    // 2) Try load cloud
    try {
      final doc = await _doc();
      final snap = await doc.get();
      final data = snap.data();

      if (data != null) {
        final cloudSettings = AppSettings.fromJson(data);

        // Sync cloud -> local (so next launch is fast)
        await localDb.setJson(LocalDb.settingsKey, cloudSettings.toJson());

        return cloudSettings;
      }
    } catch (_) {
      // If cloud fails (offline), just keep local settings
    }

    return localSettings;
  }

  /// Save settings to both local and cloud.
  Future<void> save(AppSettings settings) async {
    // 1) Save local immediately
    await localDb.setJson(LocalDb.settingsKey, settings.toJson());

    // 2) Save cloud (best effort)
    try {
      final doc = await _doc();
      await doc.set({
        ...settings.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Offline is okay, local still works
    }
  }
}
