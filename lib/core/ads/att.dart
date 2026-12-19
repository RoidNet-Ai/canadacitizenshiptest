import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// Apple App Tracking Transparency: ask once, before the ads SDK starts, and
/// only on iOS builds that ship ads. Builds with ads off never prompt.
Future<void> requestTrackingPermissionIfNeeded() async {
  if (!AppConfig.adsEnabled || !Platform.isIOS) return;

}
