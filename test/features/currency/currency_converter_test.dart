import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/currency/domain/currency_converter.dart';

void main() {
  group('CurrencyConverter', () {
    const rates = <String, double>{
      'USD': 1, 'EUR': 0.9, 'GBP': 0.8, 'AED': 3.67, 'IRR': 42000,
    };

    test('converts from a base currency using cross rates', () {
      final result = CurrencyConverter.convert(
        amount: 100, fromCode: 'EUR', toCode: 'USD', ratesFromUsd: rates);
      expect(result, closeTo(111.111111, 0.000001));
    });

    test('converts between two non-base currencies', () {
      final result = CurrencyConverter.convert(
        amount: 10, fromCode: 'GBP', toCode: 'AED', ratesFromUsd: rates);
      expect(result, closeTo(45.875, 0.000001));
    });

    test('returns the same amount when source and target are equal', () {
      expect(CurrencyConverter.convert(
        amount: 123.45, fromCode: 'USD', toCode: 'USD', ratesFromUsd: rates), 123.45);
    });

    test('rejects invalid and unavailable rates', () {
      expect(() => CurrencyConverter.convert(
        amount: -1, fromCode: 'USD', toCode: 'EUR', ratesFromUsd: rates),
        throwsArgumentError);
      expect(() => CurrencyConverter.convert(
        amount: 10, fromCode: 'USD', toCode: 'XXX', ratesFromUsd: rates),
        throwsArgumentError);
    });

    test('parses Persian and Arabic-Indic decimal digits', () {
      expect(CurrencyConverter.parseNumber('۱۲٫۵'), 12.5);
      expect(CurrencyConverter.parseNumber('١٢,٥'), 12.5);
      expect(CurrencyConverter.parseNumber('۱٬۲۰۰٬۰۰۰'), 1200000);
    });

    test('formats amounts with grouped integer digits', () {
      expect(CurrencyConverter.formatAmount(1234567), '1٬234٬567');
      expect(CurrencyConverter.formatAmount(12.5), '12٫5');
    });
  });
}
