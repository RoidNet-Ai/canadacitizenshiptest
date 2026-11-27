import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../i18n/tr.dart';
import 'telemetry.dart';

/// Remote update prompt driven by the Firestore document `config/app_control`.
/// Read-only: this app never writes to Firestore. Supports an optional and a
/// mandatory update, keyed by package name, platform or root fields.
class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  bool _checked = false;

  Future<void> checkForUpdates(BuildContext context) async {
    if (!Telemetry.enabled || _checked) return;
    _checked = true;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('config')
          .doc('app_control')
          .get();
      final data = doc.data();
      if (data == null) return;
      final info = await PackageInfo.fromPlatform();
      final key = info.packageName.replaceAll('.', '_');
      var config = data;
      for (final k in [key, info.packageName, AppConfig.packageSuffix]) {
        if (data[k] is Map) {
          config = Map<String, dynamic>.from(data[k] as Map);
          break;
        }
      }
      final platform = Platform.isIOS ? 'ios' : 'android';
      final scoped = config[platform] is Map
          ? Map<String, dynamic>.from(config[platform] as Map)
          : config;
      dynamic field(String k) => scoped[k] ?? config[k] ?? data[k];

      final latest = (field('latest_version') ?? '').toString().trim();
      final min = (field('min_version') ?? '').toString().trim();
      if (latest.isEmpty || !_lower(info.version, latest)) return;
      final rawForce = field('force_update').toString().toLowerCase();
      final mandatory =
          rawForce == 'true' || (rawForce != 'false' && min.isNotEmpty && _lower(info.version, min));
      final ar = Lang.code == 'ar';
      final title = (field(ar ? 'update_title_ar' : 'update_title_en') ??
              (ar ? 'تحديث جديد متوفر' : 'New update available'))
          .toString();
      final msg = (field(ar ? 'update_msg_ar' : 'update_msg_en') ??
              (ar
                  ? 'يتوفر إصدار جديد ($latest). يرجى التحديث الآن.'
                  : 'A new version ($latest) is available. Please update now.'))
          .toString();
      final fallback = Platform.isIOS && AppConfig.appStoreUrl.isNotEmpty
          ? AppConfig.appStoreUrl
          : AppConfig.playStoreUrl;
      final url = (field(Platform.isIOS ? 'store_url_ios' : 'store_url_android') ??
              field('store_url') ??
              fallback)
          .toString();

      if (Platform.isAndroid && mandatory) {
        try {
          final u = await InAppUpdate.checkForUpdate();
          if (u.updateAvailability == UpdateAvailability.updateAvailable) {
            await InAppUpdate.performImmediateUpdate();
            return;
          }
        } catch (e) {
          debugPrint('In-app update unavailable, using dialog: $e');
        }
      }
      if (!context.mounted) return;
      Telemetry.log('update_prompt', {'mandatory': mandatory ? 1 : 0});
      await showDialog<void>(
        context: context,
        barrierDismissible: !mandatory,
        builder: (ctx) => PopScope(
          canPop: !mandatory,
          child: AlertDialog(
            title: Text(title),
            content: Text(msg),
            actions: [
              if (!mandatory)
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(tr('Later')),
                ),
              FilledButton(
                onPressed: () async {
                  final uri = Uri.parse(url);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                child: Text(tr('Update now')),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      debugPrint('AppUpdateService error: $e');
    }
  }

  bool _lower(String current, String target) {
    List<int> parts(String v) =>
        v.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final c = parts(current);
    final t = parts(target);
    for (var i = 0; i < (c.length > t.length ? c.length : t.length); i++) {
      final a = i < c.length ? c[i] : 0;
      final b = i < t.length ? t[i] : 0;
      if (a != b) return a < b;
    }
    return false;
  }
}

/// Runs the update check once the home screen is mounted.
class UpdateOnLaunch extends StatefulWidget {
  const UpdateOnLaunch({super.key, required this.child});
  final Widget child;

  @override
  State<UpdateOnLaunch> createState() => _UpdateOnLaunchState();
}

class _UpdateOnLaunchState extends State<UpdateOnLaunch> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateService.instance.checkForUpdates(context);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
