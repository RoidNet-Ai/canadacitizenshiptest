import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// Apple App Tracking Transparency: ask once, before the ads SDK starts, and
/// only on iOS builds that ship ads. Builds with ads off never prompt.
Future<void> requestTrackingPermissionIfNeeded() async {
  if (!AppConfig.adsEnabled || !Platform.isIOS) return;
  try {
    // Let the first frame settle before the system prompt appears.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  } catch (e) {
    debugPrint('ATT request failed: $e');
  }
}
