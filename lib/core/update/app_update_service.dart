import 'package:material_ui/material_ui.dart';

/// Remote update check. There is no Firebase project in this build, so
/// there is nothing to check against and this does nothing. Kept so the
/// Home screen call site stays unchanged.
class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  Future<void> checkForUpdates(BuildContext context) async {}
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
