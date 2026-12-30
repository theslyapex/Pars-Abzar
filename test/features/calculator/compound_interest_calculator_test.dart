import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/calculator/domain/compound_interest_calculator.dart';

void main() {
  group('CompoundInterestCalculator', () {
    test('calculates compound growth for an initial lump sum', () {
      final result = CompoundInterestCalculator.calculate(
        initialPrincipal: 1000000,
        monthlyContribution: 0,
        annualRatePercent: 12,
        months: 12,
      );
      expect(result.finalBalance, 1126825);
      expect(result.totalContributed, 1000000);
      expect(result.totalInterest, result.finalBalance - result.totalContributed);
    });

    test('adds monthly contributions at the end of each month', () {
      final result = CompoundInterestCalculator.calculate(
        initialPrincipal: 0,
        monthlyContribution: 100000,
        annualRatePercent: 12,
        months: 12,
      );
      expect(result.totalContributed, 1200000);
      expect(result.finalBalance, greaterThan(1200000));
      expect(result.snapshots.last.month, 12);
    });

    test('beginning-of-month contributions grow more than end-of-month ones', () {
      final end = CompoundInterestCalculator.calculate(
        initialPrincipal: 1000000,
        monthlyContribution: 100000,
        annualRatePercent: 12,
        months: 12,
      );
      final beginning = CompoundInterestCalculator.calculate(
        initialPrincipal: 1000000,
        monthlyContribution: 100000,
        annualRatePercent: 12,
        months: 12,
        timing: ContributionTiming.beginningOfMonth,
      );
      expect(beginning.finalBalance, greaterThan(end.finalBalance));
      expect(beginning.totalContributed, end.totalContributed);
    });

    test('handles a zero interest rate', () {
      final result = CompoundInterestCalculator.calculate(
        initialPrincipal: 500000,
        monthlyContribution: 100000,
        annualRatePercent: 0,
        months: 10,
      );
      expect(result.finalBalance, 1500000);
      expect(result.totalInterest, 0);
    });

    test('calculates effective annual rate from monthly compounding', () {
      final result = CompoundInterestCalculator.calculate(
        initialPrincipal: 1000,
        monthlyContribution: 0,
        annualRatePercent: 12,
        months: 12,
      );
      expect(result.effectiveAnnualRatePercent, closeTo(12.6825, 0.001));
    });

    test('creates annual snapshots and includes a non-year-end final month', () {
      final result = CompoundInterestCalculator.calculate(
        initialPrincipal: 10000,
        monthlyContribution: 500,
        annualRatePercent: 5,
        months: 30,
      );
      expect(result.snapshots.map((item) => item.month).toList(), [12, 24, 30]);
    });

    test('parses Persian and Arabic-Indic decimal numbers', () {
      expect(CompoundInterestCalculator.parseNumber('۱۲٫۵'), 12.5);
      expect(CompoundInterestCalculator.parseNumber('١٢,٥'), 12.5);
      expect(CompoundInterestCalculator.parseNumber('۱٬۲۰۰٬۰۰۰'), 1200000);
    });

    test('rejects invalid values and zero total investment', () {
      expect(
        () => CompoundInterestCalculator.calculate(
          initialPrincipal: 0,
          monthlyContribution: 0,
          annualRatePercent: 10,
          months: 12,
        ),
        throwsArgumentError,
      );
      expect(
        () => CompoundInterestCalculator.calculate(
          initialPrincipal: -1,
          monthlyContribution: 100,
          annualRatePercent: 10,
          months: 12,
        ),
        throwsArgumentError,
      );
      expect(
        () => CompoundInterestCalculator.calculate(
          initialPrincipal: 100,
          monthlyContribution: 0,
          annualRatePercent: -1,
          months: 12,
        ),
        throwsArgumentError,
      );
      expect(
        () => CompoundInterestCalculator.calculate(
          initialPrincipal: 100,
          monthlyContribution: 0,
          annualRatePercent: 10,
          months: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => CompoundInterestCalculator.calculate(
          initialPrincipal: 100,
          monthlyContribution: 0,
          annualRatePercent: 10,
          months: 961,
        ),
        throwsArgumentError,
      );
      expect(
        () => CompoundInterestCalculator.calculate(
          initialPrincipal: double.infinity,
          monthlyContribution: 100,
          annualRatePercent: 10,
          months: 12,
        ),
        throwsArgumentError,
      );
    });
  });
}
