import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../models/models.dart';

/// Formats [value] in [currencyCode], e.g. `$1,234` or `1,234 SAR`.
String formatMoney(BuildContext context, double value, String currencyCode) {
  final lang = Localizations.localeOf(context).languageCode;
  final c = Currency.byCode(currencyCode);
  final digits = value >= 100 ? 0 : 2;
  final n = NumberFormat.decimalPatternDigits(
    locale: lang,
    decimalDigits: digits,
  ).format(value);
  return c.prefix ? '${c.symbol}$n' : '$n ${c.symbol}';
}

String formatCount(BuildContext context, num value) {
  final lang = Localizations.localeOf(context).languageCode;
  return NumberFormat.decimalPattern(lang).format(value);
}

String two(int n) => n.toString().padLeft(2, '0');

/// Label under the vape-free day count. Arabic has four plural forms;
/// other locales only distinguish one from many.
String vapeFreeDaysLabel(BuildContext context, int days) {
  if (context.isArabic) {
    if (days == 1) return context.tr('dayVapeFreeOne');
    if (days == 2) return context.tr('dayVapeFreeTwo');
    if (days >= 11) return context.tr('daysVapeFreeMany');
    return context.tr('daysVapeFreeFew');
  }
  return context.tr(days == 1 ? 'dayVapeFree' : 'daysVapeFree');
}

/// Compact duration such as `3d 4h` or `12m`.
String shortDuration(BuildContext context, Duration d) {
  String t(String k, int n) => context.tr(k, {'n': formatCount(context, n)});
  if (d.inDays >= 1) {
    final h = d.inHours % 24;
    return h == 0
        ? t('durationDays', d.inDays)
        : '${t('durationDays', d.inDays)} ${t('durationHours', h)}';
  }
  if (d.inHours >= 1) {
    final m = d.inMinutes % 60;
    return m == 0
        ? t('durationHours', d.inHours)
        : '${t('durationHours', d.inHours)} ${t('durationMinutes', m)}';
  }
  return t('durationMinutes', d.inMinutes < 1 ? 1 : d.inMinutes);
}

/// Date such as `27 Nov` or `27 نوفمبر`, with the time when [withTime].
String formatDate(BuildContext context, DateTime d, {bool withTime = false}) {
  final base = '${formatCount(context, d.day)} ${context.tr('m${d.month}')}';
  if (!withTime) return base;
  return '$base, ${two(d.hour)}:${two(d.minute)}';
}
