import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// Analytics and crash reporting. Everything is a no-op unless the build
/// ships Firebase config (AppConfig.firebaseEnabled), so local and test
/// builds never touch Firebase. Events carry no personal data.
class Telemetry {
  Telemetry._();

  static bool _on = false;

  static Future<void> init() async {
    if (!AppConfig.firebaseEnabled) return;
    try {
      await Firebase.initializeApp();
      _on = true;
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
      unawaited(FirebaseAnalytics.instance.logAppOpen());
    } catch (e) {
      debugPrint('Telemetry init failed: $e');
    }
  }

  static bool get enabled => _on;

  /// Logs an event. Parameter values must be short strings or numbers.
  static void log(String name, [Map<String, Object>? params]) {
    if (!_on) return;
    unawaited(
      FirebaseAnalytics.instance
          .logEvent(name: name, parameters: params)
          .catchError((Object e) => debugPrint('Analytics error: $e')),
    );
  }
}
