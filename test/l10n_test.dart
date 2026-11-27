import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/l10n/strings.dart';

void main() {
  final en = Strings.table['en']!;
  final slots = RegExp(r'\{(\w+)\}');
  Set<String> ph(String s) =>
      slots.allMatches(s).map((m) => m.group(1)!).toSet();

  for (final code in Strings.supported) {
    group('Strings $code', () {
      final t = Strings.table[code]!;
      test('has exactly the English keys', () {
        expect(t.keys.toSet().difference(en.keys.toSet()), isEmpty);
        expect(en.keys.toSet().difference(t.keys.toSet()), isEmpty);
      });
      test('keeps every placeholder', () {
        for (final k in en.keys) {
          expect(ph(t[k]!), ph(en[k]!), reason: '$code/$k');
        }
      });
      test('no empty values', () {
        expect(t.values.where((v) => v.trim().isEmpty), isEmpty);
      });
    });
  }

  test('Arabic never uses the transliterated vape word', () {
    final ar = Strings.table['ar']!;
    expect(ar.values.where((v) => v.contains('فيب')), isEmpty);
  });
}
