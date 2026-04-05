// lib/services/firebase/auth_service.dart
//
// AuthService (FirebaseAuth wrapper)
//
// Responsibilities:
// - Provide a clean API for authentication
// - Hide FirebaseAuth details from the rest of the app
//
// Features in this mature app:
// ✅ Ensure guest sign-in (anonymous)
// ✅ Email/password sign-in
// ✅ Upgrade/link anonymous -> email/password (keeps same uid, keeps data)
// ✅ Sign out
//
// Important concept:
// "Linking" means: convert current anonymous user into a real account
// WITHOUT changing uid. That's why data in Firestore stays.

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth;

  AuthService(this._auth);

  // Stream to observe login/logout changes.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  String? get uid => _auth.currentUser?.uid;

  bool get isSignedIn => _auth.currentUser != null;

  bool get isAnonymous => _auth.currentUser?.isAnonymous ?? false;

  /// Ensure there is SOME signed-in user.
  /// If not signed in, sign in anonymously.
  Future<User> ensureSignedInAnonymously() async {
    final existing = _auth.currentUser;
    if (existing != null) return existing;

    final result = await _auth.signInAnonymously();
    final user = result.user;
    if (user == null) {
      throw Exception('Anonymous sign-in failed (user is null)');
    }
    return user;
  }

  /// Sign in using email/password.
  Future<User> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = result.user;
    if (user == null) {
      throw Exception('Sign-in failed (user is null)');
    }
    return user;
  }

  /// Create an account using email/password.
  /// This is used when user is NOT anonymous (normal signup flow).
  Future<User> createUserWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = result.user;
    if (user == null) {
      throw Exception('Sign-up failed (user is null)');
    }
    return user;
  }

  /// Upgrade/Link current anonymous user to email/password.
  ///
  /// This keeps the SAME uid, so Firestore data remains under users/{uid}.
  ///
  /// Requirements:
  /// - current user must be anonymous
  ///
  /// Common errors:
  /// - email-already-in-use: the email is already registered
  /// - weak-password: password too weak
  Future<User> linkAnonymousToEmailPassword({
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No current user to link');
    }
    if (!user.isAnonymous) {
      throw Exception('Current user is not anonymous, cannot link');
    }

    final credential = EmailAuthProvider.credential(
      email: email.trim(),
      password: password,
    );

    final result = await user.linkWithCredential(credential);

    final linkedUser = result.user;
    if (linkedUser == null) {
      throw Exception('Link failed (user is null)');
    }
    return linkedUser;
  }

  /// Sign out.
  ///
  /// Note:
  /// After sign out, app can:
  /// - show SignIn screen
  /// - optionally allow "Continue as Guest" to create new anonymous user
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
