import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../firebase_options.dart';
import '../constants/common_constants.dart';

/// Lazy/background initializer for Firebase and Google Sign-In so app launch
/// reaches the first frame (and Login screen) immediately without waiting for
/// Google Play Services IPC or web GSI script loading.
abstract final class GoogleAuthBootstrap {
  static Future<void>? _pending;

  /// Starts initialization in the background without blocking startup.
  static void warmUp() {
    unawaited(ensureInitialized().catchError((Object _) {}));
  }

  /// Ensures both Firebase and GoogleSignIn are initialized before any Google
  /// authentication action runs. Safe to call multiple times concurrently; if
  /// an attempt fails (e.g. offline), the next call retries cleanly.
  static Future<void> ensureInitialized() {
    return _pending ??= _initialize().catchError((Object error, StackTrace st) {
      _pending = null;
      Error.throwWithStackTrace(error, st);
    });
  }

  static Future<void> _initialize() async {
    await Future.wait([
      if (Firebase.apps.isEmpty)
        Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
      GoogleSignIn.instance.initialize(
        clientId: kIsWeb ? CommonConstants.googleServerClientId : null,
        serverClientId: kIsWeb ? null : CommonConstants.googleServerClientId,
      ),
    ]);
  }
}
