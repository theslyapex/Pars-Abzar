import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/core/utils/persian_digits.dart';

void main() {
  group('PersianDigits', () {
    test('converts ASCII digits and preserves other characters', () {
      expect(
        PersianDigits.convert('Pars Abzar 2026 - 12.5%'),
        'Pars Abzar ۲۰۲۶ - ۱۲.۵%',
      );
    });

    test('leaves already Persian digits unchanged', () {
      expect(PersianDigits.convert('۱۴۰۵/۰۹/۳۰'), '۱۴۰۵/۰۹/۳۰');
    });

    test('supports mixed Persian and ASCII digits', () {
      expect(PersianDigits.convert('نسخه 1.2.3'), 'نسخه ۱.۲.۳');
    });
  });
}
