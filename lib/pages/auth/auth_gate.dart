// lib/pages/auth/auth_gate.dart
//
// AuthGate
//
// Responsibilities:
// - Decide which screen to show based on AuthProvider state.
// - Keep routing decision in one place.
//
// Flow:
// - App starts -> AuthProvider listens to authStateChanges()
// - While not ready -> show loading
// - If signed in -> show signedInChild (MainShell)
// - If not -> show SignInPage (with "Continue as Guest")

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/spending_provider.dart';
import '../../state/auth_provider.dart';
import 'sign_in_page.dart';

class AuthGate extends StatelessWidget {
  final Widget signedInChild;

  const AuthGate({super.key, required this.signedInChild});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    // Still waiting for FirebaseAuth to report current user
    if (!auth.isReady) {
      return const Scaffold(
        body: SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }

    // 🔴 NOT SIGNED IN
    if (!auth.isSignedIn) {
      // Stop spending stream when user logs out
      Future.microtask(() {
        context.read<SpendingProvider>().stop();
      });

      return const SignInPage();
    }

    // 🟢 SIGNED IN
    // Start spending stream when user logs in
    Future.microtask(() {
      context.read<SpendingProvider>().start();
    });

    return signedInChild;
  }
}
