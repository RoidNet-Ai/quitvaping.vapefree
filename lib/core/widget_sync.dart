import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import 'l10n/strings.dart';
import 'models/models.dart';
import 'store/app_store.dart';

/// Pushes the numbers the Android home-screen widget shows. The default does
/// nothing so tests and unsupported platforms stay silent.
class WidgetSync {
  const WidgetSync();
  Future<void> push(AppState app, String langCode) async {}
}

final widgetSyncProvider = Provider<WidgetSync>((ref) => const WidgetSync());

class HomeWidgetSync extends WidgetSync {
  const HomeWidgetSync();

  @override
  Future<void> push(AppState app, String langCode) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final p = app.profile;
      final s = Strings(langCode);
      final cur = Currency.byCode(p.currency);
      final data = <String, String>{
        'quitAtMs': app.onboardingDone && p.quitAtMs != null
            ? '${p.quitAtMs}'
            : '',
        'weeklyCost': '${p.unitsPerWeek * p.costPerUnit}',
        'symbol': cur.symbol,
        'symbolPrefix': cur.prefix ? '1' : '0',
        'lblDay': s.t('dayVapeFree'),
        'lblDays': s.t('daysVapeFree'),
        'lblSaved': s.t('moneySaved'),
        'lblSetup': s.t('widgetSetup'),
        'lang': langCode,
      };
      for (final e in data.entries) {
        await HomeWidget.saveWidgetData<String>(e.key, e.value);
      }
      await HomeWidget.updateWidget(
        qualifiedAndroidName:
            'com.roidnet.quitvaping.vapefree.QuitWidgetProvider',
      );
    } catch (e) {
      debugPrint('Widget sync skipped: $e');
    }
  }
}
