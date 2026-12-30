import 'package:flutter/services.dart';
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

    test('normalizes Persian and Arabic-Indic digits to ASCII', () {
      expect(PersianDigits.toLatin('۱۴۰۵ و ١٢٣'), '1405 و 123');
    });

    test('input formatter converts digits and preserves selection', () {
      const oldValue = TextEditingValue.empty;
      const newValue = TextEditingValue(
        text: '123',
        selection: TextSelection.collapsed(offset: 3),
      );

      final result = PersianDigits.inputFormatter.formatEditUpdate(
        oldValue,
        newValue,
      );

      expect(result.text, '۱۲۳');
      expect(result.selection, const TextSelection.collapsed(offset: 3));
    });
  });
}
