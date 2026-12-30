import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/calculator/domain/age_calculator.dart';
import 'package:pars_abzar/features/calculator/domain/solar_date.dart';

void main() {
  group('SolarDate', () {
    test('converts the first day of 1405 to Gregorian calendar', () {
      expect(SolarDate(1405, 1, 1).toGregorian(), DateTime(2026, 3, 21));
    });

    test('converts Gregorian date to Solar Hijri', () {
      expect(SolarDate.fromGregorian(DateTime(2026, 3, 21)).toString(),
          '1405/01/01');
    });

    test('validates month lengths and leap Esfand', () {
      expect(SolarDate(1403, 12, 30).isValid, isTrue);
      expect(SolarDate(1404, 12, 30).isValid, isFalse);
      expect(SolarDate(1404, 7, 31).isValid, isFalse);
    });
  });

  group('AgeCalculator', () {
    test('calculates exact Solar Hijri years, months, and days', () {
      final result = AgeCalculator.calculate(
        birthDate: const SolarDate(1400, 5, 10),
        today: DateTime(2026, 3, 21),
      );

      expect(result.years, 4);
      expect(result.months, 7);
      expect(result.days, 21);
      expect(result.totalDays, 1693);
    });

    test('borrows days from the previous Solar Hijri month', () {
      final result = AgeCalculator.calculate(
        birthDate: const SolarDate(1404, 12, 20),
        today: DateTime(2026, 3, 30),
      );

      expect(result.years, 0);
      expect(result.months, 0);
      expect(result.days, 20);
    });

    test('rejects invalid and future dates', () {
      expect(
        () => AgeCalculator.calculate(
          birthDate: const SolarDate(1404, 12, 30),
          today: DateTime(2026, 3, 21),
        ),
        throwsArgumentError,
      );
      expect(
        () => AgeCalculator.calculate(
          birthDate: const SolarDate(1405, 1, 2),
          today: DateTime(2026, 3, 21),
        ),
        throwsArgumentError,
      );
    });
  });
}
