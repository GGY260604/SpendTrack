// lib/app.dart
//
// SpendTrackApp (App Root)
//
// Responsibilities:
// - Provide global dependencies (services + repositories)
// - Provide global state (providers)
// - Decide which screen to show based on authentication state
//
// Key idea:
// UI does not talk directly to Firebase.
// UI -> Provider -> Repository -> Firebase/Local.
//
// This is scalable and makes refactoring easy later.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/auth/auth_gate.dart';
import 'pages/main_shell/main_shell_page.dart';

import 'services/firebase/auth_service.dart';
import 'services/local/local_db.dart';
import 'services/local/spending_local_service.dart';

import 'services/repositories/firestore_spending_repository.dart';
import 'services/repositories/local_spending_repository.dart';
import 'services/repositories/settings_repository.dart';
import 'services/repositories/spending_repository.dart';

import 'state/auth_provider.dart';
import 'state/selected_date_provider.dart';
import 'state/settings_provider.dart';
import 'state/spending_provider.dart';

class SpendTrackApp extends StatelessWidget {
  const SpendTrackApp({super.key});

  // ✅ For learning, we keep this constant.
  // Later we can expose this as a UI toggle in Settings if you want.
  static const bool useFirestore = true;

  @override
  Widget build(BuildContext context) {
    // -----------------------------
    // 1) Core Firebase dependencies
    // -----------------------------
    final firebaseAuth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;

    // -----------------------------
    // 2) Services
    // -----------------------------
    final authService = AuthService(firebaseAuth);

    // -----------------------------
    // 3) Local backend dependencies
    // -----------------------------
    final localDb = LocalDb();
    final localService = SpendingLocalService(localDb);
    final localRepo = LocalSpendingRepository(localService);

    // -----------------------------
    // 4) Firestore backend repository
    // -----------------------------
    final firestoreRepo = FirestoreSpendingRepository(firestore, authService);

    // Choose which repository to use for spendings
    final SpendingRepository spendingRepo = useFirestore
        ? firestoreRepo
        : localRepo;

    // Settings repository (store budget/theme)
    // - Local + Firestore per-user (mature app)
    final settingsRepo = SettingsRepository(
      localDb: localDb,
      firestore: firestore,
      authService: authService,
    );

    return MultiProvider(
      providers: [
        // -----------------------------
        // Auth state (important)
        // -----------------------------
        ChangeNotifierProvider(
          create: (_) => AppAuthProvider(authService)..init(),
        ),

        // Selected date for browsing history (Home/Stats/Categories)
        ChangeNotifierProvider(create: (_) => SelectedDateProvider()),

        // Settings (budget/theme/etc.)
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(settingsRepo)..load(),
        ),

        // Spendings provider
        ChangeNotifierProvider(
          create: (_) => SpendingProvider(spendingRepo, authService),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'SpendTrack',

            // Theme system
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.teal,
                brightness: Brightness.dark,
              ),
            ),

            // Theme mode comes from SettingsProvider
            themeMode: settings.themeMode,

            // -----------------------------
            // AuthGate decides:
            // - show MainShell if user signed in
            // - show SignIn/SignUp if not
            // -----------------------------
            home: const AuthGate(signedInChild: MainShellPage()),
          );
        },
      ),
    );
  }
}
