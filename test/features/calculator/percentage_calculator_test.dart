import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/calculator/domain/percentage_calculator.dart';

void main() {
  group('PercentageCalculator', () {
    test('calculates a percentage of a number', () {
      expect(
        PercentageCalculator.calculate(percentage: 15, number: 200),
        30,
      );
    });

    test('parses Persian and Arabic-Indic decimal digits', () {
      expect(PercentageCalculator.parse('۱۲٫۵'), 12.5);
      expect(PercentageCalculator.parse('١٢,٥'), 12.5);
    });

    test('returns null for empty or invalid input', () {
      expect(PercentageCalculator.parse(''), isNull);
      expect(PercentageCalculator.parse('۱۲الف'), isNull);
    });

    test('formats results without unnecessary trailing zeroes', () {
      expect(PercentageCalculator.format(25.5), '25.5');
      expect(PercentageCalculator.format(10), '10');
    });
  });
}
