import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/calculator/domain/bmi_calculator.dart';

void main() {
  group('BmiCalculator', () {
    test('calculates BMI and healthy weight range', () {
      final result = BmiCalculator.calculate(weightKg: 75, heightCm: 175);
      expect(result.bmi, closeTo(24.4898, 0.001));
      expect(result.category, BmiCategory.normal);
      expect(result.minimumHealthyWeightKg, closeTo(56.65625, 0.001));
      expect(result.maximumHealthyWeightKg, closeTo(76.25625, 0.001));
    });

    test('classifies underweight', () {
      expect(BmiCalculator.calculate(weightKg: 50, heightCm: 180).category,
          BmiCategory.underweight);
    });

    test('classifies overweight', () {
      expect(BmiCalculator.calculate(weightKg: 80, heightCm: 170).category,
          BmiCategory.overweight);
    });

    test('classifies obesity', () {
      expect(BmiCalculator.calculate(weightKg: 100, heightCm: 170).category,
          BmiCategory.obesity);
    });

    test('uses the exact adult category boundaries', () {
      expect(BmiCalculator.calculate(weightKg: 18.5, heightCm: 100).category,
          BmiCategory.normal);
      expect(BmiCalculator.calculate(weightKg: 25, heightCm: 100).category,
          BmiCategory.overweight);
      expect(BmiCalculator.calculate(weightKg: 30, heightCm: 100).category,
          BmiCategory.obesity);
    });

    test('parses Persian and Arabic-Indic decimal values', () {
      expect(BmiCalculator.parseNumber('۷۲٫۵'), 72.5);
      expect(BmiCalculator.parseNumber('٧٢,٥'), 72.5);
      expect(BmiCalculator.parseNumber(''), isNull);
    });

    test('rejects invalid measurements', () {
      expect(() => BmiCalculator.calculate(weightKg: 0, heightCm: 170),
          throwsArgumentError);
      expect(() => BmiCalculator.calculate(weightKg: 501, heightCm: 170),
          throwsArgumentError);
      expect(() => BmiCalculator.calculate(weightKg: 70, heightCm: 0),
          throwsArgumentError);
      expect(() => BmiCalculator.calculate(weightKg: 70, heightCm: 251),
          throwsArgumentError);
      expect(() => BmiCalculator.calculate(weightKg: double.nan, heightCm: 170),
          throwsArgumentError);
    });
  });
}
