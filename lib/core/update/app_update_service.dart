import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../firebase/firebase_init.dart';
import '../l10n/strings.dart';

/// Remote update check against Firestore `config/app_control`. Read only.
/// Resolution order: package-keyed map, then platform map (`android`/`ios`),
/// then root fields. Call from the Home screen after the first frame.
class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  Future<void> checkForUpdates(BuildContext context) async {
    if (!firebaseReady) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('config')
          .doc('app_control')
          .get();
      final data = doc.data();
      if (data == null) return;
      final info = await PackageInfo.fromPlatform();
      Map<String, dynamic> cfg = data;
      for (final key in [
        info.packageName.replaceAll('.', '_'),
        info.packageName,
        AppConfig.packageSuffix,
      ]) {
        if (data[key] is Map) {
          cfg = Map<String, dynamic>.from(data[key] as Map);
          break;
        }
      }
      final platform = Platform.isIOS ? 'ios' : 'android';
      final pcfg = cfg[platform] is Map
          ? Map<String, dynamic>.from(cfg[platform] as Map)
          : cfg;
      dynamic field(String k) => pcfg[k] ?? cfg[k] ?? data[k];

      final latest = (field('latest_version') ?? '').toString().trim();
      final minV = (field('min_version') ?? '').toString().trim();
      final raw = field('force_update');
      final forceFalse =
          raw == false || raw.toString().toLowerCase() == 'false';
      final forceTrue = raw == true || raw.toString().toLowerCase() == 'true';
      if (latest.isEmpty || !isVersionLower(info.version, latest)) return;
      final mandatory =
          !forceFalse &&
          (forceTrue ||
              (minV.isNotEmpty && isVersionLower(info.version, minV)));

      if (!context.mounted) return;
      final code = Localizations.localeOf(context).languageCode;
      final s = Strings(code);
      String text(String base, String fallback) =>
          (field('${base}_$code') ?? field('${base}_en') ?? fallback)
              .toString();
      final title = text('update_title', s.t('updTitle'));
      final msg = text('update_msg', s.t('updMsg', {'v': latest}));
      final url =
          (Platform.isIOS
              ? (field('store_url_ios') ?? field('store_url'))
              : (field('store_url_android') ?? field('store_url'))) ??
          (Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl);

      if (Platform.isAndroid && mandatory) {
        try {
          final u = await InAppUpdate.checkForUpdate();
          if (u.updateAvailability == UpdateAvailability.updateAvailable) {
            await InAppUpdate.performImmediateUpdate();
            return;
          }
        } catch (e) {
          debugPrint('In-app update failed, using dialog: $e');
        }
      }
      if (!context.mounted) return;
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
                  child: Text(s.t('updLater')),
                ),
              FilledButton(
                onPressed: () => launchUrl(
                  Uri.parse(url.toString()),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(s.t('updNow')),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      debugPrint('Update check skipped: $e');
    }
  }
}

/// True when [current] is an older version than [target] (build suffix ignored).
bool isVersionLower(String current, String target) {
  List<int> parts(String v) =>
      v.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  final c = parts(current), t = parts(target);
  final n = c.length > t.length ? c.length : t.length;
  for (var i = 0; i < n; i++) {
    final a = i < c.length ? c[i] : 0, b = i < t.length ? t[i] : 0;
    if (a != b) return a < b;
  }
  return false;
}
