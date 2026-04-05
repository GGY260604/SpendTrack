// lib/services/firebase/firebase_bootstrap.dart
//
// FirebaseBootstrap
//
// Responsibilities:
// - Initialize Firebase using flutterfire-generated options.
// - Keep Firebase initialization logic OUT of main.dart.
//
// This makes the app multi-platform ready (Android now, iOS later).

import 'package:firebase_core/firebase_core.dart';

import '../../firebase_options.dart';

class FirebaseBootstrap {
  static Future<void> init() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
}
