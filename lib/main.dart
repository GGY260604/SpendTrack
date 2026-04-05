// lib/main.dart
//
// Entry point of SpendTrack.
//
// Responsibilities:
// 1) Ensure Flutter bindings are initialized (required for async before runApp)
// 2) Initialize Firebase (using firebase_options.dart)
// 3) Start the app
//
// NOTE:
// - Authentication will be handled by AppAuthProvider inside app.dart
// - Keeping main.dart simple makes it easier to maintain.

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app.dart';
import 'services/firebase/firebase_bootstrap.dart';

Future<void> main() async {
  // Required when doing async work before runApp()
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  // Initialize Firebase (multi-platform using firebase_options.dart)
  await FirebaseBootstrap.init();

  runApp(const SpendTrackApp());
}
