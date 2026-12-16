import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../models/models.dart';

const _arSymbols = <String, String>{
  'SAR': 'ر.س',
  'AED': 'د.إ',
  'QAR': 'ر.ق',
  'KWD': 'د.ك',
  'BHD': 'د.ب',
  'OMR': 'ر.ع',
  'EGP': 'ج.م',
  'JOD': 'د.أ',
  'MAD': 'د.م',
};

/// Formats [value] in [currencyCode], e.g. `$1,234` or `1,234 SAR`.
String formatMoney(BuildContext context, double value, String currencyCode) {
  final lang = Localizations.localeOf(context).languageCode;
  final c = Currency.byCode(currencyCode);
  final digits = value >= 100 ? 0 : 2;
  final n = NumberFormat.decimalPatternDigits(
    locale: 'en', // Latin digits in every language (owner rule)
    decimalDigits: digits,
  ).format(value);
  final sym = lang == 'ar' ? (_arSymbols[c.code] ?? c.symbol) : c.symbol;
  return c.prefix ? '$sym$n' : '$n $sym';
}

String formatCount(BuildContext context, num value) {
  final lang = Localizations.localeOf(context).languageCode;
  return NumberFormat.decimalPattern('en').format(value); // Latin digits always
}

String two(int n) => n.toString().padLeft(2, '0');

/// Converts Arabic-Indic (0660-0669) and Persian (06F0-06F9) digits to
/// Latin and treats a comma or the Arabic decimal mark as the decimal
/// separator, so numeric parsing works in every locale.
String normalizeNumeric(String s) {
  final b = StringBuffer();
  for (final ch in s.codeUnits) {
    if (ch >= 0x0660 && ch <= 0x0669) {
      b.writeCharCode(ch - 0x0660 + 0x30);
    } else if (ch >= 0x06F0 && ch <= 0x06F9) {
      b.writeCharCode(ch - 0x06F0 + 0x30);
    } else if (ch == 0x2C || ch == 0x066B) {
      b.write('.');
    } else {
      b.writeCharCode(ch);
    }
  }
  return b.toString();
}

/// Check-in streak label. Arabic has four plural forms; other locales
/// only distinguish one from many.
String checkInStreakLabel(BuildContext context, int n) {
  if (context.isArabic) {
    if (n == 1) return context.tr('ciStreakOne');
    if (n == 2) return context.tr('ciStreakTwo');
    if (n >= 11) return context.tr('ciStreakMany', {'n': '$n'});
    return context.tr('ciStreakFew', {'n': '$n'});
  }
  return context.tr(n == 1 ? 'ciStreakOne' : 'ciStreak', {'n': '$n'});
}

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
