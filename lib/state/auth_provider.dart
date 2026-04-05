// lib/state/auth_provider.dart
//
// AuthProvider (ChangeNotifier)
//
// Responsibilities:
// - Hold authentication state for UI
// - Listen to FirebaseAuth changes via AuthService
// - Provide actions: continue as guest, sign in, sign up, link/upgrade, sign out
//
// Why provider:
// - UI should not call FirebaseAuth directly
// - UI listens to this provider and reacts (show correct screen)

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firebase/auth_service.dart';

class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService;

  StreamSubscription<User?>? _sub;

  User? _user;
  User? get user => _user;

  bool _isReady = false;
  bool get isReady => _isReady;

  bool get isSignedIn => _user != null;

  bool get isAnonymous => _user?.isAnonymous ?? false;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  AppAuthProvider(this._authService);

  /// Start listening to auth state changes.
  void init() {
    _sub?.cancel();
    _sub = _authService.authStateChanges().listen((u) {
      _user = u;
      _isReady = true;
      notifyListeners();
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> continueAsGuest() async {
    await _runBusy(() async {
      await _authService.ensureSignedInAnonymously();
      // authStateChanges listener will update _user
    });
  }

  Future<void> signIn({required String email, required String password}) async {
    await _runBusy(() async {
      await _authService.signInWithEmailPassword(
        email: email,
        password: password,
      );

      await _authService.currentUser?.reload();

      // Update local cached user + notify
      _user = _authService.currentUser;
      notifyListeners();
    });
  }

  Future<void> signUp({required String email, required String password}) async {
    await _runBusy(() async {
      await _authService.createUserWithEmailPassword(
        email: email,
        password: password,
      );

      await _authService.currentUser?.reload();

      // Update local cached user + notify
      _user = _authService.currentUser;
      notifyListeners();
    });
  }

  /// Upgrade anonymous account to email/password (link).
  Future<void> upgradeAnonymous({
    required String email,
    required String password,
  }) async {
    await _runBusy(() async {
      await _authService.linkAnonymousToEmailPassword(
        email: email,
        password: password,
      );

      // Force refresh of user fields (email/isAnonymous)
      await _authService.currentUser?.reload();

      // Update local cached user + notify
      _user = _authService.currentUser;
      notifyListeners();
    });
  }

  Future<void> signOut() async {
    await _runBusy(() async {
      await _authService.signOut();
    });
  }

  Future<void> _runBusy(Future<void> Function() action) async {
    if (_isBusy) return;

    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
